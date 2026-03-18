# Hai OS 混合内核架构设计

## 1. 总体架构

### 1.1 三层内核模型

```
┌─────────────────────────────────────────┐
│         User Applications               │
│    (EXE / ELF / Harmony Apps)          │
└─────────────────────────────────────────┘
              ↓ System Calls
┌─────────────────────────────────────────┐
│      Compatibility Translation Layer    │
│  ┌──────────┐  ┌──────────┐  ┌───────┐ │
│  │ Win32    │  │ POSIX    │  │Harmony│ │
│  │ Translator│ │ Wrapper  │  │ Native│ │
│  └──────────┘  └──────────┘  └───────┘ │
└─────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────┐
│     Hai OS Hybrid Kernel Core           │
│  ┌───────────────────────────────────┐ │
│  │  OpenHarmony Kernel (Primary)     │ │
│  │  • Process/Thread Management      │ │
│  │  • Memory Management              │ │
│  │  • IPC                            │ │
│  │  • Real-time Scheduling           │ │
│  └───────────────────────────────────┘ │
│  ┌───────────────────────────────────┐ │
│  │  Linux Kernel (Auxiliary)         │ │
│  │  • Device Drivers                 │ │
│  │  • Network Stack (TCP/IP)         │ │
│  │  • File Systems (EXT4, NTFS...)   │ │
│  │  • Block I/O                      │ │
│  └───────────────────────────────────┘ │
│  ┌───────────────────────────────────┐ │
│  │  Kernel Bridge                    │ │
│  │  • Inter-kernel Communication     │ │
│  │  • Resource Coordination          │ │
│  │  • Unified Syscall Interface      │ │
│  └───────────────────────────────────┘ │
└─────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────┐
│          Hardware Abstraction           │
│     (x86_64 / ARM64 / RISC-V)          │
└─────────────────────────────────────────┘
```

## 2. 核心组件

### 2.1 OpenHarmony Kernel (主内核)

**职责**:
- 进程/线程管理
- 内存管理
- 实时调度
- IPC 通信

**核心模块**:
```
kernel/openharmony/
├── liteos-m/
│   ├── core/
│   │   ├── task/          # 任务管理
│   │   ├── mem/           # 内存管理
│   │   ├── queue/         # 消息队列
│   │   ├── sem/           # 信号量
│   │   └── mutex/         # 互斥锁
│   └── arch/
│       ├── x86_64/
│       ├── arm64/
│       └── riscv/
├── ipc/
│   ├── binder/           # Binder IPC
│   ├── rpc/              # 远程过程调用
│   └── shm/              # 共享内存
└── scheduler/
    ├── realtime/         # 实时调度
    ├── cfs/              # 完全公平调度
    └── priority/         # 优先级调度
```

### 2.2 Linux Kernel (辅助内核)

**职责**:
- 设备驱动
- 网络栈
- 文件系统
- 块设备 I/O

**核心模块**:
```
kernel/linux/
├── drivers/
│   ├── gpu/              # 显卡驱动
│   ├── audio/            # 音频驱动
│   ├── network/          # 网卡驱动
│   └── storage/          # 存储驱动
├── net/
│   ├── ipv4/             # IPv4 协议栈
│   ├── ipv6/             # IPv6 协议栈
│   ├── tcp/              # TCP 协议
│   └── socket/           # Socket 接口
└── fs/
    ├── ext4/             # EXT4 文件系统
    ├── ntfs/             # NTFS 文件系统
    ├── fat32/            # FAT32 文件系统
    └── vfs/              # 虚拟文件系统
```

### 2.3 内核桥接层 (Kernel Bridge)

**职责**:
- 双内核通信
- 资源协调
- 统一系统调用接口

**核心模块**:
```
kernel/hybrid/
├── bridge/
│   ├── message_bus/      # 消息总线
│   ├── rpc_bridge/       # RPC 桥接
│   └── shared_mem/       # 共享内存
├── syscall/
│   ├── dispatcher/       # 系统调用分发
│   ├── translator/       # 系统调用翻译
│   └── wrapper/          # 系统调用包装
└── compatibility/
    ├── resource_manager/ # 资源管理器
    ├── sync_manager/     # 同步管理器
    └── error_handler/    # 错误处理
```

## 3. EXE 兼容层

### 3.1 PE 加载器

**功能**:
- PE 文件解析
- 段加载
- 重定位
- 导入表解析

**架构**:
```
exe-compat/pe-loader/
├── pe_parser/
│   ├── header_parser/    # PE 头解析
│   ├── section_loader/   # 段加载
│   └── import_resolver/  # 导入解析
├── memory_mapper/
│   ├── virtual_alloc/    # 虚拟内存分配
│   └── protection/       # 内存保护
└── loader/
    ├── static_link/      # 静态链接
    └── dynamic_link/     # 动态链接
```

### 3.2 Win32 API 转换层

**功能**:
- Win32 API → Harmony/Linux 系统调用
- Windows 对象模型映射
- 注册表模拟

**架构**:
```
exe-compat/win32-api/
├── kernel32/
│   ├── process/          # 进程 API
│   ├── thread/           # 线程 API
│   ├── memory/           # 内存 API
│   └── file/             # 文件 API
├── user32/
│   ├── window/           # 窗口 API
│   ├── message/          # 消息 API
│   └── input/            # 输入 API
└── gdi32/
    ├── graphics/         # 图形 API
    └── font/             # 字体 API
```

### 3.3 NT 系统调用兼容

**功能**:
- NT 系统调用号映射
- 系统调用参数转换
- 返回值转换

**架构**:
```
exe-compat/nt-syscall/
├── syscall_table/        # 系统调用表
├── parameter_conv/       # 参数转换
└── return_conv/          # 返回值转换
```

