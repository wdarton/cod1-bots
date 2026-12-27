# Closing the game after tests

While a game window is open, the game keeps a file `__CoDMP` with its process number in the folder it was started from. It deletes the file when it closes properly. If the file is still there at the next start, the game asks about safe mode and waits. Tests used to start the game from the game folder, so a test that was cut off made the next start ask, yours included.

Now (`tools/gamewindow.js`):

- **Own folder.** Every test and every launcher in `validate/` starts the game from `testenv/<instance>/run`. The marker is created there and never in the game folder. Leftovers of an earlier run are cleared before each start.
- **Closing.** Matches hosted in a window get the console command `quit` first. Then windows are closed the way the X does it, once a second for up to 12 seconds. Only after that are they stopped hard.
- **Interrupted tests.** `tools/guard.js` runs while tests run. When a test script is gone but its game is not, it closes the game within a few seconds and writes a line to `testenv/guard.log`.
- **Your own games.** A window you play in is never closed, also not one from `validate/`. A test that needs a window says "Call of Duty is open. Close it first" instead of starting.

`node tools/closetest.js` ends games and tests in every rude way and checks all of this (9 checks, about 90 seconds, opens a window a few times).

If your own game ever crashes outside the tests, it will still ask at its next start. That is the game's normal behaviour and nothing here changes it.
