# 🚀 Hai OS 快速启动指南

**完全自主开发的 64 位操作系统**

---

## 📋 前置条件

### Windows 环境 (你的当前环境)

```powershell
# 1. 安装 WSL2 (Windows Subsystem for Linux)
# 以管理员身份运行 PowerShell:
wsl --install

# 2. 安装必要工具 (在 WSL 中)
sudo apt update
sudo apt install -y build-essential nasm qemu-system-x86 grub-pc-bin xorriso gdb-multiarch
```

### 或者直接使用 Windows 工具

```powershell
# 1. 安装 MSYS2
# 下载地址：https://www.msys2.org/

# 2. 在 MSYS2 中安装工具
pacman -S mingw-w64-x86_64-gcc
pacman -S mingw-w64-x86_64-nasm
pacman -S mingw-w64-x86_64-qemu

# 3. 安装交叉编译器 (推荐)
# 下载地址：https://wiki.osdev.org/GCC_Cross-Compiler
```

---

## 🔧 构建交叉编译器 (可选但推荐)

```bash
# 在 Linux/WSL 中执行

export PREFIX="$HOME/haios-cross"
export TARGET=x86_64-elf
export PATH="$PREFIX/bin:$PATH"

# 1. 下载源码
cd /tmp
wget https://ftp.gnu.org/gnu/binutils/binutils-2.41.tar.xz
wget https://ftp.gnu.org/gnu/gcc/gcc-13.2.0/gcc-13.2.0.tar.xz

# 2. 构建 Binutils
tar xf binutils-2.41.tar.xz
cd binutils-2.41
./configure --prefix="$PREFIX" --target="$TARGET" --disable-werror
make -j$(nproc)
sudo make install

# 3. 构建 GCC
cd ../gcc-13.2.0
./contrib/download_prerequisites
cd ..
mkdir build-gcc && cd build-gcc
../gcc-13.2.0/configure --prefix="$PREFIX" \
    --target="$TARGET" \
    --disable-nls \
    --without-headers \
    --enable-languages=c \
    --disable-libssp \
    --disable-libgomp
make -j$(nproc) all-gcc
sudo make install-gcc

# 4. 验证安装
x86_64-elf-gcc --version
```

---

## 🏗️ 构建 Hai OS

### 方法 1: 使用 WSL (推荐)

```bash
# 1. 进入项目目录
cd "/mnt/c/Users/Administrator/Desktop/Hai os"

# 2. 设置环境变量
export CROSS_COMPILE=x86_64-elf-

# 3. 清理并构建
make clean
make

# 4. 构建成功后会生成 ISO 镜像
# 位置：build/haios.iso
```

### 方法 2: 使用 Windows PowerShell

```powershell
# 1. 进入项目目录
cd "C:\Users\Administrator\Desktop\Hai os"

# 2. 使用 mingw32-make (如果安装了 MSYS2)
mingw32-make clean
mingw32-make

# 注意：Windows 下可能需要修改 Makefile
```

---

## 🖥️ 运行 Hai OS

### 使用 QEMU 运行

```bash
# 基本运行
make run

# 或手动运行
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial stdio \
    -m 2G \
    -smp 2 \
    -name "Hai OS v0.1.0"

# 带日志运行
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial file:serial.log \
    -m 2G \
    -d int,cpu_reset
```

### QEMU 运行选项

```bash
# 图形界面 + 串口
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial stdio \
    -m 2G \
    -vga std

# 调试模式 (等待 GDB 连接)
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial stdio \
    -m 2G \
    -s -S

# 多核测试
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial stdio \
    -m 4G \
    -smp 4
```

---

## 🐛 调试 Hai OS

### 使用 GDB 调试

```bash
# 终端 1: 启动 QEMU (调试模式)
make debug

# 终端 2: 连接 GDB
x86_64-elf-gdb \
    -ex "set architecture i386:x86-64" \
    -ex "target remote :1234" \
    -ex "symbol-file build/kernel.bin"
```

### GDB 常用命令

```gdb
# 设置断点
break kernel_main
break *0x100000
break schedule

# 继续执行
continue

# 单步执行
next
step

# 查看寄存器
info registers

# 查看内存
x/16x 0x100000

# 查看栈
backtrace

# 查看反汇编
disassemble /m
```

### GDB 脚本示例

创建 `gdb_script`:

```gdb
set architecture i386:x86-64
target remote :1234
symbol-file build/kernel.bin

# 设置断点
break kernel_main
break serial_init
break physical_mem_init

# 继续执行
continue
```

运行:
```bash
x86_64-elf-gdb -x gdb_script
```

---

## 📊 构建工具

```bash
# 查看代码统计
make stats

# 反汇编内核
make disasm
# 输出：build/kernel.asm

# 查看符号表
make symbols

# 查看头信息
make header

# 帮助
make help
```

