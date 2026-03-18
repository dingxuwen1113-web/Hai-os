# 🚀 Hai OS 运行指南

**版本**: v1.7.0  
**日期**: 2026-03-17

---

## 📋 快速启动

### 编译系统

```bash
# 进入项目目录
cd "C:\Users\Administrator\Desktop\Hai os"

# 编译内核
gcc -o haios_kernel kernel/main.c kernel/**/*.c -I./kernel/include

# 或使用构建脚本
python build.py --build
```

### 运行系统

```bash
# 直接运行
./haios_kernel

# 或使用 Python 启动器
python run.py
```

---

## 🖥️ 启动流程

```
1. 打印启动横幅
   ↓
2. 初始化系统调用表
   ↓
3. 初始化虚拟文件系统
   ↓
4. 初始化网络栈
   ↓
5. 初始化安全模块
   ↓
6. 初始化驱动检测器
   ↓
7. 初始化工具链
   ↓
8. 初始化用户管理
   ↓
9. 初始化应用商店
   ↓
10. 初始化桌面环境
    ↓
11. 初始化小部件管理器
    ↓
12. 初始化动画系统
    ↓
13. 初始化性能监控
    ↓
14. 显示系统信息
    ↓
15. 进入 Shell
```

---

## 📟 Shell 命令

### 系统命令

| 命令 | 描述 |
|------|------|
| `help` | 显示帮助 |
| `exit` | 退出 Shell |
| `clear` | 清屏 |
| `ps` | 进程列表 |
| `uname` | 系统信息 |
| `whoami` | 当前用户 |
| `date` | 日期时间 |

### 文件命令

| 命令 | 描述 |
|------|------|
| `ls` | 列出文件 |
| `cat <file>` | 查看文件 |
| `cp <src> <dst>` | 复制文件 |
| `mv <src> <dst>` | 移动文件 |
| `rm <file>` | 删除文件 |
| `mkdir <dir>` | 创建目录 |
| `chmod <mode> <file>` | 修改权限 |
| `chown <owner> <file>` | 修改所有者 |

### 网络命令

| 命令 | 描述 |
|------|------|
| `netstat` | 网络统计 |
| `ping <host>` | Ping 测试 |
| `ifconfig` | 接口配置 |
| `firewall` | 防火墙状态 |

### 系统监控

| 命令 | 描述 |
|------|------|
| `free` | 内存信息 |
| `df` | 磁盘使用 |
| `uptime` | 运行时间 |
| `top` | 进程监控 |
| `security` | 安全状态 |

---

## 🎨 图形界面

### 启动 GUI

```bash
# 启动桌面环境
startx

# 或使用命令
haios-gui --start
```

### 桌面功能

- 🖥️ 桌面图标 (6 个默认)
- 📋 任务栏 (开始按钮、应用、系统托盘)
- 📱 开始菜单 (应用列表)
- 🎯 小部件 (时钟、天气、监控、便签)
- 🎨 主题支持 (深色/浅色)
- ✨ 动画效果

---

## 🔒 安全功能

### 用户管理

```bash
# 创建用户
useradd john

# 设置密码
passwd john

# 删除用户
userdel john

# 查看用户
who
```

### 防火墙配置

```bash
# 查看规则
firewall-list

# 添加规则
firewall-add --port 80 --action ACCEPT

# 启用防火墙
firewall-enable

# 禁用防火墙
firewall-disable
```

### 审计日志

```bash
# 查看日志
audit-log --tail 100

# 搜索日志
audit-log --search "LOGIN"

# 清除日志
audit-log --clear
```

---

## 📊 系统监控

### 性能监控

```bash
# 查看性能统计
perf-stats

# 查看 CPU 使用
top

# 查看内存使用
free -h

# 查看磁盘使用
df -h
```

### 网络监控

```bash
# 查看网络连接
netstat -an

# 查看接口统计
ifconfig -s

# 查看防火墙统计
firewall-stats

# 跟踪连接
conntrack -L
```

---

## 🛠️ 开发工具

### 编译程序

```bash
# 编译 C 程序
gcc -o myapp myapp.c

# 编译并链接
gcc -o myapp myapp.c -lhaios

# 调试程序
gdb ./myapp
```

### 包管理

```bash
# 安装包
app-store install <package>

# 卸载包
app-store uninstall <package>

# 更新包
app-store update <package>

# 列出已安装包
app-store list
```

---

## 🐛 故障排除

### 启动问题

```bash
# 安全模式启动
haios --safe-mode

# 详细日志
haios --verbose

# 恢复模式
haios --recovery
```

### 网络问题

```bash
# 重置网络
network-reset

# 测试连接
ping 8.8.8.8

# 查看路由
route -n

# DNS 测试
nslookup example.com
```

### 文件系统问题

```bash
# 检查文件系统
fsck /dev/sda1

# 修复权限
chmod -R 755 /home

# 清理临时文件
tmp-clean
```

---

## 📈 性能优化

### 内存优化

```bash
# 清理缓存
sync && echo 3 > /proc/sys/vm/drop_caches

# 查看内存使用
free -h

# 优化内存
perf-optimize --memory
```

### 磁盘优化

```bash
# 清理磁盘
disk-clean

# 整理碎片 (如果支持)
defrag /home

# 优化 I/O
io-scheduler --set deadline
```

### 网络优化

```bash
# 优化 TCP
tcp-tune --optimize

# 增加连接数
ulimit -n 65536

# 优化防火墙
firewall-optimize
```

---

## 🎯 最佳实践

### 安全建议

1. **定期更新系统**
   ```bash
   system-update
   ```

2. **启用防火墙**
   ```bash
   firewall-enable
   ```

3. **定期审计日志**
   ```bash
   audit-log --review
   ```

4. **使用强密码**
   ```bash
   passwd
   ```

5. **限制 root 访问**
   ```bash
   sudo-config --restrict
   ```

### 性能建议

1. **监控系统资源**
   ```bash
   top
   ```

2. **定期清理缓存**
   ```bash
   cache-clean
   ```

3. **优化启动项**
   ```bash
   startup-config
   ```

4. **使用 SSD**
   - 更快的启动
   - 更好的 I/O 性能

5. **增加内存**
   - 建议 8GB+
   - 优化多任务

---

## 📞 获取帮助

### 内置帮助

```bash
# 系统帮助
help

# 命令帮助
<command> --help

# 手册页
man <command>
```

### 在线资源

- **文档**: https://docs.haios.dev
- **论坛**: https://forum.haios.dev
- **GitHub**: https://github.com/hai-os
- **Discord**: https://discord.gg/haios

### 技术支持

- **Email**: support@haios.dev
- **Issues**: GitHub Issues
- **Community**: Discord Community

---

## 🎊 系统特性总结

### 核心功能

- ✅ 混合内核 (OpenHarmony + Linux)
- ✅ 完整文件系统 (VFS)
- ✅ TCP/IP 网络栈
- ✅ 企业级防火墙
- ✅ 安全模块 (用户/组/审计)
- ✅ 图形桌面环境
- ✅ 应用生态系统
- ✅ 开发工具链

### 技术规格

| 项目 | 规格 |
|------|------|
| 内核 | Hybrid (OpenHarmony + Linux) |
| 架构 | x86_64 |
| 内存 | 最小 2GB, 推荐 8GB |
| 存储 | 最小 20GB, 推荐 100GB |
| 网络 | TCP/IP, IPv4/IPv6 |
| 安全 | SELinux-like, 防火墙 |
| GUI | X11 兼容，Wayland 支持 |

---

**© 2026 Hai OS Team** | **v1.7.0**

**Happy Computing!** 🚀
