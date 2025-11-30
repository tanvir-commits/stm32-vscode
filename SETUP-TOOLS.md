# Setting Up Tools Folder

This project requires the ARM GCC toolchain and make utility to be placed in the `tools/` folder.

## Quick Setup (Recommended)

Run the automated setup script:

```powershell
.\scripts\setup-user.ps1
```

This will automatically download and extract:
- ARM GCC Embedded Toolchain
- GNU Make utility

## Manual Setup

If you prefer to set up manually, follow these steps:

### 1. Download ARM GCC Toolchain

1. Go to: https://developer.arm.com/tools-and-software/open-source-software/developer-tools/gnu-toolchain/gnu-rm
2. Download the Windows ZIP version (e.g., `gcc-arm-none-eabi-10.3-2021.10-win32.zip`)
3. Extract the ZIP file
4. Copy the extracted folder to `tools/gcc-arm/`
   - The structure should be: `tools/gcc-arm/bin/arm-none-eabi-gcc.exe`

**Important**: After extraction, ensure the path is:
```
tools/
  gcc-arm/
    bin/
      arm-none-eabi-gcc.exe
      arm-none-eabi-gcc.exe
      arm-none-eabi-objcopy.exe
      arm-none-eabi-size.exe
      ... (other tools)
```

### 2. Download Make Utility

1. Download from: https://sourceforge.net/projects/ezwinports/files/make/
2. Get: `make-4.3-without-guile-w32-bin.zip`
3. Extract the ZIP file
4. Copy `make.exe` to `tools/make/bin/make.exe`

**Important**: Ensure the path is:
```
tools/
  make/
    bin/
      make.exe
```

### 3. Verify Setup

After setting up, verify the tools are in place:

**PowerShell:**
```powershell
# Check GCC
Test-Path .\tools\gcc-arm\bin\arm-none-eabi-gcc.exe

# Check Make
Test-Path .\tools\make\bin\make.exe

# Test versions
.\tools\gcc-arm\bin\arm-none-eabi-gcc.exe --version
.\tools\make\bin\make.exe --version
```

**Command Prompt:**
```cmd
dir tools\gcc-arm\bin\arm-none-eabi-gcc.exe
dir tools\make\bin\make.exe
```

## Folder Structure

Your `tools/` folder should look like this:

```
tools/
├── gcc-arm/
│   └── bin/
│       ├── arm-none-eabi-gcc.exe
│       ├── arm-none-eabi-g++.exe
│       ├── arm-none-eabi-objcopy.exe
│       ├── arm-none-eabi-size.exe
│       ├── arm-none-eabi-gdb.exe
│       └── ... (other ARM tools)
└── make/
    └── bin/
        └── make.exe
```

## Troubleshooting

### "Toolchain not found" error

- Verify `tools/gcc-arm/bin/arm-none-eabi-gcc.exe` exists
- Check that the folder structure matches exactly as shown above
- If you extracted to a different location, move/copy the files to match the expected structure

### "make not found" error

- Verify `tools/make/bin/make.exe` exists
- Ensure it's named `make.exe` (not `make-4.3.exe` or similar)

### After setting up tools

- **Restart VS Code** to ensure PATH changes are picked up
- Try building with `Ctrl+Shift+B` or `make all`

## Notes

- The `tools/` folder is typically excluded from version control (see `.gitignore`)
- Each developer needs to set up their own `tools/` folder
- The setup script (`scripts/setup-user.ps1`) automates this process
- No administrator privileges are required for this setup

