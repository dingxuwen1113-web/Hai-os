# 🔧 Hai OS 运行库层指南

**版本**: v0.5.0  
**日期**: 2026-03-17

---

## 📋 目录

1. [Windows CRT 兼容](#windows-crt 兼容)
2. [Harmony 运行时](#harmony 运行时)
3. [运行时切换](#运行时切换)
4. [使用示例](#使用示例)

---

## Windows CRT 兼容

### 内存函数

```c
#include <stdlib.h>
#include <string.h>

// 分配内存
void* ptr = malloc(1024);

// 清零
memset(ptr, 0, 1024);

// 复制
memcpy(dest, src, size);

// 移动
memmove(dest, src, size);

// 比较
int cmp = memcmp(buf1, buf2, size);

// 查找
void* p = memchr(buf, val, size);

// 释放
free(ptr);
```

### 字符串函数

```c
#include <string.h>

// 长度
size_t len = strlen("Hello");

// 复制
strcpy(dest, src);
strncpy(dest, src, n);

// 连接
strcat(dest, src);

// 比较
int cmp = strcmp(s1, s2);
int cmp = strncmp(s1, s2, n);

// 查找
char* p = strchr(str, 'c');
char* p = strrchr(str, 'c');
char* p = strstr(haystack, needle);

// 转换
int n = atoi("123");
char* s = itoa(n, buf, 10);
```

### 数学函数

```c
#include <math.h>

// 绝对值
int n = abs(-5);
double d = fabs(-5.5);

// 幂运算
double r = pow(2.0, 3.0);  // 8.0
double r = sqrt(16.0);     // 4.0

// 三角函数
double s = sin(0.5);
double c = cos(0.5);
double t = tan(0.5);

// 对数
double l = log(2.718);    // 自然对数
double l = log10(100.0);  // 常用对数

// 指数
double e = exp(1.0);

// 取整
double f = floor(3.7);  // 3.0
double c = ceil(3.2);   // 4.0
```

---

## Harmony 运行时

### ArkTS 字符串

```c
#include "harmony_runtime.h"

// 创建字符串
arkts_string_t* str = arkts_create_string("Hello, Harmony!");

// 获取长度
uint32_t len = str->length;

// 转 UTF-8
char* utf8 = arkts_string_to_utf8(str);

// 释放
arkts_free_string(str);
free(utf8);
```

### ArkTS 数组

```c
#include "harmony_runtime.h"

// 创建数组
arkts_array_t* arr = arkts_create_array(10);

// 设置元素
int value = 42;
arkts_array_set(arr, 0, &value);

// 获取元素
void* elem = arkts_array_get(arr, 0);

// 获取长度
uint32_t len = arkts_array_length(arr);

// 释放
free(arr);
```

### ArkTS 对象

```c
#include "harmony_runtime.h"

// 创建对象
arkts_object_data_t* obj = arkts_create_object();

// 设置属性
int value = 100;
arkts_object_set(obj, "name", &value);

// 获取属性
void* val = arkts_object_get(obj, "name");

// 删除属性
arkts_object_delete(obj, "name");

// 释放
free(obj);
```

### Ability 框架

```c
#include "harmony_runtime.h"

// 定义 Ability
ability_t my_ability = {
    .name = "MyAbility",
    .type = ABILITY_TYPE_PAGE,
    .on_create = my_on_create,
    .on_foreground = my_on_foreground,
    .on_background = my_on_background,
    .on_destroy = my_on_destroy
};

// 注册 Ability
ability_register(&my_ability);

// 启动 Ability
ability_start(&my_ability);

// 停止 Ability
ability_stop(&my_ability);

// 销毁 Ability
ability_destroy(&my_ability);
```

---

## 运行时切换

### 基本切换

```c
#include "runtime_switch.h"

// 初始化运行时框架
runtime_framework_init();

// 切换到 Win32 运行时
runtime_switch_to_win32();

// 切换到 Harmony 运行时
runtime_switch_to_harmony();

// 切换到原生运行时
runtime_switch_to_native();

// 获取当前运行时
runtime_type_t type = runtime_get_current();

// 关闭运行时框架
runtime_framework_shutdown();
```

### 运行应用程序

```c
#include "runtime_switch.h"

// 运行 Win32 应用
run_win32_app("app.exe", win_main_entry);

// 运行 Harmony 应用
run_harmony_app("app.hap", arkts_entry);

// 运行原生应用
run_native_app(main_func, argc, argv);
```

### 无缝切换

```c
#include "runtime_switch.h"

// 预加载运行时
runtime_prefetch(RUNTIME_WIN32);

// 切换 (无卡顿)
runtime_switch(RUNTIME_WIN32);

// 使用 Win32 功能
// ...

// 切换到 Harmony
runtime_switch(RUNTIME_HARMONY);

// 使用 Harmony 功能
// ...

// 优化切换性能
runtime_optimize_switch();

// 清理缓存
runtime_cleanup(RUNTIME_WIN32);
```

---

## 使用示例

### 完整 Win32 程序

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char** argv) {
    // CRT 函数
    char* str = malloc(64);
    strcpy(str, "Hello, Win32!");
    printf("%s\n", str);
    
    // 字符串操作
    size_t len = strlen(str);
    printf("Length: %zu\n", len);
    
    // 数学运算
    int n = abs(-42);
    printf("Abs: %d\n", n);
    
    // 数组排序
    int arr[] = {5, 2, 8, 1, 9};
    qsort(arr, 5, sizeof(int), compare_int);
    
    // 随机数
    srand(12345);
    int r = rand();
    
    // 清理
    free(str);
    
    return 0;
}
```

### 完整 Harmony 程序

```c
#include "harmony_runtime.h"

void on_create(void* ctx) {
    printf("Ability created\n");
}

void on_foreground(void* ctx) {
    printf("Ability foreground\n");
}

void on_background(void* ctx) {
    printf("Ability background\n");
}

void on_destroy(void* ctx) {
    printf("Ability destroyed\n");
}

int main(void) {
    // 初始化 Harmony 运行时
    harmony_runtime_init();
    
    // 创建 Ability
    ability_t ability = {
        .name = "MyAbility",
        .type = ABILITY_TYPE_PAGE,
        .on_create = on_create,
        .on_foreground = on_foreground,
        .on_background = on_background,
        .on_destroy = on_destroy
    };
    
    // 注册并启动
    ability_register(&ability);
    ability_start(&ability);
    
    // 运行事件循环
    harmony_run_event_loop();
    
    // 清理
    ability_destroy(&ability);
    harmony_runtime_shutdown();
    
    return 0;
}
```

### 跨运行时程序

```c
#include "runtime_switch.h"

int main(void) {
    // 初始化运行时框架
    runtime_framework_init();
    
    // 在 Win32 运行时执行
    runtime_switch_to_win32();
    win32_function();
    
    // 在 Harmony 运行时执行
    runtime_switch_to_harmony();
    harmony_function();
    
    // 在原生运行时执行
    runtime_switch_to_native();
    native_function();
    
    // 关闭
    runtime_framework_shutdown();
    
    return 0;
}
```

---

## 📊 兼容性矩阵

| 功能 | Win32 | Harmony | Native |
|------|-------|---------|--------|
| CRT | ✅ | ⚠️ | ✅ |
| 字符串 | ✅ | ⚠️ | ✅ |
| 数学 | ✅ | ⚠️ | ✅ |
| I/O | ✅ | ⚠️ | ✅ |
| ArkTS | ❌ | ✅ | ❌ |
| Ability | ❌ | ✅ | ❌ |
| 事件循环 | ⚠️ | ✅ | ⚠️ |

✅ = 完全支持  ⚠️ = 部分支持  ❌ = 不支持

---

## 🔧 调试技巧

### 启用运行时调试

```c
#define RUNTIME_DEBUG 1

#if RUNTIME_DEBUG
    #define RUNTIME_PRINT(fmt, ...) printf("[Runtime] " fmt, ##__VA_ARGS__)
#else
    #define RUNTIME_PRINT(fmt, ...)
#endif
```

### 检查运行时状态

```c
// 打印运行时信息
runtime_print_info();

// 获取统计
int switches, uptime;
runtime_get_stats(&switches, &uptime);
printf("Switches: %d, Uptime: %d\n", switches, uptime);

// 检查兼容性
int compat = runtime_check_compatibility(RUNTIME_WIN32, RUNTIME_HARMONY);
printf("Compatibility: %d\n", compat);
```

---

**© 2026 Hai OS Team** | **v0.5.0**

**Happy Cross-Runtime Programming!** 🔧
