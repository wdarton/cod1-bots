// CodBots game DLL for Call of Duty 1.5 multiplayer (host side only).
//
// The engine loads <fs_game>/game_mp_x86.dll. This one loads the original Main/game_mp_x86.dll and
// passes every call through, except that for engine test clients it:
//   - supplies the input chosen by scripts in cvar codbots_in<slot> instead of the engine's random input
//   - dates that input with the frame it belongs to; the engine leaves the date empty, and other players' games then
//     draw a bot one frame ahead of where it is, which shows as a twitch at every change of direction
//   - connects them with the name in cvar codbots_nextname
//   - frees slots that stock 1.5 never frees (kicked bots, and bots left over from the previous map)
//   - removes the bot in slot n-1 when scripts set codbots_kick to n. Never a person: only test clients qualify
//   - prints the text in codbots_print to the host's console
// No engine or game code is patched and no original file is changed.
//
// codbots_in<slot>: 0 = stock random input, otherwise bit-packed:
//   0-7 buttons | 8-15 wbuttons | 16-17 forward | 18-19 right | 20-21 up (1 = +127, 2 = -127)
//   22-29 weapon index (0 = keep current) | 30 always set for managed bots
// Two more numbers may follow, forward and right from -127 to 127. They replace bits 16-19 for walking in any
// direction and at any pace, so that a bot can turn its view smoothly without leaving its route.
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef int (__cdecl *syscall_t)(int, ...);
typedef int (__cdecl *vmmain_t)(int, ...);
typedef void (__cdecl *dllentry_t)(syscall_t);

// Engine -> game commands and game -> engine calls, read from CoDMP.exe 1.5 (see tools/traps.js).
enum { GAME_INIT = 1, GAME_RUN_FRAME = 11 };
enum { G_PRINT = 0, G_CVAR_SET = 6, G_CVAR_INT = 7, G_CVAR_STRING = 9, G_DROP_CLIENT = 26,
       G_GET_USERINFO = 33, G_SET_USERINFO = 34, G_GET_USERCMD = 57, G_ADD_TEST_CLIENT = 69 };

typedef struct {
	int serverTime;
	unsigned char buttons, wbuttons, weapon, flags;
	int angles[3];
	signed char forward, right, up, pad;
} usercmd_t;

// Server state in CoDMP.exe 1.5. Only used after engineMatches().
#define CLIENTS       (*(char **)0x0197F1B0)
#define CLIENT_SIZE   0x5A9B4
#define SV_MAXCLIENTS (*(char **)0x019942B0)   // cvar_t *, integer at +0x20
#define CL_STATE      0x0                      // 0 free, 1 zombie, 2 connected, 3 primed, 4 active
#define CL_ADDRTYPE   0x52948                  // 0 = test client
#define CL_NOTIMEOUT  0x5A988                  // set on test clients; keeps a kicked one from being freed
#define MAX_SLOTS     64

static HMODULE original;
static syscall_t engine;
static vmmain_t originalMain;
static int supported, addingBot;
static int frameTime, inFrame;     // time of the last game frame, and whether one is running now
static char nextName[32];
static signed char botCvar[MAX_SLOTS];

static int engineMatches(void)
{
	// The engine's bot loop calling its test-client think function.
	const unsigned char *p = (const unsigned char *)0x46025F;
	MEMORY_BASIC_INFORMATION m;
	int rel;
	if (GetModuleHandleA(NULL) != (HMODULE)0x400000) return 0;
	if (!VirtualQuery(p, &m, sizeof m) || m.State != MEM_COMMIT || (m.Protect & (PAGE_NOACCESS | PAGE_GUARD))) return 0;
	memcpy(&rel, p + 1, 4);
	return p[0] == 0xE8 && 0x46025F + 5 + rel == 0x460100;
}

static char *client(int slot)
{
	if (!supported || !CLIENTS || !SV_MAXCLIENTS || slot < 0 || slot >= MAX_SLOTS) return NULL;
	if (slot >= *(int *)(SV_MAXCLIENTS + 0x20)) return NULL;
	return CLIENTS + slot * CLIENT_SIZE;
}

static int isTestClient(int slot)
{
	char *c = client(slot);
	return c && *(int *)(c + CL_STATE) != 0 && *(int *)(c + CL_ADDRTYPE) == 0;
}

static signed char axis(int bits) { bits &= 3; return bits == 1 ? 127 : bits == 2 ? -127 : 0; }
static signed char pace(long v) { return (signed char)(v > 127 ? 127 : v < -127 ? -127 : v); }

static void applyInput(int slot, usercmd_t *cmd)
{
	char name[24], text[48], *p;
	int v, fps;
	snprintf(name, sizeof name, "codbots_in%d", slot);
	text[0] = 0;
	engine(G_CVAR_STRING, name, text, (int)sizeof text);
	v = (int)strtol(text, &p, 10);
	if (!v) return;
	cmd->buttons = (unsigned char)v;
	cmd->wbuttons = (unsigned char)(v >> 8);
	cmd->forward = axis(v >> 16);
	cmd->right = axis(v >> 18);
	cmd->up = axis(v >> 20);
	if (*p) {
		cmd->forward = pace(strtol(p, &p, 10));
		cmd->right = pace(strtol(p, &p, 10));
	}
	if ((v >> 22) & 0xFF) cmd->weapon = (unsigned char)(v >> 22);
	// Bots move just before the game frame that shows the result.
	fps = engine(G_CVAR_INT, "sv_fps");
	if (!inFrame && frameTime > 0 && fps >= 5 && fps <= 1000) cmd->serverTime = frameTime + 1000 / fps;
}

