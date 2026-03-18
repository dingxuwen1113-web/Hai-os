# 🔧 CLion 调试配置指南

**项目**: Hai OS  
**版本**: v1.7.0  
**IDE**: CLion 2024.x+

---

## 📋 步骤 1: 打开项目

1. 启动 CLion
2. 选择 **File → Open**
3. 选择 `C:\Users\Administrator\Desktop\Hai os` 目录
4. 点击 **OK**
5. CLion 会自动检测 CMakeLists.txt 并加载项目

---

## 📋 步骤 2: 配置构建类型

### 调试模式

1. 右上角选择 **Build Configuration**
2. 选择 **Debug**
3. 这会启用：
   - 调试符号 (`-g3`)
   - 无优化 (`-O0`)
   - 调试宏 (`-DDEBUG`)

### 发布模式

1. 右上角选择 **Build Configuration**
2. 选择 **Release**
3. 这会启用：
   - 优化 (`-O2`)
   - 发布宏 (`-DNDEBUG`)

---

## 📋 步骤 3: 运行配置

### 创建运行配置

1. 点击顶部工具栏的 **Edit Configurations**
2. 点击 **+** 添加新配置
3. 选择 **CMake Application**
4. 配置如下:

```
Name: Hai OS - Debug
Target: haios
Configuration: Debug
Working directory: $CMakeCurrentListDir$
Program arguments: (留空)
Environment variables: (留空)
```

### 默认运行配置

CLion 会自动创建以下配置：
- **haios [Debug]** - 调试版本
- **haios [Release]** - 发布版本

---

## 📋 步骤 4: 调试设置

### 断点设置

1. **行断点**: 点击行号左侧
2. **条件断点**: 右键断点 → 输入条件
3. **函数断点**: Run → View Breakpoints → Function Breakpoints

### 调试选项

打开 **Run → Edit Configurations**:

```
Debugger:
  ☑ GDB
  ☑ LLDB (macOS)

Build:
  ☑ Build project before run
  ☑ Make project before run

Before Launch:
  - Build
```

---

## 📋 步骤 5: 调试技巧

### 常用调试操作

| 快捷键 | 功能 | 说明 |
|--------|------|------|
| `Shift+F9` | Debug | 调试运行 |
| `Shift+F10` | Run | 正常运行 |
| `F7` | Step Into | 进入函数 |
| `F8` | Step Over | 单步执行 |
| `Shift+F8` | Step Out | 跳出函数 |
| `F9` | Resume | 继续执行 |
| `Ctrl+F8` | Toggle Breakpoint | 切换断点 |
| `Ctrl+Shift+F8` | View Breakpoints | 查看断点 |

### 调试窗口

1. **Debug 工具窗口** (`Alt+5`)
   - 查看变量
   - 查看调用栈
   - 查看线程

2. **Console 窗口**
   - 查看输出
   - 输入命令

3. **Watches 窗口**
   - 添加监视变量
   - 查看表达式值

---

## 📋 步骤 6: GDB 配置

### 创建 .gdbinit 文件

在项目根目录创建 `.gdbinit`:

```gdb
# GDB 配置
set pagination on
set print pretty on
set print array on
set history save on
set history filename ~/.gdb_history

# 断点
break main
break security_init
break network_init
break vfs_init

# 捕获信号
handle SIGSEGV stop print
handle SIGABRT stop print
```

### GDB 命令

```bash
# 启动调试
gdb ./haios

# 运行
run

# 断点
break main
break security_init

# 继续
continue

# 单步
next
step

# 查看变量
print variable
display variable

# 查看栈
backtrace
info locals

# 退出
quit
```

---

## 📋 步骤 7: 内存调试

### Valgrind 配置

1. **安装 Valgrind**:
   ```bash
   # Linux
   sudo apt-get install valgrind
   
   # macOS
   brew install valgrind
   ```

2. **CLion 配置**:
   - Run → Edit Configurations
   - 添加 Before Launch → External Tool
   - 配置 Valgrind

