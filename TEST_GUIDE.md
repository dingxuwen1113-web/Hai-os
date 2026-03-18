# 🧪 Hai OS ext4fsl 完整测试指南

**更新日期**: 2026-03-18  
**测试目标**: 验证 EXT4 文件系统集成功能

---

## 📋 快速测试（3 步）

### Windows 环境

```batch
REM 1. 运行测试脚本
test_ext4fsl.bat

REM 2. 在 Hai OS 中运行测试
ext4fsl_run_tests();

REM 3. 查看结果
```

### Linux/WSL 环境

```bash
# 1. 创建测试镜像
./create_test_image.sh

# 2. 启动 QEMU
./run_qemu_test.sh

# 3. 运行测试
ext4fsl_run_tests();
```

---

## 📁 测试文件清单

| 文件 | 用途 | 状态 |
|------|------|------|
| `tests/test_ext4fsl.c` | 测试代码 | ✅ 已创建 |
| `test_ext4fsl.bat` | Windows 测试脚本 | ✅ 已创建 |
| `TEST_EXT4FSL.md` | 详细测试指南 | ✅ 已创建 |
| `ext4_test.img` | EXT4 测试镜像 | ⬜ 需创建 |

---

## 🔧 测试代码结构

### 8 个测试用例

```c
Test 1/8: 基本挂载测试     test_ext4_mount()
Test 2/8: 文件读取测试     test_ext4_read()
Test 3/8: 目录遍历测试     test_ext4_readdir()
Test 4/8: 文件写入测试     test_ext4_write()
Test 5/8: 创建目录测试     test_ext4_mkdir()
Test 6/8: 文件统计测试     test_ext4_stat()
Test 7/8: 文件系统统计     test_ext4_statfs()
Test 8/8: 卸载测试         test_ext4_unmount()
```

---

## 🚀 详细测试步骤

### 步骤 1: 准备测试环境

#### Windows

```batch
# 安装 QEMU
# 下载：https://www.qemu.org/download/

# 安装 ImDisk Toolkit (用于挂载 EXT4 镜像)
# 下载：https://sourceforge.net/projects/imdisk-toolkit/
```

#### Linux/WSL

```bash
# 安装 QEMU
sudo apt install qemu-system-x86

# 安装 EXT4 工具
sudo apt install e2fsprogs
```

### 步骤 2: 创建测试镜像

```bash
# 创建 64MB 镜像
dd if=/dev/zero of=ext4_test.img bs=1M count=64

# 格式化为 EXT4
mkfs.ext4 -F ext4_test.img

# 挂载并添加测试文件
sudo mkdir -p /mnt/ext4test
sudo mount -o loop ext4_test.img /mnt/ext4test

# 添加测试文件
echo "Hello EXT4 from Hai OS!" > /mnt/ext4test/hello.txt
echo "Test content 123" > /mnt/ext4test/test.txt
mkdir -p /mnt/ext4test/testdir
echo "Nested file" > /mnt/ext4test/testdir/nested.txt

# 卸载
sudo umount /mnt/ext4test
```

### 步骤 3: 编译内核

```bash
cd "C:\Users\Administrator\Desktop\Hai os"
make
```

### 步骤 4: 启动 QEMU 测试

```bash
qemu-system-x86_64 \
    -cdrom build/haios.iso \
    -hda ext4_test.img \
    -serial stdio \
    -m 512M \
    -name "Hai OS EXT4 Test"
```

### 步骤 5: 运行测试

在 Hai OS 内核控制台输入：

```c
ext4fsl_run_tests();
```

---

## 📊 预期输出