## 4. 系统调用流程

### 4.1 Windows EXE 系统调用流程

```
Windows EXE Application
         ↓
   Win32 API Call
         ↓
   Win32 Translation Layer
         ↓
   NT Syscall Number
         ↓
   Syscall Translator
    ┌────────────┐
    │ Translate  │
    └────────────┘
         ↓
    ┌─────────────────┐
    │ Target Kernel   │
    │ OpenHarmony │ Linux │
    └─────────────────┘
         ↓
    Hardware Execution
```

### 4.2 系统调用映射示例

```python
# Windows NT → OpenHarmony
NtCreateFile      → LiteOS_Open
NtReadFile        → LiteOS_Read
NtWriteFile       → LiteOS_Write
NtClose           → LiteOS_Close
NtCreateThread    → LiteOS_TaskCreate
NtTerminateThread → LiteOS_TaskDelete

# Windows NT → Linux
NtCreateFile      → sys_open
NtReadFile        → sys_read
NtWriteFile       → sys_write
NtCreateThread    → sys_clone
```

## 5. 内存管理

### 5.1 统一内存空间

```
0xFFFFFFFFFFFFFFFF  ┌─────────────────┐
                    │  Kernel Space   │ ← OpenHarmony Kernel
0xFFFF800000000000  ├─────────────────┤
                    │  Linux Kernel   │ ← Linux Kernel
0xFFFF000000000000  ├─────────────────┤
                    │                 │
                    │   User Space    │
                    │                 │
                    │  EXE Memory     │
                    │  (PE Loaded)    │
                    │                 │
0x0000000000000000  └─────────────────┘
```

### 5.2 内存管理策略

- **OpenHarmony**: 负责用户进程内存
- **Linux**: 负责驱动和文件系统内存
- **统一分配器**: 跨内核内存分配

## 6. 进程调度

### 6.1 统一调度器

```
┌─────────────────────────────────────┐
│      Hai OS Unified Scheduler       │
├─────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  │
│  │OpenHarmony  │  │   Linux     │  │
│  │  Tasks      │  │  Processes  │  │
│  └─────────────┘  └─────────────┘  │
│           ↓              ↓          │
│  ┌─────────────────────────────┐   │
│  │    Priority Queue (CFS)     │   │
│  └─────────────────────────────┘   │
│                ↓                    │
│         CPU Core 0, 1, 2...         │
└─────────────────────────────────────┘
```

### 6.2 调度策略

- **实时任务**: OpenHarmony 实时调度器
- **普通任务**: Linux CFS 调度器
- **EXE 进程**: 优先级映射调度

## 7. 设备驱动模型

### 7.1 驱动架构

```
┌─────────────────────────────────────┐
│         User Space Applications     │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│        Unified Device Interface     │
└─────────────────────────────────────┘
              ↓
    ┌─────────┴─────────┐
    ↓                   ↓
┌──────────┐      ┌──────────┐
│OpenHarmony│      │  Linux   │
│  Drivers │      │  Drivers │
│  (Basic) │      │(Advanced)│
└──────────┘      └──────────┘
    ↓                   ↓
┌─────────────────────────────────────┐
│          Hardware Devices           │
└─────────────────────────────────────┘
```

### 7.2 驱动分配

- **OpenHarmony**: 基础设备 (GPIO, UART, I2C)
- **Linux**: 复杂设备 (GPU, Network, Storage)

## 8. 启动流程

```
BIOS/UEFI
    ↓
Bootloader (GRUB/UEFI)
    ↓
Hai OS Kernel Loader
    ↓
┌─────────────────────┐
│ Initialize OpenHarmony │
│ - CPU, Memory        │
│ - Scheduler          │
│ - IPC                │
└─────────────────────┘
    ↓
┌─────────────────────┐
│ Initialize Linux      │
│ - Drivers            │
│ - Network            │
│ - File Systems       │
└─────────────────────┘
    ↓
┌─────────────────────┐
│ Initialize Bridge     │
│ - IPC Bridge         │
│ - Syscall Table      │
│ - Resource Manager   │
└─────────────────────┘
    ↓
┌─────────────────────┐
│ Initialize EXE Layer  │
│ - PE Loader          │
│ - Win32 API          │
│ - NT Syscall         │
└─────────────────────┘
    ↓
Start Init Process
    ↓
User Space Ready
```

## 9. 性能优化

### 9.1 优化策略

1. **内核通信优化**
   - 共享内存 IPC
   - 零拷贝数据传输
   - 批量系统调用

2. **内存优化**
   - 统一内存池
   - 页面共享
   - 按需加载

3. **调度优化**
   - CPU 亲和性
   - 缓存友好调度
   - 实时优先级继承

### 9.2 性能目标

| 指标 | 目标 |
|------|------|
| 系统调用延迟 | < 100ns |
| 进程切换时间 | < 1μs |
| EXE 启动时间 | < 500ms |
| 内存开销 | < 50MB (空闲) |

## 10. 开发路线图

### Phase 1: 基础架构 (v0.1)
- [x] 项目结构设计
- [ ] OpenHarmony 内核集成
- [ ] Linux 内核集成
- [ ] 内核桥接层

### Phase 2: EXE 支持 (v0.2)
- [ ] PE 加载器
- [ ] Win32 API 转换
- [ ] NT 系统调用兼容

### Phase 3: 完善功能 (v0.3)
- [ ] 设备驱动
- [ ] 网络栈
- [ ] 文件系统

### Phase 4: 性能优化 (v1.0)
- [ ] 调度优化
- [ ] 内存优化
- [ ] IPC 优化

---

**Hai OS Kernel Architecture v0.1.0**
