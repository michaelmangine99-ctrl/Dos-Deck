
# DOSDeck 1.1 – Mac M1 Edition

### A modern DOS gaming launcher for Apple Silicon

**Developed by Michael Mangine**

## Overview

DOSDeck is a standalone macOS frontend designed to make playing classic MS-DOS games easier on modern Apple Silicon computers. Powered by DOSBox Staging, DOSDeck provides a convenient graphical interface for launching classic DOS games without having to manually configure an emulator every time.

Designed with retro gaming enthusiasts in mind, DOSDeck combines the simplicity of a modern application with the flexibility of traditional DOS emulation.

# Screenshots
<img width="903" height="527" alt="Dosdeck" src="https://github.com/user-attachments/assets/b20e9bdd-a455-4153-81c0-6f4501386c3d" />
<img width="909" height="539" alt="Epic Pinball" src="https://github.com/user-attachments/assets/9ecba690-a47d-4425-aeff-16723a1f0d7f" />
<img width="643" height="506" alt="DD Game Mapping" src="https://github.com/user-attachments/assets/e4262ee8-c412-40db-a784-872b24b3c790" />

## Features

- Native Apple Silicon ARM64 frontend.
- Designed for Mac M1 computers.
- DOSBox Staging integration.
- Graphical DOS game launcher.
- Launch DOS executable files.
- Custom command-line arguments.
- Fullscreen and windowed gameplay.
- Simplified DOS game configuration.
- Support for classic DOS gaming libraries.
- Keyboard and mouse support through DOSBox.
- No Windows installation required.
- No Rosetta 2 required when using native ARM64 components.

## What's New in Version 1.1

DOSDeck 1.1 introduces improvements designed to provide greater flexibility when launching DOS games.

- Custom arguments can be entered after a DOS executable.
- Improved support for games requiring additional startup parameters.
- Greater flexibility when configuring DOS game launches.
- Updated launcher interface.

For example, users can enter executable commands with additional parameters:

```dos
DOOM.EXE -warp 1 1
```

```dos
DUKE3D.EXE -map E1L1.MAP
```

```dos
POWERSLAVE.EXE
```

## System Requirements

| Component | Requirement |
|---|---|
| Operating System | macOS Ventura 13 or later (target) |
| Processor | Apple Silicon M1 |
| Architecture | ARM64 |
| Emulation Engine | DOSBox Staging |
| Input | Keyboard and mouse |
| Storage | Varies depending on installed games |

Other Apple Silicon processors, including M2, M3 and M4, may also be compatible.

## Installation

1. Download DOSDeck 1.1 from the GitHub Releases section.
2. Extract the downloaded ZIP archive.
3. Open Terminal.
4. Run the included installation script:

```bash
/bin/bash "$HOME/Downloads/DOSDeck-1.1/Install-DOSDeck.command"
```

5. Follow the installation instructions.
6. Open DOSDeck from your Applications folder.

If macOS displays a security warning, right-click the application and select **Open**.

## How to Play

1. Launch DOSDeck.
2. Select your DOS game folder or executable.
3. Choose the executable you want to launch.
4. Enter additional command-line arguments if required.
5. Configure your preferred display settings.
6. Launch the game.

DOSDeck handles the DOS emulation environment through DOSBox Staging.

## Classic DOS Games

DOSDeck is intended for use with classic DOS titles such as:

- DOOM
- DOOM II
- Wolfenstein 3D
- Duke Nukem 3D
- Epic Pinball
- Duke Nukem 2
- Extreme Pinball
- Dangerous Dave
- Quake
- Heretic
- Hexen
- Commander Keen
- Descent
- Raptor: Call of the Shadows
- Terminal Velocity
- Jazz Jackrabbit
- Prince of Persia
- SimCity 2000
- Warcraft
- Warcraft II

Individual games may require additional configuration, memory settings, sound settings or CD-ROM images. Compatibility is not guaranteed for every title.

## Supported Executable Types

Through DOSBox Staging, DOSDeck is intended to launch:

- `.EXE` – DOS executable files
- `.COM` – DOS command programs
- `.BAT` – DOS batch files

## Gamepad and Keyboard Mapping

