# ============================================================================
# Hai OS - 完全自主开发操作系统
# 
# Makefile - 构建系统
# 
# Copyright (c) 2026 Hai OS Team
# Licensed under MIT License
# ============================================================================

# 架构
ARCH = x86_64

# 交叉编译工具链
CROSS_COMPILE = x86_64-elf-
CC = $(CROSS_COMPILE)gcc
LD = $(CROSS_COMPILE)ld
ASM = nasm
OBJCOPY = $(CROSS_COMPILE)objcopy
OBJDUMP = $(CROSS_COMPILE)objdump

# 版本信息
VERSION = 0.1.0
BUILD_DATE = $(shell date +%Y-%m-%d)

# 目录结构
BOOT_DIR = boot
KERNEL_DIR = kernel
ARCH_DIR = kernel/arch/x86_64
MM_DIR = kernel/mm
SCHED_DIR = kernel/sched
INCLUDE_DIR = include

# 输出目录
BUILD_DIR = build
ISO_DIR = $(BUILD_DIR)/iso

# 目标文件
TARGET = haios
KERNEL_BIN = $(BUILD_DIR)/kernel.bin
BOOT_BIN = $(BUILD_DIR)/boot.bin
ISO_FILE = $(BUILD_DIR)/$(TARGET).iso

# 编译选项
CFLAGS = -ffreestanding -fno-stack-protector -fno-pie -fno-stack-check \
         -mno-red-zone -mno-mmx -mno-sse -mno-sse2 -mno-3dnow \
         -mgeneral-regs-only \
         -Wall -Wextra -Werror -Wformat=2 -Wshadow -Wwrite-strings \
         -Wstrict-prototypes -Wredundant-decls -Wnested-externs \
         -O2 -g -I$(INCLUDE_DIR)

# 汇编选项
ASMFLAGS = -f elf64 -g -F dwarf

# 链接选项
LDFLAGS = -nostdlib -static -Bsymbolic -z max-page-size=0x1000 \
          -T $(BUILD_DIR)/linker.ld

# 查找所有源文件
BOOT_ASM = $(wildcard $(BOOT_DIR)/*.asm $(BOOT_DIR)/**/*.asm)
BOOT_C = $(wildcard $(BOOT_DIR)/*.c $(BOOT_DIR)/**/*.c)

