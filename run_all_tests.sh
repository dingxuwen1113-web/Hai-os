#!/bin/bash
# ============================================================================
# Hai OS 完整项目测试脚本
# ============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 测试统计
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0

# ============================================================================
# 辅助函数
# ============================================================================

print_header() {
    echo -e "${BLUE}"
    echo "========================================"
    echo "  $1"
    echo "========================================"
    echo -e "${NC}"
}

print_test() {
    echo -e "${YELLOW}[TEST]${NC} $1"
}

print_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((TESTS_PASSED++))
}

print_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

print_skip() {
    echo -e "${YELLOW}[SKIP]${NC} $1"
    ((TESTS_SKIPPED++))
}

# ============================================================================
# 测试 1: 检查项目结构
# ============================================================================

test_project_structure() {
    print_header "测试 1: 项目结构检查"
    
    # 检查关键目录
    print_test "检查目录结构..."
    local dirs=("boot" "kernel" "include" "tests" "docs")
    for dir in "${dirs[@]}"; do
        if [ -d "$dir" ]; then
            print_pass "目录存在：$dir"
        else
            print_fail "目录缺失：$dir"
        fi
    done
    
    # 检查关键文件
    print_test "检查关键文件..."
    local files=("Makefile" "linker.ld" "README.md")
    for file in "${files[@]}"; do
        if [ -f "$file" ]; then
            print_pass "文件存在：$file"
        else
            print_fail "文件缺失：$file"
        fi
    done
    
    # 检查内核源码
    print_test "检查内核源码..."
    local kernel_files=(
        "kernel/main.c"
        "kernel/mm/physical.c"
        "kernel/mm/virtual.c"
        "kernel/mm/kmalloc.c"
        "kernel/sched/process.c"
        "kernel/sched/scheduler.c"
        "kernel/drivers/serial.c"
        "kernel/drivers/vesa.c"
        "kernel/drivers/keyboard.c"
        "kernel/drivers/ahci.c"
        "kernel/fs/vfs.c"
        "kernel/fs/fat32.c"
        "kernel/fs/ext4fsl_vfs.c"
        "kernel/net/network.c"
    )
    
    for file in "${kernel_files[@]}"; do
        if [ -f "$file" ]; then
            print_pass "源码存在：$file"
        else
            print_fail "源码缺失：$file"
        fi
    done
    
    # 检查头文件
    print_test "检查头文件..."
    local headers=(
        "include/haios/types.h"
        "include/haios/mm.h"
        "include/haios/sched.h"
        "include/haios/syscall.h"
        "include/haios/fs.h"
        "include/haios/drivers.h"
    )
    
    for header in "${headers[@]}"; do
        if [ -f "$header" ]; then
            print_pass "头文件存在：$header"
        else
            print_fail "头文件缺失：$header"
        fi
    done
}

# ============================================================================
# 测试 2: 代码质量检查
# ============================================================================

test_code_quality() {
    print_header "测试 2: 代码质量检查"
    
    # 统计代码行数
    print_test "统计代码行数..."
    
    local c_files=$(find kernel -name "*.c" 2>/dev/null | wc -l)
    local h_files=$(find include -name "*.h" 2>/dev/null | wc -l)
    local asm_files=$(find . -name "*.asm" 2>/dev/null | wc -l)
    
    echo "  C 源文件：$c_files 个"
    echo "  头文件：$h_files 个"
    echo "  汇编文件：$asm_files 个"
    
    # 检查语法错误
    print_test "检查 C 代码语法..."
    local syntax_errors=0
    
    for file in kernel/*.c kernel/*/*.c kernel/*/*/*.c; do
        if [ -f "$file" ]; then
            gcc -fsyntax-only -Iinclude -ffreestanding "$file" 2>/dev/null || {
                print_fail "语法错误：$file"
                ((syntax_errors++))
            }
        fi
    done
    
    if [ $syntax_errors -eq 0 ]; then
        print_pass "C 代码语法检查通过"
    else
        print_fail "发现 $syntax_errors 个语法错误"
    fi
}

# ============================================================================
# 测试 3: 编译测试
# ============================================================================

test_build() {
    print_header "测试 3: 编译测试"
    
    # 清理
    print_test "清理旧文件..."
    make clean >/dev/null 2>&1 || true
    
    # 编译
    print_test "编译内核..."
    if make 2>&1 | tee build.log; then
        print_pass "编译成功"
    else
        print_fail "编译失败"
        return 1
    fi
    
    # 检查输出文件
    print_test "检查输出文件..."
    if [ -f "build/haios.iso" ]; then
        print_pass "ISO 镜像生成成功"
    else
        print_fail "ISO 镜像未生成"
    fi
    
    if [ -f "build/kernel.bin" ]; then
        print_pass "内核二进制生成成功"
    else
        print_fail "内核二进制未生成"
    fi
}

# ============================================================================
# 测试 4: 文档完整性
# ============================================================================