DOSDeck 1.1 is designed to make classic DOS games more accessible through customizable controller and keyboard mapping. Since many original DOS games were developed primarily for keyboard input, gamepad mapping allows players to enjoy retro games using modern USB controllers.

### Game Mapping Features

Using controller mapping, players can assign gamepad buttons to traditional DOS keyboard commands, including:

- Directional movement.
- Fire and attack.
- Jump and crouch.
- Run and sprint.
- Weapon selection.
- Menu navigation.
- Enter and Escape commands.
- Game-specific keyboard shortcuts.

### Example Controller Layout

| Gamepad Input | DOS Keyboard Command |
|---|---|
| D-Pad Up | Up Arrow |
| D-Pad Down | Down Arrow |
| D-Pad Left | Left Arrow |
| D-Pad Right | Right Arrow |
| Button A | Spacebar |
| Button B | Left Ctrl |
| Button X | Left Alt |
| Button Y | Left Shift |
| Left Shoulder | Q |
| Right Shoulder | E |
| Start | Enter |
| Select | Escape |

### Configuring Your Controller

1. Connect your USB gamepad to your Mac.
2. Launch DOSDeck.
3. Select your DOS game.
4. Open the controller mapping interface or DOSBox Staging keymapper.
5. Assign controller buttons to the appropriate keyboard commands.
6. Save your mapping configuration.
7. Launch the game and test your controls.

### Custom Game Controls

Different DOS games use different keyboard layouts. Players can customize their controls to accommodate a variety of gaming genres, including:

- First-person shooters.
- Platformers.
- Racing games.
- Fighting games.
- Arcade games.
- Flight simulators.
- Role-playing games.

Controller mapping is particularly useful for classic titles such as DOOM, Wolfenstein 3D, Duke Nukem 3D, PowerSlave, Commander Keen and Jazz Jackrabbit.

### Controller Compatibility

DOSDeck utilizes DOSBox Staging's input capabilities to support compatible controllers, including generic USB gamepads and modern gaming controllers.

Controller recognition and button assignments may vary depending on the hardware and emulator configuration.

The goal of DOSDeck's mapping system is to provide a console-like gaming experience while maintaining the flexibility of traditional DOS keyboard controls.

## Technology

DOSDeck combines modern macOS application development with established DOS emulation technology.

- Swift
- SwiftUI
- DOSBox Staging
- Apple Silicon ARM64
- macOS native application architecture

## Project Goals

The goal of DOSDeck is to preserve the classic DOS gaming experience while making it more accessible to modern Mac users.

DOSDeck is designed to reduce the complexity of traditional DOS emulator configuration and provide a convenient environment for launching retro PC games.

## Future Development

Potential features for future versions include:

- Custom keyboard profiles.
- Game library management.
- Game cover artwork.
- Individual game configuration profiles.
- CD-ROM and ISO image management.
- Advanced audio configuration.
- CPU cycle adjustment.
- Global fullscreen exit shortcut.
- Improved compatibility with DOS applications and games.

## Credits

**DOSDeck Developer:** Michael Mangine

**Emulation Engine:** DOSBox Staging

https://github.com/dosbox-staging/dosbox-staging

Special thanks to the DOSBox Staging developers and the retro gaming and open-source communities for helping preserve classic computer software.

## Disclaimer

DOSDeck is an independent retro gaming frontend and is not affiliated with Microsoft, Apple or the DOSBox Staging development team.

Commercial games are not included. Users must supply their own legally obtained game files.

Third-party software remains subject to its respective licenses.

## Version Information

- **Application:** DOSDeck
- **Version:** 1.1
- **Release Year:** 2026
- **Platform:** macOS
- **Architecture:** Apple Silicon ARM64
- **Developer:** Michael Mangine

## Support the Project

If you enjoy using DOSDeck, consider supporting the project by:

- Starring this GitHub repository.
- Reporting bugs through GitHub Issues.
- Suggesting new features.
- Sharing DOSDeck with other retro gaming enthusiasts.

---

**DOSDeck 1.1 — Bringing the golden age of DOS gaming to modern Macs.**

Copyright © 2026 Michael Mangine.
