CodBots 2.0 for Call of Duty (2003) multiplayer, game patch 1.5
===============================================================

Bots that walk, take cover, aim and shoot like players, for matches with a few
friends or on your own. They use the same weapons, damage and rules as people,
and they cannot see through walls or bushes.

This version covers all six modes of the game on the 16 maps that came with it:
Deathmatch, Team Deathmatch, Headquarters, Retrieval, Behind Enemy Lines, and
Search and Destroy on the 14 maps that offer it (all but Chateau and Ship).


NEW IN 2.0
----------
- All 16 maps of the game, before it was three.
- Headquarters, Search and Destroy, Retrieval and Behind Enemy Lines, before it
  was only Deathmatch and Team Deathmatch.
- Teamwork: bots call out enemies, come to help, go in pairs, and do what you
  say with the game's own voice messages.
- Everybody moves more smoothly on the screens of the host and of people on the
  same network: the server now moves players 40 times a second instead of 20.
- Fixed: in a match started from the game window, bots could stand still for
  good after the map was restarted.

To update from 1.0 or 1.1: keep a copy of your codbots_settings.cfg if you
changed it. Delete the old folder "codbots", copy the new one, and put your file
back in. It still works. New settings that are missing in it use their normal
values.


WHAT YOU NEED
-------------
- Call of Duty 1.5 on Windows (Game of the Year Edition, or patched to 1.5)
- The AWE mod by Bell, version 1.4.4, in the game's Main folder. If you do not
  have wcanka_awe_v1.4.4.pk3 there, get AWE first (originally at awemod.com)

Only the host needs CodBots. People who join need nothing extra, just the same
game and mods as before, and nothing is downloaded to their PC.


INSTALL
-------
1. Copy the folder "codbots" into the game folder, next to CoDMP.exe and Main.
   Nothing else is copied and no file of the game is changed.
2. That is all.

If the game is in "Program Files", Windows asks for permission when you copy the
folder, and Notepad may not be allowed to save the settings file there. In that
case copy the file to your desktop, change it there, and copy it back.


PLAY
----
Double-click "Play with bots.cmd" in the codbots folder. It asks for the mode
and the map and starts the match.

Friends on the same network find it under Multiplayer > Join Game, or type
    connect 192.168.1.20
in their console, with the address of your PC. Over the internet they need
your public address, and your router has to pass on UDP port 28960 to your PC.
Joining over the internet has not been tested with this version.

During the match, open the console with the key left of 1 (~ or ^) and type
    codbots_help 1        all commands
    codbots_report 1      who is playing, and anything that needs attention
COMMANDS.txt explains them all.

Bots on your team listen to the game's own voice messages: press V, 1, 1 for
"Follow me!", V, 1, 7 for "Squad, hold this position!", and so on. The list is
in COMMANDS.txt under GIVING ORDERS.

Your own settings
    codbots_settings.cfg, in the codbots folder, holds the number of bots,
    their difficulty, names and teams. Open it with Notepad.
    To use your own AWE settings as well, remove the two slashes in front of
    "exec awe_mod.cfg" at the end of that file and put in your file's name.

A dedicated server
    In the codbots folder, copy server_example.cfg to server.cfg, give the
    server a name in it, and double-click "Dedicated server.cmd". The file
    explains how to set a password for joining and one for managing the server
    from another computer.
    A window called "CoD Console" opens. You can type commands there, and
    closing it stops the server.
    The server is for your own network. To list it on the internet, change
    "dedicated 1" to "dedicated 2" in that .cmd file.


REMOVE
------
Delete the folder "codbots". The game and your other mods are as they were.
Starting the game the usual way never loads CodBots, even while it is installed.

Keys and picture settings that you change while playing with bots are kept in
the same folder, apart from your usual ones. If the game is in "Program Files",
Windows may keep them in a folder "codbots" of its own instead, somewhere under
%LOCALAPPDATA%\VirtualStore. You can delete that one as well.


HOW MANY PLAYERS
----------------
@PLAYERS@


GOOD TO KNOW
------------
- Windows may warn about game_mp_x86.dll, because it is not signed. It is a
  small add-on that gives scripts control of the bots; its source is included
  in the source folder. If Windows blocks it, no bots will join and
  codbots_report 1 says so. Everything else in the game keeps working.
- PunkBuster is switched off in matches started with these files. Bots have not
  been tested with it.
- On other maps bots stay where they spawn.
- In Behind Enemy Lines the game decides who is hunted and who hunts, so the
  settings for one side, for balancing and for locks do nothing there. The
  number of bots works as in the other modes.
- Bots do not pick up weapons, lie down or use mounted guns, and climb only some
  of the ladders.
- Bots now and then get caught on rubble for a few seconds.
- In Search and Destroy and Retrieval bots do not go looking for the last enemy.
  If that one hides, the round goes on until the time is up.
- On Ship a few starting points have no way down that bots know. A bot that
  starts there gives up after a while and starts again somewhere else.
- Leave AWE's own setting scr_awe_bots at 0.


CHECKING THE FILES
------------------
SHA256SUMS.txt lists a fingerprint of every file, to see whether a copy is
complete and unchanged. You do not need it to play. To check a file, open a
command prompt in its folder and compare what this prints with the list:
    certutil -hashfile game_mp_x86.dll SHA256


CREDITS
-------
AWE by Bell (awemod.com) and the contributors named in it. The file
_user_Ravir_admin.gsc comes from AWE
(admin tools by Ravir); one line was added to start CodBots.
Call of Duty is a trademark of its owner. No game files are included.
