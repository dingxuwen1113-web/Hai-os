# 🧪 Hai OS 测试指南

**版本**: v0.2.0  
**更新日期**: 2026-03-17

---

## 📋 目录

1. [测试环境准备](#1-测试环境准备)
2. [运行自动化测试](#2-运行自动化测试)
3. [手动测试组件](#3-手动测试组件)
4. [PE 文件测试](#4-pe-文件测试)
5. [网络功能测试](#5-网络功能测试)
6. [文件系统测试](#6-文件系统测试)
7. [性能测试](#7-性能测试)
8. [调试技巧](#8-调试技巧)

---

## 1. 测试环境准备

### 1.1 系统要求

**最低要求**:
- 操作系统：Windows 10/11 或 Linux
- Python: 3.8+
- 编译器：GCC 9.0+ 或 Clang 10.0+
- 内存：4GB RAM
- 存储：1GB 可用空间

**推荐配置**:
- 操作系统：Windows 11 或 Linux
- Python: 3.13+
- 编译器：GCC 12.0+ 或 Clang 15.0+
- 内存：8GB RAM
- 存储：2GB 可用空间

### 1.2 安装依赖

```bash
# 进入项目目录
cd "C:\Users\Administrator\Desktop\Hai os"

# 安装 Python 依赖（如果有）
pip install -r requirements.txt

# 检查编译器
gcc --version
nasm --version
```

### 1.3 验证环境

```bash
# 运行环境检查脚本
python build.py --check
```

---

## 2. 运行自动化测试

### 2.1 运行完整测试套件

```bash
# 方法 1: 使用 Python 直接运行
cd "C:\Users\Administrator\Desktop\Hai os"
python tests\test_all.py

# 方法 2: 使用 unittest 模块
python -m unittest tests.test_all

# 方法 3: 使用构建脚本
python build.py --test
```

### 2.2 运行特定测试

```bash
# 只测试 PE 加载器
python tests\test_all.py TestPELoader

# 只测试 Win32 API
python tests\test_all.py TestWin32API

# 只测试网络栈
python tests\test_all.py TestNetworkStack
```

### 2.3 详细输出

```bash
# 详细模式
python tests\test_all.py -v

# 生成测试报告
python tests\test_all.py --report
```

### 2.4 测试输出示例

```
============================================================
Hai OS Test Suite v0.2.0
============================================================

test_pe_signature (tests.test_all.TestPELoader)
Test PE file signature validation ... ok
test_pe32_load (tests.test_all.TestPELoader)
Test loading 32-bit PE file ... ok
test_pe64_load (tests.test_all.TestPELoader)
Test loading 64-bit PE file ... ok
test_relocations (tests.test_all.TestPELoader)
Test PE relocations ... ok
test_imports (tests.test_all.TestPELoader)
Test PE import table parsing ... ok

...

============================================================
Test Summary
============================================================
Tests run: 21
Failures: 0
Errors: 0
Skipped: 0
============================================================
OK
```

---

## 3. 手动测试组件

### 3.1 测试 PE 加载器

**步骤**:

1. **准备测试文件**
   ```bash
   # 创建一个简单的 PE 文件
   cd tests\fixtures
   gcc -o test.exe test.c
   ```

2. **运行 PE 加载测试**
   ```bash
   python -c "
   import sys
   sys.path.insert(0, 'exe-compat/pe-loader')
   from pe_loader import pe_load_file
   
   result = pe_load_file('tests/fixtures/test.exe')
   print('PE Load Result:', result)
   "
   ```

3. **验证结果**
   - 检查返回值是否为 0（成功）
   - 检查模块结构是否正确填充
   - 检查入口点是否有效

### 3.2 测试 Win32 API

**步骤**:

1. **创建测试程序**
   ```c
   // test_win32.c
   #include <stdio.h>
   
   int main() {
       printf("Testing Win32 API...\n");
       
       // 测试文件操作
       HANDLE hFile = CreateFileA("test.txt", ...);
       
       // 测试内存操作
       void* mem = VirtualAlloc(NULL, 1024, ...);
       
       // 测试进程创建
       CreateProcessA("notepad.exe", ...);
       
       return 0;
   }
   ```

2. **编译并运行**
   ```bash
   gcc -o test_win32.exe test_win32.c
   ./test_win32.exe
   ```

3. **检查输出**
   - 验证 API 调用是否成功
   - 检查返回值
   - 验证错误处理

### 3.3 测试内核桥接

**步骤**:

```bash
python -c "
import sys
sys.path.insert(0, 'kernel/hybrid')

# 测试初始化
from bridge import hybrid_bridge_init
result = hybrid_bridge_init()
print('Bridge Init:', result)

# 测试消息发送
from bridge import hybrid_send_message
msg = {'type': 1, 'data': 'test'}
result = hybrid_send_message(msg)
print('Send Message:', result)
"
```

---

## 4. PE 文件测试

### 4.1 准备测试 PE 文件

**创建 32 位测试文件**:
```c
// test32.c
#include <stdio.h>

int main() {
    printf("Hello from 32-bit PE!\n");
    return 0;
}
```

```bash
gcc -m32 -o test32.exe test32.c
```

**创建 64 位测试文件**:
```c
// test64.c
#include <stdio.h>

int main() {
    printf("Hello from 64-bit PE!\n");
    return 0;
}
```

```bash
gcc -m64 -o test64.exe test64.c
```

### 4.2 测试 PE 加载

```bash
# 测试 32 位 PE
python -c "
from pe_loader import pe_load_file, pe_get_entry_point

module = {}
result = pe_load_file('test32.exe', module)
print('Load 32-bit:', result)

entry = pe_get_entry_point(module)
print('Entry Point:', hex(entry))
"

# 测试 64 位 PE
python -c "
from pe_loader import pe_load_file, pe_get_type

module = {}
result = pe_load_file('test64.exe', module)
print('Load 64-bit:', result)

pe_type = pe_get_type(module)
print('PE Type:', pe_type, 'bit')
"
```

### 4.3 验证重定位

```bash
python -c "
from pe_loader import pe_load_file, pe_relocate

module = {}
pe_load_file('test.exe', module)

# 测试重定位到不同基址
base_addresses = [0x10000000, 0x20000000, 0x30000000]

for base in base_addresses:
    result = pe_relocate(module, base)
    print(f'Relocate to {hex(base)}:', 'OK' if result == 0 else 'FAIL')
"
```

---

## 5. 网络功能测试

### 5.1 测试 Socket 创建

```bash
python -c "
from network_stack import socket, close_socket

# 创建 TCP socket
tcp_sock = socket(2, 1, 0)  # AF_INET, SOCK_STREAM
print('TCP Socket:', tcp_sock)

# 创建 UDP socket
udp_sock = socket(2, 2, 0)  # AF_INET, SOCK_DGRAM
print('UDP Socket:', udp_sock)

# 关闭
close_socket(tcp_sock)
close_socket(udp_sock)
"
```

### 5.2 测试 Ping 功能

```bash
python -c "
from network_stack import ping

# 测试 Ping
result = ping(0x7F000001)  # 127.0.0.1
print('Ping localhost:', 'OK' if result == 0 else 'FAIL')

# 测试 Ping 外部地址
result = ping(0x08080808)  # 8.8.8.8
print('Ping 8.8.8.8:', 'OK' if result == 0 else 'FAIL')
"
```

### 5.3 测试 TCP 连接

```bash
python -c "
from network_stack import socket, connect, send, recv, close_socket

# 创建 socket
sock = socket(2, 1, 0)

# 连接测试服务器
server_ip = 0xC0A80101  # 192.168.1.1
result = connect(sock, server_ip, 80)
print('Connect:', 'OK' if result == 0 else 'FAIL')

# 发送 HTTP 请求
if result == 0:
    http_request = 'GET / HTTP/1.1\r\nHost: test\r\n\r\n'
    sent = send(sock, http_request, len(http_request), 0)
    print('Send:', sent, 'bytes')
    
    # 接收响应
    buffer = bytearray(1024)
    received = recv(sock, buffer, len(buffer), 0)
    print('Receive:', received, 'bytes')

# 关闭
close_socket(sock)
"
```

---

## 6. 文件系统测试

### 6.1 测试 VFS 初始化

```bash
python -c "
from file_system import filesystem_init, list_filesystems

# 初始化
result = filesystem_init()
print('VFS Init:', 'OK' if result == 0 else 'FAIL')

# 列出文件系统
list_filesystems()
"
```

### 6.2 测试文件操作

```bash
python -c "
from file_system import open, read, write, close

# 创建/打开文件
fd = open('/test.txt', 2)  # O_WRONLY | O_CREAT
print('Open:', fd)

if fd >= 0:
    # 写入数据
    data = b'Hello, Hai OS!'
    written = write(fd, data, len(data))
    print('Write:', written, 'bytes')
    
    # 关闭
    close(fd)
    print('Close: OK')
"
```

### 6.3 测试挂载操作

```bash
python -c "
from file_system import mount, umount

# 挂载 FAT32
result = mount('/dev/sda1', '/mnt/data', 'fat32')
print('Mount FAT32:', 'OK' if result == 0 else 'FAIL')

# 挂载 NTFS
result = mount('/dev/sda2', '/mnt/windows', 'ntfs')
print('Mount NTFS:', 'OK' if result == 0 else 'FAIL')

# 卸载
result = umount('/mnt/data')
print('Unmount:', 'OK' if result == 0 else 'FAIL')
"
```

---

## 7. 性能测试

### 7.1 PE 加载性能

```bash
python -c "
import time
from pe_loader import pe_load_file

# 测试加载时间
start = time.time()
for i in range(10):
    module = {}
    pe_load_file('test.exe', module)
end = time.time()

avg_time = (end - start) / 10 * 1000  # ms
print(f'Average PE load time: {avg_time:.2f} ms')
print(f'Performance: {'OK' if avg_time < 500 else 'SLOW'}')
"
```

### 7.2 网络性能

```bash
python -c "
import time
from network_stack import socket, connect, send, recv, close_socket

# 测试 TCP 延迟
sock = socket(2, 1, 0)
server_ip = 0x7F000001  # 127.0.0.1

start = time.time()
for i in range(100):
    connect(sock, server_ip, 8080)
end = time.time()

avg_latency = (end - start) / 100 * 1000  # ms
print(f'Average connection latency: {avg_latency:.2f} ms')

close_socket(sock)
"
```

### 7.3 文件系统性能

```bash
python -c "
import time
from file_system import open, write, close

# 测试写入性能
fd = open('/test_perf.bin', 2)

data = b'X' * 1024  # 1KB
iterations = 1000

start = time.time()
for i in range(iterations):
    write(fd, data, len(data))
end = time.time()

throughput = (iterations * len(data)) / (end - start) / 1024 / 1024  # MB/s
print(f'Write throughput: {throughput:.2f} MB/s')

close(fd)
"
```

---

## 8. 调试技巧

### 8.1 启用调试日志

```bash
# 设置环境变量
export HAI_OS_DEBUG=1

# 运行测试
python tests\test_all.py -v
```

### 8.2 使用 GDB 调试

```bash
# 编译带调试信息的版本
gcc -g -o test.exe test.c

# 使用 GDB 调试
gdb ./test.exe
(gdb) break main
(gdb) run
(gdb) step
(gdb) print variable
```

### 8.3 内存泄漏检测

```bash
# 使用 Valgrind (Linux)
valgrind --leak-check=full ./test_program

# 使用 Application Verifier (Windows)
appverif.exe /enable Basics Heap /for test.exe
```

### 8.4 常见问题排查

**问题 1: PE 加载失败**
```bash
# 检查 PE 文件有效性
python -c "
from pe_loader import pe_validate

with open('test.exe', 'rb') as f:
    data = f.read()
    
valid = pe_validate(data, len(data))
print('PE Valid:', valid)
"
```

**问题 2: 网络连接失败**
```bash
# 检查网络栈初始化
python -c "
from network_stack import network_stack_init

result = network_stack_init()
print('Network Init:', 'OK' if result == 0 else 'FAIL')
"
```

**问题 3: 文件系统错误**
```bash
# 检查文件系统状态
python -c "
from file_system import list_filesystems

list_filesystems()
"
```

---

## 📋 测试检查清单

### 基础测试
- [ ] 运行完整测试套件
- [ ] 所有测试通过
- [ ] 无严重错误
- [ ] 性能指标达标

### PE 加载器测试
- [ ] 32 位 PE 加载
- [ ] 64 位 PE 加载
- [ ] 重定位应用
- [ ] 导入表解析
- [ ] 出口表查询

### Win32 API 测试
- [ ] 进程创建
- [ ] 文件操作
- [ ] 内存操作
- [ ] 字符串操作

### 网络栈测试
- [ ] Socket 创建
- [ ] TCP 连接
- [ ] UDP 通信
- [ ] ICMP Ping

### 文件系统测试
- [ ] VFS 初始化
- [ ] 文件读写
- [ ] 挂载/卸载
- [ ] 多文件系统支持

### 性能测试
- [ ] PE 加载时间 < 500ms
- [ ] 网络延迟 < 10ms
- [ ] 文件吞吐 > 50MB/s
- [ ] 内存占用 < 100MB

---

## 📞 获取帮助

如果在测试过程中遇到问题：

1. **查看日志**: 检查调试输出
2. **查阅文档**: `API_REFERENCE.md`
3. **查看示例**: `tests/` 目录
4. **提交问题**: GitHub Issues

---

**© 2026 Hai OS Team** | **v0.2.0**

**Happy Testing!** 🧪
