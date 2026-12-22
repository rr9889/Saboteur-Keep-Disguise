# Keep Disguise (The Saboteur)

When enemies see through your disguise, Sean **keeps the uniform** instead of having it stripped off.
The alarm still goes off and enemies still attack; you just don't lose the outfit.
You can still take the disguise off yourself as usual.

**Game version:** GOG (unmodified `Saboteur.exe`, SHA-256 `628cdbb64a5317fef66d3c2fe87ab063b0c659dfc92f5882b85828f90568e4ef`).
The installer checks the file and changes nothing if it is a different exe. Steam is not supported.

## Install
1. Close the game.
2. Download `Saboteur-Keep-Disguise-1.0.0.zip` from [Releases](../../releases) and extract the folder into the game folder (next to `Saboteur.exe`).
3. Double-click `Install.bat`.

The installer backs up the original exe as `Saboteur.exe.keepdisguise-orig`, then changes 5 bytes.

**Uninstall:** double-click `Uninstall.bat`. It puts the 5 original bytes back.
**Check:** `powershell -ExecutionPolicy Bypass -File KeepDisguise.ps1 status`
**Other game folder:** add `-Game "D:\Games\The Saboteur"` to any command.

## How it works
In the suspicion manager's "disguise blown" routine (VA `0x898590`), the call at `0x89866f`
(`E8 EC A4 D0 FF`, start losing the disguise) is replaced with five `NOP`s. The alarm, the escalation
and the game's "blown" flag are unchanged.

## Testing
Used in game on the GOG version for weeks. The public installer is a cleaned-up version of that script:
it finds the game folder itself, works with Windows PowerShell 5.1, and its uninstall restores only the
patched bytes instead of the whole backup.

## License
MIT. See [LICENSE](LICENSE).
