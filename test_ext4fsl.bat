@echo off
REM ============================================
REM Hai OS ext4fsl Windows 快速测试脚本
REM ============================================

echo ==========================================
echo Hai OS ext4fsl 测试环境准备
echo ==========================================
echo.

REM 检查 QEMU
echo [1/5] 检查 QEMU...
where qemu-system-x86_64 >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ❌ QEMU 未安装
    echo 请安装 QEMU: https://www.qemu.org/download/
    pause
    exit /b 1
)
echo ✅ QEMU 已安装

REM 创建 EXT4 测试镜像
echo.
echo [2/5] 创建 EXT4 测试镜像...
if exist ext4_test.img (
    echo ℹ️  使用现有镜像
) else (
    echo 创建 64MB 镜像...
    fsutil file createnew ext4_test.img 67108864
    echo ✅ 镜像创建完成
)

REM 检查内核编译
echo.
echo [3/5] 检查内核编译...
if exist build\haios.iso (
    echo ✅ ISO 镜像已存在
) else (
    echo ❌ ISO 镜像不存在，请先编译内核
    echo 运行：make
    pause
    exit /b 1
)

REM 启动 QEMU
echo.
echo [4/5] 启动 QEMU...
echo 按 Ctrl+A X 退出 QEMU
echo.

start /B qemu-system-x86_64 ^
    -cdrom build\haios.iso ^
    -hda ext4_test.img ^
    -serial stdio ^
    -m 512M ^
    -name "Hai OS EXT4 Test" ^
    -no-reboot

REM 等待
timeout /t 2 /nobreak >nul

echo.
echo [5/5] 测试说明
echo ==========================================
echo 在 Hai OS 内核中运行以下命令:
echo.
echo   ext4fsl_run_tests^(^);
echo.
echo 查看测试结果
echo ==========================================
echo.
echo ✅ 测试环境准备完成！

pause
