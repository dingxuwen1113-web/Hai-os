# 🔧 Hai OS 硬件抽象层（HAL）指南

**版本**: v0.3.1  
**日期**: 2026-03-17

---

## 📋 目录

1. [HAL 架构](#hal-架构)
2. [I/O 端口操作](#io-端口操作)
3. [PCI 设备枚举](#pci-设备枚举)
4. [ACPI 支持](#acpi-支持)
5. [定时器和中断](#定时器和中断)
6. [使用示例](#使用示例)

---

## HAL 架构

```
┌─────────────────────────────────────────┐
│          Operating System               │
└────────────────┬────────────────────────┘
                 ↓
┌─────────────────────────────────────────┐
│     Hardware Abstraction Layer (HAL)    │
├─────────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐  ┌───────┐ │
│  │   PCI    │  │  ACPI    │  │ Timer │ │
│  │  Driver  │  │  Driver  │  │Driver │ │
│  └──────────┘  └──────────┘  └───────┘ │
│  ┌──────────┐  ┌──────────┐  ┌───────┐ │
│  │   CPU    │  │  Memory  │  │  IO   │ │
│  │  Abstr.  │  │  Abstr.  │  │Abstr. │ │
│  └──────────┘  └──────────┘  └───────┘ │
└─────────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────────┐
│            Hardware                     │
│    (x86_64 / ARM64 / RISC-V)           │
└─────────────────────────────────────────┘
```

---

## I/O 端口操作

### 基本 I/O

```c
#include "hal_core.h"

// 读取端口
uint8_t value8 = hal_inb(0x60);      // 读取字节
uint16_t value16 = hal_inw(0x60);    // 读取字
uint32_t value32 = hal_inl(0x60);    // 读取双字

// 写入端口
hal_outb(0x60, 0x01);     // 写入字节
hal_outw(0x60, 0x0001);   // 写入字
hal_outl(0x60, 0x00000001); // 写入双字

// 字符串 I/O
uint8_t buffer[256];
hal_ins(0x60, buffer, 256);   // 从端口读取字符串
hal_outs(0x60, buffer, 256);  // 向端口写入字符串
```

### 内存映射 I/O (MMIO)

```c
#include "hal_core.h"

volatile void* mmio_addr = (volatile void*)0xFEC00000;

// 读取 MMIO
uint8_t val8 = hal_mmio_read8(mmio_addr);
uint16_t val16 = hal_mmio_read16(mmio_addr);
uint32_t val32 = hal_mmio_read32(mmio_addr);
uint64_t val64 = hal_mmio_read64(mmio_addr);

// 写入 MMIO
hal_mmio_write8(mmio_addr, 0x01);
hal_mmio_write16(mmio_addr, 0x0001);
hal_mmio_write32(mmio_addr, 0x00000001);
hal_mmio_write64(mmio_addr, 0x0000000000000001);
```

### CPU 操作

```c
#include "hal_core.h"

// CPU 控制
hal_cpu_halt();           // HLT 指令
hal_cpu_nop();            // NOP 指令

// 内存屏障
hal_memory_barrier();     // 完整屏障 (MFENCE)
hal_read_barrier();       // 读屏障 (LFENCE)
hal_write_barrier();      // 写屏障 (SFENCE)

// CPU 信息
uint32_t cpu_id = hal_get_cpu_id();
uint64_t tsc = hal_get_tsc();

// 中断控制
hal_disable_interrupts();  // CLI
hal_enable_interrupts();   // STI
int enabled = hal_interrupts_enabled();
```

---

## PCI 设备枚举

### 基本枚举

```c
#include "hal_pci.h"

// 初始化 PCI
pci_enumerate();

// 打印所有 PCI 设备
pci_print_devices();
```

### 查找设备

```c
#include "hal_pci.h"

// 按 Vendor/Device ID 查找
pci_device_t* dev = pci_find_device(0x8086, 0x100E);  // Intel E1000

if (dev) {
    printf("Found device at %02X:%02X.%X\n", 
           dev->bus, dev->device, dev->function);
}

// 按类代码查找
pci_device_t* storage = pci_find_storage_controller();
pci_device_t* network = pci_find_network_controller();
pci_device_t* display = pci_find_display_controller();
pci_device_t* usb = pci_find_usb_controller();
```

### 配置设备

```c
#include "hal_pci.h"

pci_device_t* dev = pci_find_device(0x8086, 0x100E);

if (dev) {
    // 启用设备
    pci_enable_device(dev);
    
    // 访问 BAR
    void* mmio_base = (void*)dev->bar[0];
    
    // 配置中断
    pci_set_interrupt(dev, 11);
    
    // 禁用设备
    pci_disable_device(dev);
}
```

### 访问配置空间

```c
#include "hal_pci.h"

// 读取配置空间
uint16_t vendor_id = pci_config_read16(bus, dev, func, 0x00);
uint16_t device_id = pci_config_read16(bus, dev, func, 0x02);
uint8_t class_code = pci_config_read8(bus, dev, func, 0x0B);

// 写入配置空间
pci_config_write(bus, dev, func, 0x04, 0x0007);  // 启用 I/O 和内存
```

---

## ACPI 支持

### 初始化 ACPI

```c
#include "hal_acpi.h"

int ret = acpi_init();

if (ret == 0) {
    printf("ACPI initialized\n");
} else {
    printf("ACPI not available\n");
}
```

### 查找 ACPI 表

```c
#include "hal_acpi.h"

// 查找 FADT
acpi_fadt_t* fadt = (acpi_fadt_t*)acpi_find_table("FACP");

// 查找 APIC 表
void* apic = acpi_find_table("APIC");

// 查找 MCFG 表 (PCIe)
void* mcfg = acpi_find_table("MCFG");

// 查找 HPET 表
void* hpet = acpi_find_table("HPET");
```

### 电源管理

```c
#include "hal_acpi.h"

// 启用 ACPI
acpi_enable();

// 进入睡眠状态
acpi_sleep(3);  // S3 (Suspend to RAM)

// 关机
acpi_poweroff();

// 重启
acpi_reboot();

// 禁用 ACPI
acpi_disable();
```

### 获取 SCI 中断

```c
#include "hal_acpi.h"

uint8_t sci_irq = acpi_get_sci_irq();
printf("SCI IRQ: %d\n", sci_irq);
```

---

## 定时器和中断

### PIT 定时器

```c
#include "hal_timer.h"

// 初始化 PIT (100Hz)
pit_init(100);

// 获取滴答数
uint64_t ticks = pit_get_ticks();

// 获取频率
uint64_t freq = pit_get_frequency();

// 延迟
pit_sleep_ms(100);  // 100 毫秒
pit_sleep_us(500);  // 500 微秒
```

### Local APIC

```c
#include "hal_timer.h"

// 初始化 APIC
apic_init();

// 发送 EOI
apic_send_eoi();

// 发送 IPI
apic_send_ipi(target_apic_id, vector);

// 配置 APIC 定时器
apic_timer_configure(0x20, 1000000);  // Vector 0x20, 1M counts
```

### IO-APIC

```c
#include "hal_timer.h"

// 初始化 IO-APIC
io_apic_init();

// 路由中断
io_apic_route_irq(irq, vector, apic_id);

// 屏蔽/取消屏蔽
io_apic_mask_irq(0, irq);
io_apic_unmask_irq(0, irq);
```

### 系统运行时间

```c
#include "hal_timer.h"

// 获取运行时间 (毫秒)
uint64_t uptime = hal_get_uptime();
printf("System uptime: %lu ms\n", uptime);
```

---

## 使用示例

### 完整 HAL 初始化

```c
#include "hal_core.h"
#include "hal_pci.h"
#include "hal_acpi.h"
#include "hal_timer.h"

int main(void) {
    // 1. 初始化 HAL 核心
    hal_init();
    
    // 2. 初始化 ACPI
    acpi_init();
    
    // 3. 枚举 PCI 设备
    pci_enumerate();
    pci_print_devices();
    
    // 4. 初始化定时器
    hal_timer_init();
    
    // 5. 启用中断
    hal_enable_interrupts();
    
    // 主循环
    while (1) {
        hal_cpu_halt();
    }
    
    return 0;
}
```

### PCI 设备驱动示例

```c
#include "hal_pci.h"
#include "hal_core.h"

void init_network_driver(void) {
    // 查找网络控制器
    pci_device_t* dev = pci_find_network_controller();
    
    if (!dev) {
        printf("No network controller found\n");
        return;
    }
    
    // 启用设备
    pci_enable_device(dev);
    
    // 映射 MMIO
    volatile uint8_t* mmio = (volatile uint8_t*)dev->bar[0];
    
    // 初始化设备
    // ... 驱动代码 ...
    
    // 配置中断
    pci_set_interrupt(dev, 11);
    
    printf("Network driver initialized\n");
}
```

### ACPI 睡眠示例

```c
#include "hal_acpi.h"

void enter_sleep(void) {
    printf("Entering sleep mode...\n");
    
    // 保存状态
    // ...
    
    // 进入 S3 睡眠
    acpi_sleep(3);
    
    // 唤醒后恢复
    // ...
    
    printf("System resumed\n");
}
```

---

## 📊 支持的硬件

### 架构
- ✅ x86 (32 位)
- ✅ x86_64 (64 位)
- ⏳ ARM (32 位)
- ⏳ ARM64 (64 位)
- ⏳ RISC-V

### 总线
- ✅ PCI 2.3
- ✅ PCIe 1.0+
- ✅ ACPI 2.0+

### 定时器
- ✅ PIT (8254)
- ✅ Local APIC
- ✅ IO-APIC
- ⏳ HPET

---

## 🐛 调试技巧

### 启用 HAL 调试

```c
#define HAL_DEBUG 1

#if HAL_DEBUG
    #define HAL_DEBUG_PRINT(fmt, ...) printf("[HAL] " fmt, ##__VA_ARGS__)
#else
    #define HAL_DEBUG_PRINT(fmt, ...)
#endif
```

### 检查硬件状态

```c
// 打印 HAL 信息
hal_print_info();

// 打印 PCI 设备
pci_print_devices();

// 检查 ACPI
if (acpi_is_initialized()) {
    printf("ACPI is available\n");
}
```

---

## 📞 相关文档

- [API_REFERENCE.md](docs/API_REFERENCE.md) - 完整 API 文档
- [KERNEL_ARCHITECTURE.md](KERNEL_ARCHITECTURE.md) - 内核架构
- [HOW_TO_TEST.md](HOW_TO_TEST.md) - 测试指南

---

**© 2026 Hai OS Team** | **v0.3.1**

**Happy Hardware Hacking!** 🔧
