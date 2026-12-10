# Codex conversation

## User

hello, 你能手把手教我训练一个游戏AI吗？我想我们可以先从贪吃蛇开始

## Assistant

可以，我们就从贪吃蛇开始，一步步做出能自己玩游戏的 AI。我先看看当前项目里有什么，再结合你的代码安排第一步。

## Activity

    $ Get-Location; rg --files -g AGENTS.md -g README* -g pubspec.yaml -g package.json -g '*.py' -g '*.dart' -g requirements.txt -g pyproject.toml
    
    Path
    ----
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake
    
    
    ✗ (1) • 278ms

## Activity

    $ Get-ChildItem -Force; Get-Command python, py, node -ErrorAction SilentlyContinue | Select-Object Name,Source
    
    Name       Source
    ----       ------
    python.exe D:\python03-12-10\python.exe
    py.exe     C:\Windows\py.exe
    node.exe   D:\nodejs\node.exe
    
    
    ✓ • 502ms

## Assistant

可以，我们就从贪吃蛇开始，**一步步做出一个通过训练学会吃食物的 AI**。我会边写边解释，每一步都让你能运行、看到结果，再继续。

我看了当前工作目录：还是空的，电脑已经安装了 Python，适合从零开始。

我们按这个顺序做：

1. **做出贪吃蛇游戏**：先让你能用键盘玩。
2. **让 AI 控制蛇**：把游戏变成 AI 可以反复练习的环境。
3. **开始训练**：吃到食物加分、撞死扣分，让 AI 从尝试中学习。
4. **观察和改进**：看看它为什么绕圈、撞墙，再调整训练方法。

这里的核心叫**强化学习**。你可以把它理解为：

> AI 观察局面 → 选择动作 → 游戏给出奖励 → AI 调整下一次的选择。

例如：

| 环节 | 贪吃蛇中的例子 |
|---|---|
| 观察 | 前方会不会撞墙？食物在哪个方向？ |
| 动作 | 直走、左转、右转 |
| 奖励 | 吃到食物 +10，死亡 −10 |
| 目标 | 逐渐学会活得更久、吃得更多 |

我们先用这些数字作为起点，后面通过实验理解它们的影响。**第一阶段直接读取游戏状态，不需要先做屏幕图像识别**，更容易学清楚训练过程。

开始前，我想了解一下：**你的 Python 基础是哪一种——完全没学过、懂变量和循环，还是已经能独立写小程序？** 我会按你的基础带你完成第一课。

## User

我可以自己写一个图形化的贪吃蛇，不过蛇表现的形式会是方块的样子

## Assistant

完全可以，**方块形式的贪吃蛇很适合训练 AI**。外观不会影响学习，方格还能让位置、移动和碰撞判断更清楚。

你来写游戏，我带你接上训练部分。写游戏时，建议先把这两部分分开：

- **游戏逻辑**：蛇的位置、食物、移动、碰撞、分数。
- **画面显示**：把当前状态画成方块。

这样训练时就能关闭绘图，让 AI 更快地练习；观察效果时再打开画面。

我们先约定两个接口，暂时不用实现训练算法：

```python
state = game.reset()  # 重开一局，返回初始状态

state, reward, done = game.step(action)
# 执行一个动作，返回新状态、奖励、是否结束
```

其中，`step()` **只推进一步**，不要在里面启动整局游戏的循环。键盘操作和 AI 操作以后都可以调用它。

AI 的动作建议设为三个：**直走、左转、右转**，方向都相对于蛇头。例如蛇头朝上，左转就是朝左，也能自然避免掉头。

你准备用什么语言和图形库写？如果已经有代码，也可以直接放进当前目录，我结合你的实现带你接下一步。

## User

用C/C++吧，这样程序更轻量

## Assistant

可以，我们用 **C++**。方块画面足够，游戏运行也可以很轻量。

训练语言可以稍后再定：游戏和 AI 推理都能用 C++；训练也能用 C++，或者以后接 Python。**第一步先把方便训练的游戏核心做好。**

建议分成三部分：

- **游戏核心**：负责移动、吃食物、碰撞，不依赖窗口。
- **图形界面**：画出方块，读取键盘。
- **AI 控制器**：以后替换键盘，为蛇选择动作。

核心接口可以先设计成这样：

```cpp
enum class Action {
    Straight,   // 直走
    TurnLeft,   // 相对蛇头左转
    TurnRight   // 相对蛇头右转
};

struct StepResult {
    float reward;  // 本步奖励
    bool done;     // 本局是否结束
};

class SnakeGame {
public:
    void reset();                   // 重开一局
    StepResult step(Action action); // 只推进一格
};
```

这里最关键的是：**移动一格由 `step()` 决定，移动速度由外部循环决定。** 人玩时每隔一段时间调用一次；训练时连续调用，就能快速练习很多局。

你负责写图形化贪吃蛇，我负责带你把它变成训练环境，并解释 AI 怎么学习。你现在用的是 **Visual Studio、VS Code，还是其他 C++ 开发环境**？

## User

用的CLion，但是我对C++的语法不是特别了解。我只会一点C语言，或许你可以先测试测试我的能力

## Assistant

那我们先做一轮小摸底，**不用查资料，也不用追求全对**。不会的地方直接说“不知道”，我就能判断从哪里开始讲。

这轮只考 C 基础和游戏逻辑，不考你还没学过的 C++ 特性。你可以一次回答，也可以先答第 1 题，我逐题带你分析。

**1．变量与循环**

这段代码最后会输出什么？

```c
int x = 2;

for (int i = 0; i < 3; i++) {
    x = x + i;
}

printf("%d\n", x);
```

**2．数组与坐标**

我们用两个数组保存蛇身，第 `0` 个元素是蛇头：

```c
int x[4] = {5, 4, 3, 2};
int y[4] = {3, 3, 3, 3};
```

蛇现在向右移动一格，没有吃到食物。移动后，两个数组分别应该是什么？

**3．函数与指针**

下面程序输出什么？你觉得原因是什么？

```c
void change(int n) {
    n = 10;
}

int main(void) {
    int a = 3;
    change(a);
    printf("%d\n", a);
    return 0;
}
```

如果想让 `change()` 修改 `main()` 中的 `a`，你知道怎么改吗？后半问不会可以跳过。

**4．写一点代码**

假设棋盘宽、高都是 `20`，合法坐标是 `0` 到 `19`。请写一个函数，判断给定坐标是否越界：

```c
// 越界返回 1，否则返回 0
int isOutside(int x, int y) {
    // 你来填写
}
```

**5．思考一个容易踩的坑**

蛇头向右移动，蛇身要依次跟到前一节原来的位置。下面这样更新有什么问题？

```c
for (int i = 1; i < length; i++) {
    x[i] = x[i - 1];
    y[i] = y[i - 1];
}
```

你可以按 `1～5` 回复，尽量写一点自己的思路。答完后，我会根据你的表现安排第一节 C++ 贪吃蛇实作。

## User

1. 5
2. 保持不变   (没有说明数组里的数字代表什么，如果代表下一步要移动的方向的话，那就不是保持不变了)
3. 输出3，因为change里的n是形参
4. return x > 19 || x < 0 || y > 19 || y < 0 ? 1 : 0;
5. 有可能会出现数组越界的情况

## Assistant

你已经掌握了一些 C 基础：**循环、函数传值、条件判断都没问题。接下来重点练习数组如何表示游戏状态，以及更新数据的顺序。** 我之前第 2 题的坐标含义确实可以说得更明确。

**第 1 题：正确，输出 `5`。**

`i` 依次是 `0、1、2`，所以 `x = 2 + 0 + 1 + 2 = 5`。

**第 2 题：这里的数组保存每一节蛇身的位置。**

具体来说，第 `i` 节身体的坐标是 `(x[i], y[i])`，第 `0` 节是蛇头。假设向右就是横坐标增加，原来的位置是：

```text
蛇尾                  蛇头
(2,3) (3,3) (4,3) (5,3)
```

向右走一格，没有吃到食物，长度不变，结果就是：

```c
x = {6, 5, 4, 3};
y = {3, 3, 3, 3};
```

**第 3 题：正确，输出 `3`。**

更准确地说，`n` 得到了 `a` 的一份副本，修改副本不会影响原变量。要修改 `a`，可以传它的地址：

```c
void change(int *n) {
    *n = 10;
}

// 在 main 中调用：
change(&a);
```

`&a` 表示取得 `a` 的地址，`*n = 10` 表示修改这个地址里的值。这部分如果不熟，我们后面单独练。

**第 4 题：完全正确。**

还可以简化成：

```c
return x > 19 || x < 0 || y > 19 || y < 0;
```

因为 C 的逻辑运算本来就会得到 `0` 或 `1`，所以这里不需要再加 `? 1 : 0`。

**第 5 题：在数组容量足够、`length` 正确的前提下，不会越界。问题是旧数据被提前覆盖。**

用 `x = {5, 4, 3, 2}` 手动执行：

```text
i = 1：{5, 5, 3, 2}
i = 2：{5, 5, 5, 2}
i = 3：{5, 5, 5, 5}
```

后面的身体读到了前面**已经修改过的值**，最后全挤到了同一个位置。

解决方法是从蛇尾往前复制，然后再移动蛇头：

```c
for (int i = length - 1; i > 0; i--) {
    x[i] = x[i - 1];
    y[i] = y[i - 1];
}

x[0] += 1;  // 蛇头向右移动
```

你现在适合从**控制台里的蛇身移动**开始，先把状态更新弄清楚，再加窗口和方块绘制。

先来一道小练习：仍然使用 `x = {5, 4, 3, 2}`、`y = {3, 3, 3, 3}`，**如果蛇向上移动一格，并约定向上是 `y` 减少，移动后两个数组分别是什么？**

## User

x = {5, 4, 3, 2}; y = {2, 2, 2, 2};

## Assistant

蛇头的变化对了：从 `(5,3)` 移动到 `(5,2)`。

不过，**只有蛇头朝指定方向移动，身体每一节都跟到前一节原来的位置**。你写的结果会让整条蛇一起向上平移。

这一步应该是：

| 部位 | 原坐标 | 新坐标 |
|---|---|---|
| 蛇头 | `(5,3)` | `(5,2)` |
| 第 1 节 | `(4,3)` | `(5,3)` |
| 第 2 节 | `(3,3)` | `(4,3)` |
| 蛇尾 | `(2,3)` | `(3,3)` |

所以结果是：

```c
x = {5, 5, 4, 3};
y = {2, 3, 3, 3};
```

可以把一次移动想成：**头部增加一个新位置，尾部去掉一个旧位置。** 中间的位置就自然连成蛇身了。

再沿着这个结果想一步：如果蛇接下来继续向上走，没有吃到食物，两个数组会变成什么？

## User

x = {5, 4, 3, 2}; y = {1, 2, 3, 3};

## Assistant

这次 **`y` 数组完全正确了**，说明你已经理解身体要跟随前一节的旧位置。

`x` 也要按同样的规则更新，不能恢复成最初的数组。上一步是：

```c
x = {5, 5, 4, 3};
y = {2, 3, 3, 3};
```

身体跟随时，要把前一节的 **`x` 和 `y` 一起复制**，因为它们合起来才是一个位置。然后蛇头继续向上，得到：

```c
x = {5, 5, 5, 4};
y = {1, 2, 3, 3};
```

对应的位置是：

```text
蛇头 (5,1)
身体 (5,2)
身体 (5,3)
蛇尾 (4,3)
```

我们换个更容易看清坐标的写法。C 语言的结构体可以把一对坐标放在一起：

```c
struct Point {
    int x;
    int y;
};
```

这样，一个 `Point` 就表示一个位置，蛇身就是一组位置。你之前接触过 `struct`（结构体）吗？

## User

接触过

## Assistant

那我们就用结构体把坐标放在一起，避免更新时漏掉其中一个。

在 C++ 中，可以这样表示蛇：

```cpp
struct Point {
    int x;
    int y;
};

Point snake[100] = {
    {5, 3},  // 蛇头
    {4, 3},
    {3, 3},
    {2, 3}   // 蛇尾
};

int length = 4;
```

`snake[0].x` 就是蛇头的横坐标。C++ 允许直接写 `Point`，不用每次都写 `struct Point`。

下面这句会把一个位置的 **`x` 和 `y` 一起复制**：

```cpp
snake[3] = snake[2];
```

所以，让蛇向上移动一格可以写成：

```cpp
// 身体从尾部开始，跟到前一节原来的位置
for (int i = length - 1; i > 0; i--) {
    snake[i] = snake[i - 1];
}

// 最后移动蛇头：向上是 y 减少
snake[0].y -= 1;
```

我们先确认你理解了更新顺序：**如果把 `snake[0].y -= 1;` 放在循环前面，会出现什么问题？** 可以只描述蛇头和第 1 节身体的位置。

## User

会出现多走一步的情况

## Assistant

你注意到了执行顺序会影响结果。不过具体问题是：**第 1 节身体会和蛇头重叠**。

用最初的位置举例：

```text
蛇头：   (5,3)
第 1 节：(4,3)
```

如果先移动蛇头：

```cpp
snake[0].y -= 1;  // 蛇头变成 (5,2)
```

然后再执行身体跟随，循环最后会执行：

```cpp
snake[1] = snake[0];  // 第 1 节也变成 (5,2)
```

第 1 节应该去蛇头的**旧位置 `(5,3)`**，但旧位置已经被修改了，所以它复制到了新位置。

因此我们需要：

1. 先从尾到头复制身体的位置，保留蛇头旧位置供身体跟随。
2. 再移动蛇头。

你目前的语法基础足够开始写了，接下来我们通过实际运行、打印坐标来理解这些变化。先写一个让蛇向上走一步的完整小程序，比继续心算更直观。

## User

Emmmm，请问C++该用什么图形库更为轻量？

## Assistant

我查一下几个常见库的官方说明，结合你用 Windows、CLion 和会一点 C 的情况来选。

## Activity

    Searched the web for site.raylib.com simple easy to use library no external dependencies, site.libsdl.org SDL3 low level access cross platform library, site.sfml-dev.org SFML simple interface modules

## Assistant

**针对你的情况，我推荐 raylib。** 你会一点 C，想用 CLion 写方块贪吃蛇，它很合适。

