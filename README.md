# Source SDK 2013 Multiplayer (2015) - Linux Build Environment

This repository provides a containerized build environment for Source SDK 2013 projects on Linux

## Quick Start

### First, build container

```bash
./build-container.sh
```

### Build Script Options

The `run-build.sh` script supports the following modes:

| Command | Description |
|---------|-------------|
| `create-projects` | Generate project files and makefiles from VPC scripts |
| `build-everything` | Compile all libraries, tools, and engine components |
| `build-games` | Build game-specific modules and content |
| `shell` | Open an interactive development shell in the container |

**To Build a Mod**:
```bash
./run-build.sh create-projects # generates makefiles
./run-build.sh build-everything # compiles all libraries and tools
./run-build.sh build-games # compiles mods
```

## Source SDK 2013 on Steam

To be able to run "pre2021" source sdk 2013 on Steam, mark engine.so as not requiring executable stack:
```bash
execstack -c engine.so
```