3. **运行 Valgrind**:
   ```bash
   valgrind --leak-check=full ./haios
   ```

### AddressSanitizer

在 CMakeLists.txt 中添加：

```cmake
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -fsanitize=address -fno-omit-frame-pointer")
```

---

## 📋 步骤 8: 性能分析

### GProf 配置

1. **添加编译选项**:
   ```cmake
   set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -pg")
   ```

2. **运行程序**:
   ```bash
   ./haios
   ```

3. **查看性能**:
   ```bash
   gprof ./haios gmon.out > profile.txt
   ```

### Perf 配置

```bash
# 记录性能数据
perf record ./haios

# 查看报告
perf report
```

---

## 📋 步骤 9: 常见问题

### 问题 1: 无法找到 CMake

**解决**:
1. File → Settings → Build, Execution, Deployment → CMake
2. 设置 CMake 路径
3. 或使用 bundled CMake

### 问题 2: 调试器无法启动

**解决**:
1. 检查 GDB/LLDB 是否安装
2. File → Settings → Build, Execution, Deployment → Debugger
3. 设置调试器路径

### 问题 3: 断点不命中

**解决**:
1. 确保是 Debug 模式
2. 检查优化级别 (`-O0`)
3. 重新构建项目 (Build → Rebuild Project)

### 问题 4: 变量无法查看

**解决**:
1. 确保有调试符号 (`-g3`)
2. 变量必须在作用域内
3. 优化可能移除变量

---

## 📋 步骤 10: 最佳实践

### 代码组织

```
Hai os/
├── CMakeLists.txt          # CMake 配置
├── .clion/                  # CLion 配置
├── kernel/                  # 内核代码
├── user-space/              # 用户空间
├── tools/                   # 工具
├── tests/                   # 测试
└── docs/                    # 文档
```

### 调试技巧

1. **使用日志**:
   ```c
   #ifdef DEBUG
   printf("[DEBUG] %s:%d - %s\n", __FILE__, __LINE__, msg);
   #endif
   ```

2. **断言**:
   ```c
   #include <assert.h>
   assert(pointer != NULL);
   ```

3. **条件编译**:
   ```c
   #ifdef DEBUG
   // 调试代码
   #endif
   ```

### 性能优化

1. **Release 模式测试性能**
2. **使用性能分析工具**
3. **查看热点函数**

---

## 📋 快速参考

### 编译命令

```bash
# Debug 模式
cmake -DCMAKE_BUILD_TYPE=Debug ..
make

# Release 模式
cmake -DCMAKE_BUILD_TYPE=Release ..
make
```

### 调试命令

```bash
# GDB 调试
gdb ./haios
(gdb) break main
(gdb) run
(gdb) continue
(gdb) backtrace

# Valgrind 内存检查
valgrind --leak-check=full ./haios

# Perf 性能分析
perf record ./haios
perf report
```

### CLion 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Ctrl+Shift+A` | 查找动作 |
| `Ctrl+N` | 查找类 |
| `Ctrl+Shift+N` | 查找文件 |
| `Ctrl+F12` | 文件结构 |
| `Ctrl+B` | 跳转到定义 |
| `Ctrl+Alt+L` | 格式化代码 |
| `Ctrl+/` | 注释代码 |

---

## 🎯 推荐配置

### 最小配置

- **RAM**: 8GB+
- **CPU**: 4 核心+
- **存储**: SSD 推荐
- **IDE**: CLion 2024.x+

### 推荐配置

- **RAM**: 16GB+
- **CPU**: 8 核心+
- **存储**: NVMe SSD
- **IDE**: CLion 2024.x+ with plugins

### 推荐插件

1. **C/C++**
2. **CMake**
3. **Git**
4. **Markdown**
5. **CodeGlance** (代码地图)

---

**© 2026 Hai OS Team** | **v1.7.0**

**Happy Debugging!** 🔧