raylib 本身用 C 编写，也能在 C++ 中使用；提供窗口、绘图、键盘输入等功能，需要的依赖随库提供。你可以先用熟悉的函数调用方式写游戏。[官方介绍](https://github.com/raysan5/raylib)

几个常见选择的区别是：

| 库 | 特点 | 对当前项目的适合程度 |
|---|---|---|
| **raylib** | 函数式接口，绘图、输入等功能齐全 | **最推荐，方便边做边学** |
| **SDL3** | 提供较底层的窗口、输入和图形访问 | 也能做，但通常需要自己组织更多代码 |
| **SFML** | 面向 C++ 的多媒体接口 | 适合顺便练习 C++ 类和对象 |

参考：[SDL 官方说明](https://wiki.libsdl.org/SDL3/FAQDevelopment)、[SFML 官网](https://www.sfml-dev.org/)。

用 raylib 画一个代表蛇身的方块，就是一句：

```cpp
DrawRectangle(100, 100, 20, 20, GREEN);
```

意思是：在窗口坐标 `(100, 100)` 处，画一个宽、高都是 `20` 像素的绿色方块。

“轻量”也有不同含义：安装包大小、内存占用、代码量。**这里推荐 raylib，主要是因为它的接入和使用简单**；没有实际编译测量，不能保证它生成的程序最小。

接下来我们的第一个小目标可以是：**在 CLion 中运行一个窗口，里面画出一个绿色方块。** 然后再让它随键盘移动。

## User

我觉得第一步应该是安装raylib吧

## Assistant

对，先把 raylib 配好。我先检查本机的 CLion 和编译工具，再带你按适合当前环境的方式安装。

## Activity

    $ Get-ChildItem -Force; Get-Command cmake, gcc, g++, clang, git -ErrorAction SilentlyContinue | Select-Object Name,Source; Get-ChildItem 'C:\Program Files\JetBrains' -ErrorAction SilentlyContinue | Select-Object FullName
    
    
        目录: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake
    
    
    Mode                 LastWriteTime         Length Name
    ----                 -------------         ------ ----
    d-----         2026/12/7     14:29                .idea
    -a----         2026/12/7     14:29            290 1.txt
    
    Name   : cmake.exe
    Source : C:\Program Files\CMake\bin\cmake.exe
    
    
    Name   : git.exe
    Source : D:\Git\cmd\git.exe
    
    
    
    ✗ (1) • 684ms

## Activity

    Searched the web for site.raylib.com wiki Working on Windows CLion CMake FetchContent, site.github.com raysan5 raylib-game-template CMakeLists FetchContent raylib

## Assistant

对，**先把 raylib 配置好，再写游戏**。我刚才跳快了一步。

你用 CLion，建议让项目的 **CMake 自动下载和编译 raylib**。这样不用手动往系统目录复制头文件、配置 `.lib` 文件；raylib 的官方模板也是这种方式。[官方配置示例](https://github.com/raysan5/raylib-game-template/blob/main/CMakeLists.txt)

我们先完成一次最小配置，你来操作。

**1．检查 CLion 的编译环境**

打开：

`Settings → Build, Execution, Deployment → Toolchains`

确认有一个可用的工具链，里面的 **C Compiler、C++ Compiler、Build Tool** 都能被识别。如果使用 CLion 自带的 MinGW，就选它。

这里有红色报错的话，先停在这一步，把报错文字发给我。

**2．创建 C++ 项目**

用 CLion 创建 **C++ Executable** 项目，语言标准选择 **C++17**。也可以在当前 Snake 目录中建立下面两个文件：

```text
Snake/
├── CMakeLists.txt
└── main.cpp
```

**3．配置 `CMakeLists.txt`**

将内容替换为：

```cmake
cmake_minimum_required(VERSION 3.24)
project(Snake LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(FetchContent)

# 不编译 raylib 自带的示例
set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)

# 下载 raylib 源码
FetchContent_Declare(
    raylib
    URL https://github.com/raysan5/raylib/archive/refs/tags/6.0.tar.gz
    DOWNLOAD_EXTRACT_TIMESTAMP OFF
)

# 将 raylib 加入项目并编译
FetchContent_MakeAvailable(raylib)

add_executable(Snake main.cpp)

# 让我们的程序使用 raylib
target_link_libraries(Snake PRIVATE raylib)
```

这里暂时只需要理解：**前半部分准备 raylib，最后两行创建我们的程序，并把它和 raylib 连接起来。**

**4．用最小程序验证**

在 `main.cpp` 中写入：

```cpp
#include "raylib.h"

int main() {
    InitWindow(640, 480, "Snake");
    SetTargetFPS(60);

    while (!WindowShouldClose()) {
        BeginDrawing();
        ClearBackground(RAYWHITE);

        DrawRectangle(100, 100, 20, 20, GREEN);

        EndDrawing();
    }

    CloseWindow();
    return 0;
}
```

**5．加载并运行**

点击 CLion 提示的 **Reload CMake Project**，等待配置完成，再运行 `Snake`。

第一次配置需要联网从 GitHub 下载 raylib，可能比较慢。**看到一个白底窗口，里面有绿色方块，就说明配置成功了。**

你先从第 1 步做起；遇到错误就把报错文字发给我，我们逐步解决。

## User

====================[ Build | Snake | Debug ]===================================
cmake.exe --build /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/cmake-build-debug --target Snake -j 10
[1/1] Linking CXX executable Snake.exe
FAILED: [code=1] Snake.exe 
: && /usr/bin/c++.exe -g -Wl,--enable-auto-import CMakeFiles/Snake.dir/main.cpp.o -o Snake.exe -Wl,--out-implib,libSnake.dll.a -Wl,--major-image-version,0,--minor-image-version,0 -L/cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib -lraylib && :
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x60e4): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x6239): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x631d): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x6511): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x652b): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x6545): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x655f): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x6579): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x6593): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x84b2): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x19929): undefined reference to `__imp_timeEndPeriod'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c4ac): undefined reference to `__mingw_vprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c4b7): undefined reference to `__imp___acrt_iob_func'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c57c): undefined reference to `__mingw_vprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c587): undefined reference to `__imp___acrt_iob_func'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c5ed): undefined reference to `__mingw_vprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x1c5f8): undefined reference to `__imp___acrt_iob_func'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x20d63): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x21ea5): undefined reference to `__mingw_fprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x21f54): undefined reference to `__imp__access'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x22148): undefined reference to `stat64i32'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x223b9): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x228e2): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x22948): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x22966): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x229b8): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x229de): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x22b98): undefined reference to `__imp__getcwd'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x235c1): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x235ce): undefined reference to `__imp_timeBeginPeriod'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23a56): undefined reference to `_time64'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23d4b): undefined reference to `__imp__mkdir'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23d56): undefined reference to `__imp__mkdir'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23ebb): undefined reference to `__imp__chdir'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23f19): undefined reference to `stat64i32'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x240a8): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x243bf): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x2447e): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x24697): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x2583b): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x258e0): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x25ca1): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x25d0a): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x5f2e): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x5f9b): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x5fb5): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x6084): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x60ec): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x6359): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x1f76c): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x2002b): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x204a0): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x20657): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x206bd): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x20794): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x20c42): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x330db): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x33171): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x33190): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x331ac): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x331c7): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x33219): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtextures.o):rtextures.c:(.text+0x3323f): more undefined references to `__mingw_sprintf' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x5b3): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x5cd): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x6a1): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x760): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x790): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x7e8): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x8fab): undefined reference to `__mingw_vsnprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x9138): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x91b4): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x921d): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0x991a): undefined reference to `__mingw_sscanf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xa6d2): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xaaf5): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xb24f): undefined reference to `__mingw_snprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbaf0): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbbda): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbc29): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbc54): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbcc2): undefined reference to `__mingw_sprintf'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rtext.o):rtext.c:(.text+0xbd34): more undefined references to `__mingw_sprintf' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x15e5): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x18d0): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x1911): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x192b): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x1945): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x1982): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x31a8): undefined reference to `__imp_CreateRectRgn'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x31e8): undefined reference to `__imp_DeleteObject'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x32b6): undefined reference to `__imp_SwapBuffers'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3db2): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3e8d): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3ee7): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3f55): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3f98): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x3ffd): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x474d): undefined reference to `__imp_CreateDCW'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x4761): undefined reference to `__imp_GetDeviceGammaRamp'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x476a): undefined reference to `__imp_DeleteDC'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x4bf2): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x4c0c): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x4c26): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x5386): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x54af): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x5af6): more undefined references to `__imp__wassert' follow
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xc556): undefined reference to `__imp_CreateDCW'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xc585): undefined reference to `__imp_GetDeviceCaps'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xc5a2): undefined reference to `__imp_DeleteDC'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xc712): undefined reference to `__imp_GetDeviceCaps'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xc74e): undefined reference to `__imp_GetDeviceCaps'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xd806): undefined reference to `__imp_CreateDIBSection'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xd840): undefined reference to `__imp_CreateBitmap'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xd8e4): undefined reference to `__imp_DeleteObject'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xd933): undefined reference to `__imp_DeleteObject'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xdfb3): undefined reference to `__imp_GetDeviceCaps'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xf211): undefined reference to `__imp_CreateDCW'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xf220): undefined reference to `__imp_SetDeviceGammaRamp'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xf229): undefined reference to `__imp_DeleteDC'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xf2a0): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0xf313): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x10713): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x110cb): undefined reference to `__imp__wassert'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x113a7): undefined reference to `__imp_ChoosePixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x113b5): undefined reference to `__imp_SetPixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x11791): undefined reference to `__imp_DescribePixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x11a84): undefined reference to `__imp_DescribePixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x11e90): undefined reference to `__imp_DescribePixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x11eb2): undefined reference to `__imp_SetPixelFormat'
/usr/lib/gcc/x86_64-pc-cygwin/14/../../../../x86_64-pc-cygwin/bin/ld: /cygdrive/c/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rglfw.o):rglfw.c:(.text+0x1262e): undefined reference to `__imp__wassert'
collect2: error: ld returned 1 exit status
ninja: build stopped: subcommand failed.

## Assistant

日志里能看出主要原因：当前用的是 Cygwin 编译器，但下载的 raylib 是 MinGW 版本。我先看看项目配置，确认需要调整的地方。

## Activity

    $ Get-Content CMakeLists.txt; Get-Content main.cpp; rg --files -g AGENTS.md -g '*cmake*.xml' -g '*toolchain*' -g README* -g '*Config.cmake' -g '*config.cmake' -g '*Makefile*' -g '*.pc'; Get-Content .idea/cmake.xml -ErrorAction SilentlyContinue
    
    cmake_minimum_required(VERSION 3.24)
    project(Snake LANGUAGES C CXX)
    
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    
    include(FetchContent)
    
    # 涓嶇紪璇?raylib 鑷甫鐨勭ず渚?
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    
    include_directories("raylib-6.2_win64_mingw-w64/include")
    link_directories("raylib-6.2_win64_mingw-w64/lib")
    
    add_executable(Snake main.cpp
            main.h)
    
    # 璁╂垜浠殑绋嬪簭浣跨敤 raylib
    target_link_libraries(Snake PRIVATE raylib)
    #include "raylib.h"
    #include "main.h"
    
    int main() {
        InitWindow(640, 480, "Snake");
        SetTargetFPS(60);
    
        while (!WindowShouldClose()) {
            BeginDrawing();
            ClearBackground(RAYWHITE);
    
            DrawRectangle(100, 100, 20, 20, GREEN);
    
            EndDrawing();
        }
    
        CloseWindow();
        return 0;
    }
    
    raylib-6.2_win64_mingw-w64\README.md
    ✗ (1) • 794ms

## Activity

    Searched the web for site.jetbrains.com/help/clion mingw toolchain bundled reset cache reload cmake, site.raylib.com mingw windows link gdi32 winmm

## Activity

    $ Get-Content raylib-6.2_win64_mingw-w64/README.md -TotalCount 160; Get-ChildItem .idea -Force | Select-Object Name; Get-Content main.h
    <img align="left" style="width:260px" src="https://github.com/raysan5/raylib/blob/master/logo/raylib_logo_animation.gif" width="288px">
    
    **raylib is a simple and easy-to-use library to enjoy videogames programming.**
    
    raylib is highly inspired by Borland BGI graphics lib and by XNA framework and it's especially well suited for prototyping, tooling, graphical applications, embedded systems and education.
    
    *NOTE for ADVENTURERS: raylib is a programming library to enjoy videogames programming; no fancy interface, no visual helpers, no debug button... just coding in the most pure spartan-programmers way.*
    
    Ready to learn? Jump to [code examples!](https://www.raylib.com/examples.html)
    
    ---
    
    <br>
    
    [![GitHub Releases Downloads](https://img.shields.io/github/downloads/raysan5/raylib/total)](https://github.com/raysan5/raylib/releases)
    [![GitHub Stars](https://img.shields.io/github/stars/raysan5/raylib?style=flat&label=stars)](https://github.com/raysan5/raylib/stargazers)
    [![GitHub commits since tagged version](https://img.shields.io/github/commits-since/raysan5/raylib/6.0)](https://github.com/raysan5/raylib/commits/master)
    [![GitHub Sponsors](https://img.shields.io/github/sponsors/raysan5?label=sponsors)](https://github.com/sponsors/raysan5)
    [![License](https://img.shields.io/badge/license-zlib%2Flibpng-blue.svg)](LICENSE)
    
    [![Discord Members](https://img.shields.io/discord/426912293134270465.svg?label=Discord&logo=discord)](https://discord.gg/raylib)
    [![Reddit Static Badge](https://img.shields.io/badge/-r%2Fraylib-red?style=flat&logo=reddit&label=reddit)](https://www.reddit.com/r/raylib/)
    [![Youtube Static Badge](https://img.shields.io/badge/YouTube-raylib-red?style=flat&logo=youtube&logoColor=red)](https://www.youtube.com/c/raylib)
    [![Twitch Status](https://img.shields.io/twitch/status/raysan5?style=flat&label=Twitch&logo=twitch)](https://www.twitch.tv/raysan5)
    
    [![Build Windows](https://github.com/raysan5/raylib/actions/workflows/build_windows.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_windows.yml)
    [![Build Linux](https://github.com/raysan5/raylib/actions/workflows/build_linux.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_linux.yml)
    [![Build macOS](https://github.com/raysan5/raylib/actions/workflows/build_macos.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_macos.yml)
    [![Build WebAssembly](https://github.com/raysan5/raylib/actions/workflows/build_webassembly.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_webassembly.yml)
    
    [![Build CMake](https://github.com/raysan5/raylib/actions/workflows/build_cmake.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_cmake.yml)
    [![Build examples Windows](https://github.com/raysan5/raylib/actions/workflows/build_examples_windows.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_examples_windows.yml)
    [![Build examples Linux](https://github.com/raysan5/raylib/actions/workflows/build_examples_linux.yml/badge.svg)](https://github.com/raysan5/raylib/actions/workflows/build_examples_linux.yml)
    
    features
    --------
      - **NO external dependencies**, all required libraries are [included in raylib](https://github.com/raysan5/raylib/tree/master/src/external)
      - Multiple platforms supported: **Windows, Linux, MacOS, RPI, Android, HTML5... and more!**
      - Written in plain C code (C99) using PascalCase/camelCase notation
      - Hardware accelerated with OpenGL: **1.1, 2.1, 3.3, 4.3, ES 2.0, ES 3.0**
      - **Unique OpenGL abstraction layer** (usable as standalone module): [rlgl](https://github.com/raysan5/raylib/blob/master/src/rlgl.h)
      - **Software Renderer** backend (no OpenGL required!): [rlsw](https://github.com/raysan5/raylib/blob/master/src/external/rlsw.h)
      - Multiple **Texture** formats supported, including **compressed formats** (DXT, ETC, ASTC)
      - Multiple **Fonts** formats supported (TTF, OTF, FNT, BDF, sprite fonts)
      - **Full 3D support**, including 3D Shapes, Models, Billboards, Heightmaps and more!
      - Flexible Materials system, supporting classic maps and **PBR maps**
      - **Animated 3D models** supported (skeletal bones animation, GPU-skinning) (IQM, M3D, glTF)
      - Shaders support, including model shaders and **postprocessing** shaders
      - **Powerful math module** for Vector, Matrix and Quaternion operations: [raymath](https://github.com/raysan5/raylib/blob/master/src/raymath.h)
      - Audio loading and playing with streaming support (WAV, QOA, OGG, MP3, FLAC, XM, MOD)
      - **VR stereo rendering** support with configurable HMD device parameters
      - Huge examples collection with [+220 code examples](https://github.com/raysan5/raylib/tree/master/examples)!
      - Bindings to [+70 programming languages](https://github.com/raysan5/raylib/blob/master/BINDINGS.md)!
      - **Free and open source**
    
    limitations
    -----------
    
    raylib presents some limitations by design for code simplicity. Some forks, alternatives, and samples are available to overcome most of them but it's up to the users to modify the library for their specific needs.
    
      - Single window with single OpenGL context by default, no multi-window support
      - Window resize and move stops the rendering loop on platforms supporting a window
      - `RenderTextures` are flipped vertically, as provided by OpenGL, it's up to the user to draw them flipped to the screen
      - Font rasterization has lower quality than alternatives like `Freetype2`, `HarfBuzz` or `Slug`
      - Text drawing does not support RTL, ligatures or emojis
    
    basic example
    --------------
    This is a basic raylib example, it creates a window and draws the text `"Congrats! You created your first window!"` in the middle of the screen. Check this example [running live on web here](https://www.raylib.com/examples/core/loader.html?name=core_basic_window).
    ```c
    #include "raylib.h"
    
    int main(void)
    {
        InitWindow(800, 450, "raylib example - basic window");
    
        while (!WindowShouldClose())
        {
            BeginDrawing();
                ClearBackground(RAYWHITE);
                DrawText("Congrats! You created your first window!", 190, 200, 20, LIGHTGRAY);
            EndDrawing();
        }
    
        CloseWindow();
    
        return 0;
    }
    ```
    
    build and installation
    ----------------------
    
    raylib binary releases for Windows, Linux, macOS, Android and HTML5 are available at the [Github Releases page](https://github.com/raysan5/raylib/releases).
    
    raylib is also available via multiple package managers on multiple OS distributions.
    
    #### Installing and building raylib on multiple platforms
    
    [raylib Wiki](https://github.com/raysan5/raylib/wiki#development-platforms) contains detailed instructions on building and usage on multiple platforms.
    
     - [Working on Windows](https://github.com/raysan5/raylib/wiki/Working-on-Windows)
     - [Working on macOS](https://github.com/raysan5/raylib/wiki/Working-on-macOS)
     - [Working on GNU Linux](https://github.com/raysan5/raylib/wiki/Working-on-GNU-Linux)
     - [Working on Chrome OS](https://github.com/raysan5/raylib/wiki/Working-on-Chrome-OS)
     - [Working on FreeBSD](https://github.com/raysan5/raylib/wiki/Working-on-FreeBSD)
     - [Working on Raspberry Pi](https://github.com/raysan5/raylib/wiki/Working-on-Raspberry-Pi)
     - [Working for Android](https://github.com/raysan5/raylib/wiki/Working-for-Android)
     - [Working for Web (HTML5)](https://github.com/raysan5/raylib/wiki/Working-for-Web-(HTML5))
     - [Working anywhere with CMake](https://github.com/raysan5/raylib/wiki/Working-with-CMake)
    
    *Note that the Wiki is open to edits, if you find some issues while building raylib for your target platform, feel free to edit the Wiki or open an issue related to it.*
    
    #### Setup raylib with multiple IDEs
    
    raylib has been developed on Windows platform using [Notepad++](https://notepad-plus-plus.org/) and [MinGW GCC](https://www.mingw-w64.org/) compiler but it can be used with other IDEs on multiple platforms.
    
    [Projects directory](https://github.com/raysan5/raylib/tree/master/projects) contains several ready-to-use **project templates** to build raylib and code examples with multiple IDEs.
    
    *Note that there are lots of IDEs supported, some of the provided templates could require some review, so please, if you find some issue with a template or you think they could be improved, feel free to send a PR or open a related issue.*
    
    learning and docs
    ------------------
    
    raylib is designed to be learned using [the examples](https://github.com/raysan5/raylib/tree/master/examples) as the main reference. There is no standard API documentation but there is a [**cheatsheet**](https://www.raylib.com/cheatsheet/cheatsheet.html) containing all the functions available in the library with a short description of each one; input parameters and result value names should be intuitive enough to understand how each function works.
    
    Some additional documentation about raylib design can be found in [raylib GitHub Wiki](https://github.com/raysan5/raylib/wiki). Here are the relevant links:
    
     - [raylib cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html)
     - [raylib architecture](https://github.com/raysan5/raylib/wiki/raylib-architecture)
     - [raylib library design](https://github.com/raysan5/raylib/wiki)
     - [raylib examples collection](https://github.com/raysan5/raylib/tree/master/examples)
     - [raylib games collection](https://github.com/raysan5/raylib-games)
    
    
    contact and networks
    ---------------------
    
    raylib is present in several networks and raylib community is growing everyday. If you are using raylib and enjoying it, feel free to join us in any of these networks. The most active network is our [Discord server](https://discord.gg/raylib)! :)
    
     - Webpage: [https://www.raylib.com](https://www.raylib.com)
     - Discord: [https://discord.gg/raylib](https://discord.gg/raylib)
     - X: [https://x.com/raysan5](https://x.com/raysan5)
     - BlueSky: [https://bsky.app/profile/raysan5](https://bsky.app/profile/raysan5.bsky.social)
     - Twitch:  [https://www.twitch.tv/raysan5](https://www.twitch.tv/raysan5)
     - Reddit:  [https://www.reddit.com/r/raylib](https://www.reddit.com/r/raylib)
     - Patreon: [https://www.patreon.com/raylib](https://www.patreon.com/raylib)
     - YouTube: [https://www.youtube.com/channel/raylib](https://www.youtube.com/c/raylib)
    
    contributors
    ------------
    
    <a href="https://github.com/raysan5/raylib/graphs/contributors">
      <img src="https://contrib.rocks/image?repo=raysan5/raylib&max=800&columns=24&anon=0" />
    </a>
    
    license
    -------
    
    raylib is licensed under an unmodified zlib/libpng license, which is an OSI-certified, BSD-like license that allows static linking with closed source software. Check [LICENSE](LICENSE) for further details.
    
    Name
    ----
    .gitignore
    editor.xml
    misc.xml
    modules.xml
    Snake.iml
    workspace.xml
    //
    // Created by Administrator on 2026/12/7.
    //
    
    #ifndef SNAKE_MAIN_H
    #define SNAKE_MAIN_H
    
    
    class main {
    };
    
    
    #endif //SNAKE_MAIN_H
    
    
    ✓ • 777ms

## Assistant

另外，当前配置只链接了 raylib，还缺少它使用的 Windows 系统库。我会先补上这一行；你需要在 CLion 中把工具链切换到 MinGW，然后清除 CMake 缓存重新构建。

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\CMakeLists.txt
    @@ -19,2 +19,2 @@
     # 让我们的程序使用 raylib
    -target_link_libraries(Snake PRIVATE raylib)
    \ No newline at end of file
    +target_link_libraries(Snake PRIVATE raylib opengl32 gdi32 winmm)

## Assistant

**主要原因是工具链不匹配：你正在用 Cygwin 编译器，链接的却是 MinGW 版本 raylib。**

日志中的这两处就是依据：

```text
编译器：x86_64-pc-cygwin
raylib：raylib-6.2_win64_mingw-w64
```

现在按下面顺序调整：

1. 打开 **Settings → Build, Execution, Deployment → Toolchains**。
2. 点击 **＋ → MinGW**，优先选择 CLion 自带的 **Bundled MinGW**，等待编译器识别完成。[官方工具链说明](https://www.jetbrains.com/help/clion/quick-tutorial-on-configuring-clion-on-windows.html)
3. 打开同级的 **CMake** 设置，将 **Debug 配置的 Toolchain** 改为刚才的 MinGW。仅添加工具链还不够，项目必须选用它。
4. 点击 **Apply → OK**。
5. 执行 **Tools → CMake → Reset Cache and Reload Project**，再重新构建。这会清除之前记录的 Cygwin 编译器配置。[官方缓存说明](https://www.jetbrains.com/help/clion/cmake.html)

另外，我已在你的 `CMakeLists.txt` 中补上 Windows 系统库：

```cmake
target_link_libraries(Snake PRIVATE raylib opengl32 gdi32 winmm)
```

**目前尚未验证构建成功，需要先完成 CLion 工具链切换。** 重新构建后，日志中的编译器应该来自 MinGW，不能再是 `/usr/bin/c++.exe` 对应的 Cygwin 编译器。如果还有报错，发新的日志即可。

## User

====================[ Build | Snake | Debug-MinGW64 ]===========================
"D:\CLion 2026.1.3\bin\cmake\win\x64\bin\cmake.exe" --build C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\cmake-build-debug-mingw64 --target Snake -j 10
[1/2] Building CXX object CMakeFiles/Snake.dir/main.cpp.obj
[2/2] Linking CXX executable Snake.exe
FAILED: [code=1] Snake.exe 
C:\Windows\system32\cmd.exe /C "cd . && D:\CLION2~1.3\bin\mingw\bin\G__~1.EXE -g  CMakeFiles/Snake.dir/main.cpp.obj -o Snake.exe -Wl,--out-implib,libSnake.dll.a -Wl,--major-image-version,0,--minor-image-version,0 -LC:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib -lraylib  -lopengl32  -lgdi32  -lwinmm  -lkernel32 -luser32 -lgdi32 -lwinspool -lshell32 -lole32 -loleaut32 -luuid -lcomdlg32 -ladvapi32 && cd ."
D:\CLion 2026.1.3\bin\mingw\bin/ld.exe: C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x22148): undefined reference to `stat64i32'
D:\CLion 2026.1.3\bin\mingw\bin/ld.exe: C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/raylib-6.2_win64_mingw-w64/lib/libraylib.a(rcore.o):rcore.c:(.text+0x23f19): undefined reference to `stat64i32'
collect2.exe: error: ld returned 1 exit status
ninja: build stopped: subcommand failed.

## Assistant

工具链已经切换成功了。现在只剩 `stat64i32`，说明下载的 raylib 预编译库与当前 MinGW 的运行库仍有兼容问题。我先检查本地是否带有源码；用同一套编译器编译 raylib 和游戏，可以避免这种不匹配。

## Activity

    $ Get-Content CMakeLists.txt; Get-ChildItem raylib-6.2_win64_mingw-w64; Get-ChildItem 'D:\CLion 2026.1.3\bin\mingw\bin' -Filter '*gcc*' | Select-Object Name; rg --files -g AGENTS.md -g rcore.c -g raylib.h -g CMakeLists.txt -g '*.zip' -g '*.gz'
    
    cmake_minimum_required(VERSION 3.24)
    project(Snake LANGUAGES C CXX)
    
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    
    include(FetchContent)
    
    # 涓嶇紪璇?raylib 鑷甫鐨勭ず渚?
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    
    include_directories("raylib-6.2_win64_mingw-w64/include")
    link_directories("raylib-6.2_win64_mingw-w64/lib")
    
    add_executable(Snake main.cpp
            main.h)
    
    # 璁╂垜浠殑绋嬪簭浣跨敤 raylib
    target_link_libraries(Snake PRIVATE raylib opengl32 gdi32 winmm)
    
    
        目录: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\raylib-6.2_win64_mingw-w64
    
    
    Mode                 LastWriteTime         Length Name
    ----                 -------------         ------ ----
    d-----         2026/12/7     14:59                include
    d-----         2026/12/7     14:59                lib
    -a----        2026/10/16      0:19         261661 CHANGELOG
    -a----        2026/10/16      0:19            893 LICENSE
    -a----        2026/10/16      0:19          11263 README.md
    
    Name : gcc-ar.exe
    
    
    Name : gcc-nm.exe
    
    
    Name : gcc-ranlib.exe
    
    
    Name : gcc.exe
    
    
    Name : libgcc_s_seh-1.dll
    
    raylib-6.2_win64_mingw-w64\include\raylib.h
    CMakeLists.txt
    
    
    ✓ • 1.57s

## Activity

    Opened https://github.com/raysan5/raylib/releases

## Activity

    $ Get-Content cmake-build-debug-mingw64/CMakeCache.txt | Select-String 'CMAKE_(C_COMPILER:|CXX_COMPILER:|MAKE_PROGRAM:|GENERATOR:)'; Get-ChildItem 'D:\CLion 2026.1.3\bin\ninja\win\x64' -ErrorAction SilentlyContinue
    
    CMAKE_CXX_COMPILER:FILEPATH=D:/CLion 2026.1.3/bin/mingw/bin/g++.exe
    CMAKE_C_COMPILER:FILEPATH=D:/CLion 2026.1.3/bin/mingw/bin/gcc.exe
    CMAKE_MAKE_PROGRAM:FILEPATH=D:/CLion 2026.1.3/bin/ninja/win/x64/ninja.exe
    CMAKE_GENERATOR:INTERNAL=Ninja
    
    LastWriteTime : 2026/6/9 2:44:12
    Length        : 614240
    Name          : ninja.exe
    
    
    
    ✓ • 640ms

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\CMakeLists.txt
    @@ -12,4 +12,8 @@
     
    -include_directories("raylib-6.2_win64_mingw-w64/include")
    -link_directories("raylib-6.2_win64_mingw-w64/lib")
    +FetchContent_Declare(
    +    raylib
    +    URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
    +    DOWNLOAD_EXTRACT_TIMESTAMP OFF
    +)
    +FetchContent_MakeAvailable(raylib)
     
    @@ -19,2 +23,2 @@
     # 让我们的程序使用 raylib
    -target_link_libraries(Snake PRIVATE raylib opengl32 gdi32 winmm)
    +target_link_libraries(Snake PRIVATE raylib)

## Activity

    $ & 'D:\CLion 2026.1.3\bin\cmake\win\x64\bin\cmake.exe' -S . -B cmake-build-debug-mingw64
    -- Configuring done (0.1s)
    CMake Error:
      Running
    
       'D:/CLION2~1.3/bin/ninja/win/x64/ninja.exe' '-C' 'C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/cmake-build-debug-mingw64/_deps/raylib-subbuild' '-t' 'recompact'
    
      failed with:
    
       ninja: error: failed recompaction: Permission denied
    
    
    
    CMake Error:
      Running
    
       'D:/CLION2~1.3/bin/ninja/win/x64/ninja.exe' '-C' 'C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/cmake-build-debug-mingw64/_deps/raylib-subbuild' '-t' 'restat' 'build.ninja' 'C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/cmake-build-debug-mingw64/_deps/raylib-subbuild/cmake_install.cmake'
    
      failed with:
    
       ninja: error: failed recompaction: Permission denied
    
    
    
    -- Generating done (0.0s)
    CMake Generate step failed.  Build files cannot be regenerated correctly.
    
    CMake Error at D:/CLion 2026.1.3/bin/cmake/win/x64/share/cmake-4.2/Modules/FetchContent.cmake:1916 (message):
      CMake step for raylib failed: 1
    Call Stack (most recent call first):
      D:/CLion 2026.1.3/bin/cmake/win/x64/share/cmake-4.2/Modules/FetchContent.cmake:1619 (__FetchContent_populateSubbuild)
      D:/CLion 2026.1.3/bin/cmake/win/x64/share/cmake-4.2/Modules/FetchContent.cmake:2155:EVAL:2 (__FetchContent_doPopulation)
      D:/CLion 2026.1.3/bin/cmake/win/x64/share/cmake-4.2/Modules/FetchContent.cmake:2155 (cmake_language)
      D:/CLion 2026.1.3/bin/cmake/win/x64/share/cmake-4.2/Modules/FetchContent.cmake:2394 (__FetchContent_Populate)
      CMakeLists.txt:18 (FetchContent_MakeAvailable)
    
    
    -- Configuring incomplete, errors occurred!
    ✗ (1) • 487ms

## Assistant

**这次已经正确使用 MinGW 了。** 剩下的 `stat64i32` 错误说明：下载的 raylib 预编译库与 CLion 自带的 MinGW 仍有运行库兼容问题。

解决办法是：**用 CLion 的同一套编译器，同时编译 raylib 和你的游戏。**

我已修改 [CMakeLists.txt](/C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/CMakeLists.txt)，移除了手动指定预编译库的配置，改为自动下载并编译 raylib 6.2 源码。这也是 [raylib 官方模板](https://github.com/raysan5/raylib-game-template/blob/main/CMakeLists.txt)采用的接入方式。

你现在操作：

1. 保持当前的 **Debug-MinGW64** 工具链。
2. 点击 **Tools → CMake → Reset Cache and Reload Project**。
3. 等待下载和配置完成，再运行 `Snake`。第一次会编译 raylib，构建步骤会比之前多。

我在这里尝试验证时，构建目录中的 Ninja 缓存操作报了 `Permission denied`，所以**尚未验证构建成功**。如果你也遇到这个错误，在 CMake 设置里把 **Build directory** 改为新的 `cmake-build-raylib`，再重新加载即可。

## User

算了，我还是用VScode

## Assistant

可以，换成 VS Code。我们继续用现有的 MinGW 编译器，并让 raylib 从源码编译；这样能处理刚才的库兼容问题。我先检查项目，准备 VS Code 的构建配置。

## Activity

    $ Get-Content CMakeLists.txt; Get-ChildItem .vscode -ErrorAction SilentlyContinue; Get-Command code -ErrorAction SilentlyContinue | Select-Object Source; Test-Path 'D:\CLion 2026.1.3\bin\mingw\bin\g++.exe'
    
    cmake_minimum_required(VERSION 3.24)
    project(Snake LANGUAGES C CXX)
    
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    
    include(FetchContent)
    
    # 涓嶇紪璇?raylib 鑷甫鐨勭ず渚?
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    
    FetchContent_Declare(
        raylib
        URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
        DOWNLOAD_EXTRACT_TIMESTAMP OFF
    )
    FetchContent_MakeAvailable(raylib)
    
    add_executable(Snake main.cpp
            main.h)
    
    # 璁╂垜浠殑绋嬪簭浣跨敤 raylib
    target_link_libraries(Snake PRIVATE raylib)
    
    Source
    ------
    D:\Microsoft VS Code\bin\code.cmd
    True
    
    
    ✓ • 1.48s

## Activity

    Searched the web for site.code.visualstudio.com docs cpp cmake quickstart CMake Tools kits MinGW

## Activity

    file changes: Completed · 3 changes
    Add: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\.vscode\cmake-kits.json
    [
        {
            "name": "MinGW (from CLion)",
            "compilers": {
                "C": "D:/CLion 2026.1.3/bin/mingw/bin/gcc.exe",
                "CXX": "D:/CLion 2026.1.3/bin/mingw/bin/g++.exe"
            },
            "environmentVariables": {
                "PATH": "D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
            }
        }
    ]
    Add: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\.vscode\extensions.json
    {
        "recommendations": [
            "ms-vscode.cpptools",
            "ms-vscode.cmake-tools"
        ]
    }
    Add: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\.vscode\settings.json
    {
        "cmake.cmakePath": "C:/Program Files/CMake/bin/cmake.exe",
        "cmake.useCMakePresets": "never",
        "cmake.generator": "Ninja",
        "cmake.buildDirectory": "${workspaceFolder}/build-vscode",
        "cmake.configureSettings": {
            "CMAKE_MAKE_PROGRAM": "D:/CLion 2026.1.3/bin/ninja/win/x64/ninja.exe",
            "CMAKE_EXPORT_COMPILE_COMMANDS": true
        },
        "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools"
    }

## Activity

    $ & 'D:\Microsoft VS Code\bin\code.cmd' --list-extensions
    [Error: EPERM: operation not permitted, mkdir 'c:\Users\Administrator\AppData\Roaming\Code\logs\20261207T153113'] {
      errno: -4048,
      code: 'EPERM',
      syscall: 'mkdir',
      path: 'c:\\Users\\Administrator\\AppData\\Roaming\\Code\\logs\\20261207T153113'
    }
    bowlerhatllc.vscode-as3mxml
    dotjoshjohnson.xml
    espressif.esp-idf-extension
    formulahendry.code-runner
    google.geminicodeassist
    ms-python.debugpy
    ms-python.python
    ms-python.vscode-pylance
    ms-python.vscode-python-envs
    ms-vscode-remote.remote-containers
    ms-vscode.cmake-tools
    ms-vscode.cpp-devtools
    ms-vscode.cpptools
    ms-vscode.cpptools-extension-pack
    ms-vscode.cpptools-themes
    redhat.vscode-xml
    ritwickdey.liveserver
    vue.volar
    wokwi.wokwi-vscode
    ✓ • 662ms

## Assistant

VS Code 已经安装了所需的 C/C++ 和 CMake Tools 扩展，我也准备好了项目配置。新构建目录中的编译器检测已通过，目前正在等待 raylib 源码下载完成。

## Activity

    $ $env:PATH = 'D:\CLion 2026.1.3\bin\mingw\bin;' + $env:PATH
        & 'C:\Program Files\CMake\bin\cmake.exe' -S . -B build-vscode -G Ninja '-DCMAKE_MAKE_PROGRAM=D:/CLion 2026.1.3/bin/ninja/win/x64/ninja.exe' '-DCMAKE_C_COMPILER=D:/CLion 2026.1.3/bin/mingw/bin/gcc.exe' '-DCMAKE_CXX_COMPILER=D:/CLion 2026.1.3/bin/mingw/bin/g++.exe' -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
    -- The C compiler identification is GNU 13.1.0
    -- The CXX compiler identification is GNU 13.1.0
    -- Detecting C compiler ABI info
    -- Detecting C compiler ABI info - done
    -- Check for working C compiler: D:/CLion 2026.1.3/bin/mingw/bin/gcc.exe - skipped
    -- Detecting C compile features
    -- Detecting C compile features - done
    -- Detecting CXX compiler ABI info
    -- Detecting CXX compiler ABI info - done
    -- Check for working CXX compiler: D:/CLion 2026.1.3/bin/mingw/bin/g++.exe - skipped
    -- Detecting CXX compile features
    -- Detecting CXX compile features - done
    ✗ (1) • 1m 19s

## Assistant

可以，**我们改用 VS Code**。我已准备好项目配置，你的 C/C++ 和 CMake Tools 扩展也已经安装好了。

现在按这个顺序操作：

1. 在 VS Code 中选择 **文件 → 打开文件夹**，打开当前 `Snake` 文件夹。
2. 按 `Ctrl + Shift + P`，执行 **CMake: Select a Kit**，选择 **MinGW (from CLion)**。
3. 执行 **CMake: Configure**，等待 raylib 下载和配置完成。
4. 执行 **CMake: Build**。
5. 构建成功后，执行 **CMake: Run Without Debugging**。

先用 CMake 命令构建整个项目，**不要点 Code Runner 的“运行代码”按钮**，它可能只编译 `main.cpp`，遗漏 raylib 的链接配置。

目前继续借用 CLion 目录里的 MinGW 和 Ninja，暂时保留 CLion。换编辑器后，仍需要用源码编译 raylib 来解决之前的兼容问题。

**验证情况：编译器检测已通过；源码下载长时间未完成，我已停止本次验证，尚未构建成功。** 你从第 1 步开始，配置时有新报错就发给我。

## User

Command'CMake:Select a kit' resulted in an error    No usable generator found.

## Assistant

这个错误表示 CMake Tools 没找到可用的构建工具。我检查一下刚才配置的 Ninja 路径，以及 VS Code 的工具链设置。

## Activity

    $ Get-Content .vscode/settings.json; Get-Content .vscode/cmake-kits.json; Test-Path 'D:\CLion 2026.1.3\bin\ninja\win\x64\ninja.exe'; Test-Path 'D:\CLion 2026.1.3\bin\mingw\bin\mingw32-make.exe'; & 'D:\CLion 2026.1.3\bin\ninja\win\x64\ninja.exe' --version
    {
        "cmake.cmakePath": "C:/Program Files/CMake/bin/cmake.exe",
        "cmake.useCMakePresets": "never",
        "cmake.generator": "Ninja",
        "cmake.buildDirectory": "${workspaceFolder}/build-vscode",
        "cmake.configureSettings": {
            "CMAKE_MAKE_PROGRAM": "D:/CLion 2026.1.3/bin/ninja/win/x64/ninja.exe",
            "CMAKE_EXPORT_COMPILE_COMMANDS": true
        },
        "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools"
    }
    [
        {
            "name": "MinGW (from CLion)",
            "compilers": {
                "C": "D:/CLion 2026.1.3/bin/mingw/bin/gcc.exe",
                "CXX": "D:/CLion 2026.1.3/bin/mingw/bin/g++.exe"
            },
            "environmentVariables": {
                "PATH": "D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
            }
        }
    ]
    True
    True
    1.13.2
    ✓ • 229ms

## Activity

    Searched the web for github microsoft vscode-cmake-tools "cmake.additionalCompilerSearchDirs" "cmake.environment" Ninja path generator, github microsoft vscode-cmake-tools "No usable generator" CMAKE_MAKE_PROGRAM

## Assistant

Ninja 文件存在，也能正常运行。是我之前的配置漏了一处：只给 CMake 指定了 Ninja 路径，没把它加入扩展查找工具时使用的 PATH。我会补上项目配置。

## Activity

    file changes: Completed · 2 changes
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\.vscode\cmake-kits.json
    @@ -8,3 +8,3 @@
             "environmentVariables": {
    -            "PATH": "D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
    +            "PATH": "D:/CLion 2026.1.3/bin/ninja/win/x64;D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
             }
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\.vscode\settings.json
    @@ -5,2 +5,5 @@
         "cmake.buildDirectory": "${workspaceFolder}/build-vscode",
    +    "cmake.environment": {
    +        "PATH": "D:/CLion 2026.1.3/bin/ninja/win/x64;D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
    +    },
         "cmake.configureSettings": {

## Activity

    $ $taskSettings = Get-Content .vscode/settings.json -Raw | ConvertFrom-Json
        $taskKit = Get-Content .vscode/cmake-kits.json -Raw | ConvertFrom-Json
        $env:PATH = $taskSettings.'cmake.environment'.PATH.Replace('${env:PATH}', $env:PATH)
        Get-Command ninja, gcc, g++ | Select-Object Name, Source
        ninja --version
    
    1.13.2
    Name      Source
    ----      ------
    ninja.exe D:/CLion 2026.1.3/bin/ninja/win/x64\ninja.exe
    gcc.exe   D:/CLion 2026.1.3/bin/mingw/bin\gcc.exe
    g++.exe   D:/CLion 2026.1.3/bin/mingw/bin\g++.exe
    
    
    ✓ • 813ms

## Assistant

这是我之前漏配了 **Ninja 的 PATH**，已修正。现在使用项目配置能找到 Ninja、gcc 和 g++，Ninja 运行检查也已通过。

你在 VS Code 中依次操作：

1. 按 `Ctrl + Shift + P`，执行 **Developer: Reload Window**。
2. 执行 **CMake: Select a Kit**，选择 **MinGW (from CLion)**。
3. 执行 **CMake: Delete Cache and Reconfigure**。

这次应该能通过构建工具检测，接着进入 raylib 下载和配置阶段。如果仍失败，请复制 **“输出 → CMake/Build”** 中的完整日志，我们根据具体错误继续处理。

## User

为什么一直在配置

## Assistant

我检查一下配置卡在哪一步，重点看 raylib 下载进度和 CMake 日志。

## Activity

    $ Get-Process cmake,ninja,curl -ErrorAction SilentlyContinue | Select-Object Id,ProcessName,CPU,StartTime; Get-ChildItem build-vscode/_deps -ErrorAction SilentlyContinue; rg --files build-vscode -g '*log*' -g '*stamp*' -g '*download*' -g CMakeCache.txt; Get-Content CMakeLists.txt
    
    build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\raylib-populate-stamp\download-raylib-populate.cmake
    build-vscode\_deps\raylib-subbuild\CMakeCache.txt
    build-vscode\_deps\raylib-subbuild\.ninja_log
       Id ProcessName      CPU StartTime
       -- -----------      --- ---------
     2380 cmake       0.046875 2026/12/7 16:36:45
     4544 cmake        0.15625 2026/12/7 14:46:24
    13340 cmake         0.0625 2026/12/7 14:46:24
    14840 cmake       0.015625 2026/12/7 16:36:45
    15164 cmake       0.015625 2026/12/7 16:38:55
    15584 cmake              0 2026/12/7 14:46:24
    19244 cmake       0.203125 2026/12/7 14:46:24
    19656 cmake         0.4375 2026/12/7 16:36:44
    19660 ninja              0 2026/12/7 16:36:45
    
    
    
    
    cmake_minimum_required(VERSION 3.24)
    project(Snake LANGUAGES C CXX)
    
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    
    include(FetchContent)
    
    # 涓嶇紪璇?raylib 鑷甫鐨勭ず渚?
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    
    FetchContent_Declare(
        raylib
        URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
        DOWNLOAD_EXTRACT_TIMESTAMP OFF
    )
    FetchContent_MakeAvailable(raylib)
    
    add_executable(Snake main.cpp
            main.h)
    
    # 璁╂垜浠殑绋嬪簭浣跨敤 raylib
    target_link_libraries(Snake PRIVATE raylib)
    
    
    ✓ • 713ms

## Activity

    $ Get-ChildItem build-vscode/_deps -Recurse -File | Select-Object FullName,Length,LastWriteTime | Format-Table -AutoSize; Get-CimInstance Win32_Process -Filter "name = 'cmake.exe' OR name = 'ninja.exe'" | Select-Object ProcessId,ParentProcessId,CommandLine | Format-List; Get-Content build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/raylib-populate-stamp/download-raylib-populate.cmake -TotalCount 90
    
    FullName
    --------
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\.ninja_lock
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\.ninja_log
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\build.ninja
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeCache.txt
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeLists.txt
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\cmake_install.cmake
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\cmake.check_cache
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\CMakeConfigureLog...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\InstallScripts.json
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\rules.ninja
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\TargetDirectories...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\4.4.2\CMakeSystem...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\raylib-populate.d...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\CMakeFiles\raylib-populate.d...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\6...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\src\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\tmp\r...
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\_deps\raylib-subbuild\raylib-populate-prefix\tmp\r...
    
    
    Get-CimInstance : 拒绝访问
    所在位置 行:2 字符: 121
    + ...  -AutoSize; Get-CimInstance Win32_Process -Filter "name = 'cmake.exe' ...
    +                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        + CategoryInfo          : PermissionDenied: (:) [Get-CimInstance], CimException
        + FullyQualifiedErrorId : HRESULT 0x80041003,Microsoft.Management.Infrastructure.CimCmdlets.GetCimInstanceCommand
    
    # Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
    # file LICENSE.rst or https://cmake.org/licensing for details.
    
    cmake_minimum_required(VERSION ${CMAKE_VERSION}) # this file comes with cmake
    
    function(check_file_hash has_hash hash_is_good)
      if("${has_hash}" STREQUAL "")
        message(FATAL_ERROR "has_hash Can't be empty")
      endif()
    
      if("${hash_is_good}" STREQUAL "")
        message(FATAL_ERROR "hash_is_good Can't be empty")
      endif()
    
      if("" STREQUAL "")
        # No check
        set("${has_hash}" FALSE PARENT_SCOPE)
        set("${hash_is_good}" FALSE PARENT_SCOPE)
        return()
      endif()
    
      set("${has_hash}" TRUE PARENT_SCOPE)
    
      message(VERBOSE "verifying file...
           file='C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz'")
    
      file("" "C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz" actual_value)
    
      if(NOT "${actual_value}" STREQUAL "")
        set("${hash_is_good}" FALSE PARENT_SCOPE)
        message(VERBOSE " hash of
        C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz
      does not match expected value
        expected: ''
          actual: '${actual_value}'")
      else()
        set("${hash_is_good}" TRUE PARENT_SCOPE)
      endif()
    endfunction()
    
    function(sleep_before_download attempt)
      if(attempt EQUAL 0)
        return()
      endif()
    
      if(attempt EQUAL 1)
        message(VERBOSE "Retrying...")
        return()
      endif()
    
      set(sleep_seconds 0)
    
      if(attempt EQUAL 2)
        set(sleep_seconds 5)
      elseif(attempt EQUAL 3)
        set(sleep_seconds 5)
      elseif(attempt EQUAL 4)
        set(sleep_seconds 15)
      elseif(attempt EQUAL 5)
        set(sleep_seconds 60)
      elseif(attempt EQUAL 6)
        set(sleep_seconds 90)
      elseif(attempt EQUAL 7)
        set(sleep_seconds 300)
      else()
        set(sleep_seconds 1200)
      endif()
    
      message(VERBOSE "Retry after ${sleep_seconds} seconds (attempt #${attempt}) ...")
    
      execute_process(COMMAND "${CMAKE_COMMAND}" -E sleep "${sleep_seconds}")
    endfunction()
    
    if(EXISTS "C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz")
      check_file_hash(has_hash hash_is_good)
      if(has_hash)
        if(hash_is_good)
          message(VERBOSE "File already exists and hash match (skip download):
      file='C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz'
      =''"
          )
          return()
        else()
          message(VERBOSE "File already exists but hash mismatch. Removing...")
          file(REMOVE "C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz")
        endif()
      else()
        message(VERBOSE "File already exists but no hash specified (use URL_HASH):
      file='C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz'
    Old file will be removed and new file downloaded from URL."
    ✓ • 729ms

## Activity

    $ Get-Item build-vscode/_deps/raylib-subbuild/raylib-populate-prefix/src/6.2.tar.gz | Select-Object Length,LastWriteTime; Get-ChildItem build-vscode/_deps/raylib-src -Force -ErrorAction SilentlyContinue | Select-Object -First 3 Name; curl.exe -I -L --connect-timeout 5 --max-time 12 https://codeload.github.com/raysan5/raylib/tar.gz/refs/tags/6.2
    
      % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                     Dload  Upload   Total   Spent    Left  Speed
    
    curl: (35) schannel: AcquireCredentialsHandle failed: SEC_E_NO_CREDENTIALS (0x8009030E) - ��ȫ����û�п��õ�ƾ֤
    Length LastWriteTime
    ------ -------------
         0 2026/12/7 16:38:34
    
    
    ✗ (1) • 847ms

## Assistant

找到了：raylib 的源码压缩包目前是 **0 字节**，源码目录也是空的，配置停在下载阶段。CMake 的下载脚本会反复重试，所以看起来一直在配置。我会加上下载超时，并支持使用手动下载的本地源码。

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\CMakeLists.txt
    @@ -12,8 +12,16 @@
     
    -FetchContent_Declare(
    -    raylib
    -    URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
    -    DOWNLOAD_EXTRACT_TIMESTAMP OFF
    -)
    -FetchContent_MakeAvailable(raylib)
    +if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/raylib-src/CMakeLists.txt")
    +    add_subdirectory(raylib-src)
    +else()
    +    message(STATUS "Downloading raylib source. For offline builds, extract it into raylib-src.")
    +    set(FETCHCONTENT_QUIET OFF)
    +    FetchContent_Declare(
    +        raylib
    +        URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
    +        DOWNLOAD_EXTRACT_TIMESTAMP OFF
    +        TIMEOUT 60
    +        INACTIVITY_TIMEOUT 15
    +    )
    +    FetchContent_MakeAvailable(raylib)
    +endif()
     

## Assistant

**卡在 raylib 源码下载了。** 我检查到下载文件还是 **0 字节**，源码目录也为空。CMake 会反复重试，所以 VS Code 一直显示“正在配置”。

我们改成手动下载源码，避免每次配置都等网络：

1. 先执行 **CMake: Stop**，停止当前配置。
2. 用浏览器打开 [raylib 6.2 源码下载](https://github.com/raysan5/raylib/archive/refs/tags/6.2.zip)。
3. 解压到项目目录，将解压后的 `raylib-6.2` 文件夹改名为 `raylib-src`，确认结构是：

```text
Snake/
├── CMakeLists.txt
├── main.cpp
└── raylib-src/
    ├── CMakeLists.txt
    └── src/