---

## 🔍 故障排除

### 问题 1: 找不到交叉编译器

```bash
# 检查编译器路径
which x86_64-elf-gcc

# 如果找不到，设置正确的 CROSS_COMPILE
export CROSS_COMPILE=x86_64-linux-gnu-  # Ubuntu 默认
# 或
export CROSS_COMPILE=/path/to/cross/bin/x86_64-elf-
```

### 问题 2: QEMU 启动失败

```bash
# 检查 QEMU 是否安装
qemu-system-x86_64 --version

# 尝试使用系统 QEMU
make run QEMU=qemu-system-x86_64
```

### 问题 3: 编译错误

```bash
# 清理并重新构建
make clean
make -j1  # 单线程构建，便于查看错误

# 查看详细编译信息
make V=1
```

### 问题 4: 串口无输出

```bash
# 检查 QEMU 串口配置
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial stdio \
    -m 2G

# 尝试使用文件输出
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -serial file:serial.log

# 查看日志
cat serial.log
```

---

## 📁 输出文件说明

```
build/
├── boot.bin              # 引导程序
├── kernel.bin            # 内核镜像
├── haios.iso             # 可启动 ISO
├── linker.ld             # 链接器脚本 (复制)
├── kernel.asm            # 反汇编代码 (make disasm)
└── iso/
    └── boot/
        ├── boot.bin      # ISO 中的引导程序
        └── kernel.bin    # ISO 中的内核
```

---

## 🎯 预期输出

成功启动后，你应该看到:

```
  _   _                     ____  _             _     
 | | | | __ _ _ __   ___   / ___|(_)_ __ ___ | |__  
 | |_| |/ _` | '_ \ / _ \ | |   _| | '_ ` _ \| '_ \ 
 |  _  | (_| | | | |  __/ | |__| | | | | | | | |_) |
 |_| |_|\__,_|_| |_|\___|  \____|_|_| |_| |_|_.__/ 

  Next Generation Hybrid Kernel Operating System
  Version: 0.1.0 (Development)
  Build: 2026-03-18
  (C) 2026 Hai OS Team - MIT License
  完全自主开发 - 100% 达成 macOS 级别

[BOOT] Boot info validated
[BOOT] Kernel at 0x100000, size 64 KB

[MEMORY] Kernel Memory Layout:
  Kernel:   0x... - 0x... (XX KB)
  .text:    0x... - 0x...
  .rodata:  0x... - 0x...
  .data:    0x... - 0x...
  .bss:     0x... - 0x...

[INIT] Phase 1: Basic initialization...
[INIT] Initializing GDT...
[INIT] Initializing IDT...
[INIT] Initializing serial...

[INIT] Phase 2: Memory management...
[MM] Initializing physical memory...
[MM] Physical memory initialized: 1024 MB (262144 pages)

=== Physical Memory Statistics ===
Total Pages:    262144 (1024 MB)
Free Pages:     262XXX (XXXX KB)
Used Pages:     XXX (XXX KB)
Reserved Pages: XXX
===============================

[MM] Initializing kernel heap...
[KMEM] Kernel heap initialized: 0x... (65536 KB)

=== Kernel Memory Statistics ===
Heap Start:    0x...
Heap End:      0x...
Used:          X KB
Free:          XXXXX KB

Slab Caches:
  Size: 32 bytes, Objects/slab: XX, Free: XX
  Size: 64 bytes, Objects/slab: XX, Free: XX
  ...
===============================

[INIT] Phase 3: Scheduler...
[SCHED] Initializing scheduler...
[SCHED] Scheduler initialized (CFS)
[SCHED] Idle task initialized (PID 0)

=== Task Statistics ===
Total tasks: 1
Current task: idle (PID 0)

Task List:
  [   0] idle             I
=======================

========================================
  Hai OS 内核初始化完成!
========================================

[IDLE] Entering idle loop...
```

---

## 📚 下一步学习

1. **阅读文档**:
   - `docs/PHASE1_KERNEL_PLAN.md` - Phase 1 详细计划
   - `docs/ROADMAP_TO_MACOS_EQUIVALENT.md` - 完整路线图
   - `docs/PHASE1_SUMMARY.md` - Phase 1 总结

2. **理解代码**:
   - `kernel/main.c` - 内核入口和初始化流程
   - `kernel/mm/physical.c` - 物理内存管理
   - `kernel/sched/scheduler.c` - CFS 调度器

3. **开始贡献**:
   - 添加新的系统调用
   - 实现文件系统
   - 开发设备驱动

---

## 🤝 获取帮助

- **OSDev Wiki**: https://wiki.osdev.org/
- **OSDev 论坛**: https://forum.osdev.org/
- **项目文档**: `docs/` 目录

---

**© 2026 Hai OS Team** | **快速启动指南 v1.0**

**Happy Coding! 🚀**