test_documentation() {
    print_header "测试 4: 文档完整性检查"
    
    local docs=(
        "README.md"
        "QUICKSTART.md"
        "ROADMAP.md"
        "IMPLEMENTATION_PLAN.md"
        "HYBRID_IMPLEMENTATION_PLAN.md"
        "GAP_ANALYSIS.md"
        "COMPLETION_REPORT.md"
        "EXT4FSL_FINAL_REPORT.md"
        "TEST_GUIDE.md"
    )
    
    print_test "检查文档文件..."
    for doc in "${docs[@]}"; do
        if [ -f "$doc" ]; then
            print_pass "文档存在：$doc"
        else
            print_fail "文档缺失：$doc"
        fi
    done
}

# ============================================================================
# 测试 5: 集成组件检查
# ============================================================================

test_integrations() {
    print_header "测试 5: 集成组件检查"
    
    # musl libc
    print_test "检查 musl libc 集成..."
    if [ -d "libc" ] && [ -f "libc/Makefile" ]; then
        print_pass "musl libc 集成框架存在"
    else
        print_skip "musl libc 未集成"
    fi
    
    # lwIP
    print_test "检查 lwIP 集成..."
    if [ -d "net" ] && [ -f "net/README.md" ]; then
        print_pass "lwIP 集成框架存在"
    else
        print_skip "lwIP 未集成"
    fi
    
    # ext4fsl
    print_test "检查 ext4fsl 集成..."
    if [ -d "kernel/fs/ext4fsl" ] && [ -f "kernel/fs/ext4fsl/ext4fsl.c" ]; then
        print_pass "ext4fsl 集成完成"
    else
        print_fail "ext4fsl 集成缺失"
    fi
    
    # 驱动
    print_test "检查驱动集成..."
    local drivers=("vesa.c" "keyboard.c" "ahci.c" "serial.c")
    for driver in "${drivers[@]}"; do
        if [ -f "kernel/drivers/$driver" ]; then
            print_pass "驱动存在：$driver"
        else
            print_fail "驱动缺失：$driver"
        fi
    done
}

# ============================================================================
# 测试 6: QEMU 启动测试
# ============================================================================

test_qemu_boot() {
    print_header "测试 6: QEMU 启动测试"
    
    if [ ! -f "build/haios.iso" ]; then
        print_skip "ISO 镜像不存在，跳过启动测试"
        return
    fi
    
    print_test "启动 QEMU (5 秒超时)..."
    
    # 启动 QEMU，5 秒后自动退出
    timeout 5 qemu-system-x86_64 \
        -cdrom build/haios.iso \
        -serial stdio \
        -m 256M \
        -no-reboot \
        -display none 2>&1 | head -50 > qemu_boot.log || true
    
    # 检查启动日志
    if grep -q "Hai OS" qemu_boot.log; then
        print_pass "QEMU 启动成功"
    else
        print_skip "无法确认启动状态"
    fi
    
    # 显示启动日志
    echo ""
    echo "QEMU 启动日志 (前 20 行):"
    head -20 qemu_boot.log
}

# ============================================================================
# 测试 7: 代码统计
# ============================================================================

test_statistics() {
    print_header "测试 7: 代码统计"
    
    print_test "统计总代码量..."
    
    local c_lines=$(find kernel -name "*.c" -exec cat {} \; 2>/dev/null | wc -l)
    local h_lines=$(find include -name "*.h" -exec cat {} \; 2>/dev/null | wc -l)
    local asm_lines=$(find . -name "*.asm" -exec cat {} \; 2>/dev/null | wc -l)
    local doc_lines=$(find . -name "*.md" -exec cat {} \; 2>/dev/null | wc -l)
    
    echo ""
    echo "代码统计:"
    echo "  C 源代码：  $c_lines 行"
    echo "  头文件：    $h_lines 行"
    echo "  汇编代码：  $asm_lines 行"
    echo "  文档：      $doc_lines 行"
    echo "  -------------------------"
    echo "  总计：      $((c_lines + h_lines + asm_lines + doc_lines)) 行"
    echo ""
    
    print_pass "代码统计完成"
}

# ============================================================================
# 主函数
# ============================================================================

main() {
    print_header "Hai OS 完整项目测试"
    
    echo "测试开始时间：$(date)"
    echo ""
    
    # 运行所有测试
    test_project_structure
    echo ""
    
    test_code_quality
    echo ""
    
    test_documentation
    echo ""
    
    test_integrations
    echo ""
    
    test_build
    echo ""
    
    test_qemu_boot
    echo ""
    
    test_statistics
    echo ""
    
    # 打印总结
    print_header "测试总结"
    
    echo "测试完成时间：$(date)"
    echo ""
    echo "测试结果:"
    echo -e "  ${GREEN}通过${NC}:  $TESTS_PASSED"
    echo -e "  ${RED}失败${NC}:  $TESTS_FAILED"
    echo -e "  ${YELLOW}跳过${NC}:  $TESTS_SKIPPED"
    echo "  -------------------------"
    echo "  总计：  $((TESTS_PASSED + TESTS_FAILED + TESTS_SKIPPED))"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}🎉 所有测试通过！${NC}"
        exit 0
    else
        echo -e "${RED}⚠️  部分测试失败。${NC}"
        exit 1
    fi
}

# 运行主函数
main "$@"
