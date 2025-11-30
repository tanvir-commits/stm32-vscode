# Quick Start Guide - Building in VS Code

## Setup Required

This project requires tools to be placed in the `tools/` folder. The Makefile will **only** use tools from this folder.

## Quick Setup (Recommended)

Run the automated setup script:

```powershell
.\scripts\setup-user.ps1
```

This will:
- Download ARM GCC toolchain (~200MB)
- Download make utility
- Extract them to `tools/` folder
- Set everything up automatically

**After running, restart VS Code** and try building (`Ctrl+Shift+B`).

## Manual Setup

If you prefer to set up manually, see **SETUP-TOOLS.md** for detailed instructions.

### Quick Manual Steps:

1. **Download ARM GCC Toolchain:**
   - From: https://developer.arm.com/tools-and-software/open-source-software/developer-tools/gnu-toolchain/gnu-rm
   - Extract to: `tools/gcc-arm/`
   - Ensure: `tools/gcc-arm/bin/arm-none-eabi-gcc.exe` exists

2. **Download Make:**
   - From: https://sourceforge.net/projects/ezwinports/files/make/
   - Extract and place `make.exe` in: `tools/make/bin/make.exe`

3. **Verify:**
   ```powershell
   Test-Path .\tools\gcc-arm\bin\arm-none-eabi-gcc.exe
   Test-Path .\tools\make\bin\make.exe
   ```

## Building

Once tools are set up:
- Press `Ctrl+Shift+B` in VS Code, or
- Run `make all` in the terminal

Build output will be in `build/` folder.

## Debugging

1. Install **Cortex-Debug** extension in VS Code
2. Connect STM32 board via ST-Link
3. Press `F5` or use Run and Debug panel
4. Select "Debug (ST-Link)" configuration

## Troubleshooting

### "Toolchain not found" error
- Verify `tools/gcc-arm/bin/arm-none-eabi-gcc.exe` exists
- Check folder structure matches: `tools/gcc-arm/bin/`
- Restart VS Code after setting up tools

### "make not found" error
- Verify `tools/make/bin/make.exe` exists
- Restart VS Code after setting up tools

### Still having issues?
- See `SETUP-TOOLS.md` for detailed setup instructions
- See `VSCODE_SETUP.md` for more troubleshooting
