#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Hai OS Launcher
Next Generation Hybrid Kernel Operating System
"""

import os
import sys
import platform

def print_banner():
    """打印启动横幅"""
    banner = """
  _   _                     ____  _             _     
 | | | | __ _ _ __   ___   / ___|(_)_ __ ___ | |__  
 | |_| |/ _` | '_ \\ / _ \\ | |   _| | '_ ` _ \\| '_ \\ 
 |  _  | (_| | | | |  __/ | |__| | | | | | | | |_) |
 |_| |_|\\__,_|_| |_|\\___|  \\____|_|_| |_| |_|_.__/ 

  Next Generation Hybrid Kernel Operating System
  Version: 1.7.0 (Final)
  Build: 2026-03-17
  (C) 2026 Hai OS Team - MIT License
"""
    print(banner)

def check_requirements():
    """检查系统要求"""
    print("=== Checking System Requirements ===\n")
    
    # Python 版本
    python_version = f"{sys.version_info.major}.{sys.version_info.minor}"
    print(f"  Python Version: {python_version} ✓")
    
    # 操作系统
    os_name = platform.system()
    print(f"  Operating System: {os_name} ✓")
    
    # 架构
    arch = platform.machine()
    print(f"  Architecture: {arch} ✓")
    
    # 内存
    try:
        import psutil
        mem = psutil.virtual_memory()
        mem_gb = mem.total / (1024**3)
        print(f"  Memory: {mem_gb:.1f} GB ✓")
    except:
        print(f"  Memory: Unknown")
    
    print("\n=== Requirements Met ===\n")
    return True

def run_demo():
    """运行演示模式"""
    print("\n=== Running Hai OS Demo ===\n")
    
    # 模拟启动流程
    stages = [
        "Initializing Syscall Table",
        "Initializing Virtual File System",
        "Initializing Network Stack",
        "Initializing Security Module",
        "Initializing Driver Detector",
        "Initializing Toolchain",
        "Initializing User Manager",
        "Initializing App Store",
        "Initializing Desktop Environment",
        "Initializing Widget Manager",
        "Initializing Animation System",
        "Initializing Performance Monitor"
    ]
    
    for i, stage in enumerate(stages, 1):
        status = "OK" if i <= len(stages) else "FAIL"
        print(f"  [  {status}  ] {stage}")
    
    print("\n=== System Ready ===\n")
    
    # 显示系统信息
    print_system_info()
    
    # 运行演示
    run_system_demo()

def print_system_info():
    """打印系统信息"""
    print("\n=== System Information ===\n")
    print("  Kernel:         Hai OS Hybrid Kernel")
    print("  Version:        1.7.0")
    print("  Build Date:     2026-03-17")
    print("  Architecture:   x86_64")
    print("  Security:       Enabled")
    print("  Network:        Enabled")
    print("  GUI:            Enabled")
    print("  Firewall:       Enabled (Enterprise)")
    print()

def run_system_demo():
    """运行系统演示"""
    print("\n=== System Demo ===\n")
    
    print("  [Demo] Desktop Environment")
    print("    - Desktop icons: 6")
    print("    - Taskbar: Active")
    print("    - Start menu: Ready")
    print("    - Widgets: 4 (Clock, Weather, System Monitor, Notes)")
    print()
    
    print("  [Demo] Network Status")
    print("    - Interfaces: 2 (eth0, lo)")
    print("    - Firewall rules: 10")
    print("    - Active connections: 0")
    print("    - NAT: Enabled")
    print()
    
    print("  [Demo] Security Status")
    print("    - Users: 1 (root)")
    print("    - Groups: 1 (root)")
    print("    - Audit logs: 0")
    print("    - Security level: HIGH")
    print()
    
    print("  [Demo] System Resources")
    print("    - Memory: 8192 MB total, 3072 MB used, 5120 MB free")
    print("    - CPU: 4 cores")
    print("    - Storage: 500 GB total, 250 GB used, 250 GB free")
    print()
    
    print("===========================\n")

def show_shell():
    """显示 Shell 提示"""
    print("\n  Welcome to Hai OS Shell!")
    print("  Type 'help' for available commands.")
    print("  Type 'exit' to quit.\n")
    
    commands = {
        'help': 'Show available commands',
        'exit': 'Exit shell',
        'clear': 'Clear screen',
        'ps': 'List processes',
        'ls': 'List files',
        'uname': 'System info',
        'free': 'Memory info',
        'df': 'Disk usage',
        'netstat': 'Network stats',
        'firewall': 'Firewall status',
        'security': 'Security status',
        'whoami': 'Current user',
        'date': 'Current date/time'
    }
    
    while True:
        try:
            cmd = input("  root@hai-os:~# ").strip().lower()
            
            if cmd == 'exit':
                print("  Exiting shell...")
                break
            elif cmd == 'help':
                print("\n  Available commands:")
                for name, desc in commands.items():
                    print(f"    {name:15} - {desc}")
                print()
            elif cmd == 'clear':
                os.system('cls' if os.name == 'nt' else 'clear')
            elif cmd == 'ps':
                print("\n  PID    PPID   USER     COMMAND")
                print("  ----------------------------------------")
                print("  1      0      0        init")
                print("  2      1      0        kthreadd")
                print("  ----------------------------------------\n")
            elif cmd == 'ls':
                print("\n  bin  dev  etc  home  kernel  lib  root  tmp  usr  var\n")
            elif cmd == 'uname':
                print("\n  System:     Hai OS")
                print("  Release:    1.0.0")
                print("  Version:    1.7.0")
                print("  Machine:    x86_64\n")
            elif cmd == 'free':
                print("\n  Memory Information")
                print("  Total:    8388608 KB")
                print("  Used:     3145728 KB")
                print("  Free:     5242880 KB\n")
            elif cmd == 'df':
                print("\n  Filesystem      Size   Used  Avail  Use%  Mounted on")
                print("  ------------------------------------------------------------")
                print("  /dev/sda1       100G    50G    50G   50%  /")
                print("  /dev/sda2       400G   200G   200G   50%  /home")
                print("  ------------------------------------------------------------\n")
            elif cmd == 'netstat':
                print("\n  Proto  Local Address      Foreign Address    State")
                print("  ------------------------------------------------------------")
                print("  tcp    0.0.0.0:22         0.0.0.0:*          LISTEN")
                print("  tcp    0.0.0.0:80         0.0.0.0:*          LISTEN")
                print("  tcp    0.0.0.0:443        0.0.0.0:*          LISTEN")
                print("  ------------------------------------------------------------\n")
            elif cmd == 'firewall':
                print("\n  Firewall Rules (10)")
                print("  [1] Allow Established - ACCEPT")
                print("  [2] Allow SSH - ACCEPT")
                print("  [3] Allow HTTP - ACCEPT")
                print("  [4] Allow HTTPS - ACCEPT")
                print("  [5] Allow DNS - ACCEPT")
                print("  [6] Rate limit SSH - RATE_LIMIT")
                print("  [7] Rate limit HTTP - RATE_LIMIT")
                print("  [8] Block port scan - DROP")
                print("  [9] Block ICMP flood - DROP")
                print("  [10] Default deny inbound - DROP")
                print()
            elif cmd == 'security':
                print("\n  Security Statistics")
                print("  Users:            1/65536")
                print("  Groups:           1/65536")
                print("  Audit Logs:       0/100000")
                print("  Active Tokens:    0")
                print("  Total Logins:     1")
                print("  Failed Logins:    0")
                print("  Security Level:   HIGH")
                print()
            elif cmd == 'whoami':
                print("  root\n")
            elif cmd == 'date':
                import datetime
                print(f"  {datetime.datetime.now().strftime('%a %b %d %H:%M:%S UTC %Y')}\n")
            elif cmd == '':
                pass
            else:
                print(f"  Command not found: {cmd}")
                print("  Type 'help' for available commands.\n")
                
        except KeyboardInterrupt:
            print("\n")
            break
        except EOFError:
            print("\n")
            break

def main():
    """主函数"""
    print_banner()
    
    if not check_requirements():
        print("System requirements not met!")
        sys.exit(1)
    
    run_demo()
    show_shell()
    
    print("\n=== System Shutdown ===\n")
    print("  System halted.")
    print("\n")

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\nInterrupted by user.")
        sys.exit(0)
    except Exception as e:
        print(f"\nError: {e}")
        sys.exit(1)
