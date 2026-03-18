# 🎨 Hai OS GUI 和用户管理指南

**版本**: v0.4.0  
**日期**: 2026-03-17

---

## 📋 目录

1. [窗口管理器](#窗口管理器)
2. [用户管理](#用户管理)
3. [使用示例](#使用示例)

---

## 窗口管理器

### 初始化

```c
#include "window_manager.h"

// 初始化窗口管理器
void* framebuffer = ...;  // 帧缓冲地址
int width = 1920;
int height = 1080;
int pitch = 1920 * 4;

wm_init(framebuffer, width, height, pitch);
```

### 创建窗口

```c
#include "window_manager.h"

// 创建普通窗口
window_t* win = wm_create_window(
    "My Window",      // 标题
    100, 100,         // 位置 (x, y)
    400, 300,         // 大小 (宽，高)
    WIN_FLAG_BORDER | WIN_FLAG_MOVABLE  // 标志
);

// 设置回调函数
win->on_paint = my_paint_callback;
win->on_click = my_click_callback;
win->on_close = my_close_callback;

// 显示窗口
wm_show_window(win);
```

### 窗口标志

```c
#define WIN_FLAG_VISIBLE    0x01  // 可见
#define WIN_FLAG_ACTIVE     0x02  // 活动
#define WIN_FLAG_BORDER     0x04  // 边框
#define WIN_FLAG_RESIZABLE  0x08  // 可调整大小
#define WIN_FLAG_MOVABLE    0x10  // 可移动
```

### 窗口操作

```c
// 移动窗口
wm_move_window(win, 200, 200);

// 调整大小
wm_resize_window(win, 500, 400);

// 隐藏窗口
wm_hide_window(win);

// 显示窗口
wm_show_window(win);

// 关闭窗口
wm_close_window(win);

// 设置活动窗口
wm_set_active_window(win);
```

### 创建控件

```c
// 创建按钮
window_t* btn = wm_create_button(
    parent_win,   // 父窗口
    "Click Me",   // 文本
    50, 50,       // 位置
    100, 30       // 大小
);

// 创建标签
window_t* lbl = wm_create_label(
    parent_win,
    "Hello World",
    50, 100,
    200, 20
);
```

### 事件处理

```c
// 鼠标点击
wm_handle_mouse_click(x, y, button);

// 鼠标移动
wm_handle_mouse_move(x, y, dx, dy);

// 重绘所有窗口
wm_paint_all();

// 重绘单个窗口
wm_paint_window(win);
```

---

## 用户管理

### 初始化

```c
#include "user_manager.h"

// 初始化用户管理器
user_manager_init();

// 创建默认账户：
// - admin / admin123 (管理员)
// - guest (访客，无密码)
```

### 创建用户

```c
#include "user_manager.h"

// 创建普通用户
user_t* user = user_create(
    "john",           // 用户名
    "password123",    // 密码
    USER_GROUP_USER   // 用户组
);

// 创建管理员
user_t* admin = user_create(
    "admin2",
    "secure_pass",
    USER_GROUP_ADMIN
);
```

### 用户组

```c
typedef enum {
    USER_GROUP_GUEST = 0,   // 访客
    USER_GROUP_USER = 1,    // 普通用户
    USER_GROUP_ADMIN = 2,   // 管理员
    USER_GROUP_ROOT = 3     // 超级管理员
} user_group_t;
```

### 登录/登出

```c
#include "user_manager.h"

// 用户登录
session_t* session = user_login("john", "password123");

if (session) {
    printf("Login successful! Session: %u\n", session->id);
} else {
    printf("Login failed\n");
}

// 用户登出
user_logout(session->id);

// 获取当前用户
user_t* current = user_get_current();
if (current) {
    printf("Current user: %s\n", current->username);
}
```

### 权限检查

```c
// 检查是否有管理员权限
if (user_has_permission(USER_GROUP_ADMIN)) {
    printf("User has admin privileges\n");
}

// 检查是否有普通用户权限
if (user_has_permission(USER_GROUP_USER)) {
    printf("User has user privileges\n");
}
```

### 用户管理

```c
// 获取用户
user_t* user = user_get_by_name("john");
user_t* user = user_get_by_id(1);

// 修改密码
user_change_password(user->id, "old_pass", "new_pass");

// 锁定用户
user_lock(user->id);

// 解锁用户
user_unlock(user->id);

// 提升权限
user_promote(user->id, USER_GROUP_ADMIN);

// 删除用户
user_delete(user->id);
```

### 会话管理

```c
// 获取会话
session_t* session = session_get(session_id);

// 更新活动
session_update_activity(session_id);

// 销毁会话
session_destroy(session_id);

// 注销所有会话
session_logout_all();
```

---

## 使用示例

### 完整 GUI 程序

```c
#include "window_manager.h"
#include "framebuffer.h"

window_t* main_win = NULL;
window_t* btn_ok = NULL;
window_t* btn_cancel = NULL;

void on_paint(window_t* win) {
    // 自定义绘制
    printf("Painting window %u\n", win->id);
}

void on_click(window_t* win, int32_t x, int32_t y) {
    printf("Clicked at (%d, %d)\n", x, y);
}

void on_close(window_t* win) {
    printf("Window %u closing\n", win->id);
}

int main(void) {
    // 初始化图形
    framebuffer_init(...);
    
    // 初始化窗口管理器
    wm_init(framebuffer, 1920, 1080, 1920 * 4);
    
    // 创建主窗口
    main_win = wm_create_window(
        "Main Window",
        100, 100, 600, 400,
        WIN_FLAG_BORDER | WIN_FLAG_MOVABLE
    );
    main_win->on_paint = on_paint;
    main_win->on_click = on_click;
    main_win->on_close = on_close;
    
    // 创建按钮
    btn_ok = wm_create_button(main_win, "OK", 100, 300, 100, 30);
    btn_cancel = wm_create_button(main_win, "Cancel", 250, 300, 100, 30);
    
    // 主循环
    while (1) {
        // 处理事件
        // ...
        
        // 重绘
        wm_paint_all();
    }
    
    // 清理
    wm_shutdown();
    
    return 0;
}
```

### 完整登录程序

```c
#include "user_manager.h"

int main(void) {
    // 初始化用户管理器
    user_manager_init();
    
    // 登录界面
    char username[32];
    char password[64];
    
    printf("Username: ");
    scanf("%31s", username);
    
    printf("Password: ");
    scanf("%63s", password);
    
    // 尝试登录
    session_t* session = user_login(username, password);
    
    if (session) {
        printf("Login successful!\n");
        
        // 获取用户信息
        user_t* user = user_get_current();
        printf("Welcome, %s!\n", user->username);
        printf("Group: %d\n", user->group);
        printf("Login count: %u\n", user->login_count);
        
        // 检查权限
        if (user_has_permission(USER_GROUP_ADMIN)) {
            printf("Admin privileges granted\n");
        }
        
        // 使用系统...
        
        // 登出
        user_logout(session->id);
        printf("Logged out\n");
    } else {
        printf("Login failed\n");
    }
    
    // 清理
    user_manager_shutdown();
    
    return 0;
}
```

### 用户管理工具

```c
#include "user_manager.h"

void show_user_list(void) {
    user_print_users();
}

void create_new_user(void) {
    char username[32];
    char password[64];
    
    printf("Username: ");
    scanf("%31s", username);
    
    printf("Password: ");
    scanf("%63s", password);
    
    user_t* user = user_create(username, password, USER_GROUP_USER);
    
    if (user) {
        printf("User created: %u\n", user->id);
    } else {
        printf("Failed to create user\n");
    }
}

void delete_user(void) {
    uint32_t user_id;
    
    printf("User ID to delete: ");
    scanf("%u", &user_id);
    
    if (user_delete(user_id) == 0) {
        printf("User deleted\n");
    } else {
        printf("Failed to delete user\n");
    }
}

int main(void) {
    user_manager_init();
    
    while (1) {
        printf("\n=== User Management ===\n");
        printf("1. List users\n");
        printf("2. Create user\n");
        printf("3. Delete user\n");
        printf("4. Exit\n");
        printf("Choice: ");
        
        int choice;
        scanf("%d", &choice);
        
        switch (choice) {
            case 1:
                show_user_list();
                break;
            case 2:
                create_new_user();
                break;
            case 3:
                delete_user();
                break;
            case 4:
                user_manager_shutdown();
                return 0;
            default:
                printf("Invalid choice\n");
        }
    }
}
```

---

## 📊 限制和特性

### 窗口管理器

| 项目 | 限制 |
|------|------|
| 最大窗口数 | 64 |
| 标题长度 | 64 字符 |
| 支持控件 | 按钮、标签 |
| 绘制方式 | 软件渲染 |
| 事件处理 | 鼠标点击/移动 |

### 用户管理

| 项目 | 限制 |
|------|------|
| 最大用户数 | 256 |
| 用户名长度 | 32 字符 |
| 密码长度 | 64 字符 |
| 邮箱长度 | 64 字符 |
| 主目录长度 | 256 字符 |
| 最大会话数 | 256 |
| 密码加密 | 简单哈希 |

---

## 🔧 调试技巧

### 窗口调试

```c
// 打印所有窗口信息
wm_print_windows();

// 获取窗口管理器信息
int32_t width, height;
uint32_t count;
wm_get_info(&width, &height, &count);
printf("Screen: %dx%d, Windows: %u\n", width, height, count);
```

### 用户调试

```c
// 打印用户列表
user_print_users();

// 打印会话列表
session_print_sessions();

// 获取用户管理器信息
uint32_t users, sessions, current;
user_manager_get_info(&users, &sessions, &current);
printf("Users: %u, Sessions: %u, Current: %u\n", users, sessions, current);
```

---

**© 2026 Hai OS Team** | **v0.4.0**

**Happy GUI Programming!** 🎨