```

4. 执行 **CMake: Delete Cache and Reconfigure**，成功后再执行 **CMake: Build**。

我已经修改项目配置：**找到 `raylib-src` 就直接使用本地源码，跳过下载**。这里要下载源码 ZIP，之前那个 `win64_mingw-w64` 包是预编译库，不能替代源码。

## User

CMake: Build完成后呢？

## Assistant

构建成功后，就可以运行了：

1. 按 `Ctrl + Shift + P`。
2. 执行 **CMake: Run Without Debugging**（不调试直接运行）。
3. 如果让你选择运行目标，选 **Snake**。

正常情况下，你会看到一个 **640 × 480 的白底窗口，里面有一个绿色方块**。按 `Esc` 或点击关闭按钮可以退出。

也可以在 VS Code 的 PowerShell 终端中运行：

```powershell
.\build-vscode\Snake.exe
```

**看到绿色方块，就说明环境配置完成了。** 接下来我们再逐行理解这个程序，然后让方块随方向键移动。

## User

每次都要Ctrl+Shift+P吗？有没有更方便的方式？

## Assistant

有，可以用底部按钮或快捷键。我确认一下 CMake Tools 的默认快捷键。

## Activity

    Searched the web for site.github.com/microsoft/vscode-cmake-tools "shift+f5" "f7" launch

## Assistant

不用每次打开命令面板，**可以给“运行 Snake”设置一个快捷键**：

1. 按 `Ctrl + K`，松开后再按 `Ctrl + S`，打开键盘快捷方式。
2. 搜索 **CMake: Run Without Debugging**。
3. 点击它左侧的铅笔，按下你想用的快捷键，例如 `F6`，再按回车。
4. 搜索 **CMake: Build**，也可以为构建设置快捷键。

以后修改代码后：

**`Ctrl + S` 保存 → 构建 → `F6` 运行。**

你还可以点击 VS Code 左侧的 **CMake 图标**，在项目面板里使用构建和运行按钮。具体快捷键以你本机的绑定为准，可以自行修改。[CMake Tools 官方说明](https://github.com/microsoft/vscode-cmake-tools/blob/main/docs/how-to.md)

## User

好了，请继续

## Assistant

接下来让绿色方块随方向键移动。**这一步先练习坐标和键盘输入，还不用处理蛇身。**

打开 `main.cpp`，我们只改三处。

**1．在 `while` 循环前添加坐标变量**

```cpp
int x = 100;
int y = 100;
```

放在循环前，变量才能一直保存方块的位置；如果放在循环里面，每一轮都会重新变回 `100`。

**2．在循环内、`BeginDrawing()` 前处理键盘**

```cpp
if (IsKeyPressed(KEY_RIGHT)) {
    x += 20;
}