KERNEL_ASM = $(wildcard $(ARCH_DIR)/*.asm)
KERNEL_C = $(wildcard $(KERNEL_DIR)/*.c)
KERNEL_C += $(wildcard $(MM_DIR)/*.c)
KERNEL_C += $(wildcard $(SCHED_DIR)/*.c)

# 生成目标文件列表
BOOT_OBJ = $(patsubst %.asm,$(BUILD_DIR)/%.o,$(BOOT_ASM))
BOOT_OBJ += $(patsubst %.c,$(BUILD_DIR)/%.o,$(BOOT_C))

KERNEL_OBJ = $(patsubst $(ARCH_DIR)/%.asm,$(BUILD_DIR)/%.o,$(KERNEL_ASM))
KERNEL_OBJ += $(patsubst $(KERNEL_DIR)/%.c,$(BUILD_DIR)/%.o,$(KERNEL_C))
KERNEL_OBJ += $(patsubst $(MM_DIR)/%.c,$(BUILD_DIR)/mm/%.o,$(wildcard $(MM_DIR)/*.c))
KERNEL_OBJ += $(patsubst $(SCHED_DIR)/%.c,$(BUILD_DIR)/sched/%.o,$(wildcard $(SCHED_DIR)/*.c))

# 默认目标
.PHONY: all
all: $(ISO_FILE)
	@echo ""
	@echo "========================================"
	@echo "  Hai OS v$(VERSION) 构建完成!"
	@echo "  日期：$(BUILD_DATE)"
	@echo "  ISO: $(ISO_FILE)"
	@echo "========================================"
	@echo ""

# ============================================================================
# 引导程序构建
# ============================================================================

# 汇编引导程序
$(BUILD_DIR)/boot/%.o: $(BOOT_DIR)/%.asm | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  ASM   $<"
	@$(ASM) $(ASMFLAGS) $< -o $@

# 编译引导程序 C 代码
$(BUILD_DIR)/boot/%.o: $(BOOT_DIR)/%.c | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  CC    $<"
	@$(CC) $(CFLAGS) -c $< -o $@

# ============================================================================
# 内核构建
# ============================================================================

# 汇编内核代码
$(BUILD_DIR)/%.o: $(ARCH_DIR)/%.asm | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  ASM   $<"
	@$(ASM) $(ASMFLAGS) $< -o $@

# 编译内核代码
$(BUILD_DIR)/%.o: $(KERNEL_DIR)/%.c | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  CC    $<"
	@$(CC) $(CFLAGS) -c $< -o $@

# 编译内存管理代码
$(BUILD_DIR)/mm/%.o: $(MM_DIR)/%.c | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  CC    $<"
	@$(CC) $(CFLAGS) -c $< -o $@

# 编译调度器代码
$(BUILD_DIR)/sched/%.o: $(SCHED_DIR)/%.c | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "  CC    $<"
	@$(CC) $(CFLAGS) -c $< -o $@

# ============================================================================
# 链接
# ============================================================================

# 生成链接器脚本
$(BUILD_DIR)/linker.ld: linker.ld | $(BUILD_DIR)
	@echo "  GEN   linker.ld"
	@cp $< $@

# 链接内核
$(KERNEL_BIN): $(KERNEL_OBJ) $(BUILD_DIR)/linker.ld
	@echo ""
	@echo "  链接内核..."
	@echo "  LD    $(KERNEL_BIN)"
	@$(LD) $(LDFLAGS) -o $@ $(KERNEL_OBJ)
	@echo ""

# ============================================================================
# ISO 制作
# ============================================================================

$(ISO_FILE): $(KERNEL_BIN) $(BOOT_BIN)
	@echo ""
	@echo "  制作 ISO 镜像..."
	@echo "  GEN   $(ISO_FILE)"
	@mkdir -p $(ISO_DIR)/boot
	@cp $(BOOT_BIN) $(ISO_DIR)/boot/
	@cp $(KERNEL_BIN) $(ISO_DIR)/boot/
	@grub-mkrescue -o $(ISO_FILE) $(ISO_DIR) 2>/dev/null || \
	 xorriso -as mkisofs -iso-level 3 -rock -joliet \
	    -max-size 1024 -max-directory-depth 255 \
	    -b boot/boot.bin -no-emul-boot -boot-load-size 4 -boot-info-table \
	    -o $(ISO_FILE) $(ISO_DIR)
	@echo ""

# 简化 boot.bin (仅用于测试)
$(BOOT_BIN): $(BOOT_OBJ) | $(BUILD_DIR)
	@echo "  LD    $(BOOT_BIN)"
	@$(LD) -nostdlib -static -o $@ $(BOOT_OBJ)

# ============================================================================
# 工具
# ============================================================================

# 创建输出目录
$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)
	@mkdir -p $(BUILD_DIR)/boot
	@mkdir -p $(BUILD_DIR)/arch/x86_64
	@mkdir -p $(BUILD_DIR)/mm
	@mkdir -p $(BUILD_DIR)/sched
	@mkdir -p $(ISO_DIR)/boot

# 清理
.PHONY: clean
clean:
	@echo "  CLEAN"
	@rm -rf $(BUILD_DIR)

# 运行 (QEMU)
.PHONY: run
run: $(ISO_FILE)
	@echo ""
	@echo "  启动 QEMU..."
	@qemu-system-x86_64 \
	    -cdrom $(ISO_FILE) \
	    -serial stdio \
	    -m 2G \
	    -smp 2 \
	    -name "Hai OS v$(VERSION)" \
	    -d int,cpu_reset -no-reboot

# 调试 (QEMU + GDB)
.PHONY: debug
debug: $(ISO_FILE)
	@echo ""
	@echo "  启动 QEMU (调试模式)..."
	@echo "  在另一个终端运行：x86_64-elf-gdb -x gdb_script"
	@qemu-system-x86_64 \
	    -cdrom $(ISO_FILE) \
	    -serial stdio \
	    -m 2G \
	    -smp 2 \
	    -s -S \
	    -name "Hai OS v$(VERSION) [DEBUG]"

# 反汇编内核
.PHONY: disasm
disasm: $(KERNEL_BIN)
	@echo ""
	@echo "  反汇编内核..."
	@$(OBJDUMP) -d $(KERNEL_BIN) > $(BUILD_DIR)/kernel.asm
	@echo "  输出：$(BUILD_DIR)/kernel.asm"

# 查看符号表
.PHONY: symbols
symbols: $(KERNEL_BIN)
	@echo ""
	@echo "  内核符号表:"
	@$(OBJDUMP) -t $(KERNEL_BIN) | head -50

# 查看头信息
.PHONY: header
header: $(KERNEL_BIN)
	@echo ""
	@echo "  内核头信息:"
	@$(OBJDUMP) -f $(KERNEL_BIN)

# 统计代码行数
.PHONY: stats
stats:
	@echo ""
	@echo "  代码统计:"
	@echo "  汇编代码:"
	@find $(BOOT_DIR) $(ARCH_DIR) -name "*.asm" -exec cat {} \; | wc -l
	@echo "  C 代码:"
	@find $(BOOT_DIR) $(KERNEL_DIR) -name "*.c" -exec cat {} \; | wc -l
	@echo "  头文件:"
	@find $(INCLUDE_DIR) -name "*.h" -exec cat {} \; | wc -l
	@echo ""

# 帮助
.PHONY: help
help:
	@echo ""
	@echo "Hai OS 构建系统"
	@echo "==============="
	@echo ""
	@echo "  make          - 构建 ISO 镜像"
	@echo "  make clean    - 清理构建文件"
	@echo "  make run      - 构建并在 QEMU 中运行"
	@echo "  make debug    - 在 QEMU 中调试 (GDB)"
	@echo "  make disasm   - 反汇编内核"
	@echo "  make symbols  - 查看符号表"
	@echo "  make header   - 查看头信息"
	@echo "  make stats    - 统计代码行数"
	@echo "  make help     - 显示此帮助"
	@echo ""

# 打印变量 (调试用)
.PHONY: print-vars
print-vars:
	@echo "CC = $(CC)"
	@echo "LD = $(LD)"
	@echo "ASM = $(ASM)"
	@echo "CFLAGS = $(CFLAGS)"
	@echo "LDFLAGS = $(LDFLAGS)"
	@echo "BOOT_OBJ = $(BOOT_OBJ)"
	@echo "KERNEL_OBJ = $(KERNEL_OBJ)"
