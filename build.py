#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Hai OS Build System
"""

import os
import sys
import subprocess
import shutil
from pathlib import Path

# 项目根目录
PROJECT_ROOT = Path(__file__).parent.absolute()

# 目录结构
DIRS = {
    'kernel': PROJECT_ROOT / 'kernel',
    'exe_compat': PROJECT_ROOT / 'exe-compat',
    'user_space': PROJECT_ROOT / 'user-space',
    'docs': PROJECT_ROOT / 'docs',
    'tools': PROJECT_ROOT / 'tools',
    'build': PROJECT_ROOT / 'build',
    'dist': PROJECT_ROOT / 'dist'
}

# 编译器配置
COMPILER_CONFIG = {
    'cc': 'gcc',
    'cxx': 'g++',
    'as': 'nasm',
    'ld': 'ld',
    'flags': {
        'c': ['-Wall', '-Wextra', '-O2', '-ffreestanding', '-nostdlib'],
        'cxx': ['-Wall', '-Wextra', '-O2', '-ffreestanding', '-nostdlib'],
        'asm': ['-felf64'],
        'ld': ['-T', 'linker.ld']
    }
}

def print_banner():
    """打印横幅"""
    print("=" * 60)
    print("Hai OS Build System v0.1.0")
    print("=" * 60)
    print()

def check_tools():
    """检查构建工具"""
    print("[1/5] Checking build tools...")
    
    tools = ['gcc', 'g++', 'nasm', 'ld', 'python3']
    missing = []
    
    for tool in tools:
        try:
            subprocess.run([tool, '--version'], 
                         stdout=subprocess.DEVNULL, 
                         stderr=subprocess.DEVNULL,
                         check=True)
            print(f"  ✓ {tool}")
        except (subprocess.CalledProcessError, FileNotFoundError):
            print(f"  ✗ {tool} (not found)")
            missing.append(tool)
    
    if missing:
        print(f"\nMissing tools: {', '.join(missing)}")
        print("Please install required tools.")
        return False
    
    print()
    return True

def create_directories():
    """创建目录结构"""
    print("[2/5] Creating directory structure...")
    
    for name, path in DIRS.items():
        if not path.exists():
            path.mkdir(parents=True, exist_ok=True)
            print(f"  ✓ Created {name}/")
        else:
            print(f"  ✓ {name}/ exists")
    
    print()

def build_kernel():
    """编译内核"""
    print("[3/5] Building kernel...")
    
    kernel_dir = DIRS['kernel']
    build_dir = DIRS['build']
    
    # 内核源文件
    kernel_sources = []
    
    # 查找所有 C 文件
    for pattern in ['**/*.c', '**/*.cpp', '**/*.s', '**/*.asm']:
        kernel_sources.extend(kernel_dir.glob(pattern))
    
    if not kernel_sources:
        print("  ⚠ No kernel source files found")
        return True
    
    print(f"  Found {len(kernel_sources)} source files")
    
    # 编译每个源文件
    objects = []
    for src in kernel_sources:
        obj = build_dir / (src.relative_to(PROJECT_ROOT).with_suffix('.o'))
        obj.parent.mkdir(parents=True, exist_ok=True)
        
        if src.suffix in ['.c', '.cpp']:
            cmd = [COMPILER_CONFIG['cc']]
            cmd.extend(COMPILER_CONFIG['flags']['c'])
            cmd.extend(['-c', str(src), '-o', str(obj)])
        else:
            cmd = [COMPILER_CONFIG['as']]
            cmd.extend(COMPILER_CONFIG['flags']['asm'])
            cmd.extend([str(src), '-o', str(obj)])
        
        try:
            subprocess.run(cmd, check=True, capture_output=True)
            print(f"  ✓ Compiled {src.relative_to(PROJECT_ROOT)}")
            objects.append(obj)
        except subprocess.CalledProcessError as e:
            print(f"  ✗ Failed to compile {src}")
            print(e.stderr.decode())
            return False
    
    print()
    return True

def build_exe_compat():
    """编译 EXE 兼容层"""
    print("[4/5] Building EXE compatibility layer...")
    
    exe_dir = DIRS['exe_compat']
    build_dir = DIRS['build']
    
    # 查找源文件
    exe_sources = list(exe_dir.glob('**/*.c')) + list(exe_dir.glob('**/*.cpp'))
    
    if not exe_sources:
        print("  ⚠ No EXE compatibility source files found")
        return True
    
    print(f"  Found {len(exe_sources)} source files")
    
    # 编译
    for src in exe_sources:
        obj = build_dir / (src.relative_to(PROJECT_ROOT).with_suffix('.o'))
        obj.parent.mkdir(parents=True, exist_ok=True)
        
        cmd = [COMPILER_CONFIG['cc']]
        cmd.extend(COMPILER_CONFIG['flags']['c'])
        cmd.extend(['-c', str(src), '-o', str(obj)])
        
        try:
            subprocess.run(cmd, check=True, capture_output=True)
            print(f"  ✓ Compiled {src.relative_to(PROJECT_ROOT)}")
        except subprocess.CalledProcessError as e:
            print(f"  ✗ Failed to compile {src}")
            return False
    
    print()
    return True

def link_kernel():
    """链接内核"""
    print("[5/5] Linking kernel...")
    
    build_dir = DIRS['build']
    dist_dir = DIRS['dist']
    
    # 查找所有目标文件
    objects = list(build_dir.glob('**/*.o'))
    
    if not objects:
        print("  ⚠ No object files found")
        return True
    
    print(f"  Found {len(objects)} object files")
    
    # 链接
    output = dist_dir / 'haios.bin'
    linker_script = PROJECT_ROOT / 'linker.ld'
    
    cmd = [COMPILER_CONFIG['ld']]
    cmd.extend(COMPILER_CONFIG['flags']['ld'])
    cmd.extend(['-o', str(output)])
    cmd.extend([str(obj) for obj in objects])
    
    if linker_script.exists():
        print(f"  Using linker script: {linker_script}")
    
    try:
        subprocess.run(cmd, check=True, capture_output=True)
        print(f"  ✓ Linked: {output}")
        print(f"  Size: {output.stat().st_size} bytes")
    except subprocess.CalledProcessError as e:
        print(f"  ✗ Link failed")
        print(e.stderr.decode())
        return False
    
    print()
    return True

def main():
    """主函数"""
    print_banner()
    
    # 检查工具
    if not check_tools():
        return 1
    
    # 创建目录
    create_directories()
    
    # 构建内核
    if not build_kernel():
        return 1
    
    # 构建 EXE 兼容层
    if not build_exe_compat():
        return 1
    
    # 链接
    if not link_kernel():
        return 1
    
    print("=" * 60)
    print("Build completed successfully!")
    print("=" * 60)
    print()
    print("Output: dist/haios.bin")
    print()
    
    return 0

if __name__ == '__main__':
    sys.exit(main())
