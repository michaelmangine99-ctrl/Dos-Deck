DOSDeck 1.1
A macOS launcher for classic DOSBox 0.74-3

INSTALL
Unzip the download, then run Install-DOSDeck.command. If macOS asks
how to open it, you can run this in Terminal after unzipping:

    bash "$HOME/Downloads/DOSDeck-1.1/Install-DOSDeck.command"

Adjust the path if you extracted DOSDeck elsewhere. The installer
builds the app using Apple's Command Line Tools and opens it from
your personal Applications folder. If the tools are missing, finish
the Apple installation prompt, then run the installer again.

Requires macOS 13 or later and a working DOSBox installation.
Download classic DOSBox from https://www.dosbox.com/download.php?main=1
If your DOSBox build is Intel-only, macOS may ask to install Rosetta
when you open that DOSBox app the first time on an Apple silicon Mac.

SETUP AND PLAY
1. Open Setup. Browse for DOSBox.app or select its executable.
   You can also specify the folder where you keep your DOS games.
2. Click Add Game. Choose the folder to mount as C:, then choose the
   EXE inside it. COM and BAT files work as well. For a Boxer gamebox,
   browse into the package and select its C.harddisk folder.
3. Optionally choose a D: folder and mount it as a CD-ROM.
4. In Launch arguments, enter any options that go after the executable.
   For PowerSlave, select PS.EXE and enter /cdoff (not PS.EXE /cdoff).
   Quote arguments with spaces, for example /config "MY GAME.CFG".
   Leave the field blank for games that do not need options. Edit a
   game and save it to change the arguments for later launches.
5. Pick Windowed or Fullscreen, save, and click Play.

UPGRADING
Quit DOSDeck before running the installer and confirm replacement
when prompted. The installer replaces the app only; it does not
remove your saved game library or controller maps.

Classic DOSBox uses DOS short filenames. If a relative path contains
a long folder name, mount the game folder itself as C: or supply its
DOS short path in the override field. If the executable name itself
is long, use its DOS alias. To find aliases, open DOSBox, run
mount c "/path/to/game folder", switch to C:, and run dir.

GAMEPAD MAPPING
Plug in the gamepad before clicking Map Gamepad. Select the keyboard
key on DOSBox's virtual keyboard, click Add, and press a controller
button or direction. Repeat for each key. Click Save, then Exit.
Close the DOSBox window and click Play in DOSDeck. Mappings are saved
with the game profile and are shared between its two display modes.
Use the same controller and joystick mode after saving. D-pad / hat
mapping uses DOSBox FCS mode. If your pad does not report a hat, try
turning FCS mode off in the game profile and then remap it. Button
and axis availability depends on what DOSBox detects.

Game profiles, controller maps, and launch logs are stored in
~/Library/Application Support/DOSDeck.
