# VS Code Setup for STM32 Project

This project is now configured to build and debug in VS Code instead of STM32CubeIDE.

## Prerequisites

**All tools must be in the `tools/` folder.** The Makefile will only use tools from this location.

1. **ARM GCC Toolchain**: Must be in `tools/gcc-arm/bin/`
   - Run `scripts/setup-user.ps1` to download automatically, or
   - See `SETUP-TOOLS.md` for manual setup instructions

2. **Make**: Must be in `tools/make/bin/`
   - The setup script will download this automatically, or
   - See `SETUP-TOOLS.md` for manual setup instructions

3. **VS Code Extensions**:
   - **C/C++** (Microsoft) - for IntelliSense
   - **Cortex-Debug** (marus25) - for debugging STM32

4. **ST-Link Drivers**: Required for debugging (may need admin rights to install)

## Building

### Option 1: VS Code Task
1. Press `Ctrl+Shift+P` (or `Cmd+Shift+P` on Mac)
2. Type "Tasks: Run Build Task"
3. Or use `Ctrl+Shift+B` (default build shortcut)

### Option 2: Terminal
```bash
make all
```

The build output will be in the `build/` directory:
- `build/Button_Interrupt_HAL.elf` - ELF file for debugging
- `build/Button_Interrupt_HAL.hex` - HEX file for flashing
- `build/Button_Interrupt_HAL.bin` - BIN file for flashing

## Debugging

1. Connect your STM32 board via ST-Link
2. Press `F5` or go to Run and Debug panel
3. Select "Debug (ST-Link)" configuration
4. The debugger will:
   - Build the project first (if using "Debug (ST-Link)" config)
   - Connect to the ST-Link
   - Load the program
   - Run to `main()`

## Cleaning

### Option 1: VS Code Task
- Run "Clean" task from the task list

### Option 2: Terminal
```bash
make clean
```

## Project Structure

- `Makefile` - Standalone build configuration (root level)
- `.vscode/tasks.json` - Build tasks configuration
- `.vscode/launch.json` - Debug configurations
- `.vscode/c_cpp_properties.json` - IntelliSense configuration
- `build/` - Build output directory (created automatically)

## Troubleshooting

### Build fails with "arm-none-eabi-gcc not found"
- The Makefile only uses tools from `tools/` folder
- Verify `tools/gcc-arm/bin/arm-none-eabi-gcc.exe` exists
- Run `scripts/setup-user.ps1` to set up tools automatically
- See `SETUP-TOOLS.md` for manual setup instructions

### Debug fails to connect
- Check ST-Link drivers are installed
- Verify ST-Link is connected and recognized by Windows
- Try the "Debug (ST-Link) - No Build" configuration if build succeeds but debug fails

### IntelliSense not working
- Reload VS Code window (`Ctrl+Shift+P` → "Developer: Reload Window")
- Check that the C/C++ extension is installed
- Verify `c_cpp_properties.json` paths are correct

## Notes

- The build system is independent of STM32CubeIDE
- You can still use STM32CubeIDE if needed, but VS Code is now the primary IDE
- The `Debug/` folder from CubeIDE is not used by this setup