// Replace the value of \name\ in an info string, if the result fits.
static void renameInfo(char *info, int size, const char *name)
{
	char out[1024], *v = strstr(info, "\\name\\"), *end;
	int n;
	if (!v) return;
	v += 6;
	end = strchr(v, '\\');
	n = snprintf(out, sizeof out, "%.*s%s%s", (int)(v - info), info, name, end ? end : "");
	if (n > 0 && n < (int)sizeof out && n < size) memcpy(info, out, n + 1);
}

static int __cdecl syscallHook(int cmd, int a, int b, int c, int d, int e, int f, int g, int h, int i, int j, int k, int l)
{
	int r;
	if (supported && cmd == G_ADD_TEST_CLIENT) {
		char *p;
		engine(G_CVAR_STRING, "codbots_nextname", nextName, (int)sizeof nextName);
		for (p = nextName; *p; p++) if (*p == '\\' || *p == '"' || *p == ';') *p = '_';
		addingBot = 1;
		r = engine(cmd, a, b, c, d, e, f, g, h, i, j, k, l);
		addingBot = 0;
		return r;
	}
	r = engine(cmd, a, b, c, d, e, f, g, h, i, j, k, l);
	if (cmd == G_GET_USERCMD && isTestClient(a)) applyInput(a, (usercmd_t *)b);
	// Connecting is synchronous, so the only client asked about here is the new bot. Its slot is not marked in use yet.
	if (cmd == G_GET_USERINFO && addingBot && nextName[0] && client(a)) {
		renameInfo((char *)b, c, nextName);
		engine(G_SET_USERINFO, a, b);
	}
	return r;
}

// Runs before each server frame, when no test client is part-way through connecting.
static void tendSlots(void)
{
	int s;
	for (s = 0; s < MAX_SLOTS; s++) {
		char *c = client(s), name[24];
		int bot = 0;
		if (c && isTestClient(s)) {
			int state = *(int *)(c + CL_STATE);
			if (state == 2) engine(G_DROP_CLIENT, s, "EXE_DISCONNECTED");
			if (state <= 2) *(int *)(c + CL_NOTIMEOUT) = 0;
			bot = state > 2;
		}
		if (bot != botCvar[s]) {
			botCvar[s] = (signed char)bot;
			snprintf(name, sizeof name, "codbots_bot%d", s);
			engine(G_CVAR_SET, name, bot ? "1" : "0");
		}
	}
}

// Two things scripts cannot do themselves in 1.5.
static void scriptRequests(void)
{
	char text[1024], *p;
	int n = engine(G_CVAR_INT, "codbots_kick");
	if (n) {
		engine(G_CVAR_SET, "codbots_kick", "0");
		if (n > 0 && isTestClient(n - 1)) engine(G_DROP_CLIENT, n - 1, "EXE_PLAYERKICKED");
	}
	text[0] = 0;
	engine(G_CVAR_STRING, "codbots_print", text, (int)sizeof text - 1);
	if (text[0]) {
		engine(G_CVAR_SET, "codbots_print", "");
		for (p = text; *p; p++) if (*p == '%') *p = ' ';
		strcpy(p, "\n");
		engine(G_PRINT, text);
	}
}

__declspec(dllexport) int __cdecl vmMain(int cmd, int a, int b, int c, int d, int e, int f, int g, int h, int i, int j, int k, int l)
{
	if (!originalMain) return -1;
	if (cmd == GAME_INIT) {
		memset(botCvar, -1, sizeof botCvar);
		frameTime = inFrame = 0;
		engine(G_CVAR_SET, "codbots_native", supported ? "3" : "0");   // 2: codbots_kick and codbots_print work, 3: any pace and direction
		engine(G_PRINT, supported ? "CodBots: bot input control is active\n"
		                          : "CodBots: this is not CoD 1.5; bots are disabled\n");
	}
	if (cmd == GAME_RUN_FRAME && supported) {
		int r;
		tendSlots();
		scriptRequests();
		frameTime = a;
		inFrame = 1;
		r = originalMain(cmd, a, b, c, d, e, f, g, h, i, j, k, l);
		inFrame = 0;
		return r;
	}
	return originalMain(cmd, a, b, c, d, e, f, g, h, i, j, k, l);
}

__declspec(dllexport) void __cdecl dllEntry(syscall_t syscall)
{
	char path[MAX_PATH + 32], *slash;
	dllentry_t entry;
	engine = syscall;
	GetModuleFileNameA(NULL, path, MAX_PATH);
	slash = strrchr(path, '\\');
	strcpy(slash ? slash + 1 : path, "Main\\game_mp_x86.dll");
	original = LoadLibraryA(path);
	entry = original ? (dllentry_t)(void *)GetProcAddress(original, "dllEntry") : NULL;
	originalMain = original ? (vmmain_t)(void *)GetProcAddress(original, "vmMain") : NULL;
	if (!entry || !originalMain) {
		originalMain = NULL;
		MessageBoxA(NULL, path, "CodBots could not load the original game DLL", MB_ICONERROR);
		return;
	}
	supported = engineMatches();
	entry((syscall_t)(void *)syscallHook);
}

BOOL WINAPI DllMain(HINSTANCE self, DWORD reason, LPVOID exiting)
{
	(void)self;
	// The engine reloads the game DLL between maps; the original must start fresh as well.
	if (reason == DLL_PROCESS_DETACH && !exiting && original) FreeLibrary(original);
	return TRUE;
}