```
========================================
  ext4fsl EXT4 Filesystem Test Suite
========================================

[TEST 1/8] Mount test
[TEST] Testing EXT4 mount...
[ext4fsl] Mounting /dev/sda1...
[ext4fsl] Mounted successfully
[TEST] ✅ Mount successful

[TEST 2/8] File read test
[TEST] Testing EXT4 file read...
[TEST] ✅ Read 24 bytes: Hello EXT4 from Hai OS!

[TEST 3/8] Directory readdir test
[TEST] Testing EXT4 readdir...
[TEST]   Entry: .                    (inode=2     , type=DIR)
[TEST]   Entry: ..                   (inode=2     , type=DIR)
[TEST]   Entry: hello.txt            (inode=12    , type=FILE)
[TEST]   Entry: test.txt             (inode=13    , type=FILE)
[TEST]   Entry: testdir              (inode=14    , type=DIR)
[TEST] ✅ Found 5 entries

[TEST 4/8] File write test
[TEST] Testing EXT4 file write...
[TEST] ✅ Wrote 24 bytes

[TEST 5/8] Mkdir test
[TEST] Testing EXT4 mkdir...
[TEST] ✅ Directory created

[TEST 6/8] Stat test
[TEST] Testing EXT4 stat...
[TEST] ✅ File size: 24 bytes

[TEST 7/8] Statfs test
[TEST] Testing EXT4 statfs...
[TEST] ✅ Statfs test passed

[TEST 8/8] Unmount test
[TEST] Testing EXT4 unmount...
[TEST] ✅ Unmount successful

========================================
  Test Results
========================================
  Passed:  8
  Failed:  0
  Skipped: 0
  Total:   8
========================================

  🎉 All tests passed!
```

---

## 🔍 故障排除

### 问题 1: 挂载失败

**错误**: `Mount failed: -5`

**原因**:
- 块设备未正确初始化
- 分区不存在
- 文件系统不是 EXT4

**解决**:
```bash
# 检查镜像是否正确创建
file ext4_test.img

# 应该显示:
# ext4_test.img: Linux rev 1.0 ext4 filesystem data
```

### 问题 2: 文件打开失败

**错误**: `Open failed: -2`

**原因**:
- 文件路径错误
- 文件不存在

**解决**:
```bash
# 检查文件是否存在
sudo mount -o loop ext4_test.img /mnt/ext4test
ls -la /mnt/ext4test/
```

### 问题 3: 编译失败

**错误**: `undefined reference to 'ext4fsl_*'`

**原因**:
- ext4fsl 库未链接

**解决**:
```bash
# 确保 ext4fsl 已编译
cd kernel/fs/ext4fsl
make

# 重新编译内核
cd ../..
make clean
make
```

---

## ✅ 测试检查清单

测试前:
- [ ] QEMU 已安装
- [ ] EXT4 测试镜像已创建
- [ ] 测试文件已添加到镜像
- [ ] 内核已编译成功

测试中:
- [ ] 挂载成功
- [ ] 文件读取成功
- [ ] 目录遍历成功
- [ ] 文件写入成功
- [ ] 创建目录成功
- [ ] 文件统计正确
- [ ] 卸载成功

测试后:
- [ ] 所有测试通过
- [ ] 无内存泄漏
- [ ] 无错误消息

---

## 📈 性能测试（可选）

### 顺序读写测试

```c
int test_ext4_performance(void) {
    int fd;
    char buf[4096];
    uint64_t start, end;
    size_t total = 0;
    
    // 写入测试
    fd = vfs_open("/ext4/perf_test.bin", 
                  VFS_O_WRONLY | VFS_O_CREAT, 0644);
    
    start = get_ticks();
    for (int i = 0; i < 100; i++) {
        vfs_write(fd, buf, sizeof(buf));
        total += sizeof(buf);
    }
    end = get_ticks();
    
    printk("Write: %zu bytes in %lu ticks\n", 
           total, end - start);
    
    vfs_close(fd);
    return 0;
}
```

---

## 📄 相关文档

1. **集成指南**: `kernel/fs/ext4fsl/README.md`
2. **完成报告**: `EXT4FSL_FINAL_REPORT.md`
3. **详细测试**: `TEST_EXT4FSL.md`
4. **测试代码**: `tests/test_ext4fsl.c`

---

## 🎯 下一步

测试通过后:

1. ✅ 确认 ext4fsl 集成成功
2. ✅ 继续集成其他组件 (lwIP, USB, GPU)
3. ✅ 完善文件系统功能
4. ✅ 添加更多测试用例

---

**© 2026 Hai OS Team** | **ext4fsl 测试指南 v1.0**

**🧪 开始测试 EXT4 文件系统！**

**📁 测试文件位置**: `tests/test_ext4fsl.c`

**🚀 快速开始**: 运行 `test_ext4fsl.bat` (Windows)
