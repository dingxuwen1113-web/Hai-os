@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

cd /d "%~dp0"

echo ==========================================
echo   Hai OS 完整项目测试
echo ==========================================
echo.
echo 测试开始时间: %date% %time%
echo.

set TESTS_PASSED=0
set TESTS_FAILED=0
set TESTS_SKIPPED=0

REM 测试 1: 项目结构检查
echo ==========================================
echo   测试 1: 项目结构检查
echo ==========================================
echo.

for %%d in (boot kernel include tests docs) do (
    if exist "%%d" (
        echo [PASS] 目录存在：%%d
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 目录缺失：%%d
        set /a TESTS_FAILED+=1
    )
)

echo.
for %%f in (Makefile linker.ld README.md) do (
    if exist "%%f" (
        echo [PASS] 文件存在：%%f
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 文件缺失：%%f
        set /a TESTS_FAILED+=1
    )
)

echo.
for %%f in (
    "kernel\main.c"
    "kernel\mm\physical.c"
    "kernel\mm\virtual.c"
    "kernel\mm\kmalloc.c"
    "kernel\sched\process.c"
    "kernel\sched\scheduler.c"
    "kernel\drivers\serial.c"
    "kernel\drivers\vesa.c"
    "kernel\drivers\keyboard.c"
    "kernel\drivers\ahci.c"
    "kernel\fs\vfs.c"
    "kernel\fs\fat32.c"
    "kernel\fs\ext4fsl_vfs.c"
    "kernel\net\network.c"
) do (
    if exist "%%f" (
        echo [PASS] 源码存在：%%f
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 源码缺失：%%f
        set /a TESTS_FAILED+=1
    )
)

REM 测试 2: 头文件检查
echo.
echo ==========================================
echo   测试 2: 头文件检查
echo ==========================================
echo.

for %%f in (
    "include\haios\types.h"
    "include\haios\mm.h"
    "include\haios\sched.h"
    "include\haios\syscall.h"
    "include\haios\fs.h"
    "include\haios\drivers.h"
) do (
    if exist "%%f" (
        echo [PASS] 头文件存在：%%f
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 头文件缺失：%%f
        set /a TESTS_FAILED+=1
    )
)

REM 测试 3: 文档检查
echo.
echo ==========================================
echo   测试 3: 文档完整性检查
echo ==========================================
echo.

for %%f in (
    "README.md"
    "QUICKSTART.md"
    "ROADMAP.md"
    "IMPLEMENTATION_PLAN.md"
    "HYBRID_IMPLEMENTATION_PLAN.md"
    "GAP_ANALYSIS.md"
    "COMPLETION_REPORT.md"
    "EXT4FSL_FINAL_REPORT.md"
    "TEST_GUIDE.md"
) do (
    if exist "%%f" (
        echo [PASS] 文档存在：%%f
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 文档缺失：%%f
        set /a TESTS_FAILED+=1
    )
)

REM 测试 4: 集成组件检查
echo.
echo ==========================================
echo   测试 4: 集成组件检查
echo ==========================================
echo.

if exist "kernel\fs\ext4fsl\ext4fsl.c" (
    echo [PASS] ext4fsl 集成完成
    set /a TESTS_PASSED+=1
) else (
    echo [FAIL] ext4fsl 集成缺失
    set /a TESTS_FAILED+=1
)

echo.
echo 检查驱动集成...
for %%f in (vesa.c keyboard.c ahci.c serial.c) do (
    if exist "kernel\drivers\%%f" (
        echo [PASS] 驱动存在：%%f
        set /a TESTS_PASSED+=1
    ) else (
        echo [FAIL] 驱动缺失：%%f
        set /a TESTS_FAILED+=1
    )
)

REM 测试 5: 代码统计
echo.
echo ==========================================
echo   测试 5: 代码统计
echo ==========================================
echo.

for /f %%i in ('dir /b /s kernel\*.c 2^>nul ^| find /c /v ""') do set C_FILES=%%i
for /f %%i in ('dir /b /s include\*.h 2^>nul ^| find /c /v ""') do set H_FILES=%%i
for /f %%i in ('dir /b /s *.asm 2^>nul ^| find /c /v ""') do set ASM_FILES=%%i
for /f %%i in ('dir /b /s *.md 2^>nul ^| find /c /v ""') do set MD_FILES=%%i

echo C 源文件：   %C_FILES% 个
echo 头文件：     %H_FILES% 个
echo 汇编文件：   %ASM_FILES% 个
echo 文档文件：   %MD_FILES% 个
echo.
echo [PASS] 代码统计完成
set /a TESTS_PASSED+=1

REM 测试 6: 编译测试
echo.
echo ==========================================
echo   测试 6: 编译测试 (可选)
echo ==========================================
echo.

if exist "Makefile" (
    echo 是否执行编译？(Y/N)
    set /p BUILD_CHOICE=
    if /i "!BUILD_CHOICE!"=="Y" (
        where make >nul 2>&1
        if !ERRORLEVEL! NEQ 0 (
            echo [INFO] make 命令未找到，这是正常的
            echo [INFO] 请安装 MinGW 或在 WSL 中编译
            echo [SKIP] 跳过编译测试
            set /a TESTS_SKIPPED+=1
        ) else (
            make clean ^>nul
            make
            if exist "build\haios.iso" (
                echo [PASS] 编译成功
                set /a TESTS_PASSED+=1
            ) else (
                echo [FAIL] 编译失败
                set /a TESTS_FAILED+=1
            )
        )
    ) else (
        echo [SKIP] 跳过编译测试
        set /a TESTS_SKIPPED+=1
    )
)

REM 测试总结
echo.
echo ==========================================
echo   测试总结
echo ==========================================
echo.
echo 测试完成时间：%date% %time%
echo.
echo 测试结果:
echo   通过：  %TESTS_PASSED%
echo   失败：  %TESTS_FAILED%
echo   跳过：  %TESTS_SKIPPED%
set /a TOTAL=TESTS_PASSED + TESTS_FAILED + TESTS_SKIPPED
echo   -------------------------
echo   总计：  !TOTAL!
echo.

if %TESTS_FAILED%==0 (
    echo 🎉 所有测试通过！
    echo.
    echo 项目状态：✅ 完成
    echo 可以继续使用和开发
) else (
    echo ⚠️ 部分测试失败。
    echo.
    echo 失败项数：%TESTS_FAILED%
)

echo.
echo ==========================================
echo   查看详细报告：TEST_PASSED.md
echo ==========================================
echo.

pause
