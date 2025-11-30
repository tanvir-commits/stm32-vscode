################################################################################
# Makefile for STM32C031C6 Button Interrupt HAL Project
# Builds the project independently of STM32CubeIDE
################################################################################

#######################################
# Variables
#######################################

# Target
TARGET = Button_Interrupt_HAL

# Build directory
BUILD_DIR = build

# Toolchain
# All tools must be in the tools/ folder
TOOLS_DIR = tools/gcc-arm/bin
ifeq ($(OS),Windows_NT)
    PREFIX = $(TOOLS_DIR)/arm-none-eabi-
    CC = $(PREFIX)gcc.exe
    AS = $(PREFIX)gcc.exe -x assembler-with-cpp
    CP = $(PREFIX)objcopy.exe
    SZ = $(PREFIX)size.exe
else
    PREFIX = $(TOOLS_DIR)/arm-none-eabi-
    CC = $(PREFIX)gcc
    AS = $(PREFIX)gcc -x assembler-with-cpp
    CP = $(PREFIX)objcopy
    SZ = $(PREFIX)size
endif

HEX = $(CP) -O ihex
BIN = $(CP) -O binary -S

#######################################
# MCU
#######################################
MCU = -mcpu=cortex-m0plus -mthumb -mfloat-abi=soft

#######################################
# Source files
#######################################
# Automatically discover all C source files
C_SOURCES = $(wildcard Core/Src/*.c)
C_SOURCES += $(wildcard Drivers/STM32C0xx_HAL_Driver/Src/*.c)

# Automatically discover all assembly source files
ASM_SOURCES = $(wildcard Core/Startup/*.s)

#######################################
# Include paths
#######################################
C_INCLUDES =  \
-ICore/Inc \
-IDrivers/STM32C0xx_HAL_Driver/Inc \
-IDrivers/STM32C0xx_HAL_Driver/Inc/Legacy \
-IDrivers/CMSIS/Device/ST/STM32C0xx/Include \
-IDrivers/CMSIS/Include

#######################################
# Compiler flags
#######################################
CFLAGS = $(MCU) -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32C031xx $(C_INCLUDES) \
-O0 -ffunction-sections -fdata-sections -Wall -fstack-usage --specs=nano.specs

ASFLAGS = $(MCU) -g3 -DDEBUG -c -x assembler-with-cpp --specs=nano.specs

# Generate dependency information
CFLAGS += -MMD -MP -MF"$(@:%.o=%.d)"

#######################################
# Linker flags
#######################################
LDFLAGS = $(MCU) -T$(LDSCRIPT) -Wl,-Map=$(BUILD_DIR)/$(TARGET).map \
--specs=nano.specs -Wl,--gc-sections -static \
-Wl,--start-group -lc -lm -Wl,--end-group

# Linker script
LDSCRIPT = STM32C031C6TX_FLASH.ld

#######################################
# Build object files
#######################################
OBJECTS = $(addprefix $(BUILD_DIR)/,$(notdir $(C_SOURCES:.c=.o)))
vpath %.c $(sort $(dir $(C_SOURCES)))

OBJECTS += $(addprefix $(BUILD_DIR)/,$(notdir $(ASM_SOURCES:.s=.o)))
vpath %.s $(sort $(dir $(ASM_SOURCES)))

#######################################
# Check for compiler
#######################################
# Verify that the toolchain exists in tools/ folder
ifeq ($(OS),Windows_NT)
    ifeq ($(wildcard $(CC)),)
        $(info )
        $(info ================================================================)
        $(info ERROR: ARM GCC toolchain not found in tools/ folder!)
        $(info ================================================================)
        $(info )
        $(info Expected location: $(CC))
        $(info )
        $(info Please set up the tools folder:)
        $(info   1. Run the setup script (recommended):)
        $(info      PowerShell: .\scripts\setup-user.ps1)
        $(info )
        $(info   2. Or manually download and extract:)
        $(info      - Download: https://developer.arm.com/tools-and-software/open-source-software/developer-tools/gnu-toolchain/gnu-rm)
        $(info      - Extract to: tools/gcc-arm/)
        $(info      - Ensure: tools/gcc-arm/bin/arm-none-eabi-gcc.exe exists)
        $(info )
        $(info See SETUP-TOOLS.md for detailed instructions.)
        $(info )
        $(error Toolchain not found. Please set up tools/ folder and try again)
    endif
else
    ifeq ($(wildcard $(CC)),)
        $(info )
        $(info ================================================================)
        $(info ERROR: ARM GCC toolchain not found in tools/ folder!)
        $(info ================================================================)
        $(info )
        $(info Expected location: $(CC))
        $(info )
        $(info Please download and extract ARM GCC toolchain to:)
        $(info   tools/gcc-arm/)
        $(info )
        $(info Download from: https://developer.arm.com/tools-and-software/open-source-software/developer-tools/gnu-toolchain/gnu-rm)
        $(info )
        $(error Toolchain not found. Please set up tools/ folder and try again)
    endif
endif

#######################################
# Build rules
#######################################
all: $(BUILD_DIR)/$(TARGET).elf $(BUILD_DIR)/$(TARGET).hex $(BUILD_DIR)/$(TARGET).bin

$(BUILD_DIR)/$(TARGET).elf: $(OBJECTS) Makefile
	$(CC) $(OBJECTS) $(LDFLAGS) -o $@
	$(SZ) $@

$(BUILD_DIR)/%.o: %.c Makefile | $(BUILD_DIR)
	$(CC) -c $(CFLAGS) -Wa,-a,-ad,-alms=$(BUILD_DIR)/$(notdir $(<:.c=.lst)) $< -o $@

$(BUILD_DIR)/%.o: %.s Makefile | $(BUILD_DIR)
	$(AS) -c $(ASFLAGS) $< -o $@

$(BUILD_DIR)/$(TARGET).hex: $(BUILD_DIR)/$(TARGET).elf | $(BUILD_DIR)
	$(HEX) $< $@
	
$(BUILD_DIR)/$(TARGET).bin: $(BUILD_DIR)/$(TARGET).elf | $(BUILD_DIR)
	$(BIN) $< $@
	
$(BUILD_DIR):
	mkdir $@

#######################################
# Clean
#######################################
clean:
ifeq ($(OS),Windows_NT)
	-if exist $(BUILD_DIR) rmdir /s /q $(BUILD_DIR)
else
	-rm -fR $(BUILD_DIR)
endif

#######################################
# Dependencies
#######################################
-include $(wildcard $(BUILD_DIR)/*.d)

.PHONY: all clean

