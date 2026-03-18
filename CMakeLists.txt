cmake_minimum_required(VERSION 3.20)
project(HaiOS VERSION 1.7.0 LANGUAGES C)

# C 标准
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

# 编译选项
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Wall -Wextra")

# 调试模式
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    add_definitions(-DDEBUG -D_DEBUG)
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -O0 -g3")
endif()

# 发布模式
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    add_definitions(-DNDEBUG)
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -O2")
endif()

# 包含目录
include_directories(
    ${PROJECT_SOURCE_DIR}/kernel
    ${PROJECT_SOURCE_DIR}/kernel/include
    ${PROJECT_SOURCE_DIR}/user-space
)

# 源文件
set(SOURCES
    kernel/main.c
    kernel/drivers/driver.c
    kernel/drivers/display.c
    kernel/drivers/system_drivers.c
    kernel/meta/meta_core.c
    kernel/meta/meta_isolation.c
    kernel/meta/meta_scheduler.c
    kernel/meta/meta_ipc.c
    kernel/meta/meta_syscall_router.c
    kernel/meta/multikernel_boot.c
    kernel/meta/multikernel_ipc.c
    kernel/meta/service_registry.c
    kernel/meta/global_scheduler.c
    kernel/meta/pe_loader.c
    kernel/meta/formal_verification.c
    kernel/meta/filesystem_service.c
    kernel/meta/network_service.c
    kernel/meta/unified_process.c
    kernel/syscall/syscall_table.c
    kernel/fs/vfs_core.c
    kernel/fs/fs_fat32.c
    kernel/net/network_stack.c
    kernel/security/security_core.c
    kernel/hal/hal_core.c
    kernel/hal/hal_pci.c
    kernel/hal/hal_acpi.c
    kernel/hal/hal_timer.c
    kernel/hal/driver_detector.c
    user-space/gui/window_manager.c
    user-space/gui/desktop_environment_minimal.c
    user-space/gui/desktop_widgets.c
    user-space/gui/desktop_animations.c
    user-space/gui/widgets.c
    user-space/apps/app_store.c
    user-space/apps/file_explorer.c
    user-space/runtime/win32_crt.c
    user-space/runtime/harmony_runtime.c
    user-space/runtime/runtime_switch.c
    user-space/system/performance_tuner.c
    user-space/system/user_manager.c
    user-space/system/system_utilities.c
    tools/toolchain.c
)

# Phase 6 工具 (独立可执行文件)
add_executable(haigdb tools/debugger/haigdb.c)
add_executable(haiv tools/editor/haiv.c)
add_executable(haiserv tools/server/haiserv.c)
add_executable(haiosh tools/shell/haiosh.c)

# X-face 桌面环境
add_executable(xface 
    user-space/xface/xface.c
    user-space/xface/xwm.c
    user-space/xface/xface_main.c
    user-space/xface/xface_widgets.c
    user-space/xface/xface_extensions.c
    user-space/xface/xface_apps.c
)
target_include_directories(xface PRIVATE user-space/xface/include)

# macOS 风格桌面环境
add_executable(macos_demo
    user-space/macos/macos_demo.c
)

# Firefox 浏览器
add_executable(firefox
    user-space/browser/firefox/firefox_demo.c
)
target_include_directories(firefox PRIVATE user-space/browser/firefox)

# Phase 2-5 头文件 (仅用于文档，不参与编译)
set(PHASE_HEADERS
    kernel/meta/service_registry.h
    kernel/meta/filesystem_service.h
    kernel/meta/network_service.h
    kernel/meta/unified_process.h
    kernel/meta/global_scheduler.h
    kernel/meta/pe_loader.h
    kernel/meta/win32_syscall.h
    kernel/meta/formal_verification.h
)

# 主可执行文件
add_executable(haios ${SOURCES})

# 链接库
target_link_libraries(haios m)

# 打印配置
message(STATUS "Hai OS v${PROJECT_VERSION}")
message(STATUS "Build Type: ${CMAKE_BUILD_TYPE}")