if (IsKeyPressed(KEY_LEFT)) {
    x -= 20;
}

if (IsKeyPressed(KEY_UP)) {
    y -= 20;
}

if (IsKeyPressed(KEY_DOWN)) {
    y += 20;
}
```

`IsKeyPressed()` 用来检测按键刚被按下的那一下，所以每按一次移动一格。

窗口的坐标规则是：**向右 `x` 增加，向下 `y` 增加**。因此向上移动要减小 `y`。

**3．把绘制语句中的固定位置换成变量**

原来：

```cpp
DrawRectangle(100, 100, 20, 20, GREEN);
```

改成：

```cpp
DrawRectangle(x, y, 20, 20, GREEN);
```

现在每轮循环的顺序就是：

```text
读取按键 → 修改坐标 → 清空画面 → 在新位置画方块
```

保存、构建、运行，再点击游戏窗口，用方向键试试。当前还没有边界限制，方块走出窗口后会看不见，可以按反方向移回来。

先完成这一步，再试着解释一下：**为什么 `ClearBackground()` 要放在循环里，每次绘制前都调用？**

## User

因为不放的话，出现移动轨迹以及屏闪

## Assistant

**“会留下移动轨迹”是对的**：旧位置的方块没有被擦掉，再画新位置，就会留下残影。

不过，**不清背景不一定会导致屏闪**。屏闪与绘制、缓冲和画面提交方式有关；这里清背景的主要作用是去掉上一帧的内容。

接下来，我们把“按一下走一步”改成**自动前进，方向键控制方向**，这样才更像贪吃蛇。

先在 `while` 循环前添加：

```cpp
int dx = 20;
int dy = 0;

float elapsed = 0.0f;
```

`dx`、`dy` 表示每次移动时，坐标分别变化多少。初始值 `(20, 0)` 就是向右走。

将原来的键盘处理替换为：

```cpp
if (IsKeyPressed(KEY_RIGHT)) {
    dx = 20;
    dy = 0;
}

if (IsKeyPressed(KEY_LEFT)) {
    dx = -20;
    dy = 0;
}

if (IsKeyPressed(KEY_UP)) {
    dx = 0;
    dy = -20;
}

if (IsKeyPressed(KEY_DOWN)) {
    dx = 0;
    dy = 20;
}
```

然后在键盘处理之后、`BeginDrawing()` 之前添加：

```cpp
elapsed += GetFrameTime();

if (elapsed >= 0.15f) {
    x += dx;
    y += dy;
    elapsed -= 0.15f;
}
```

`GetFrameTime()` 返回上一帧经过的秒数。我们把时间累积起来，**每经过约 `0.15` 秒移动一格**，而画面仍然按原来的帧率刷新。

保存、构建、运行，你应该能看到方块自动向右走，按方向键后改变行进方向。

想一想：**如果向上时只写 `dy = -20;`，忘了写 `dx = 0;`，原本向右移动的方块会怎么走？**

## User

会往右上移动

## Assistant

对，**`dx = 20` 和 `dy = -20` 同时生效，就会往右上移动**。

下一步，我们让这个方块变成一条有身体的蛇。这正好用上之前练习的结构体和数组。

把循环前的：

```cpp
int x = 100;
int y = 100;
```

替换为：

```cpp
struct Point {
    int x;
    int y;
};

Point snake[100] = {
    {100, 100},  // 蛇头
    {80, 100},
    {60, 100},
    {40, 100}   // 蛇尾
};

