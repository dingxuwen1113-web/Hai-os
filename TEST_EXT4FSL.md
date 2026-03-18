# 🧪 Hai OS ext4fsl 测试指南

**测试目标**: 验证 ext4fsl EXT4 文件系统集成功能

---

## 📋 测试环境准备

### 方法 1: QEMU 模拟器测试（推荐）

```bash
# 1. 创建 EXT4 测试镜像
dd if=/dev/zero of=ext4_test.img bs=1M count=64
mkfs.ext4 -F ext4_test.img

# 2. 挂载镜像（Windows 需要工具）
# Windows: 使用 ImDisk Toolkit 或 OSFMount
# Linux/WSL: 
sudo mkdir -p /mnt/ext4test
sudo mount -o loop ext4_test.img /mnt/ext4test

# 3. 添加测试文件
echo "Hello EXT4!" > /mnt/ext4test/test.txt
echo "Test file 2" > /mnt/ext4test/test2.txt
mkdir /mnt/ext4test/testdir

# 4. 卸载
sudo umount /mnt/ext4test
```

### 方法 2: 使用预创建镜像

```bash
# 下载测试镜像
# 或使用已有 Linux 分区作为测试
```

---

## 🔧 测试代码

### 测试 1: 基本挂载测试

```c
/**
 * 测试 1: 基本挂载功能
 */
#include <haios/fs.h>

int test_ext4_mount(void) {
    int ret;
    
    printk("[TEST] Testing EXT4 mount...\n");
    
    // 挂载 EXT4 分区
    ret = vfs_mount("/dev/sda1", "/ext4", "ext4fsl", 0);
    if (ret != 0) {
        printk("[TEST] ❌ Mount failed: %d\n", ret);
        return -1;
    }
    
    printk("[TEST] ✅ Mount successful\n");
    return 0;
}
```

### 测试 2: 文件读取测试

```c
/**
 * 测试 2: 文件读取功能
 */
int test_ext4_read(void) {
    int fd;
    char buf[256];
    ssize_t n;
    
    printk("[TEST] Testing EXT4 file read...\n");
    
    // 打开文件
    fd = vfs_open("/ext4/test.txt", VFS_O_RDONLY, 0);
    if (fd < 0) {
        printk("[TEST] ❌ Open failed: %d\n", fd);
        return -1;
    }
    
    // 读取文件
    n = vfs_read(fd, buf, sizeof(buf) - 1);
    if (n < 0) {
        printk("[TEST] ❌ Read failed: %zd\n", n);
        vfs_close(fd);
        return -1;
    }
    
    buf[n] = '\0';
    printk("[TEST] ✅ Read %zd bytes: %s\n", n, buf);
    
    // 关闭文件
    vfs_close(fd);
    return 0;
}
```

### 测试 3: 目录遍历测试

```c
/**
 * 测试 3: 目录遍历功能
 */
int test_ext4_readdir(void) {
    int fd;
    struct dirent entry;
    int count = 0;
    
    printk("[TEST] Testing EXT4 readdir...\n");
    
    // 打开目录
    fd = vfs_open("/ext4", VFS_O_RDONLY, 0);
    if (fd < 0) {
        printk("[TEST] ❌ Open dir failed: %d\n", fd);
        return -1;
    }
    
    // 读取目录条目
    while (vfs_readdir(fd, &entry) == 0) {
        printk("[TEST]   Entry: %s (inode=%lu, type=%d)\n", 
               entry.d_name, entry.d_ino, entry.d_type);
        count++;
        
        if (count > 20) break;  // 限制显示数量
    }
    
    printk("[TEST] ✅ Found %d entries\n", count);
    vfs_close(fd);
    return 0;
}
```

### 测试 4: 文件写入测试

```c
/**
 * 测试 4: 文件写入功能
 */
int test_ext4_write(void) {
    int fd;
    const char* msg = "Hello from Hai OS EXT4!\n";
    ssize_t n;
    
    printk("[TEST] Testing EXT4 file write...\n");
    
    // 创建/打开文件
    fd = vfs_open("/ext4/write_test.txt", 
                  VFS_O_WRONLY | VFS_O_CREAT | VFS_O_TRUNC, 
                  0644);
    if (fd < 0) {
        printk("[TEST] ❌ Open for write failed: %d\n", fd);
        return -1;
    }
    
    // 写入数据
    n = vfs_write(fd, msg, strlen(msg));
    if (n < 0) {
        printk("[TEST] ❌ Write failed: %zd\n", n);
        vfs_close(fd);
        return -1;
    }
    
    printk("[TEST] ✅ Wrote %zd bytes\n", n);
    
    // 关闭文件
    vfs_close(fd);
    return 0;
}
```

### 测试 5: 创建目录测试

```c
/**
 * 测试 5: 创建目录功能
 */
int test_ext4_mkdir(void) {
    int ret;
    
    printk("[TEST] Testing EXT4 mkdir...\n");
    
    // 创建目录
    ret = vfs_mkdir("/ext4/newdir", 0755);
    if (ret != 0) {
        printk("[TEST] ❌ Mkdir failed: %d\n", ret);
        return -1;
    }
    
    printk("[TEST] ✅ Directory created\n");
    return 0;
}
```

### 测试 6: 完整测试套件

```c
/**
 * ext4fsl 完整测试套件
 */
int ext4fsl_run_tests(void) {
    int passed = 0;
    int failed = 0;
    
    printk("\n");
    printk("========================================\n");
    printk("  ext4fsl EXT4 Filesystem Test Suite\n");
    printk("========================================\n");
    printk("\n");
    
    // 测试 1: 挂载
    if (test_ext4_mount() == 0) {
        passed++;
    } else {
        failed++;
        goto done;  // 挂载失败，跳过后续测试
    }
    
    // 测试 2: 文件读取
    if (test_ext4_read() == 0) {
        passed++;
    } else {
        failed++;
    }
    
    // 测试 3: 目录遍历
    if (test_ext4_readdir() == 0) {
        passed++;
    } else {
        failed++;
    }
    
    // 测试 4: 文件写入
    if (test_ext4_write() == 0) {
        passed++;
    } else {
        failed++;
    }
    
    // 测试 5: 创建目录
    if (test_ext4_mkdir() == 0) {
        passed++;
    } else {
        failed++;
    }
    
done:
    // 卸载
    vfs_unmount("/ext4");
    
    // 打印结果
    printk("\n");
    printk("========================================\n");
    printk("  Test Results\n");
    printk("========================================\n");
    printk("  Passed: %d\n", passed);
    printk("  Failed: %d\n", failed);
    printk("  Total:  %d\n", passed + failed);
    printk("========================================\n");
    printk("\n");
    
    return failed > 0 ? -1 : 0;
}
```

---

## 🚀 在 QEMU 中测试

### 步骤 1: 创建启动脚本

创建 `test_ext4.sh`:

```bash
#!/bin/bash

echo "=========================================="
echo "Hai OS ext4fsl QEMU 测试"
echo "=========================================="

# 创建 EXT4 测试镜像
echo "创建 EXT4 测试镜像..."
dd if=/dev/zero of=ext4_test.img bs=1M count=64 status=none
mkfs.ext4 -F -q ext4_test.img

# 挂载并添加测试文件
echo "添加测试文件..."
sudo mkdir -p /mnt/ext4test
sudo mount -o loop ext4_test.img /mnt/ext4test

echo "Hello EXT4 from Hai OS!" > /mnt/ext4test/hello.txt
echo "Test content 123" > /mnt/ext4test/test.txt
mkdir -p /mnt/ext4test/testdir
echo "Nested file" > /mnt/ext4test/testdir/nested.txt

sudo umount /mnt/ext4test

# 启动 QEMU
echo "启动 QEMU..."
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -hda ext4_test.img \
    -serial stdio \
    -m 512M \
    -name "Hai OS EXT4 Test" \
    -d guest_errors \
    --no-reboot

echo "测试完成"
```

### 步骤 2: 运行测试

```bash
chmod +x test_ext4.sh
./test_ext4.sh
```

---

## 📊 预期输出

```
========================================
  ext4fsl EXT4 Filesystem Test Suite
========================================

[TEST] Testing EXT4 mount...
[ext4fsl] Mounting /dev/sda1...
[ext4fsl] Mounted successfully
[TEST] ✅ Mount successful

[TEST] Testing EXT4 file read...
[TEST] ✅ Read 24 bytes: Hello EXT4 from Hai OS!

[TEST] Testing EXT4 readdir...
[TEST]   Entry: . (inode=2, type=2)
[TEST]   Entry: .. (inode=2, type=2)
[TEST]   Entry: hello.txt (inode=12, type=1)
[TEST]   Entry: test.txt (inode=13, type=1)
[TEST]   Entry: testdir (inode=14, type=2)
[TEST] ✅ Found 5 entries

[TEST] Testing EXT4 file write...
[TEST] ✅ Wrote 24 bytes

[TEST] Testing EXT4 mkdir...
[TEST] ✅ Directory created

========================================
  Test Results
========================================
  Passed: 5
  Failed: 0
  Total:  5
========================================
```

---

## 🔍 故障排除

### 问题 1: 挂载失败

```
可能原因:
- 块设备驱动未初始化
- 分区表不存在
- EXT4 魔数不匹配

解决方法:
1. 检查块设备驱动
2. 使用 fdisk 创建分区
3. 使用 mkfs.ext4 格式化
```

### 问题 2: 文件打开失败

```
可能原因:
- 路径错误
- 文件不存在
- 权限问题

解决方法:
1. 检查路径是否正确
2. 确认文件已创建
3. 检查权限设置
```

### 问题 3: 读取返回空数据

```
可能原因:
- 文件为空
- 块设备读取失败

解决方法:
1. 确认文件有内容
2. 检查块设备驱动
```

---

## 📁 测试文件位置

```
C:\Users\Administrator\Desktop\Hai os\
├── tests/
│   ├── test_ext4fsl.c           # 测试代码
│   ├── test_ext4fsl.h           # 测试头文件
│   └── run_tests.sh             # 测试脚本
│
├── ext4_test.img                # EXT4 测试镜像
└── test_ext4.sh                 # QEMU 测试脚本
```

---

## ✅ 测试检查清单

- [ ] EXT4 测试镜像创建成功
- [ ] 测试文件已添加到镜像
- [ ] QEMU 启动正常
- [ ] 挂载成功
- [ ] 文件读取成功
- [ ] 目录遍历成功
- [ ] 文件写入成功
- [ ] 创建目录成功
- [ ] 卸载成功

---

**© 2026 Hai OS Team** | **ext4fsl 测试指南 v1.0**

**🧪 开始测试 EXT4 文件系统！**