int length = 4;
```

数组容量是 `100`，但目前只使用前 `4` 个元素。

接着，把计时判断中的移动代码换成：

```cpp
if (elapsed >= 0.15f) {
    // 先移动身体：从蛇尾开始复制
    for (int i = length - 1; i > 0; i--) {
        snake[i] = snake[i - 1];
    }

    // 再移动蛇头
    snake[0].x += dx;
    snake[0].y += dy;

    elapsed -= 0.15f;
}
```

最后，把原来的 `DrawRectangle(x, y, ...)` 替换为：

```cpp
for (int i = 0; i < length; i++) {
    DrawRectangle(
        snake[i].x,
        snake[i].y,
        18,
        18,
        GREEN
    );
}
```

每格仍然相隔 `20` 像素，方块画成 `18 × 18`，这样各节之间会留一点空隙，便于观察。

运行后，你应该能看到 **4 个方块组成的蛇，转弯时身体会依次跟随**。目前先避免直接按反方向，下一步我们再限制掉头。

这里再确认一下：**为什么身体循环要从 `length - 1` 开始，向前复制？**

## User

向前复制，才能避免蛇头的位置被覆盖掉。

## Assistant

接近了，关键是：**避免身体的旧位置被提前覆盖**。蛇头不会被这个循环覆盖，因为循环只修改 `snake[1]` 到 `snake[length - 1]`。

例如从前往后复制：

```cpp
snake[1] = snake[0];
snake[2] = snake[1];
```

第二句读到的 `snake[1]` 已经被第一句改过了，结果两节身体都复制成了蛇头的位置。

从尾部开始就能保留需要的旧数据：

```cpp
snake[3] = snake[2];
snake[2] = snake[1];
snake[1] = snake[0];
```

接下来加上**禁止直接掉头**。不过现在每次移动前可能收到多次按键，我们先做一个简单可靠的限制：**每移动一格，最多接受一次转向。**

在循环前添加：

```cpp
bool turned = false;
```

将方向键处理替换为：

```cpp
if (!turned) {
    if (IsKeyPressed(KEY_RIGHT) && dx == 0) {
        dx = 20;
        dy = 0;
        turned = true;
    }
    else if (IsKeyPressed(KEY_LEFT) && dx == 0) {
        dx = -20;
        dy = 0;
        turned = true;
    }
    else if (IsKeyPressed(KEY_UP) && dy == 0) {
        dx = 0;
        dy = -20;
        turned = true;
    }
    else if (IsKeyPressed(KEY_DOWN) && dy == 0) {
        dx = 0;
        dy = 20;
        turned = true;
    }
}
```

最后，在移动蛇头之后添加：

```cpp
turned = false;
```

`bool` 是 C++ 的布尔类型，只保存 `true`（真）或 `false`（假）；`!turned` 表示“还没有转向”。

这里 `dx == 0` 表示蛇正在竖直移动，因此可以转向左或右；同理，`dy == 0` 时才允许转向上或下。

运行测试一下：**向右走时按左键，蛇应该继续向右；按上键则可以向上转弯。**

## User

请继续

## Assistant

接下来加上**撞墙后停止移动**。先完成这一种碰撞，之后再处理撞到自己。

窗口是 `640 × 480`，每格 `20` 像素，所以蛇头的合法坐标是：

```text
x：0～620
y：0～460
```

**1．在 `while` 循环前添加游戏结束标记**

```cpp
bool gameOver = false;
```

**2．给方向键处理加上限制**

把：

```cpp
if (!turned) {
```

改成：

```cpp
if (!gameOver && !turned) {
```

`&&` 表示“并且”：游戏没结束，并且本步还没有转向，才接受方向键。

**3．只在游戏进行时累计移动时间**

把原来的：

```cpp
elapsed += GetFrameTime();

if (elapsed >= 0.15f) {
```

改成：

```cpp
if (!gameOver) {
    elapsed += GetFrameTime();
}

if (!gameOver && elapsed >= 0.15f) {
```

身体跟随和蛇头移动的代码继续保留。在蛇头移动后，添加：

```cpp
if (snake[0].x < 0 || snake[0].x >= 640 ||
    snake[0].y < 0 || snake[0].y >= 480) {
    gameOver = true;
}
```

这样蛇头一旦越界，就会把 `gameOver` 设为 `true`，后续不再移动。

**4．在 `EndDrawing()` 前显示提示**

```cpp
if (gameOver) {
    DrawText("Game Over", 220, 200, 36, RED);
}
```

绘图循环仍然运行，所以撞墙后窗口会保留，并显示文字。此时蛇头已经走出窗口，看到剩余身体停在边缘是正常的。

保存、构建、运行，试着让蛇撞一次墙。

想一想：**为什么游戏结束后只停止移动，却不直接退出 `while` 循环？**

## User

因为要设计重新开启游戏

## Assistant

对，**保留循环，才能继续处理重开按键和显示结束画面**。如果直接退出循环，程序就会走到 `CloseWindow()`，把窗口关掉。

现在我们加上：**游戏结束后，按 `R` 重新开始。**

把下面代码放在 `while` 循环内、方向键处理之前：

```cpp
if (gameOver && IsKeyPressed(KEY_R)) {
    // 恢复蛇的长度和初始位置
    length = 4;

    for (int i = 0; i < length; i++) {
        snake[i].x = 100 - i * 20;
        snake[i].y = 100;
    }

    // 恢复向右移动
    dx = 20;
    dy = 0;

    // 重置计时和状态
    elapsed = 0.0f;
    turned = false;
    gameOver = false;
}
```

这里的：

```cpp
snake[i].x = 100 - i * 20;
```

会依次生成 `100、80、60、40`，也就是我们最初设置的蛇身横坐标。

再把结束提示改成：

```cpp
if (gameOver) {
    DrawText("Game Over", 220, 200, 36, RED);
    DrawText("Press R to restart", 210, 250, 20, DARKGRAY);
}
```

运行后测试：**撞墙 → 停止 → 按 `R` → 蛇回到初始位置，重新向右移动。**

注意，我们重置的不只是蛇的位置，还包括方向、计时和转向标记。以后加入食物、分数时，也需要在这里恢复它们。

你觉得：**如果重开时忘记把 `gameOver` 改回 `false`，会发生什么？**

## User

撞墙的蛇会回到初始位置，但是其不会自己动

## Assistant

对，**位置会恢复，但 `gameOver` 仍是 `true`，移动代码就不会执行。**

接下来加上**撞到自己也会结束游戏**。

找到移动蛇头的代码：

```cpp
snake[0].x += dx;
snake[0].y += dy;
```

在它后面添加下面的检查，与撞墙判断放在同一个移动步骤里：

```cpp
// 检查蛇头是否撞到身体
for (int i = 1; i < length; i++) {
    if (snake[0].x == snake[i].x &&
        snake[0].y == snake[i].y) {
        gameOver = true;
        break;
    }
}
```

这里有三个要点：

- 从 `i = 1` 开始，因为 `snake[0]` 是蛇头，不需要和自己比较。
- **横坐标和纵坐标都相等**，才表示占据了同一格。
- `break` 表示立即结束这个 `for` 循环，发现一次碰撞就够了。

保存、构建、运行。现在蛇只有 4 格长，可以先测试正常转弯是否仍然顺畅；等加入食物、让身体变长后，再测试绕回来撞到身体。

想一下：**如果把坐标判断中的 `&&` 换成 `||`，会出现什么问题？**

## User

会出现一开局就GameOver

## Assistant

对。初始蛇身都在同一行，`y` 相等，用 `||` 就会误判碰撞。

接下来加入**食物和分数**，先实现吃到食物加分，下一步再让蛇变长。

在 `while` 循环前添加：

```cpp
Point food = {200, 100};
int score = 0;
```

在蛇头移动后、碰撞检查之后添加：

```cpp
if (!gameOver &&
    snake[0].x == food.x &&
    snake[0].y == food.y) {
    score += 1;

    // 随机选择一个格子放食物
    food.x = GetRandomValue(0, 31) * 20;
    food.y = GetRandomValue(0, 23) * 20;
}
```

窗口横向有 `640 / 20 = 32` 格，格子编号是 `0～31`；纵向有 `24` 格，编号是 `0～23`。乘以 `20`，就得到绘图使用的像素坐标。

在绘图部分，`ClearBackground()` 后添加：

```cpp
DrawRectangle(food.x, food.y, 18, 18, RED);
```

在画完蛇之后添加：

```cpp
DrawText(TextFormat("Score: %d", score), 10, 10, 20, BLACK);
```

`TextFormat()` 的格式写法和你熟悉的 `printf()` 类似，这里会生成用于显示的分数字符串。

最后，在按 `R` 重开的代码里添加：

```cpp
food = {200, 100};
score = 0;
```

现在测试：**蛇碰到红色食物时，分数增加，食物换一个位置。**

这个版本的随机食物暂时可能出现在蛇身上，我们随后解决。先想一想：**为什么不能直接用 `GetRandomValue(0, 639)` 生成食物的横坐标？**

## User

因为食物会有概率刷到地图外

## Assistant

这里其实**不会刷到地图外**，因为 `0～639` 都在窗口横坐标范围内。问题是：**食物没有对齐格子。**

蛇头每次移动 `20` 像素，所以横坐标只能是：

```text
0、20、40、60……620
```

如果食物随机到了 `137`，蛇头的横坐标就永远不会等于它，导致吃不到。

所以我们先随机选择格子编号，再转换成像素坐标：

```cpp
food.x = GetRandomValue(0, 31) * 20;
```

例如抽到第 `7` 格，横坐标就是 `7 × 20 = 140`，蛇就能到达。

再确认一下：**如果每格改为 `16` 像素，窗口宽度仍是 `640`，生成食物横坐标的代码应该怎么写？**

## User

food.x = GetRandomValue(0, windowWidth / 16) * 16

## Assistant

思路对了，但上限需要 **减 `1`**：

```cpp
food.x = GetRandomValue(0, windowWidth / 16 - 1) * 16;
```

因为 `GetRandomValue()` **包含两个端点**。宽度 `640`、每格 `16`，共有 `40` 格，编号是 `0～39`。

你的写法可能抽到 `40`，得到 `x = 640`，这才会刷到窗口外。

我们顺便把格子大小定义成变量，避免以后到处修改数字：

```cpp
const int cellSize = 20;
const int windowWidth = 640;
const int windowHeight = 480;
```

`const` 表示这个变量初始化后不能再修改。食物坐标就可以写成：

```cpp
food.x = GetRandomValue(0, windowWidth / cellSize - 1) * cellSize;
food.y = GetRandomValue(0, windowHeight / cellSize - 1) * cellSize;
```

先保持 `cellSize = 20`，让它和现有移动步长一致。下一步我们处理**食物不能生成在蛇身上**：生成一个位置后，检查它是否与任意一节蛇身重合；如果重合，就重新生成。

你先试着写出检查部分，补全这个条件：

```cpp
bool onSnake = false;

for (int i = 0; i < length; i++) {
    if (/* 食物与第 i 节蛇身重合 */) {
        onSnake = true;
        break;
    }
}
```

## User

请继续

## Assistant

我们把“食物不能生成在蛇身上”补完整。**随机生成位置后检查，重合就重新生成，直到找到空位置。**

把吃到食物后原来的两行随机坐标代码替换为：

```cpp
bool onSnake;

do {
    food.x = GetRandomValue(0, windowWidth / cellSize - 1) * cellSize;
    food.y = GetRandomValue(0, windowHeight / cellSize - 1) * cellSize;

    onSnake = false;

    for (int i = 0; i < length; i++) {
        if (food.x == snake[i].x &&
            food.y == snake[i].y) {
            onSnake = true;
            break;
        }
    }
} while (onSnake);
```

`do ... while` 的意思是：**先执行一次，再判断是否重复。** 每次重新生成后，都要把 `onSnake` 重置为 `false`，然后检查全部蛇身。

接下来，让蛇吃到食物后**增长一节**。找到身体移动循环：

```cpp
for (int i = length - 1; i > 0; i--) {
    snake[i] = snake[i - 1];
}
```

在这个循环**前面**保存旧蛇尾的位置：

```cpp
Point oldTail = snake[length - 1];
```

然后在吃到食物的代码中，`score += 1;` 后面、生成新食物前面添加：

```cpp
if (length < 100) {
    snake[length] = oldTail;
    length += 1;
}
```

这里的顺序是：

```text
记住旧蛇尾 → 移动整条蛇 → 吃到食物 → 在旧蛇尾处补上一节
```

例如原来长度为 `4`，使用的是 `snake[0]～snake[3]`，新增一节就放在 `snake[4]`，然后把长度改成 `5`。

`length < 100` 是为了保护数组边界：目前数组只能容纳 `100` 节，到达上限后会继续加分，但不再增长。当前棋盘有 `768` 格，所以生成食物时始终存在空位置。

保存、构建、运行，测试这三个效果：

- 吃一次食物，分数加 `1`，身体多一节。
- 新食物不会出现在蛇身上。
- 按 `R` 重开后，长度恢复为 `4`，分数恢复为 `0`。

## User

请继续

## Assistant

现在基本玩法齐了。接下来先练习**把移动逻辑提取成函数**。以后键盘和 AI 都能调用它，不用各写一份移动代码。

我们这一步只整理代码，游戏行为保持一致。

**1．把 `Point` 的定义放到 `main()` 外面**

放在头文件引用之后：

```cpp
#include "raylib.h"

struct Point {
    int x;
    int y;
};
```

如果原来的 `Point` 定义在 `main()` 里面，就将它移出来，避免重复定义。这样下面的新函数也能使用这个类型。

**2．在 `main()` 前添加移动函数**

```cpp
void moveSnake(Point snake[], int length, int dx, int dy) {
    // 身体跟随
    for (int i = length - 1; i > 0; i--) {
        snake[i] = snake[i - 1];
    }

    // 移动蛇头
    snake[0].x += dx;
    snake[0].y += dy;
}
```

参数分别表示蛇身数组、当前长度、横向步长、纵向步长。

**3．在原来移动的位置调用函数**

找到计时判断里的这部分：

```cpp
Point oldTail = snake[length - 1];

for (int i = length - 1; i > 0; i--) {
    snake[i] = snake[i - 1];
}

snake[0].x += dx;
snake[0].y += dy;
```

替换为：

```cpp
Point oldTail = snake[length - 1];

moveSnake(snake, length, dx, dy);
```

后面的碰撞、吃食物、增长、计时重置等代码保留。`oldTail` 仍然要在移动前保存，增长时会用到。

这里有个和之前函数传参题相关的知识点：**数组参数不会复制整条蛇。** 在这个函数参数中，`Point snake[]` 实际上等价于 `Point* snake`，函数通过它修改的是原数组里的元素。

保存、构建、运行，确认移动和吃食物仍然正常。

思考一下：**如果在 `moveSnake()` 里面写 `length += 1;`，`main()` 中的 `length` 会跟着增加吗？**

## User

不会，会数组越界

## Assistant

**“不会”是对的，但 `length += 1;` 本身不会导致数组越界。**

这里要分开看两个参数：

```cpp
void moveSnake(Point snake[], int length, int dx, int dy)
```

- `length` 是传值，函数拿到的是副本。修改它不会改变 `main()` 中的长度。
- `snake` 指向原数组，所以修改 `snake[i]` 会改变实际的蛇身。

例如，在函数里：

```cpp
length += 1;       // 只修改局部的长度副本
snake[0].x += dx;  // 修改原数组里的蛇头
```

只有访问了数组范围之外的元素，才是越界。对于 `Point snake[100]`，合法下标是 `0～99`。

接下来，我们把**撞墙判断**也提取成函数。在 `main()` 前添加：

```cpp
bool isOutside(Point head, int width, int height) {
    return head.x < 0 || head.x >= width ||
           head.y < 0 || head.y >= height;
}
```

`bool` 返回值表示判断结果：越界返回 `true`，否则返回 `false`。

然后把原来的撞墙判断替换为：

```cpp
if (isOutside(snake[0], windowWidth, windowHeight)) {
    gameOver = true;
}
```

现在读起来就是：**如果蛇头在地图外，游戏结束。**

这里传入的 `head` 也是一份副本，不过我们只读取坐标，所以不影响判断。保存、构建后，测试四面墙是否仍然都能触发游戏结束。

## User

请继续

## Assistant

接下来提取**撞到自身的判断**。之后我们就能用函数判断一次移动是否安全，为 AI 做准备。

在 `main()` 前添加：

```cpp
bool hitsBody(const Point snake[], int length) {
    for (int i = 1; i < length; i++) {
        if (snake[0].x == snake[i].x &&
            snake[0].y == snake[i].y) {
            return true;
        }
    }

    return false;
}
```

这里有两个知识点：

- `const Point snake[]` 表示函数可以读取蛇身，但不能通过这个参数修改蛇身元素。
- `return true;` 会立即结束整个函数，所以不需要再写 `break`。

然后找到移动之后原来的自身碰撞检查：

```cpp
for (int i = 1; i < length; i++) {
    if (snake[0].x == snake[i].x &&
        snake[0].y == snake[i].y) {
        gameOver = true;
        break;
    }
}
```

把它替换为：

```cpp
if (hitsBody(snake, length)) {
    gameOver = true;
}
```

现在，撞墙和撞身体的判断还可以合起来写：

```cpp
if (isOutside(snake[0], windowWidth, windowHeight) ||
    hitsBody(snake, length)) {
    gameOver = true;
}
```

意思是：**撞墙或撞到身体，任意一种发生就结束游戏。** 用这一段替换原来的两段碰撞判断即可，位置仍然在蛇头移动之后、吃食物之前。

保存、构建、运行，确认碰撞和重开都正常。

想一想：**为什么函数末尾的 `return false;` 要放在 `for` 循环外面？如果放在循环内部、`if` 后面，会漏掉什么？**

## User

会漏掉一部分蛇身

## Assistant

对，**第一次比较没有碰撞就返回 `false`，后面的蛇身便不会检查了。** 所以只有检查完全部身体，才能确认没有碰撞。

接下来，把“生成食物”提取为函数。它需要修改食物坐标，这次我们学习 C++ 的**引用参数**。

在 `main()` 前添加：

```cpp
void spawnFood(Point& food, const Point snake[], int length,
               int width, int height, int cellSize) {
    bool onSnake;

    do {
        food.x = GetRandomValue(0, width / cellSize - 1) * cellSize;
        food.y = GetRandomValue(0, height / cellSize - 1) * cellSize;

        onSnake = false;

        for (int i = 0; i < length; i++) {
            if (food.x == snake[i].x &&
                food.y == snake[i].y) {
                onSnake = true;
                break;
            }
        }
    } while (onSnake);
}
```

这里最值得注意的是：

```cpp
Point& food
```

`&` 在这个参数声明中表示**引用**。你可以把它理解为原变量的另一个名字：在函数里修改 `food`，就会修改调用者的食物坐标。

对比一下：

```cpp
void example(Point food);   // 得到副本
void example(Point& food);  // 可以修改原变量
```

然后，找到吃到食物后那一整段 `do ... while`，替换成：

```cpp
spawnFood(food, snake, length,
          windowWidth, windowHeight, cellSize);
```

这样，吃到食物的处理就更清楚了：

```cpp
if (!gameOver &&
    snake[0].x == food.x &&
    snake[0].y == food.y) {
    score += 1;

    if (length < 100) {
        snake[length] = oldTail;
        length += 1;
    }

    spawnFood(food, snake, length,
              windowWidth, windowHeight, cellSize);
}
```

先保存、构建，确认吃食物仍然正常。

这里有个限制：这个函数要求棋盘上还有空格。当前蛇最多 `100` 节，棋盘有 `768` 格，所以能够满足；以后允许填满棋盘时，我们再补上胜利判断。

小练习：**如果要让一个函数直接修改 `main()` 里的长度，参数应该写 `int length`，还是 `int& length`？**

## User

int& length

## Assistant

对，**`int& length` 能让函数修改调用者的长度变量**。

接下来，我们把**重开游戏**提取成函数。以后 AI 每结束一局，也需要调用它开始下一局。

在 `main()` 前、`spawnFood()` 后添加：

```cpp
void resetGame(Point snake[], int& length, Point& food,
               int& score, int& dx, int& dy,
               float& elapsed, bool& turned, bool& gameOver,
               int width, int height, int cellSize) {
    length = 4;

    for (int i = 0; i < length; i++) {
        snake[i].x = (5 - i) * cellSize;
        snake[i].y = 5 * cellSize;
    }

    dx = cellSize;
    dy = 0;

    score = 0;
    elapsed = 0.0f;
    turned = false;
    gameOver = false;

    spawnFood(food, snake, length, width, height, cellSize);
}
```

这里需要修改的普通变量都用了引用，例如 `int& score`、`bool& gameOver`。蛇身数组继续通过数组参数修改。

然后，把原来按 `R` 重开时的一大段重置代码，替换成：

```cpp
if (gameOver && IsKeyPressed(KEY_R)) {
    resetGame(snake, length, food,
              score, dx, dy,
              elapsed, turned, gameOver,
              windowWidth, windowHeight, cellSize);
}
```

为了让**第一次开始和重开使用相同的初始化规则**，在 `main()` 中所有这些变量声明完成后、`while` 循环之前，也调用一次：

```cpp
resetGame(snake, length, food,
          score, dx, dy,
          elapsed, turned, gameOver,
          windowWidth, windowHeight, cellSize);
```

运行后检查：

- 开局时食物出现在随机空格。
- 吃食物能加分和增长。
- 死亡后按 `R`，分数、长度、方向都恢复初始状态。

这个函数的参数已经比较多了。下一步我们会用你熟悉的**结构体把游戏状态集中保存**，让重开和移动接口更简洁，也方便之后接入 AI。

## User

请继续

## Assistant

现在把蛇身、食物、分数等放进同一个结构体。**它们共同描述“游戏当前是什么状态”。**

这次改动稍多，我们先只整理数据和重开函数。

**1．在 `Point` 定义后添加：**

```cpp
struct GameState {
    Point snake[100];
    int length;

    Point food;
    int score;

    int dx;
    int dy;

    float elapsed;
    bool turned;
    bool gameOver;
};
```

结构体里也能包含数组和其他结构体，所以 `GameState` 可以保存整局游戏的数据。

**2．简化重开函数**

把原来的 `resetGame()` 整个替换为：

```cpp
void resetGame(GameState& game,
               int width, int height, int cellSize) {
    game.length = 4;

    for (int i = 0; i < game.length; i++) {
        game.snake[i].x = (5 - i) * cellSize;
        game.snake[i].y = 5 * cellSize;
    }

    game.dx = cellSize;
    game.dy = 0;

    game.score = 0;
    game.elapsed = 0.0f;
    game.turned = false;
    game.gameOver = false;

    spawnFood(game.food, game.snake, game.length,
              width, height, cellSize);
}
```

`GameState& game` 表示直接修改传进来的游戏状态。

**3．在 `main()` 中创建一个游戏状态变量**

保留窗口尺寸和格子大小：

```cpp
const int cellSize = 20;
const int windowWidth = 640;
const int windowHeight = 480;
```

删除原来单独声明的 `snake`、`length`、`food`、`score`、`dx`、`dy`、`elapsed`、`turned`、`gameOver`，改成：

```cpp
GameState game{};

resetGame(game, windowWidth, windowHeight, cellSize);
```

`{}` 会将这里的成员初始化为零或 `false`，随后由 `resetGame()` 设置开局状态。

**4．修改 `main()` 内的变量访问**

原来直接使用的状态变量，都改为通过 `game` 访问：

| 原来 | 现在 |
|---|---|
| `snake` | `game.snake` |
| `length` | `game.length` |
| `food` | `game.food` |
| `score` | `game.score` |
| `dx`、`dy` | `game.dx`、`game.dy` |
| `elapsed` | `game.elapsed` |
| `turned` | `game.turned` |
| `gameOver` | `game.gameOver` |

例如，移动代码变成：

```cpp
Point oldTail = game.snake[game.length - 1];

moveSnake(game.snake, game.length, game.dx, game.dy);
```

重开代码变成：

```cpp
if (game.gameOver && IsKeyPressed(KEY_R)) {
    resetGame(game, windowWidth, windowHeight, cellSize);
}
```

**只修改 `main()` 中的访问，以及上面替换的 `resetGame()`；其他函数内部的参数名先保留。** 不要对整个文件直接执行全部替换。

保存、构建，确认玩法仍然正常。完成后，我们就能用一个 `game` 变量把当前游戏状态传给 AI。

## User

请继续

## Assistant

接下来，把**“游戏前进一步”提取成函数**。以后人玩时由计时器调用，AI 训练时也能直接调用它。

这个函数只负责：移动、碰撞、吃食物和增长。

**1．在 `main()` 前添加 `stepGame()`**

放在 `moveSnake()`、`isOutside()`、`hitsBody()`、`spawnFood()` 这些函数的后面：

```cpp
void stepGame(GameState& game,
              int width, int height, int cellSize) {
    if (game.gameOver) {
        return;
    }

    // 保存旧蛇尾，吃到食物时用于增长
    Point oldTail = game.snake[game.length - 1];

    moveSnake(game.snake, game.length, game.dx, game.dy);

    // 判断碰撞
    if (isOutside(game.snake[0], width, height) ||
        hitsBody(game.snake, game.length)) {
        game.gameOver = true;
        return;
    }

    // 判断是否吃到食物
    if (game.snake[0].x == game.food.x &&
        game.snake[0].y == game.food.y) {
        game.score += 1;

        if (game.length < 100) {
            game.snake[game.length] = oldTail;
            game.length += 1;
        }

        spawnFood(game.food, game.snake, game.length,
                  width, height, cellSize);
    }
}
```

这里的：

```cpp
return;
```

表示**立即结束函数**。`void` 函数不返回数值，所以后面不写表达式。撞墙后立即返回，就不会继续处理吃食物。

**2．简化 `main()` 中的计时代码**

将原来的计时判断及其中的移动、碰撞、吃食物代码，整体替换为：

```cpp
if (!game.gameOver) {
    game.elapsed += GetFrameTime();
}

if (!game.gameOver && game.elapsed >= 0.15f) {
    stepGame(game, windowWidth, windowHeight, cellSize);

    game.elapsed -= 0.15f;
    game.turned = false;
}
```

方向键处理、重开和绘图代码继续保留。注意把原来的移动逻辑删掉，避免调用函数后又移动一次。

现在分工就清楚了：

```text
main()       决定什么时候移动、读取键盘、显示画面
stepGame()   执行一步游戏规则
resetGame()  开始新的一局
```

**`stepGame()` 里没有等待时间，也没有绘图。** 这对训练很有用：以后 AI 可以连续执行很多步，不必每步都等 `0.15` 秒。

保存、构建，测试移动、吃食物、碰撞和重开是否正常。

想一想：**如果在同一轮循环里连续调用两次 `stepGame()`，中间不改变方向，蛇会移动几格？**

## User

会移动两格

## Assistant

对，**只要第一步没有死亡，就会移动两格**。如果第一步撞墙了，第二次调用会直接返回。

现在游戏已经有了 `resetGame()` 和 `stepGame()`，我们可以开始接入 AI 了。第一步是让 AI 通过动作控制蛇。

我们约定三个动作：**直走、左转、右转**。这里的左右都是相对于蛇头而言。

**1．在 `GameState` 定义后添加动作类型**

```cpp
enum class Action {
    Straight,
    TurnLeft,
    TurnRight
};
```

`enum class` 是 C++ 的枚举类型，用几个有名字的选项表示动作。例如：

```cpp
Action action = Action::TurnLeft;
```

**2．在 `main()` 前添加动作处理函数**

```cpp
void applyAction(GameState& game, Action action) {
    int oldDx = game.dx;
    int oldDy = game.dy;

    if (action == Action::TurnLeft) {
        game.dx = oldDy;
        game.dy = -oldDx;
    }
    else if (action == Action::TurnRight) {
        game.dx = -oldDy;
        game.dy = oldDx;
    }
}
```

直走时不需要改变方向，所以没有对应的处理分支。

例如蛇原本向右，方向是 `(20, 0)`：

| 动作 | 新方向 |
|---|---|
| 左转 | `(0, -20)`，朝上 |
| 右转 | `(0, 20)`，朝下 |

这里先保存 `oldDx`、`oldDy`，是为了让两个新坐标都根据**修改前的方向**计算。

**3．暂时用随机动作替代键盘**

先注释掉原来的方向键处理代码。然后将计时判断改成：

```cpp
if (!game.gameOver && game.elapsed >= 0.15f) {
    int choice = GetRandomValue(0, 2);

    Action action = Action::Straight;

    if (choice == 1) {
        action = Action::TurnLeft;
    }
    else if (choice == 2) {
        action = Action::TurnRight;
    }

    applyAction(game, action);
    stepGame(game, windowWidth, windowHeight, cellSize);

    game.elapsed -= 0.15f;
    game.turned = false;
}
```

运行后，蛇会自动随机转向。死亡后仍然按 `R` 重开。

**这还没有学习能力**，只是先验证 AI 能否通过动作接口控制游戏。下一步我们让它读取“前方是否危险”等信息，逐渐替换随机选择。

先算一下：**蛇朝上时，方向是 `(0, -20)`，执行右转后，`dx` 和 `dy` 分别是多少？**

## User

dx=20,dy=0

## Assistant

对，右转后是 `(20, 0)`，蛇会朝右走。

下一步让 AI **观察附近的危险**。我们先写一个函数，判断采取某个动作后，下一格是否会发生碰撞。

在 `applyAction()`、`isOutside()` 后面，`main()` 前面添加：

```cpp
bool isDanger(const GameState& game, Action action,
              int width, int height) {
    // 复制状态，在副本上计算方向
    GameState next = game;

    applyAction(next, action);

    Point nextHead = {
        game.snake[0].x + next.dx,
        game.snake[0].y + next.dy
    };

    if (isOutside(nextHead, width, height)) {
        return true;
    }

    // 吃食物时尾巴保留，否则尾巴会移走
    bool willEat =
        nextHead.x == game.food.x &&
        nextHead.y == game.food.y;

    int end = willEat ? game.length : game.length - 1;

    for (int i = 1; i < end; i++) {
        if (nextHead.x == game.snake[i].x &&
            nextHead.y == game.snake[i].y) {
            return true;
        }
    }

    return false;
}
```

这里有两个新写法：

```cpp
const GameState& game
```

表示通过引用读取游戏状态，避免复制，而且不允许通过它修改状态。

```cpp
GameState next = game;
```

这句则是**主动复制一份状态**，所以修改 `next` 的方向不会影响正在玩的蛇。

尾巴需要特别处理：没有吃食物时，移动会让旧尾巴所在格空出来，因此可以进入那一格。当前函数按“吃到食物就增长”预测；长度达到 `100` 的上限时，它可能保守地将尾格判断为危险。

先验证判断结果。在绘图部分、`EndDrawing()` 前添加：

```cpp
bool danger = isDanger(
    game, Action::Straight, windowWidth, windowHeight
);

DrawText(
    danger ? "Ahead: DANGER" : "Ahead: SAFE",
    10, 35, 20,
    danger ? RED : DARKGREEN
);
```

现在你会看到“前方安全”或“前方危险”的提示。**先保留随机动作**，这一步只让 AI 获得观察能力，下一步再让它根据危险选择动作。

想一想：**为什么不直接调用 `applyAction(game, action)` 来预测方向，而要修改副本？**

## User

因为直接调用会直接修改game的状态

## Assistant

对，**预测动作时应该读取真实状态，修改副本**，否则还没决定怎么走，蛇的方向就已经变了。

现在让蛇根据危险选择动作：**优先直走，前方危险时再转弯。**

在 `main()` 前、`isDanger()` 后添加：

```cpp
Action chooseAction(const GameState& game,
                    int width, int height) {
    if (!isDanger(game, Action::Straight, width, height)) {
        return Action::Straight;
    }

    if (!isDanger(game, Action::TurnLeft, width, height)) {
        return Action::TurnLeft;
    }

    if (!isDanger(game, Action::TurnRight, width, height)) {
        return Action::TurnRight;
    }

    // 三个方向都危险，已经没有安全动作
    return Action::Straight;
}
```

然后，把计时判断中**随机生成动作**的部分替换为调用这个函数：

```cpp
if (!game.gameOver && game.elapsed >= 0.15f) {
    Action action = chooseAction(
        game, windowWidth, windowHeight
    );

    applyAction(game, action);
    stepGame(game, windowWidth, windowHeight, cellSize);

    game.elapsed -= 0.15f;
    game.turned = false;
}
```

保存、构建、运行。观察它是否会在墙前转弯。

**这是一种规则 AI，还没有经过训练。** 它的决策规则由我们直接写出来，适合作为后面训练结果的比较对象。它只考虑下一格安全，也没有主动寻找食物，因此可能一直绕圈；即使每一步暂时安全，也可能进入死胡同。

下一步训练时，我们会让 AI 根据奖励学习如何选择动作。先想一下：**如果只奖励“活着”，完全不奖励“吃食物”，AI 可能学出什么行为？**

## User

最优解来看，不吃食物活着的概率最大，所以它会一直不吃食物。

## Assistant

你抓住了关键：**如果只奖励存活，AI 可能学会绕圈，并尽量避免让身体变长。** 不过它不一定完全不吃食物，具体行为还取决于局面和奖励规则。

这就是训练中很重要的一点：**奖励要体现我们真正希望它完成的目标。**

我们先用一组简单奖励作为实验起点：

| 结果 | 奖励 |
|---|---:|
| 吃到食物 | `+10` |
| 死亡 | `-10` |
| 普通移动 | `-0.01` |

普通移动的小扣分，是为了让长期绕圈也有代价。这组数字后面可以通过实验调整。

现在让 `stepGame()` 返回本步奖励。

**1．把返回类型从 `void` 改为 `float`**

```cpp
float stepGame(GameState& game,
               int width, int height, int cellSize)
```

**2．修改函数中的返回值**

开头游戏已经结束时：

```cpp
if (game.gameOver) {
    return 0.0f;
}
```

发生碰撞时：

```cpp
if (isOutside(game.snake[0], width, height) ||
    hitsBody(game.snake, game.length)) {
    game.gameOver = true;
    return -10.0f;
}
```

吃到食物的分支中，保留加分、增长和生成食物的代码，在这个分支末尾添加：

```cpp
return 10.0f;
```

最后，在整个函数末尾、吃食物的 `if` 外面添加：

```cpp
return -0.01f;
```

这样每次调用都能得到一个奖励值。

**3．在 `main()` 中接收奖励**

把：

```cpp
stepGame(game, windowWidth, windowHeight, cellSize);
```

改成：

```cpp
float reward = stepGame(
    game, windowWidth, windowHeight, cellSize
);
```

这里的 `reward` 是本次移动的奖励，`game.score` 仍然表示吃了多少食物，两者用途不同。

**目前规则 AI 还不会使用这个奖励。** 下一步，我们开始做一个小型的 **Q-learning** 学习表，让奖励真正影响它之后的选择。

## User

请继续

## Assistant

现在开始做 **Q-learning**。先建立它的“记忆表”，暂时不改动作选择，分清每一步在做什么。

AI 会记录：

> 在某种局面下，选择某个动作，预计能获得多少累计奖励。

这个估计值叫 **Q 值**。它会通过练习不断更新。

我们先让 AI 观察 5 个信息：

| 信息 | 可能的值 |
|---|---|
| 直走是否危险 | 否 / 是 |
| 左转是否危险 | 否 / 是 |
| 右转是否危险 | 否 / 是 |
| 食物在前方还是后方 | 后 / 同一横线 / 前 |
| 食物在左侧还是右侧 | 左 / 同一纵线 / 右 |

后两项都**相对于蛇头朝向**判断。因此总共最多有：

```text
2 × 2 × 2 × 3 × 3 = 72 种状态
```

每种状态有 3 个动作，所以只需要 `72 × 3` 个数。

**1．先固定动作对应的编号**

将原来的枚举改为：

```cpp
enum class Action {
    Straight = 0,
    TurnLeft = 1,
    TurnRight = 2
};
```

**2．添加状态编码函数**

放在 `isDanger()` 后、`main()` 前：

```cpp
int getState(const GameState& game, int width, int height) {
    int straight = isDanger(
        game, Action::Straight, width, height
    );
    int left = isDanger(
        game, Action::TurnLeft, width, height
    );
    int right = isDanger(
        game, Action::TurnRight, width, height
    );

    int foodX = game.food.x - game.snake[0].x;
    int foodY = game.food.y - game.snake[0].y;

    // 食物在行进方向上的位置：正数为前，负数为后
    int forward = foodX * game.dx + foodY * game.dy;

    // 食物在右侧方向上的位置：正数为右，负数为左
    int sideways = foodX * (-game.dy) + foodY * game.dx;

    // 将负数、零、正数分别编码为 0、1、2
    int foodForward = 1;
    if (forward < 0) {
        foodForward = 0;
    }
    else if (forward > 0) {
        foodForward = 2;
    }

    int foodSide = 1;
    if (sideways < 0) {
        foodSide = 0;
    }
    else if (sideways > 0) {
        foodSide = 2;
    }

    return ((((straight * 2 + left) * 2 + right)
             * 3 + foodForward) * 3 + foodSide);
}
```

最后一行把这 5 项信息组合成 `0～71` 的编号。暂时不需要背下公式，可以理解成用不同进制的“数位”保存各项信息。

这里保存的是局面的简化信息；不同蛇身形状可能得到同一个编号，因此这个入门模型不会记住整个棋盘。

**3．在 `main()` 的 `while` 循环前创建记忆表**

```cpp
float qTable[72][3] = {};
```

这表示 72 行、3 列，初始值全部为 `0`。例如：

```cpp
qTable[5][1]
```

表示：**状态编号为 `5` 时，选择左转的 Q 值。**

现在先构建，确认这些代码没有编译错误。下一步我们会让 AI 根据这张表选择动作，并在每次移动后更新它。

先确认一个小问题：**`qTable[12][2]` 表示什么？**

## User

状态编号为12时，选择右转的Q值。

## Assistant

对！现在让 AI **根据 Q 表选择动作，并用奖励更新 Q 表**。

这一步完成后，它才真正开始学习。

**1．添加选择动作的函数**

放在 `main()` 前：

```cpp
Action chooseLearningAction(const float qTable[][3],
                            int state, float epsilon) {
    // 按一定概率随机探索
    if (GetRandomValue(0, 9999) < epsilon * 10000.0f) {
        return static_cast<Action>(GetRandomValue(0, 2));
    }

    // 否则选择 Q 值最大的动作
    int best = GetRandomValue(0, 2);

    for (int i = 0; i < 3; i++) {
        if (qTable[state][i] > qTable[state][best]) {
            best = i;
        }
    }

    return static_cast<Action>(best);
}
```

`epsilon` 是**随机探索的概率**，例如 `0.2f` 表示约有 20% 的机会随机行动。

`static_cast<Action>(2)` 是 C++ 的类型转换，这里把整数 `2` 转换为动作 `Action::TurnRight`。

**2．添加更新 Q 值的函数**

```cpp
void updateQ(float qTable[][3],
             int state, Action action, float reward,
             int nextState, bool done,
             float alpha, float gamma) {
    int actionIndex = static_cast<int>(action);

    float target = reward;

    if (!done) {
        float bestNext = qTable[nextState][0];

        for (int i = 1; i < 3; i++) {
            if (qTable[nextState][i] > bestNext) {
                bestNext = qTable[nextState][i];
            }
        }

        target += gamma * bestNext;
    }

    float& current = qTable[state][actionIndex];

    current += alpha * (target - current);
}
```

先理解最后一句就够了：

```cpp
current += alpha * (target - current);
```

意思是：**让原来的估计，朝这次得到的新估计靠近一点。**

两个参数的作用：

- `alpha`：学习率，控制每次修改多大。
- `gamma`：未来奖励的折扣，控制对后续收益的重视程度。

死亡时没有下一步收益，所以 `done` 为真时只使用当前奖励。

**3．在 `main()` 中设置参数**

放在 `qTable` 后、`while` 循环前：

```cpp
float epsilon = 0.2f;
const float alpha = 0.1f;
const float gamma = 0.95f;
```

这些只是第一组实验参数。

**4．替换原来的计时移动代码**

```cpp
if (!game.gameOver && game.elapsed >= 0.15f) {
    // 行动前观察状态
    int state = getState(
        game, windowWidth, windowHeight
    );

    Action action = chooseLearningAction(
        qTable, state, epsilon
    );

    applyAction(game, action);

    float reward = stepGame(
        game, windowWidth, windowHeight, cellSize
    );

    // 死亡后不再计算下一个状态
    int nextState = 0;

    if (!game.gameOver) {
        nextState = getState(
            game, windowWidth, windowHeight
        );
    }

    updateQ(qTable, state, action, reward,
            nextState, game.gameOver, alpha, gamma);

    game.elapsed -= 0.15f;
    game.turned = false;
}
```

现在每一步都会完成：

```text
观察状态 → 选择动作 → 执行动作 → 获得奖励 → 更新 Q 值
```

运行后，它一开始仍然会乱走、死亡。继续按 `R` 开始新的一局，**Q 表会保留在内存里，经验会逐渐积累**；关闭程序后则会丢失，我们后面再加保存。

注意不要在 `resetGame()` 中清空 Q 表。下一步我们加入自动重开和加速训练，就不需要你反复按 `R` 了。

## User

请继续

## Assistant

现在加入**自动重开和加速训练**。我们把“一步学习”封装起来，让每一帧可以练习很多步。

**1．在 `main()` 前添加函数**

放在 `getState()`、`chooseLearningAction()`、`updateQ()` 后面：

```cpp
void trainOneStep(GameState& game, float qTable[][3],
                  float epsilon, float alpha, float gamma,
                  int width, int height, int cellSize) {
    int state = getState(game, width, height);

    Action action = chooseLearningAction(
        qTable, state, epsilon
    );

    applyAction(game, action);

    float reward = stepGame(
        game, width, height, cellSize
    );

    int nextState = 0;

    if (!game.gameOver) {
        nextState = getState(game, width, height);
    }

    updateQ(qTable, state, action, reward,
            nextState, game.gameOver, alpha, gamma);
}
```

它就是刚才一整步学习的代码，行为没有改变。

**2．在 `main()` 的 `while` 循环前添加训练统计**

```cpp
bool fastTraining = false;

int episodes = 0;
int bestScore = 0;
int episodeSteps = 0;

const int maxEpisodeSteps = 2000;
```

`episode` 表示一局练习。我们先限制每局最多 `2000` 步，防止蛇绕圈太久。

**3．替换原来的计时和学习代码**

删除原来累计 `elapsed`、计时判断和其中的学习代码，换成：

```cpp
if (IsKeyPressed(KEY_SPACE)) {
    fastTraining = !fastTraining;
}

int stepsToRun = 0;

if (fastTraining) {
    stepsToRun = 100;
}
else {
    game.elapsed += GetFrameTime();

    if (game.elapsed >= 0.15f) {
        stepsToRun = 1;
        game.elapsed -= 0.15f;
    }
}

for (int i = 0; i < stepsToRun; i++) {
    trainOneStep(
        game, qTable, epsilon, alpha, gamma,
        windowWidth, windowHeight, cellSize
    );

    episodeSteps += 1;

    if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
        if (game.score > bestScore) {
            bestScore = game.score;
        }

        episodes += 1;

        resetGame(game, windowWidth, windowHeight, cellSize);
        episodeSteps = 0;
    }
}
```

**同时删除原来按 `R` 重开的代码**，现在统一由这里结束一局、记录结果并重开，避免统计不一致。方向键控制也继续保持禁用。

这里达到步数上限时，我们直接结束本局；最后一步仍按普通移动学习，相当于截断练习，**不额外给予死亡惩罚**。

**4．在绘图部分添加统计**

放在 `EndDrawing()` 前：

```cpp
DrawText(
    TextFormat("Episodes: %d  Best: %d", episodes, bestScore),
    10, 60, 20, BLACK
);

DrawText(
    fastTraining
        ? "FAST - Space to slow down"
        : "SLOW - Space to speed up",
    10, 85, 20, DARKGRAY
);
```

运行后：

- **慢速模式**：每 `0.15` 秒学习一步，方便观察。
- **按空格切换快速模式**：每帧学习 `100` 步，画面只显示这些步骤结束后的状态。
- 死亡或达到步数上限后，自动开始下一局，**Q 表持续保留**。

快速模式下，画面看起来跳跃是正常的。先观察练习局数是否增加、最高分是否更新；最高分上升只能说明出现过更好的表现，后面我们还会加入平均分来判断学习是否稳定。

## User

请继续

## Assistant

现在加入**逐渐减少探索**和**平均分统计**，让我们看清它有没有学会吃食物。

目前 `epsilon = 0.2f`，意味着它一直有约 20% 的概率随机行动。我们改为：**初期多探索，练习后逐渐更多地使用学到的经验。**

**1．修改探索概率**

在 `main()` 的 `while` 循环前，把原来的：

```cpp
float epsilon = 0.2f;
```

改成：

```cpp
float epsilon = 1.0f;

const float minEpsilon = 0.05f;
const float epsilonDecay = 0.995f;
```

初始完全随机探索，每结束一局，将概率乘以 `0.995`，最低保留 5%。

这些参数是实验起点，并不保证一定能训练出好结果。

**2．添加平均分变量**

放在 `episodes`、`bestScore` 等统计变量旁边：

```cpp
int batchScore = 0;
int batchEpisodes = 0;

float averageScore = 0.0f;
```

我们统计**每 100 局的平均分**。

找到结束一局的处理：

```cpp
if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
```

将这个分支完整替换为：

```cpp
if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
    if (game.score > bestScore) {
        bestScore = game.score;
    }

    // 记录这一局的分数
    batchScore += game.score;
    batchEpisodes += 1;
    episodes += 1;

    if (batchEpisodes == 100) {
        averageScore = batchScore / 100.0f;

        batchScore = 0;
        batchEpisodes = 0;
    }

    // 逐渐减少随机探索
    epsilon *= epsilonDecay;

    if (epsilon < minEpsilon) {
        epsilon = minEpsilon;
    }

    resetGame(game, windowWidth, windowHeight, cellSize);
    episodeSteps = 0;
}
```

注意：**必须先记录分数，再重开游戏**，因为 `resetGame()` 会把分数清零。

这里除以 `100.0f`，可以保留小数。如果写 `100`，两个整数相除会丢掉小数部分。

**3．添加显示**

在 `EndDrawing()` 前添加：

```cpp
DrawText(
    TextFormat("Explore: %.1f%%", epsilon * 100.0f),
    10, 110, 20, BLACK
);

DrawText(
    TextFormat("Last 100 avg: %.2f", averageScore),
    10, 135, 20, BLACK
);
```

前 100 局完成前，平均分暂时显示为 `0`；之后每完成一组 100 局更新一次。

运行快速训练，观察：

- `Explore` 是否逐渐下降，最终停在 5%。
- 每组 100 局的平均分是否总体提高。
- 切回慢速后，是否更经常主动接近食物。

**平均分也可能波动或停滞**，这正是我们需要观察的实验结果。由于探索概率同时在变化，这个平均分反映的是训练中的表现；后面我们会关闭探索，单独测试学到的策略。

小问题：**如果把记录 `batchScore` 的代码放在 `resetGame()` 后面，统计结果会怎样？**

## User

统计结果会出现偏差

## Assistant

对，更具体地说：**如果紧接着重开后记录分数，每次读到的都是 `0`，平均分也会一直是 `0`。**

接下来加上**保存和读取 Q 表**，避免关闭程序后丢掉训练成果。

**1．在文件顶部添加头文件**

```cpp
#include <fstream>
#include <cmath>
```

`fstream` 用来读写文件，`cmath` 在这里用于检查读入的数值是否有效。

**2．在 `main()` 前添加保存函数**

```cpp
bool saveQTable(const float qTable[][3]) {
    std::ofstream file("qtable.txt");

    if (!file) {
        return false;
    }

    file.precision(9);

    for (int state = 0; state < 72; state++) {
        for (int action = 0; action < 3; action++) {
            file << qTable[state][action] << ' ';
        }

        file << '\n';
    }

    file.close();
    return !file.fail();
}
```

它把 `72 × 3` 个 Q 值写入文本文件。`bool` 返回值表示是否保存成功。

**3．添加读取函数**

```cpp
bool loadQTable(float qTable[][3]) {
    std::ifstream file("qtable.txt");

    if (!file) {
        return false;
    }

    float loaded[72][3] = {};

    for (int state = 0; state < 72; state++) {
        for (int action = 0; action < 3; action++) {
            if (!(file >> loaded[state][action]) ||
                !std::isfinite(loaded[state][action])) {
                return false;
            }
        }
    }

    for (int state = 0; state < 72; state++) {
        for (int action = 0; action < 3; action++) {
            qTable[state][action] = loaded[state][action];
        }
    }

    return true;
}
```

先读入临时数组 `loaded`，全部读取成功后才覆盖 Q 表。这样文件不完整时，就不会只更新一半。

**4．在 Q 表创建后读取**

```cpp
float qTable[72][3] = {};

bool loaded = loadQTable(qTable);
```

第一次运行还没有文件，读取失败是正常的，Q 表会保持全零。

在 `epsilon` 声明之后添加：

```cpp
if (loaded) {
    epsilon = 0.1f;
}
```

这只是恢复训练时的简化设置：已有经验就从 10% 探索开始。当前只保存 Q 表，还没有保存训练局数和探索概率。

**5．正常退出时保存**

在 `while` 循环结束后、`CloseWindow()` 之前添加：

```cpp
if (!saveQTable(qTable)) {
    TraceLog(LOG_WARNING, "Failed to save qtable.txt");
}
```

现在训练一段时间，再按 `Esc` 正常退出，就会保存。直接强制结束进程则不会执行这里的代码。

`qtable.txt` 会出现在程序的**工作目录**，不一定与源文件或 `.exe` 在同一个文件夹。继续使用相同的运行方式，通常就能从同一位置读取。

先测试一次：**训练 → 正常退出 → 再次运行**。成功读取时，`Explore` 应从约 `10%` 开始，而不是 `100%`。

这张表目前对应我们约定的 **72 种状态和 3 个动作**；以后修改状态编码或动作编号时，旧表就不能直接沿用。

## User

请继续

## Assistant

接下来加上**测试模式**，看看 AI 学到的策略到底怎么样。

训练时它会随机探索，并修改 Q 表；测试时我们让它**只按 Q 表选动作，停止学习**。这样结果更容易比较。

**1．在 `while` 循环前添加变量**

```cpp
bool training = true;

int testEpisodes = 0;
int testTotalScore = 0;
```

**2．在循环内、计算 `stepsToRun` 之前添加切换代码**

```cpp
if (IsKeyPressed(KEY_T)) {
    training = !training;

    resetGame(game, windowWidth, windowHeight, cellSize);
    episodeSteps = 0;

    // 每次切换模式，都重新统计测试结果
    testEpisodes = 0;
    testTotalScore = 0;
}
```

按 `T` 切换训练和测试。切换时重开一局，避免将半局训练的结果混入测试。

**3．替换原来的步进循环**

保留前面计算 `stepsToRun` 的代码，将整个：

```cpp
for (int i = 0; i < stepsToRun; i++) {
    // ...
}
```

替换为：

```cpp
for (int i = 0; i < stepsToRun; i++) {
    if (training) {
        trainOneStep(
            game, qTable, epsilon, alpha, gamma,
            windowWidth, windowHeight, cellSize
        );
    }
    else {
        int state = getState(
            game, windowWidth, windowHeight
        );

        // 探索概率为零，只根据 Q 表选择
        Action action = chooseLearningAction(
            qTable, state, 0.0f
        );

        applyAction(game, action);

        stepGame(
            game, windowWidth, windowHeight, cellSize
        );

        // 测试模式不调用 updateQ()
    }

    episodeSteps += 1;

    if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
        if (training) {
            if (game.score > bestScore) {
                bestScore = game.score;
            }

            batchScore += game.score;
            batchEpisodes += 1;
            episodes += 1;

            if (batchEpisodes == 100) {
                averageScore = batchScore / 100.0f;
                batchScore = 0;
                batchEpisodes = 0;
            }

            epsilon *= epsilonDecay;

            if (epsilon < minEpsilon) {
                epsilon = minEpsilon;
            }
        }
        else {
            testEpisodes += 1;
            testTotalScore += game.score;
        }

        resetGame(game, windowWidth, windowHeight, cellSize);
        episodeSteps = 0;
    }
}
```

注意，测试时我们没有把 `epsilon` 变量改成零，而是**调用选择函数时传入零**。所以切回训练后，原来的探索概率仍然保留。

如果多个动作的 Q 值相同，现有选择函数仍可能随机选择其中一个，这属于相同估值之间的选择。

**4．显示模式和测试平均分**

在绘图部分、`EndDrawing()` 前添加：

```cpp
DrawText(
    training ? "TRAINING - T to switch"
             : "TESTING - T to switch",
    10, 160, 20, BLUE
);

if (!training) {
    float testAverage = 0.0f;

    if (testEpisodes > 0) {
        testAverage =
            static_cast<float>(testTotalScore) / testEpisodes;
    }

    DrawText(
        TextFormat("Test games: %d  Avg: %.2f",
                   testEpisodes, testAverage),
        10, 185, 20, BLACK
    );
}
```

这里先转换为 `float` 再相除，才能保留平均分的小数。

现在可以做一次小实验：

1. 快速训练一段时间。
2. 按 `T` 进入测试，完成约 `100` 局，记录测试平均分。
3. 再按 `T` 继续训练，之后重新测试比较。

**测试期间 Q 表保持不变，统计只包括完整结束的测试局。** 达到 `2000` 步也算本局结束，所以比较结果时先保持这个上限不变。

先确认一下：**为什么测试模式除了将探索概率设为零，还要停止调用 `updateQ()`？**

## User

如果不停止调用updateQ，将会使Q表发生改变，违背了测试模式的初衷

## Assistant

对，**测试时固定 Q 表，才能评估同一份策略的表现**。否则模型一边测试一边变化，结果就不容易比较。

现在先暂停增加功能，做第一次正式实验，看看它是否真的学会了吃食物。

按下面的流程操作：

1. **训练到约 1000 局**，按 `T` 切换测试。
2. 使用快速模式，完成约 **100 局测试**，记录测试平均分。
3. 切回训练，训练到约 **2000 局**，再测试约 100 局。
4. 重复一次，训练到约 **3000 局**后测试。

用下面的表记录，不需要刚好停在整数局：

| 累计训练局数 | 测试局数 | 测试平均分 |
|---:|---:|---:|
| 约 1000 | 约 100 | 待填写 |
| 约 2000 | 约 100 | 待填写 |
| 约 3000 | 约 100 | 待填写 |

每次测试保持相同的棋盘、奖励和每局步数上限。**快速和慢速只是执行速度不同，都可以用于测试。**

另外，切回慢速观察几局，留意：

- 是否会主动接近食物？
- 是否经常绕圈？
- 蛇变长后，是否容易把自己堵住？

**训练更多不保证分数一直上涨。** 如果表现停滞，我们就根据这些现象判断原因，而不是直接增加训练次数。例如，当前状态只描述附近危险和食物方向，没有保存完整蛇身，可能无法区分一些需要不同决策的局面。

你先跑完第一组：**约 1000 局训练、约 100 局测试**，把测试平均分和观察到的行为告诉我。接下来我们根据真实结果改进它。

## User

奇怪的是，我开启测试模式，蛇一直往一个方向移动

## Assistant

我先检查当前的动作选择和测试循环，确认是 Q 表没有学到有效值，还是测试模式的代码有问题。

## Activity

    $ rg --files -g AGENTS.md -g '*.cpp' -g '*.h' -g 'qtable.txt' -g CMakeLists.txt -g settings.json; Get-Content main.cpp
    CMakeLists.txt
    main.cpp
    main.h
    raylib-6.2_win64_mingw-w64\include\rlgl.h
    raylib-6.2_win64_mingw-w64\include\raymath.h
    raylib-6.2_win64_mingw-w64\include\raylib.h
    build-vscode\raylib-src\raylib\include\rlgl.h
    build-vscode\raylib-src\raylib\include\rcamera.h
    build-vscode\raylib-src\raylib\include\raymath.h
    build-vscode\raylib-src\raylib\include\raylib.h
    build-vscode\_deps\raylib-subbuild\CMakeLists.txt
    build-vscode\qtable.txt
    cmake-build-debug\CMakeFiles\4.2.1\CompilerIdCXX\CMakeCXXCompilerId.cpp
    cmake-build-debug-mingw64\_deps\raylib-subbuild\CMakeLists.txt
    build-vscode\CMakeFiles\4.4.2\CompilerIdCXX\CMakeCXXCompilerId.cpp
    raylib-src\CMakeLists.txt
    raylib-src\examples\CMakeLists.txt
    raylib-src\projects\CMake\CMakeLists.txt
    raylib-src\src\rlgl.h
    raylib-src\src\rgestures.h
    raylib-src\src\rcamera.h
    raylib-src\src\raymath.h
    raylib-src\src\raylib.h
    cmake-build-debug-mingw64\CMakeFiles\4.2.2\CompilerIdCXX\CMakeCXXCompilerId.cpp
    raylib-src\examples\shaders\raygui.h
    raylib-src\examples\models\rlights.h
    raylib-src\projects\Notepad++\raylib_npp_parser\raylib_to_parse.h
    raylib-src\examples\models\raygui.h
    raylib-src\examples\shaders\rlights.h
    raylib-src\src\external\win32_clipboard.h
    raylib-src\src\external\vox_loader.h
    raylib-src\src\external\tinyobj_loader_c.h
    raylib-src\src\external\stb_truetype.h
    raylib-src\src\external\stb_rect_pack.h
    raylib-src\src\external\stb_perlin.h
    raylib-src\src\external\stb_image_write.h
    raylib-src\src\external\stb_image_resize2.h
    raylib-src\src\external\stb_image.h
    raylib-src\src\external\sinfl.h
    raylib-src\src\external\sdefl.h
    raylib-src\src\external\rprand.h
    raylib-src\src\external\rltexgpu.h
    raylib-src\src\external\rlsw.h
    raylib-src\examples\textures\raygui.h
    raylib-src\src\external\glad.h
    raylib-src\src\external\fix_win32_compatibility.h
    raylib-src\src\external\dr_wav.h
    raylib-src\src\external\dr_mp3.h
    raylib-src\src\external\dr_flac.h
    raylib-src\src\external\dirent.h
    raylib-src\src\external\cgltf_write.h
    raylib-src\src\external\cgltf.h
    raylib-src\src\config.h
    raylib-src\src\CMakeLists.txt
    raylib-src\src\external\m3d.h
    raylib-src\src\external\jar_xm.h
    raylib-src\src\external\jar_mod.h
    raylib-src\examples\audio\raygui.h
    raylib-src\src\external\RGFW\RGFW.h
    raylib-src\examples\others\external\include\GLFW\glfw3native.h
    raylib-src\examples\others\external\include\GLFW\glfw3.h
    raylib-src\examples\others\external\include\glad_gles2.h
    raylib-src\examples\others\external\include\glad.h
    raylib-src\examples\core\msf_gif.h
    raylib-src\examples\core\raygui.h
    raylib-src\examples\others\resources\image_data.h
    raylib-src\examples\others\resources\audio_data.h
    raylib-src\src\external\RGFW\deps\minigamepad.h
    raylib-src\src\external\qoi.h
    raylib-src\src\external\qoa.h
    raylib-src\src\external\pep.h
    raylib-src\src\external\par_shapes.h
    raylib-src\src\external\miniaudio.h
    raylib-src\examples\text\raygui.h
    raylib-src\src\external\glfw\src\x11_platform.h
    raylib-src\src\external\glfw\src\wl_platform.h
    raylib-src\src\external\glfw\src\win32_time.h
    raylib-src\src\external\glfw\src\win32_thread.h
    raylib-src\src\external\glfw\src\win32_platform.h
    raylib-src\src\external\glfw\src\win32_joystick.h
    raylib-src\src\external\glfw\src\posix_time.h
    raylib-src\src\external\glfw\src\posix_thread.h
    raylib-src\src\external\glfw\src\posix_poll.h
    raylib-src\src\external\glfw\src\platform.h
    raylib-src\src\external\glfw\src\null_platform.h
    raylib-src\src\external\glfw\src\null_joystick.h
    raylib-src\src\external\glfw\src\mappings.h
    raylib-src\src\external\glfw\src\macos_time.h
    raylib-src\src\external\glfw\src\linux_joystick.h
    raylib-src\src\external\glfw\src\internal.h
    raylib-src\src\external\glfw\src\cocoa_platform.h
    raylib-src\src\external\glfw\src\cocoa_joystick.h
    raylib-src\src\external\glfw\src\CMakeLists.txt
    raylib-src\examples\text\reasings.h
    raylib-src\examples\shapes\raygui.h
    raylib-src\src\external\glfw\include\GLFW\glfw3native.h
    raylib-src\examples\shapes\reasings.h
    raylib-src\src\external\glfw\include\GLFW\glfw3.h
    raylib-src\src\external\glad_gles2.h
    raylib-src\src\external\glfw\CMakeLists.txt
    #include "raylib.h"
    #include "main.h"
    #include <fstream>
    #include <cmath>
    
    const int cellSize = 20;
    const int windowWidth = 1000;     // 1000 / 20 = 50
    const int windowHeight = 800;     // 800 / 20 = 40
    
    struct Point {
        int x;
        int y;
    };
    
    struct GameState {
        Point snake[windowWidth / cellSize * windowHeight / cellSize];
        int length;
    
        Point food;
        int score;
    
        int dx;
        int dy;
    
        float elapsed;
        bool turned;
        bool gameOver;
    };
    
    enum class Action {
        Straight = 0,
        TurnLeft = 1,
        TurnRight = 2
    };
    
    void moveSnake(Point snake[], int length, int dx, int dy) {
        for (int i = length - 1; i > 0; i--) {
            snake[i] = snake[i - 1];
        }
    
        snake[0].x += dx;
        snake[0].y += dy;
    }
    
    bool isOutSide(Point head) {
        return head.x < 0 || head.x >= windowWidth || head.y < 0 || head.y >= windowHeight;
    }
    
    bool hitBody(const Point snake[], int length) {
        for (int i = 1; i < length; i++) {
            if (snake[0].x == snake[i].x && snake[0].y == snake[i].y) {
                return true;
            }
        }
        return false;
    }
    
    void spawnFood(Point& food, const Point snake[], int length) {
        bool onSnake;
    
        do {
            onSnake = false;
            food.x = GetRandomValue(0, windowWidth / cellSize - 1) * cellSize;
            food.y = GetRandomValue(0, windowHeight / cellSize - 1) * cellSize;
    
            for (int i = 0; i < length; i++) {
                if (snake[i].x == food.x && snake[i].y == food.y) {
                    onSnake = true;
                    break;
                }
            }
        } while (onSnake);
    }
    
    void resetGame(GameState& game) {
    
        game.length = 5;
        for (int i = 0; i < game.length; i++) {
            game.snake[i].x = 100 - i * 20;
            game.snake[i].y = 100;
        }
    
        game.dx = cellSize;
        game.dy = 0;
        game.elapsed = 0.0f;
        game.turned = false;
        game.gameOver = false;
        game.food = {200, 200};
        game.score = 0;
    }
    
    float stepGame(GameState& game) {
        moveSnake(game.snake, game.length, game.dx, game.dy);
    
        // 鎾炲姝讳骸 / 鍚冭嚜宸辨浜?
        if (isOutSide(game.snake[0]) || hitBody(game.snake, game.length)) {
            game.gameOver = true;
            return -10.0f;
        }
    
        // 鏄惁鍚冨埌椋熺墿
        if (game.snake[0].x == game.food.x && game.snake[0].y == game.food.y) {
            game.length++;
            game.score++;
    
            spawnFood(game.food, game.snake, game.length);
            return 10.0f;
        }
        return -0.01f;
    }
    
    void applyAction(GameState& game, Action action) {
        int oldDx = game.dx;
        int oldDy = game.dy;
    
        if (action == Action::TurnLeft) {
            game.dx = oldDy;
            game.dy = -oldDx;
        } else if (action == Action::TurnRight) {
            game.dx = -oldDy;
            game.dy = oldDx;
        }
    }
    
    bool isDanger(GameState game, Action action) {
        GameState next = game;
    
        applyAction(next, action);
    
        Point nextHead = {
            game.snake[0].x + next.dx,
            game.snake[0].y + next.dy
        };
    
        // 鍒ゆ柇鏄惁鎾炲
        if (isOutSide(nextHead)) {
            return true;
        }
    
        bool willEat = nextHead.x == game.food.x && nextHead.y == game.food.y;
    
        int end = willEat ? game.length : game.length - 1;
    
        for (int i = 0; i < end; i++) {
            if (nextHead.x == game.snake[i].x && nextHead.y == game.snake[i].y) {
                return true;
            }
        }
        return false;
    }
    
    Action choiceAction(GameState& game) {
        if (!isDanger(game, Action::Straight)) {
            return Action::Straight;
        }
        if (!isDanger(game, Action::TurnLeft)) {
            return Action::TurnLeft;
        }
        if (!isDanger(game, Action::TurnRight)) {
            return Action::TurnRight;
        }
        // 宸茬粡娌℃湁瀹夊叏鏂瑰悜浜?
        return Action::Straight;
    }
    
    int getState(const GameState& game) {
        int straight = isDanger(game, Action::Straight);
        int left = isDanger(game, Action::TurnLeft);
        int right = isDanger(game, Action::TurnRight);
    
        int foodX = game.food.x - game.snake[0].x;
        int foodY = game.food.y - game.snake[0].y;
    
        // 椋熺墿鍦ㄨ杩涙柟鍚戝摢涓綅缃?姝ｆ暟涓哄墠锛?璐熸暟涓哄悗)
        int forward = foodX * game.dx + foodY * game.dy;
        // 椋熺墿鍦ㄨ杩涙柟鍚戝摢杈?姝ｆ暟涓哄彸, 璐熸暟涓哄乏)
        int sideways = foodX * (-game.dy) + foodY * game.dx;
    
        int foodForward = 1;
        if (forward < 0) {
            foodForward = 0;
        } else if (forward > 0) {
            foodForward = 2;
        }
    
        int foodSide = 1;
        if (sideways < 0) {
            foodSide = 0;
        } else if (sideways > 0) {
            foodSide = 2;
        }
    
        return (((straight * 2 + left) * 2 + right) * 3 + foodForward) * 3 + foodSide;
    }
    
    Action chooseLearningAction(const float qTable[][3], int state, float epsilon) {
    
        // 鎸変竴瀹氭鐜囬殢鏈烘帰绱?
        if (GetRandomValue(0, 9999) < epsilon * 10000.0f) {
            return static_cast<Action>(GetRandomValue(0, 2));
        }
    
        // 鍚﹀垯閫夋嫨Q鍊兼渶澶х殑鍔ㄤ綔
        int best = GetRandomValue(0, 2);
        for (int i = 0; i < 3; i++) {
            if (qTable[state][i] > qTable[state][best]) {
                best = i;
            }
        }
    
        return static_cast<Action>(best);
    }
    
    void updateQ(float qTable[][3], int state, Action action, float reward,
                int nextState, bool done, float alpha, float gamma) {
        int actionIndex = static_cast<int>(action);
    
        float target = reward;
    
        if (!done) {
            float bestNext = qTable[nextState][0];
            for (int i = 1; i < 3; i++) {
                if (qTable[nextState][i] > bestNext) {
                    bestNext = qTable[nextState][i];
                }
            }
            target += gamma * bestNext;
        }
    
        float& current = qTable[state][actionIndex];
        current += alpha * (target * current);
    }
    
    void trainOneStep(GameState& game, float qTable[][3], float epsilon, float alpha, float gamma) {
        int state = getState(game);
    
        Action action = chooseLearningAction(qTable, state, epsilon);
    
        applyAction(game, action);
        float reward = stepGame(game);
    
        int nextState = 0;
        if (!game.gameOver) {
            nextState = getState(game);
        }
        updateQ(qTable, state, action, reward, nextState, game.gameOver, alpha, gamma);
    
    }
    
    bool saveQTable(const float qTable[][3]) {
        std::ofstream file("qtable.txt");
    
        if (!file) {
            return false;
        }
        file.precision(9);
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                file << qTable[state][action] << ' ';
            }
    
            file << '\n';
        }
        file.close();
        return !file.fail();
    }
    
    bool loadQTable(float qTable[][3]) {
        std::ifstream file("qtable.txt");
    
        if (!file) {
            return false;
        }
        float loaded[72][3] = {};
    
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                if (!(file >> loaded[state][action]) || !std::isfinite(loaded[state][action])) {
                    return false;
                }
            }
        }
    
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                qTable[state][action] = loaded[state][action];
            }
        }
    
        return true;
    }
    
    int main() {
        GameState game{};
        float qTable[72][3] = {};
        bool loaded = loadQTable(qTable);
        float epsilon = 1.0f;
        if (loaded) {
            epsilon = 0.1f;
        }
        const float minEpsilon = 0.05f;
        const float epsilonDecay = 0.995f;
    
        const float alpha = 0.1f;
        const float gamma = 0.95f;
        bool fastTraining = false;
        int episodes = 0;
        int bestScore = 0;
        int batchScore = 0;
        int batchEpisodes = 0;
        float averageScore = 0.0f;
        int episodeSteps = 0;
    
        const int maxEpisodeSteps = 2000;   // 鏈€澶ф鏁?
    
        bool training = true;
        int testEpisodes = 0;
        int testTotalScore = 0;
    
        InitWindow(windowWidth, windowHeight, "Snake");
        SetTargetFPS(60);
    
        resetGame(game);
    
        while (!WindowShouldClose()) {
            if (IsKeyPressed(KEY_T)) {
                training = !training;
                resetGame(game);
                episodeSteps = 0;
    
                testEpisodes = 0;
                testTotalScore = 0;
            }
            if (IsKeyPressed(KEY_SPACE)) {
                fastTraining = !fastTraining;
            } else if (IsKeyPressed(KEY_ESCAPE)) {
                break;
            }
            int stepsToRun = 0;
    
            if (fastTraining) {
                stepsToRun = 100;
            } else {
                game.elapsed += GetFrameTime();
    
                if (game.elapsed >= 0.15f) {
                    stepsToRun = 1;
                    game.elapsed -= 0.15f;
                }
            }
    
            for (int i = 0; i < stepsToRun; i++) {
                if (training) {
                    trainOneStep(game, qTable, epsilon, alpha, gamma);
                } else {
                    int state = getState(game);
    
                    Action action = chooseLearningAction(qTable, state, 0.0f);
    
                    stepGame(game);
                }
                episodeSteps += 1;
    
                if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
                    if (training) {
                        if (game.score > bestScore) {
                            bestScore = game.score;
                        }
    
                        // 璁板綍杩欎竴灞€鐨勫垎鏁?
                        batchScore += game.score;
                        batchEpisodes += 1;
                        episodes += 1;
                        if (batchEpisodes == 100) {
                            averageScore = batchScore / 100.0f;
    
                            batchScore = 0;
                            batchEpisodes = 0;
                        }
    
                        // 閫愭笎鍑忓皯闅忔満鎺㈢储
                        epsilon *= epsilonDecay;
                        if (epsilon < minEpsilon) {
                            epsilon = minEpsilon;
                        }
                    } else {
                        testEpisodes += 1;
                        testTotalScore += game.score;
                    }
    
                    resetGame(game);
                    episodeSteps = 0;
                }
            }
    
            BeginDrawing();
            ClearBackground(RAYWHITE);
            DrawRectangle(game.food.x, game.food.y, cellSize - 2, cellSize - 2, RED);
    
            for (int i = 0; i < game.length; i++) {
                DrawRectangle(game.snake[i].x, game.snake[i].y, cellSize - 2, cellSize - 2, GREEN);
            }
    
            bool danger = isDanger(game, Action::Straight);
            DrawText(danger ? "Ahead: DANGER" : "Ahead: SAFE", 10, 35, 20, danger ? RED : DARKGREEN);
    
            DrawText(TextFormat("Score: %d", game.score), 10, 10, 20, BLACK);
            if (game.gameOver) {
                DrawText("Game Over!", windowWidth / 2 - MeasureText("Game Over!", 20) / 2, windowHeight / 2 - 10, 20, RED);
                DrawText("Press R to restart", windowWidth / 2 - MeasureText("Press R to restart", 20) / 2, windowHeight / 2 + 20, 20, RED);
            }
    
            DrawText(TextFormat("Episodes: %d Best: %d", episodes, bestScore), 10, 60, 20, BLACK);
    
            DrawText(fastTraining ? "FAST - Space to slow down" : "SLOW - Space to speed up", 10, 85, 20, DARKGRAY);
    
            DrawText(TextFormat("Explore: %.1f%%", epsilon * 100.0f), 10, 110, 20, BLACK);
    
            DrawText(TextFormat("Last 100 avg: %.2f", averageScore), 10, 135, 20, BLACK);
    
            DrawText(training ? "TRAINING - T to switch" : "TESTING - T to switch", 10, 160, 20, BLUE);
    
            if (!training) {
                float testAverage = 0.0f;
    
                if (testEpisodes > 0) {
                    testAverage = static_cast<float>(testTotalScore) / testEpisodes;
                }
    
                DrawText(TextFormat("Test games: %d  Avg: %.2f", testEpisodes, testAverage), 10, 185, 20, BLACK);
            }
            EndDrawing();
        }
        if (!saveQTable(qTable)) {
            TraceLog(LOG_WARNING, "淇濆瓨qTable.txt澶辫触");
        }
    
        CloseWindow();
        return 0;
    }
    
    ✓ • 338ms

## Assistant

找到直接原因了：测试模式选出了 `action`，却漏了 `applyAction(game, action)`，所以蛇一直沿原方向走。

另外还有两处会影响训练：Q 值更新公式把减号写成了乘号，导致全零 Q 表一直保持为零；吃食物时只增加长度，没有补上旧蛇尾。我会一起修正，并验证动作、学习和增长逻辑。

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\main.cpp
    @@ -92,2 +92,6 @@
     float stepGame(GameState& game) {
    +    if (game.gameOver) {
    +        return 0.0f;
    +    }
    +    Point oldTail = game.snake[game.length - 1];
         moveSnake(game.snake, game.length, game.dx, game.dy);
    @@ -102,5 +106,13 @@
         if (game.snake[0].x == game.food.x && game.snake[0].y == game.food.y) {
    -        game.length++;
    +        const int capacity = windowWidth / cellSize * (windowHeight / cellSize);
    +        if (game.length < capacity) {
    +            game.snake[game.length] = oldTail;
    +            game.length++;
    +        }
             game.score++;
     
    +        if (game.length == capacity) {
    +            game.gameOver = true;
    +            return 10.0f;
    +        }
             spawnFood(game.food, game.snake, game.length);
    @@ -124,3 +136,3 @@
     
    -bool isDanger(GameState game, Action action) {
    +bool isDanger(const GameState& game, Action action) {
         GameState next = game;
    @@ -230,3 +242,3 @@
         float& current = qTable[state][actionIndex];
    -    current += alpha * (target * current);
    +    current += alpha * (target - current);
     }
    @@ -296,4 +308,12 @@
         bool loaded = loadQTable(qTable);
    +    bool hasExperience = false;
    +    for (int state = 0; state < 72; state++) {
    +        for (int action = 0; action < 3; action++) {
    +            if (qTable[state][action] != 0.0f) {
    +                hasExperience = true;
    +            }
    +        }
    +    }
         float epsilon = 1.0f;
    -    if (loaded) {
    +    if (loaded && hasExperience) {
             epsilon = 0.1f;
    @@ -359,2 +379,3 @@
     
    +                applyAction(game, action);
                     stepGame(game);

## Activity

    $ Get-Content .vscode/settings.json; Get-Content CMakeLists.txt; Get-ChildItem build-vscode -Filter '*.a' -Recurse | Select-Object FullName; Get-Content build-vscode/qtable.txt -TotalCount 3
    {
        "cmake.cmakePath": "C:/Program Files/CMake/bin/cmake.exe",
        "cmake.useCMakePresets": "never",
        "cmake.generator": "Ninja",
        "cmake.buildDirectory": "${workspaceFolder}/build-vscode",
        "cmake.environment": {
            "PATH": "D:/CLion 2026.1.3/bin/ninja/win/x64;D:/CLion 2026.1.3/bin/mingw/bin;${env:PATH}"
        },
        "cmake.configureSettings": {
            "CMAKE_MAKE_PROGRAM": "D:/CLion 2026.1.3/bin/ninja/win/x64/ninja.exe",
            "CMAKE_EXPORT_COMPILE_COMMANDS": true
        },
        "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools"
    }
    
    cmake_minimum_required(VERSION 3.24)
    project(Snake LANGUAGES C CXX)
    
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    
    include(FetchContent)
    
    # 涓嶇紪璇?raylib 鑷甫鐨勭ず渚?
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    
    if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/raylib-src/CMakeLists.txt")
        add_subdirectory(raylib-src)
    else()
        message(STATUS "Downloading raylib source. For offline builds, extract it into raylib-src.")
        set(FETCHCONTENT_QUIET OFF)
        FetchContent_Declare(
            raylib
            URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
            DOWNLOAD_EXTRACT_TIMESTAMP OFF
            TIMEOUT 60
            INACTIVITY_TIMEOUT 15
        )
        FetchContent_MakeAvailable(raylib)
    endif()
    
    add_executable(Snake main.cpp
            main.h)
    
    # 璁╂垜浠殑绋嬪簭浣跨敤 raylib
    target_link_libraries(Snake PRIVATE raylib)
    
    FullName
    --------
    C:\Users\Administrator\Desktop\1\DeepStudyGame\Snake\build-vscode\raylib-src\raylib\libraylib.a
    0 0 0
    0 0 0
    0 0 0
    
    
    ✓ • 460ms

## Activity

    $ $env:PATH = 'D:\CLion 2026.1.3\bin\mingw\bin;D:\CLion 2026.1.3\bin\ninja\win\x64;' + $env:PATH
        & 'C:\Program Files\CMake\bin\cmake.exe' --build build-vscode --target Snake -j 4
    [1/2] Building CXX object CMakeFiles/Snake.dir/main.cpp.obj
    [2/2] Linking CXX executable Snake.exe
    FAILED: [code=1] Snake.exe
    C:\Windows\system32\cmd.exe /C "cd . && "D:\CLion 2026.1.3\bin\mingw\bin\g++.exe" -g  CMakeFiles/Snake.dir/main.cpp.obj -o Snake.exe -Wl,--out-implib,libSnake.dll.a -Wl,--major-image-version,0,--minor-image-version,0  raylib-src/raylib/libraylib.a  -lopengl32  -lglu32  -lwinmm  -lkernel32 -luser32 -lgdi32 -lwinspool -lshell32 -lole32 -loleaut32 -luuid -lcomdlg32 -ladvapi32 && cd ."
    D:\CLion 2026.1.3\bin\mingw\bin/ld.exe: cannot open output file Snake.exe: Permission denied
    collect2.exe: error: ld returned 1 exit status
    ninja: build stopped: subcommand failed.
    ✗ (1) • 739ms

## Activity

    $ @'
        #define main snakeAppMain
        #include "../main.cpp"
        #undef main
        #include <cassert>
        #include <cstdio>
        int main() {
            float table[72][3] = {};
            updateQ(table, 0, Action::Straight, 10.0f, 1, true, 0.1f, 0.95f);
            assert(std::fabs(table[0][0] - 1.0f) < 0.00001f);
            table[1][2] = 4.0f;
            updateQ(table, 0, Action::TurnLeft, 1.0f, 1, false, 0.1f, 0.95f);
            assert(std::fabs(table[0][1] - 0.48f) < 0.00001f);
            GameState game{};
            resetGame(game);
            int state = getState(game);
            table[state][0] = -1.0f;
            table[state][1] = -1.0f;
            table[state][2] = 5.0f;
            Action action = chooseLearningAction(table, state, 0.0f);
            assert(action == Action::TurnRight);
            applyAction(game, action);
            stepGame(game);
            assert(game.snake[0].x == 100 && game.snake[0].y == 120);
            resetGame(game);
            Point tail = game.snake[game.length - 1];
            game.food = {120, 100};
            assert(stepGame(game) == 10.0f);
            assert(game.length == 6 && game.score == 1);
            assert(game.snake[5].x == tail.x && game.snake[5].y == tail.y);
            game.gameOver = true;
            Point head = game.snake[0];
            assert(stepGame(game) == 0.0f);
            assert(game.snake[0].x == head.x && game.snake[0].y == head.y);
            std::puts("PASS: Q updates, selected turn, growth, terminal state");
        }
        '@ | Set-Content build-vscode/logic_check.cpp -Encoding utf8
        $env:PATH = 'D:\CLion 2026.1.3\bin\mingw\bin;' + $env:PATH
        & 'D:\CLion 2026.1.3\bin\mingw\bin\g++.exe' -std=c++17 build-vscode/logic_check.cpp -I raylib-src/src build-vscode/raylib-src/raylib/libraylib.a -lopengl32 -lgdi32 -lwinmm -o build-vscode/logic_check.exe
        if ($LASTEXITCODE -eq 0) { & .\build-vscode\logic_check.exe }
    PASS: Q updates, selected turn, growth, terminal state
    ✓ • 1.10s

## Activity

    $ $taskValues = (Get-Content build-vscode/qtable.txt -Raw) -split '\s+' | Where-Object { $_ -ne '' }
        [pscustomobject]@{Values=$taskValues.Count; NonZero=($taskValues | Where-Object { [double]$_ -ne 0 }).Count}
        Get-Process Snake -ErrorAction SilentlyContinue | Select-Object Id,ProcessName
    
    Values NonZero
    ------ -------
       216       0
    
    
    ✗ (1) • 441ms

## Assistant

找到原因了，已修改 [main.cpp](/C:/Users/Administrator/Desktop/1/DeepStudyGame/Snake/main.cpp)。

**直接原因：测试模式选了动作，却没有执行转向。** 已补上：

```cpp
Action action = chooseLearningAction(qTable, state, 0.0f);

applyAction(game, action);  // 原来漏了这一句
stepGame(game);
```

还发现一个影响学习的公式错误：

```cpp
// 原来：
current += alpha * (target * current);

// 正确：
current += alpha * (target - current);
```

原来的公式使初始为 `0` 的 Q 值始终为 `0`。我检查了保存的文件，**216 个值确实全部为零，因此之前没有积累到有效经验**。现在读到全零表会重新从充分探索开始。

另外已修复吃食物增长时没有补上旧蛇尾的问题。动作转向、Q 值更新和身体增长的逻辑检查均已通过。

请停止旧程序，重新构建、运行，再训练后测试。本次完整构建在覆盖 `Snake.exe` 时遇到 `Permission denied`，所以旧的可执行文件尚未更新；如果停止运行后仍有这个错误，把构建日志发给我。

## User

训练999局，测试100局，测试平均分24.63    训练2000局，测试101局，测试平均分38.34  训练3004局，测试100局，测试平均分50.65

## Assistant

这组结果说明，**随着训练增加，AI 的测试表现有明显提升**：

| 训练局数 | 测试局数 | 平均吃到的食物数 |
|---:|---:|---:|
| 999 | 100 | 24.63 |
| 2000 | 101 | 38.34 |
| 3004 | 100 | 50.65 |

最后一组平均分约为第一组的 **2.06 倍**。测试时关闭了探索和 Q 表更新，因此这支持“学到的策略在改善”，而不是仅仅随机碰巧获得高分。不过每组只有约 100 局，还不能保证以后一直上涨。

下一步先观察它**为什么失败**，这样才能决定如何改进：

1. 切换到测试模式，再切换慢速。
2. 观察几局，特别留意蛇变长后的行为。
3. 区分是撞墙、撞身体，还是一直绕圈直到达到 2000 步上限。

我们目前只有“本局结束”的总数，**下一项值得加的统计是结束原因**。例如平均分停在 50 左右，如果多数是达到步数上限，应该研究绕圈；如果多数是撞身体，则要研究蛇身信息不足的问题。

你慢速观察时，它主要是哪种表现：**主动追食物后撞到身体，还是经常绕圈？**

## User

它追食物的方式很神奇，就是假设蛇在往下走，食物在其右下角，然后它会往左走S路线到跟食物一个y时，再往右一直直行，而它也是为了这样去变动才导致死亡的。

## Assistant

这个观察很有用。**它学会了吃食物，但绕行说明它的策略还有缺陷。** 它不会提前规划一整条 S 路线，而是每走一步，根据当前状态的 Q 值选择动作，连续选择后形成了这种轨迹。

目前的设计有两个限制，可能促成这种行为：

- **只记录食物的方向，没有记录距离。** 食物在右下方一格和右下方二十格，可能得到同一个状态编号，但适合的行动未必相同。
- **只检查下一格危险，没有描述身体的整体形状。** 下一步安全，连续转弯后却可能把自己堵住。

此外，有限的训练可能让某些绕行动作获得了较高估值。平均分提高说明它越来越会得分，**不代表它已经找到了最短或最安全的路线**。仅凭轨迹，还不能确定哪个因素是主要原因。

下一步建议先**显示当前三个动作的 Q 值和实际选择**，在慢速测试时观察它为什么转向。例如：

```text
Straight: 2.10
Left:     3.45  ← 选择左转
Right:    1.80
```

这样我们能确认：它绕行时，是明确认为某个方向更好，还是几个动作估值接近。先理解错误决策，再调整状态信息，比直接加“禁止绕路”的规则更适合学习训练原理。

## User

好的，请继续

## Assistant

我来把当前状态编号、三个动作的 Q 值和实际选择显示在画面上，并确保显示的是做决定那一刻的数据，方便逐步观察。

## Activity

    $ Get-Content main.cpp -Encoding utf8; rg --files -g AGENTS.md -g launch.json -g tasks.json
    #include "raylib.h"
    #include "main.h"
    #include <fstream>
    #include <cmath>
    
    const int cellSize = 20;
    const int windowWidth = 1000;     // 1000 / 20 = 50
    const int windowHeight = 800;     // 800 / 20 = 40
    
    struct Point {
        int x;
        int y;
    };
    
    struct GameState {
        Point snake[windowWidth / cellSize * windowHeight / cellSize];
        int length;
    
        Point food;
        int score;
    
        int dx;
        int dy;
    
        float elapsed;
        bool turned;
        bool gameOver;
    };
    
    enum class Action {
        Straight = 0,
        TurnLeft = 1,
        TurnRight = 2
    };
    
    void moveSnake(Point snake[], int length, int dx, int dy) {
        for (int i = length - 1; i > 0; i--) {
            snake[i] = snake[i - 1];
        }
    
        snake[0].x += dx;
        snake[0].y += dy;
    }
    
    bool isOutSide(Point head) {
        return head.x < 0 || head.x >= windowWidth || head.y < 0 || head.y >= windowHeight;
    }
    
    bool hitBody(const Point snake[], int length) {
        for (int i = 1; i < length; i++) {
            if (snake[0].x == snake[i].x && snake[0].y == snake[i].y) {
                return true;
            }
        }
        return false;
    }
    
    void spawnFood(Point& food, const Point snake[], int length) {
        bool onSnake;
    
        do {
            onSnake = false;
            food.x = GetRandomValue(0, windowWidth / cellSize - 1) * cellSize;
            food.y = GetRandomValue(0, windowHeight / cellSize - 1) * cellSize;
    
            for (int i = 0; i < length; i++) {
                if (snake[i].x == food.x && snake[i].y == food.y) {
                    onSnake = true;
                    break;
                }
            }
        } while (onSnake);
    }
    
    void resetGame(GameState& game) {
    
        game.length = 5;
        for (int i = 0; i < game.length; i++) {
            game.snake[i].x = 100 - i * 20;
            game.snake[i].y = 100;
        }
    
        game.dx = cellSize;
        game.dy = 0;
        game.elapsed = 0.0f;
        game.turned = false;
        game.gameOver = false;
        game.food = {200, 200};
        game.score = 0;
    }
    
    float stepGame(GameState& game) {
        if (game.gameOver) {
            return 0.0f;
        }
        Point oldTail = game.snake[game.length - 1];
        moveSnake(game.snake, game.length, game.dx, game.dy);
    
        // 撞墙死亡 / 吃自己死亡
        if (isOutSide(game.snake[0]) || hitBody(game.snake, game.length)) {
            game.gameOver = true;
            return -10.0f;
        }
    
        // 是否吃到食物
        if (game.snake[0].x == game.food.x && game.snake[0].y == game.food.y) {
            const int capacity = windowWidth / cellSize * (windowHeight / cellSize);
            if (game.length < capacity) {
                game.snake[game.length] = oldTail;
                game.length++;
            }
            game.score++;
    
            if (game.length == capacity) {
                game.gameOver = true;
                return 10.0f;
            }
            spawnFood(game.food, game.snake, game.length);
            return 10.0f;
        }
        return -0.01f;
    }
    
    void applyAction(GameState& game, Action action) {
        int oldDx = game.dx;
        int oldDy = game.dy;
    
        if (action == Action::TurnLeft) {
            game.dx = oldDy;
            game.dy = -oldDx;
        } else if (action == Action::TurnRight) {
            game.dx = -oldDy;
            game.dy = oldDx;
        }
    }
    
    bool isDanger(const GameState& game, Action action) {
        GameState next = game;
    
        applyAction(next, action);
    
        Point nextHead = {
            game.snake[0].x + next.dx,
            game.snake[0].y + next.dy
        };
    
        // 判断是否撞墙
        if (isOutSide(nextHead)) {
            return true;
        }
    
        bool willEat = nextHead.x == game.food.x && nextHead.y == game.food.y;
    
        int end = willEat ? game.length : game.length - 1;
    
        for (int i = 0; i < end; i++) {
            if (nextHead.x == game.snake[i].x && nextHead.y == game.snake[i].y) {
                return true;
            }
        }
        return false;
    }
    
    Action choiceAction(GameState& game) {
        if (!isDanger(game, Action::Straight)) {
            return Action::Straight;
        }
        if (!isDanger(game, Action::TurnLeft)) {
            return Action::TurnLeft;
        }
        if (!isDanger(game, Action::TurnRight)) {
            return Action::TurnRight;
        }
        // 已经没有安全方向了
        return Action::Straight;
    }
    
    int getState(const GameState& game) {
        int straight = isDanger(game, Action::Straight);
        int left = isDanger(game, Action::TurnLeft);
        int right = isDanger(game, Action::TurnRight);
    
        int foodX = game.food.x - game.snake[0].x;
        int foodY = game.food.y - game.snake[0].y;
    
        // 食物在行进方向哪个位置(正数为前， 负数为后)
        int forward = foodX * game.dx + foodY * game.dy;
        // 食物在行进方向哪边(正数为右, 负数为左)
        int sideways = foodX * (-game.dy) + foodY * game.dx;
    
        int foodForward = 1;
        if (forward < 0) {
            foodForward = 0;
        } else if (forward > 0) {
            foodForward = 2;
        }
    
        int foodSide = 1;
        if (sideways < 0) {
            foodSide = 0;
        } else if (sideways > 0) {
            foodSide = 2;
        }
    
        return (((straight * 2 + left) * 2 + right) * 3 + foodForward) * 3 + foodSide;
    }
    
    Action chooseLearningAction(const float qTable[][3], int state, float epsilon) {
    
        // 按一定概率随机探索
        if (GetRandomValue(0, 9999) < epsilon * 10000.0f) {
            return static_cast<Action>(GetRandomValue(0, 2));
        }
    
        // 否则选择Q值最大的动作
        int best = GetRandomValue(0, 2);
        for (int i = 0; i < 3; i++) {
            if (qTable[state][i] > qTable[state][best]) {
                best = i;
            }
        }
    
        return static_cast<Action>(best);
    }
    
    void updateQ(float qTable[][3], int state, Action action, float reward,
                int nextState, bool done, float alpha, float gamma) {
        int actionIndex = static_cast<int>(action);
    
        float target = reward;
    
        if (!done) {
            float bestNext = qTable[nextState][0];
            for (int i = 1; i < 3; i++) {
                if (qTable[nextState][i] > bestNext) {
                    bestNext = qTable[nextState][i];
                }
            }
            target += gamma * bestNext;
        }
    
        float& current = qTable[state][actionIndex];
        current += alpha * (target - current);
    }
    
    void trainOneStep(GameState& game, float qTable[][3], float epsilon, float alpha, float gamma) {
        int state = getState(game);
    
        Action action = chooseLearningAction(qTable, state, epsilon);
    
        applyAction(game, action);
        float reward = stepGame(game);
    
        int nextState = 0;
        if (!game.gameOver) {
            nextState = getState(game);
        }
        updateQ(qTable, state, action, reward, nextState, game.gameOver, alpha, gamma);
    
    }
    
    bool saveQTable(const float qTable[][3]) {
        std::ofstream file("qtable.txt");
    
        if (!file) {
            return false;
        }
        file.precision(9);
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                file << qTable[state][action] << ' ';
            }
    
            file << '\n';
        }
        file.close();
        return !file.fail();
    }
    
    bool loadQTable(float qTable[][3]) {
        std::ifstream file("qtable.txt");
    
        if (!file) {
            return false;
        }
        float loaded[72][3] = {};
    
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                if (!(file >> loaded[state][action]) || !std::isfinite(loaded[state][action])) {
                    return false;
                }
            }
        }
    
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                qTable[state][action] = loaded[state][action];
            }
        }
    
        return true;
    }
    
    int main() {
        GameState game{};
        float qTable[72][3] = {};
        bool loaded = loadQTable(qTable);
        bool hasExperience = false;
        for (int state = 0; state < 72; state++) {
            for (int action = 0; action < 3; action++) {
                if (qTable[state][action] != 0.0f) {
                    hasExperience = true;
                }
            }
        }
        float epsilon = 1.0f;
        if (loaded && hasExperience) {
            epsilon = 0.1f;
        }
        const float minEpsilon = 0.05f;
        const float epsilonDecay = 0.995f;
    
        const float alpha = 0.1f;
        const float gamma = 0.95f;
        int episodes = 0;
        int bestScore = 0;
        int batchScore = 0;
        int batchEpisodes = 0;
        float averageScore = 0.0f;
        int episodeSteps = 0;
    
        const int maxEpisodeSteps = 2000;   // 最大步数
    
        bool training = true;
        int testEpisodes = 0;
        int testTotalScore = 0;
    
        InitWindow(windowWidth, windowHeight, "Snake");
        SetTargetFPS(60);
    
        resetGame(game);
    
        int stepsToRun = 1;
        while (!WindowShouldClose()) {
            if (IsKeyPressed(KEY_T)) {
                training = !training;
                resetGame(game);
                episodeSteps = 0;
    
                testEpisodes = 0;
                testTotalScore = 0;
            }
            if (IsKeyPressed(KEY_SPACE)) {
                if (stepsToRun < 100) {
                    stepsToRun += 20;
                } else {
                    stepsToRun = 1;
                }
            } else if (IsKeyPressed(KEY_ESCAPE)) {
                break;
            }
    
            if (stepsToRun == 1) {
                game.elapsed += GetFrameTime();
    
                if (game.elapsed >= 0.15f) {
                    stepsToRun = 1;
                    game.elapsed -= 0.15f;
                }
            }
    
            for (int i = 0; i < stepsToRun; i++) {
                if (training) {
                    trainOneStep(game, qTable, epsilon, alpha, gamma);
                } else {
                    int state = getState(game);
    
                    Action action = chooseLearningAction(qTable, state, 0.0f);
    
                    applyAction(game, action);
                    stepGame(game);
                }
                episodeSteps += 1;
    
                if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
                    if (training) {
                        if (game.score > bestScore) {
                            bestScore = game.score;
                        }
    
                        // 记录这一局的分数
                        batchScore += game.score;
                        batchEpisodes += 1;
                        episodes += 1;
                        if (batchEpisodes == 100) {
                            averageScore = batchScore / 100.0f;
    
                            batchScore = 0;
                            batchEpisodes = 0;
                        }
    
                        // 逐渐减少随机探索
                        epsilon *= epsilonDecay;
                        if (epsilon < minEpsilon) {
                            epsilon = minEpsilon;
                        }
                    } else {
                        testEpisodes += 1;
                        testTotalScore += game.score;
                    }
    
                    resetGame(game);
                    episodeSteps = 0;
                }
            }
    
            BeginDrawing();
            ClearBackground(RAYWHITE);
            DrawRectangle(game.food.x, game.food.y, cellSize - 2, cellSize - 2, RED);
    
            for (int i = 0; i < game.length; i++) {
                DrawRectangle(game.snake[i].x, game.snake[i].y, cellSize - 2, cellSize - 2, GREEN);
            }
    
            bool danger = isDanger(game, Action::Straight);
            DrawText(danger ? "Ahead: DANGER" : "Ahead: SAFE", 10, 35, 20, danger ? RED : DARKGREEN);
    
            DrawText(TextFormat("Score: %d", game.score), 10, 10, 20, BLACK);
            if (game.gameOver) {
                DrawText("Game Over!", windowWidth / 2 - MeasureText("Game Over!", 20) / 2, windowHeight / 2 - 10, 20, RED);
                DrawText("Press R to restart", windowWidth / 2 - MeasureText("Press R to restart", 20) / 2, windowHeight / 2 + 20, 20, RED);
            }
    
            DrawText(TextFormat("Episodes: %d Best: %d", episodes, bestScore), 10, 60, 20, BLACK);
    
            DrawText(TextFormat("%d - Space to change speed", stepsToRun), 10, 85, 20, DARKGRAY);
    
            DrawText(TextFormat("Explore: %.1f%%", epsilon * 100.0f), 10, 110, 20, BLACK);
    
            DrawText(TextFormat("Last 100 avg: %.2f", averageScore), 10, 135, 20, BLACK);
    
            DrawText(training ? "TRAINING - T to switch" : "TESTING - T to switch", 10, 160, 20, BLUE);
    
            if (!training) {
                float testAverage = 0.0f;
    
                if (testEpisodes > 0) {
                    testAverage = static_cast<float>(testTotalScore) / testEpisodes;
                }
    
                DrawText(TextFormat("Test games: %d  Avg: %.2f", testEpisodes, testAverage), 10, 185, 20, BLACK);
            }
            EndDrawing();
        }
        if (!saveQTable(qTable)) {
            TraceLog(LOG_WARNING, "保存qTable.txt失败");
        }
    
        CloseWindow();
        return 0;
    }
    
    ✗ (1) • 267ms

## Assistant

还发现慢速模式没有真正限速：即使计时未满，每帧仍会走一步。我会修好它，并加入 `P` 暂停、`N` 单步。这样你能停在一次转弯后，看清它当时的 Q 值和选择。

## User

请勿直接修改我的代码

## Assistant

明白，**接下来我只讲解并提供代码片段，由你自己修改。刚才只读取了文件，还没有修改代码。**

我们先显示测试时的决策信息，分三步完成。

**1．保存一次决策的信息**

在 `main()` 的 `while` 循环前添加：

```cpp
int lastState = 0;
float lastQ[3] = {};
Action lastAction = Action::Straight;
bool hasDecision = false;
```

这些变量保存**行动之前**的状态、Q 值和选择，避免画面显示成移动后的另一种状态。

**2．在测试分支中记录**

找到测试模式里的：

```cpp
Action action = chooseLearningAction(qTable, state, 0.0f);
```

在它后面、`applyAction()` 前添加：

```cpp
lastState = state;
lastAction = action;
hasDecision = true;

for (int a = 0; a < 3; a++) {
    lastQ[a] = qTable[state][a];
}
```

**3．在绘图部分显示**

放在 `EndDrawing()` 前：

```cpp
if (!training && hasDecision) {
    DrawText(
        TextFormat("Decision state: %d", lastState),
        10, 220, 20, BLACK
    );

    const char* names[3] = {
        "Straight", "Left", "Right"
    };

    int selected = static_cast<int>(lastAction);

    for (int a = 0; a < 3; a++) {
        DrawText(
            TextFormat("%s %s: %.4f",
                       a == selected ? ">" : " ",
                       names[a],
                       lastQ[a]),
            10, 245 + a * 25, 20,
            a == selected ? BLUE : DARKGRAY
        );
    }
}
```

例如显示：

```text
Decision state: 8
  Straight: 2.1000
> Left:     3.4500
  Right:    1.8000
```

表示**它在状态 8 下，认为左转的预计累计奖励最高，因此选择左转**。注意，Left 和 Right 都相对于蛇头朝向。

另外，在按 `T` 切换模式的分支中添加：

```cpp
hasDecision = false;
```

防止切换后短暂显示上一局的信息。

先完成这部分并构建。之后我们再手动修正慢速计时、加入暂停和单步，让你能看清 S 路线中每一次转向的原因。

## User

请继续

## Assistant

这次加入 **`P` 暂停、`N` 单步**，同时修正慢速计时。你自己按下面步骤修改即可。

你目前的慢速逻辑中，`stepsToRun` 一直为 `1`，所以即使没到 `0.15` 秒，后面的循环也会执行。我们需要分开保存：

- `stepsPerFrame`：选定的速度。
- `stepsToRun`：这一帧实际要执行几步，可以为 `0`。

**1．替换循环前的速度变量**

把 `while` 前的：

```cpp
int stepsToRun = 1;
```

改成：

```cpp
int stepsPerFrame = 1;
bool paused = false;
```

**2．替换循环内的速度控制和计时代码**

保留按 `T` 切换模式的代码。把后面的空格键处理、慢速计时，一直到 `for` 循环之前，替换为：

```cpp
if (IsKeyPressed(KEY_SPACE)) {
    if (stepsPerFrame >= 100) {
        stepsPerFrame = 1;
    }
    else {
        stepsPerFrame += 20;

        if (stepsPerFrame > 100) {
            stepsPerFrame = 100;
        }
    }

    game.elapsed = 0.0f;
}

if (IsKeyPressed(KEY_P)) {
    paused = !paused;
    game.elapsed = 0.0f;
}

// 每帧重新计算，默认不移动
int stepsToRun = 0;

if (paused) {
    if (IsKeyPressed(KEY_N)) {
        stepsToRun = 1;
    }
}
else if (stepsPerFrame == 1) {
    game.elapsed += GetFrameTime();

    if (game.elapsed >= 0.15f) {
        stepsToRun = 1;
        game.elapsed -= 0.15f;
    }
}
else {
    stepsToRun = stepsPerFrame;
}
```

后面的学习和测试循环保留：

```cpp
for (int i = 0; i < stepsToRun; i++) {
    // 保留原有代码
}
```

当 `stepsToRun` 为 `0` 时，这个循环一次也不会执行，但窗口仍然正常绘制、接收按键。

**3．修改速度显示**

原来的速度显示改为：

```cpp
DrawText(
    TextFormat("Speed: %d - Space to change", stepsPerFrame),
    10, 85, 20, DARKGRAY
);
```

再在 `EndDrawing()` 前添加：

```cpp
DrawText(
    paused ? "PAUSED - N: one step, P: resume"
           : "P: pause",
    10, 330, 20, BLUE
);
```

现在这样观察：

1. 按 `T` 进入测试。
2. 按 `P` 暂停。
3. 每按一次 `N`，蛇执行一个动作。
4. 查看 `>` 标出的选择及三个 Q 值。

**面板显示的是刚刚执行那一步时、行动之前的 Q 值。** 所以按一次 `N` 后，可以结合蛇的位置变化理解这次选择。

另外，暂停不会自动切换成测试模式；如果在训练模式按 `N`，仍然会学习并更新 Q 表。请在测试模式观察 S 路线，记下一次奇怪转向时的三个 Q 值。

## User

我大概知道了，目前来看是蛇把自己困住了。简单而言就是把自己卷起来了。

## Assistant

对，这很符合当前 AI 的局限：**它知道下一格是否安全，却不知道走进去之后还有没有出路。**

蛇可能连续选择“眼前安全”的格子，逐渐卷进自己的身体。等它发现三个方向都危险时，已经来不及了。Q 值估计的是简化状态下的收益，也不保证这个具体局面一定安全。

我们先做一个小实验：**计算每个动作之后，蛇头还能到达多少空格**，暂时只显示结果。

方法叫 **洪水填充（Flood Fill）**，可以想成往蛇头所在区域倒水：

1. 在副本中模拟移动一步。
2. 从新蛇头出发，向上、下、左、右搜索。
3. 墙和蛇身视为障碍。
4. 数出能连通到的格子数量。

例如：

```text
动作       Q 值       可达格数
直走       3.20       8
左转       3.05       700
右转       2.80       0（碰撞）
```

这时就能看出：直走虽然 Q 值略高，却可能进入狭小区域。

**可达格数也只是辅助判断**：搜索时把蛇身当作静止障碍，而实际尾巴会移动，所以它不能证明某条路线一定安全。但它能帮助我们验证“卷进小空间”是不是主要死因。

下一步我们就手写这个搜索函数，先显示三个方向的可达格数，观察后再决定如何让 AI 使用它。

## User

你说的洪水填充指的是BFS吧。

## Assistant

对，**这里可以用 BFS 实现洪水填充**。你认出来了。

更准确地说：

- **洪水填充**是任务：找出起点所在的连通区域。
- **BFS 或 DFS**是完成这个任务的方法。

在我们的棋盘中，把每个格子看作节点，上下左右相邻的空格之间可以通行。从模拟移动后的蛇头开始 BFS，用队列搜索，再统计访问过的格子数即可，时间复杂度是 `O(棋盘格数)`。

不过，**它计算的是当前身体布局下的可达空间**。尾巴之后会移动，因此这个数字适合辅助判断是否进入狭小区域，不能直接保证未来一定安全。

既然你了解 BFS，我们可以直接从“模拟一步后，如何标记障碍和处理蛇尾”开始实现。

## User

好的，请继续

## User

另外提一下，我知道BFS、DFS、A*

## Assistant

那我们跳过搜索算法基础，重点看**如何正确模拟蛇的下一步，以及怎样把搜索结果接到决策面板上**。下面仍由你自己修改代码。

这里选择 BFS，只统计连通区域大小，不涉及最短路径。

**1．添加头文件**

```cpp
#include <queue>
```

**2．添加可达空间函数**

放在 `isDanger()` 后、`main()` 前：

```cpp
int reachableSpace(const GameState& game, Action action) {
    if (game.gameOver || isDanger(game, action)) {
        return 0;
    }

    // 在副本上模拟动作和移动
    GameState next = game;
    Point oldTail = next.snake[next.length - 1];

    applyAction(next, action);
    moveSnake(next.snake, next.length, next.dx, next.dy);

    // 如果吃到食物，旧尾巴不会消失
    bool willEat =
        next.snake[0].x == next.food.x &&
        next.snake[0].y == next.food.y;

    const int columns = windowWidth / cellSize;
    const int rows = windowHeight / cellSize;

    if (willEat && next.length < columns * rows) {
        next.snake[next.length] = oldTail;
        next.length += 1;
    }

    // true 表示障碍，或者已经访问过
    bool unavailable[rows][columns] = {};

    // 身体是障碍，蛇头作为搜索起点
    for (int i = 1; i < next.length; i++) {
        int x = next.snake[i].x / cellSize;
        int y = next.snake[i].y / cellSize;

        unavailable[y][x] = true;
    }

    // 搜索中使用格子坐标，不使用像素坐标
    Point start = {
        next.snake[0].x / cellSize,
        next.snake[0].y / cellSize
    };

    std::queue<Point> frontier;
    frontier.push(start);
    unavailable[start.y][start.x] = true;

    const int offsetX[4] = {1, -1, 0, 0};
    const int offsetY[4] = {0, 0, 1, -1};

    int count = 0;

    while (!frontier.empty()) {
        Point current = frontier.front();
        frontier.pop();
        count += 1;

        for (int d = 0; d < 4; d++) {
            int x = current.x + offsetX[d];
            int y = current.y + offsetY[d];

            if (x < 0 || x >= columns ||
                y < 0 || y >= rows) {
                continue;
            }

            if (unavailable[y][x]) {
                continue;
            }

            unavailable[y][x] = true;
            frontier.push(Point{x, y});
        }
    }

    return count;
}
```

这段代码有三个与蛇有关的细节：

- **先模拟移动，再标记身体障碍**，因此普通移动后的旧尾格可以进入。
- 如果吃到食物，补回旧蛇尾，使障碍与实际增长一致。
- 不调用 `stepGame()`，避免预测时生成新食物、消耗随机数，影响实际游戏。

返回值包含蛇头所在格；立即碰撞的动作返回 `0`。它只计算这一步之后的静态连通区域。

**3．把结果保存在同一份决策记录中**

在 `main()` 中，与 `lastQ` 等变量放在一起：

```cpp
int lastSpace[3] = {};
bool hasSpace = false;
```

在测试分支中，找到之前记录 Q 值的代码。在 `applyAction(game, action)` **之前**添加：

```cpp
// 只在慢速或暂停单步时搜索，避免拖慢快速测试
hasSpace = paused || stepsPerFrame == 1;

if (hasSpace) {
    for (int a = 0; a < 3; a++) {
        lastSpace[a] = reachableSpace(
            game, static_cast<Action>(a)
        );
    }
}
```

这样 Q 值和可达空间都对应**同一个行动前的局面**。

**4．修改决策面板的三行文字**

将原来显示动作 Q 值的那个 `for` 循环替换为：

```cpp
for (int a = 0; a < 3; a++) {
    const char* line;

    if (hasSpace) {
        line = TextFormat(
            "%s %s: Q=%.4f  Space=%d",
            a == selected ? ">" : " ",
            names[a], lastQ[a], lastSpace[a]
        );
    }
    else {
        line = TextFormat(
            "%s %s: Q=%.4f",
            a == selected ? ">" : " ",
            names[a], lastQ[a]
        );
    }

    DrawText(
        line, 10, 245 + a * 25, 20,
        a == selected ? BLUE : DARKGRAY
    );
}
```

构建后，进入测试模式，按 `P` 暂停、`N` 单步。观察蛇卷起来的过程中，**被选动作的 `Space` 是否明显小于其他动作**。

先只观察，不改变策略。如果三个方向的可达格数一样，也正常：它们可能仍通向同一个连通区域，而危险要到更多步之后才显现。
