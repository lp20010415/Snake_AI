#include "raylib.h"
#include "main.h"
#include <fstream>
#include <cmath>
#include <queue>
#include <deque>
#include <sstream>
#include <iomanip>
#include <chrono>
#include <iostream>
#include <string>
#include <array>
#include <random>

const int cellSize = 20;
const int windowWidth = 1000;     // 1000 / 20 = 50
const int windowHeight = 800;     // 800 / 20 = 40

constexpr int boardColumns = windowWidth / cellSize;
constexpr int boardRows = windowHeight / cellSize;
constexpr int boardCells = boardColumns * boardRows;

constexpr int observationChannels = 6;
constexpr int observationSize = observationChannels * boardCells;

using Observation = std::array<float, observationSize>;

const int stateCount = 72 * 8 * 8;    // 576种状态
int updateCount[stateCount][3] = {};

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

Observation makeObservation(const GameState& game) {
    Observation observation{};

    // 一维数组存二维数组的坐标，这里是获取二维的坐标
    auto index = [](int channel, int x, int y) {
        return channel * boardCells + y * boardColumns + x;
    };

    for (int i = 0; i < game.length; i++) {
        int x = game.snake[i].x / cellSize;
        int y = game.snake[i].y / cellSize;

        if (game.snake[i].x < 0 || game.snake[i].y < 0 || x >= boardColumns || y >= boardRows) {
            continue;
        }

        if (i == 0) {
            observation[index(0, x, y)] = 1.0f;
        } else {
            observation[index(1, x, y)] = static_cast<float>(game.length - i) / game.length;
        }
    }

    int foodX = game.food.x / cellSize;
    int foodY = game.food.y / cellSize;

    observation[index(2, foodX, foodY)] = 1.0f;

    float directionX = static_cast<float>(game.dx) / cellSize;
    float directionY = static_cast<float>(game.dy) / cellSize;
    float lengthRatio = static_cast<float>(game.length) / boardCells;

    for (int y = 0; y < boardRows; y++) {
        for (int x = 0; x < boardColumns; x++) {
            observation[index(3, x, y)] = directionX;
            observation[index(4, x, y)] = directionY;
            observation[index(5, x, y)] = lengthRatio;
        }
    }

    return observation;
}

enum class Action {
    Straight = 0,
    TurnLeft = 1,
    TurnRight = 2
};

struct ReplayFrame {
    GameState before;
    int step;
    int state;
    Action action;
    float q[3];

    Point target;
    float reward;
    bool done;

    int updates[3];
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

void spawnFood(Point& food, const Point snake[], int length,
                std::mt19937* simulationRng = nullptr) {
    auto randomCell = [simulationRng](int last) {
        if (simulationRng == nullptr) {
            return GetRandomValue(0, last);
        }
        return std::uniform_int_distribution<int>(0, last)(*simulationRng);
    };
    bool onSnake;

    do {
        onSnake = false;
        food.x = randomCell(boardColumns - 1) * cellSize;
        food.y = randomCell(boardRows - 1) * cellSize;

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

float stepGame(GameState& game, std::mt19937* simulationRng = nullptr) {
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
        spawnFood(game.food, game.snake, game.length, simulationRng);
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

int reachableSpace(const GameState& game, Action action) {
    if (game.gameOver || isDanger(game, action)) {
        return 0;
    }

    GameState next = game;
    Point oldTail = next.snake[next.length - 1];

    applyAction(next, action);
    moveSnake(next.snake, next.length, next.dx, next.dy);

    bool willEat = next.snake[0].x == next.food.x && next.snake[0].y == next.food.y;

    const int columns = windowWidth / cellSize;
    const int rows = windowHeight / cellSize;

    if (willEat && next.length < columns * rows) {
        next.snake[next.length] = oldTail;
        next.length += 1;
    }

    bool unavailable[rows][columns] = {};

    for (int i = 1; i < next.length; i++) {
        int x = next.snake[i].x / cellSize;
        int y = next.snake[i].y / cellSize;

        unavailable[y][x] = true;
    }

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

            if (x < 0 || x >= columns || y < 0 || y >= rows) {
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

bool canReachTail(const GameState& game, Action action) {
    if (game.gameOver || isDanger(game, action)) {
        return false;
    }

    GameState next = game;
    Point oldTail = next.snake[next.length - 1];

    applyAction(next, action);
    moveSnake(next.snake, next.length, next.dx, next.dy);

    const int columns = windowWidth / cellSize;
    const int rows = windowHeight / cellSize;

    bool willEat = next.snake[0].x == next.food.x && next.snake[0].y == next.food.y;

    if (willEat && next.length < columns * rows) {
        next.snake[next.length] = oldTail;
        next.length += 1;
    }

    Point start = {
        next.snake[0].x / cellSize,
        next.snake[0].y / cellSize
    };

    Point target = {
        next.snake[next.length - 1].x / cellSize,
        next.snake[next.length - 1].y / cellSize
    };

    bool unavailable[rows][columns] = {};

    for (int i = 1; i < next.length - 1; i++) {
        int x = next.snake[i].x / cellSize;
        int y = next.snake[i].y / cellSize;
        unavailable[y][x] = true;
    }

    std::queue<Point> frontier;
    frontier.push(start);
    unavailable[start.y][start.x] = true;

    const int offsetX[4] = {1, -1, 0, 0};
    const int offsetY[4] = {0, 0, -1, 1};

    while (!frontier.empty()) {
        Point current = frontier.front();
        frontier.pop();

        if (current.x == target.x && current.y == target.y) return true;

        for (int d = 0; d < 4; d++) {
            int x = current.x + offsetX[d];
            int y = current.y + offsetY[d];

            if (x < 0 || x >= columns || y < 0 || y >= rows) continue;

            if (unavailable[y][x]) continue;

            unavailable[y][x] = true;
            frontier.push(Point{x, y});
        }
    }

    return false;
    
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

    int baseState = (((straight * 2 + left) * 2 + right) * 3 + foodForward) * 3 + foodSide;

    int smallStraight = reachableSpace(game, Action::Straight) < game.length;
    int smallLeft = reachableSpace(game, Action::TurnLeft) < game.length;
    int smallRight = reachableSpace(game, Action::TurnRight) < game.length;
    int spaceState = (smallStraight * 2 + smallLeft) * 2 + smallRight;

    int currentState = baseState * 8 + spaceState;

    int tailStraight = canReachTail(game, Action::Straight);
    int tailLeft = canReachTail(game, Action::TurnLeft);
    int tailRight = canReachTail(game, Action::TurnRight);

    int tailState = (tailStraight * 2 + tailLeft) * 2 + tailRight;

    return currentState * 8 + tailState;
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
    updateCount[state][actionIndex] += 1;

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
    std::ofstream file("qtable_v3.txt");

    if (!file) {
        return false;
    }
    file.precision(9);
    for (int state = 0; state < stateCount; state++) {
        for (int action = 0; action < 3; action++) {
            file << qTable[state][action] << ' ';
        }

        file << '\n';
    }
    file.close();
    return !file.fail();
}

bool loadQTable(float qTable[][3]) {
    std::ifstream file("qtable_v3.txt");

    if (!file) {
        return false;
    }
    float loaded[stateCount][3] = {};

    for (int state = 0; state < stateCount; state++) {
        for (int action = 0; action < 3; action++) {
            if (!(file >> loaded[state][action]) || !std::isfinite(loaded[state][action])) {
                return false;
            }
        }
    }

    for (int state = 0; state < stateCount; state++) {
        for (int action = 0; action < 3; action++) {
            qTable[state][action] = loaded[state][action];
        }
    }

    return true;
}

int straightClearance(const GameState& game, Action action) {
    GameState next = game;
    applyAction(next, action);

    Point position = game.snake[0];
    int count = 0;

    while (true)
    {
        position.x += next.dx;
        position.y += next.dy;

        if (isOutSide(position)) {
            return count;
        }

        bool blocked = false;

        for (int i = 1; i < game.length; i++) {
            if (position.x == game.snake[i].x && position.y == game.snake[i].y) {
                blocked = true;
                break;
            }
        }

        if (blocked) {
            return count;
        }

        count += 1;
    }
    
}

void copyReplay(const ReplayFrame& frame,
                int index, int total) {
    std::ostringstream text;
    text << std::setprecision(9);

    text << "REPLAY " << index + 1 << "/" << total
         << " Step:" << frame.step << '\n';

    text << "Before move State:" << frame.state
         << " Length:" << frame.before.length << '\n';

    text << "Head=("
         << frame.before.snake[0].x << ","
         << frame.before.snake[0].y << ")"
         << " Direction=("
         << frame.before.dx << ","
         << frame.before.dy << ")"
         << " Food=("
         << frame.before.food.x << ","
         << frame.before.food.y << ")\n";

    const char* names[3] = {
        "Straight", "Left", "Right"
    };

    int selected = static_cast<int>(frame.action);

    for (int a = 0; a < 3; a++) {
        Action action = static_cast<Action>(a);

        text << (a == selected ? ">" : " ")
             << names[a]
             << " Q=" << frame.q[a]
             << " Updates=" << frame.updates[a]
             << " Space=" << reachableSpace(frame.before, action)
             << " Tail="
             << (canReachTail(frame.before, action) ? "YES" : "NO")
             << " "
             << (isDanger(frame.before, action) ? "DANGER" : "SAFE")
             << " Clear=" << straightClearance(frame.before, action)
             << '\n';
    }

    text << "Reward:" << frame.reward
         << " Ended:" << (frame.done ? "YES" : "NO")
         << '\n';

    std::string result = text.str();
    SetClipboardText(result.c_str());
}

void drawReplay(const ReplayFrame& frame, int index, int total) {
    const GameState& scene = frame.before;

    BeginDrawing();
    ClearBackground(RAYWHITE);

    DrawRectangle(scene.food.x, scene.food.y, cellSize - 2, cellSize - 2, RED);

    for (int i = scene.length - 1; i >= 0; i--) {
        DrawRectangle(scene.snake[i].x, scene.snake[i].y, cellSize - 2, cellSize - 2, i == 0 ? BLUE : GREEN);
    }

    DrawRectangleLines(frame.target.x, frame.target.y, cellSize, cellSize, ORANGE);

    int panelX = windowWidth - 470;

    // DrawRectangle(panelX, 0, 470, 245, Fade(RAYWHITE, 0.95f));

    DrawText(TextFormat("REPLAY %d/%d  Step: %d", index + 1, total, frame.step), panelX + 10, 10, 20, BLUE);

    DrawText(TextFormat("Before move | State: %d  Length: %d", frame.state, scene.length), panelX + 10, 40, 18, BLACK);

    const char* names[3] = {"Straight", "Left", "Right"};
    int selected = static_cast<int>(frame.action);

    for (int a = 0; a < 3; a++) {
        Action action = static_cast<Action>(a);
        int clear = straightClearance(scene, action);

        int space = reachableSpace(scene, action);
        bool danger = isDanger(scene, action);
        bool tailConnected = canReachTail(scene, action);

        int y = 75 + a * 65;
        Color color = a == selected ? BLUE : DARKGRAY;

        DrawText(
            TextFormat("%s %s Q=%.9g Updates=%d",
                a == selected ? ">" : " ",
                names[a], frame.q[a], frame.updates[a]),
            panelX + 10, y, 18, color
        );

        DrawText(
            TextFormat("Space=%d  Tail=%s  %s",
                    space,
                    tailConnected ? "YES" : "NO",
                    danger ? "DANGER" : "SAFE"),
            panelX + 25, y + 20, 18, color
        );

        DrawText(
            TextFormat("Clear=%d cells", clear),
            panelX + 25, y + 40, 18, color
        );
    }


    DrawText(
        TextFormat("Reward: %.2f  Ended: %s",
                   frame.reward, frame.done ? "YES" : "NO"),
        panelX + 10, 280, 18, BLACK
    );

    DrawText(
        "Orange box: target of selected action",
        panelX + 10, 305, 18, ORANGE
    );

    DrawText(
        "Left/Right: browse | R: exit replay",
        panelX + 10, 335, 18, DARKGRAY
    );

    EndDrawing();
}

int runHeadlessTraining(int durationSeconds) {
    float qTable[stateCount][3] = {};
    bool loaded = loadQTable(qTable);

    bool hasExperience = false;

    for (int s = 0; s < stateCount; s++) {
        for (int a = 0; a < 3; a++) {
            if (qTable[s][a] != 0.0f) {
                hasExperience = true;
            }
        }
    }

    float epsilon = hasExperience ? 0.1f : 1.0f;

    const float alpha = 0.1f;
    const float gamma = 0.95f;
    const float epsilonDecay = 0.995f;
    const float minEpsilon = 0.05f;
    const int maxEpisodeSteps = 20000;

    SetRandomSeed(12345);

    GameState game{};
    resetGame(game);

    int state = getState(game);
    int episodeSteps = 0;

    long long totalSteps = 0;
    long long episodes = 0;
    long long totalScore = 0;
    int bestScore = 0;

    using Clock = std::chrono::steady_clock;
    auto start = Clock::now();

    double nextReport = 5.0;

    std::cout
        << "Headless training\n"
        << "Loaded: " << (loaded ? "YES" : "NO") << '\n'
        << "Duration: " << durationSeconds << " seconds\n"
        << "Model: qtable_v3.txt (current directory)\n"
        << std::flush;

    while (true)
    {
        Action action = chooseLearningAction(qTable, state, epsilon);

        applyAction(game, action);
        float reward = stepGame(game);

        int nextState = 0;

        if (!game.gameOver) {
            nextState = getState(game);
        }

        updateQ(qTable, state, action, reward, nextState, game.gameOver, alpha, gamma);

        totalSteps += 1;
        episodeSteps += 1;

        if (game.gameOver || episodeSteps >= maxEpisodeSteps) {
            episodes += 1;
            totalScore += game.score;

            if (game.score > bestScore) {
                bestScore = game.score;
            }

            epsilon *= epsilonDecay;

            if (epsilon < minEpsilon) {
                epsilon = minEpsilon;
            }

            resetGame(game);
            episodeSteps = 0;
            state = getState(game);
        } else {
            state = nextState;
        }

        if (totalSteps % 256 != 0) {
            continue;
        }

        double elapsed = std::chrono::duration<double>(Clock::now() - start).count();

        if (elapsed >= nextReport) {
            double average = episodes > 0 ? static_cast<double>(totalScore) / episodes : 0.0;

            std::cout
                << std::fixed << std::setprecision(2)
                << "Time=" << elapsed
                << "s Steps=" << totalSteps
                << " Steps/s=" << totalSteps / elapsed
                << " Episodes=" << episodes
                << " Avg=" << average
                << " Best=" << bestScore
                << " Epsilon=" << epsilon
                << '\n' << std::flush;
            
            if (!saveQTable(qTable)) {
                std::cerr << "Checkpoint save failed\n";
            }

            nextReport = elapsed + 5.0;
        }
        if (elapsed >= durationSeconds) {
            break;
        }
    }

    if (!saveQTable(qTable)) {
        std::cerr << "Final Save failed\n";
        return 1;
    }

    std::cout << "Training finished. Model saved.\n";
    return 0;
}


bool leadsToDeadEnd(const GameState& game, Action action) {
    if (game.gameOver || isDanger(game, action)) {
        return false;
    }

    GameState next = game;
    Point oldTail = game.snake[game.length - 1];

    applyAction(next, action);
    moveSnake(next.snake, next.length, next.dx, next.dy);

    bool ateFood = next.snake[0].x == game.food.x &&
                   next.snake[0].y == game.food.y;

    if (ateFood) {
        next.snake[next.length++] = oldTail;
        if (next.length == boardCells) {
            return false;  // 填满棋盘，本局获胜。
        }
    }

    return isDanger(next, Action::Straight) &&
           isDanger(next, Action::TurnLeft) &&
           isDanger(next, Action::TurnRight);
}



std::array<float, 5> makeCompactObservation(const GameState& game) {
    if (game.gameOver) {
        return {};
    }

    int foodX = (game.food.x - game.snake[0].x) / cellSize;
    int foodY = (game.food.y - game.snake[0].y) / cellSize;

    int dx = game.dx / cellSize;
    int dy = game.dy / cellSize;

    float forward = foodX * dx + foodY * dy;
    float right = -foodX * dy + foodY * dx;

    const float scale = 49.0f;

    return {
        forward / scale,
        right / scale,
        static_cast<float>(isDanger(game, Action::Straight)),
        static_cast<float>(isDanger(game, Action::TurnLeft)),
        static_cast<float>(isDanger(game, Action::TurnRight))
    };
}

bool canSurvive(const GameState& game, Action action, int steps) {
    if (game.gameOver || isDanger(game, action)) {
        return false;
    }

    GameState next = game;
    applyAction(next, action);
    moveSnake(next.snake, next.length, next.dx, next.dy);

    if (steps == 1 ||
        (next.snake[0].x == next.food.x && next.snake[0].y == next.food.y)) {
        return true;
    }

    for (Action candidate : {Action::Straight, Action::TurnLeft, Action::TurnRight}) {
        if (canSurvive(next, candidate, steps - 1)) {
            return true;
        }
    }
    return false;
}

void sendObservation(const GameState& game, float reward, bool compact = false, int lookaheadDepth = 0) {
    std::cout << std::setprecision(9)
              << reward << ' '
              << (game.gameOver ? 1 : 0);

    if (compact) {
        for (float value : makeCompactObservation(game)) {
            std::cout << ' ' << value;
        }
        if (lookaheadDepth > 0) {
            for (Action action : {Action::Straight, Action::TurnLeft, Action::TurnRight}) {
                bool deadEnd = lookaheadDepth == 2
                    ? leadsToDeadEnd(game, action)
                    : !game.gameOver && !isDanger(game, action) &&
                      !canSurvive(game, action, lookaheadDepth);
                std::cout << ' ' << static_cast<int>(deadEnd);
            }
        }
    } else {
        for (float value : makeObservation(game)) {
            std::cout << ' ' << value;
        }
    }

    std::cout << '\n' << std::flush;
}

int runEnviroment(bool compact = false, int lookaheadDepth = 0) {
    SetTraceLogLevel(LOG_NONE);
    SetRandomSeed(12345);
    std::mt19937 simulationRng(54321u);

    GameState game{};
    bool initialized = false;

    std::string command;

    while (std::cin >> command) {
        if (command == "reset") {
            resetGame(game);
            initialized = true;

            sendObservation(game, 0.0f, compact, lookaheadDepth);
        } else if (command == "reset_random") {
            unsigned int seed;

            if (!(std::cin >> seed)) {
                return 1;
            }

            SetRandomSeed(seed);

            resetGame(game);
            spawnFood(game.food, game.snake, game.length);

            initialized = true;
            sendObservation(game, 0.0f, compact, lookaheadDepth);
        }else if (command == "peek") {
            int actionId;

            if (!(std::cin >> actionId)) {
                return 1;
            }

            if (!initialized || game.gameOver ||
                actionId < 0 || actionId > 2) {
                std::cout << "ERROR invalid peek\n" << std::flush;
                continue;
            }

            // 复制当前游戏状态
            GameState next = game;
            applyAction(next, static_cast<Action>(actionId));
            
            float reward = stepGame(next, &simulationRng);
            // Point target = {
            //     next.snake[0].x + next.dx,
            //     next.snake[0].y + next.dy
            // };

            // // 吃到食物会生成随机食物，暂时跳过这种模拟
            // if (target.x == next.food.x &&
            //     target.y == next.food.y) {
            //     std::cout << "SKIP\n" << std::flush;
            //     continue;
            // }

            // float reward = stepGame(next);

            sendObservation(next, reward, compact, lookaheadDepth);
        } else if (command == "step") {
            int actionId;

            if (!(std::cin >> actionId)) {
                return 1;
            }

            if (!initialized || game.gameOver) {
                std::cout << "ERROR reset required\n"
                          << std::flush;
                continue;
            }

            if (actionId < 0 || actionId > 2) {
                std::cout << "ERROR invalid action\n"
                          << std::flush;
                continue;
            }

            applyAction(game, static_cast<Action>(actionId));

            float reward = stepGame(game);
            sendObservation(game, reward, compact, lookaheadDepth);
        } else if (command == "quit") {
            return 0;
        } else {
            std::cout << "ERROR unknown command\n"
                      << std::flush;
        }
    }

    return 0;
}

int main(int argc, char* argv[]) {
    if (argc >= 2 && std::string(argv[1]) == "--env") {
        return runEnviroment();
    }
    if (argc >= 2 && std::string(argv[1]) == "--train") {
        int seconds = 60;

        if (argc >= 3) {
            try {
                seconds = std::stoi(argv[2]);
            } catch (...) {
                std::cerr << "Invalid duration\n";
                return 1;
            }
        }
        if (seconds <= 0) {
            std::cerr << "Duration must be positive\n";
            return 1;
        }

        return runHeadlessTraining(seconds);
    }
    if (argc >= 2 && std::string(argv[1]) == "--env-compact") {
        return runEnviroment(true);
    }
    if (argc >= 2 && std::string(argv[1]) == "--env-lookahead") {
        return runEnviroment(true, 2);
    }
    if (argc >= 2 && std::string(argv[1]) == "--env-lookahead5") {
        return runEnviroment(true, 5);
    }

    GameState game{};
    float qTable[stateCount][3] = {};
    bool loaded = loadQTable(qTable);
    bool hasExperience = false;
    for (int state = 0; state < stateCount; state++) {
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

    const int maxEpisodeSteps = 20000;   // 最大步数

    bool training = true;
    int testEpisodes = 0;
    int testTotalScore = 0;

    InitWindow(windowWidth, windowHeight, "Snake");
    SetTargetFPS(60);

    resetGame(game);
    Observation observation = makeObservation(game);

    int headCount = 0;
    int bodyCount = 0;
    int foodCount = 0;

    for (int i = 0; i < boardCells; i++) {
        if (observation[i] > 0.0f) {
            headCount += 1;
        }
        if (observation[boardCells + i] > 0.0f) {
            bodyCount += 1;
        }
        if (observation[2 * boardCells + i] > 0.0f) {
            foodCount += 1;
        }
    }
    std::cout
    << "Observation values: " << observation.size()
    << "\nHead cells: " << headCount
    << "\nBody cells: " << bodyCount
    << "\nFood cells: " << foodCount
    << '\n';

    int stepsPerFrame = 1; 
    bool paused = false;
    
    int lastState = 0;
    float lastQ[3] = {};
    Action lastAction = Action::Straight;
    bool hasDecision = false;

    int lastSpace[3] = {};
    bool hasSpace = false;
    bool lastDanger[3] = {};

    std::deque<ReplayFrame> histroy;
    const int replayLimit = 300;
    bool replaying = false;
    int replayIndex = 0;

    while (!WindowShouldClose()) {
        if (!training && IsKeyPressed(KEY_R)) {
            if (replaying) {
                replaying = false;
            } else if (!histroy.empty()) {
                replaying = true;
                replayIndex = static_cast<int>(histroy.size()) - 1;
            }

            paused = true;
            game.elapsed = 0.0f;
        }
        if (replaying) {
            if (IsKeyPressed(KEY_C)) {
                copyReplay(
                    histroy[replayIndex],
                    replayIndex,
                    static_cast<int>(histroy.size())
                );
            }
            if (IsKeyPressed(KEY_LEFT) && replayIndex > 0) {
                replayIndex -= 1;
            }
            if (IsKeyPressed(KEY_RIGHT) && replayIndex + 1 < static_cast<int>(histroy.size())) {
                replayIndex += 1;
            }
            drawReplay(histroy[replayIndex], replayIndex, static_cast<int>(histroy.size()));

            continue;
        }
        if (IsKeyPressed(KEY_T)) {
            histroy.clear();
            training = !training;
            hasDecision = false;
            resetGame(game);
            episodeSteps = 0;

            testEpisodes = 0;
            testTotalScore = 0;
        }
        if (IsKeyPressed(KEY_SPACE)) {
            if (stepsPerFrame < 100) {
                stepsPerFrame += 20;
                if (stepsPerFrame > 100) {
                    stepsPerFrame = 100;
                }
            } else {
                stepsPerFrame = 1;
            }
            game.elapsed = 0.0f;
        } else if (IsKeyPressed(KEY_ESCAPE)) {
            break;
        }
        if (IsKeyPressed(KEY_P)) {
            paused = !paused;
            game.elapsed = 0.0f;
        }

        int stepsToRun = 0;
        if (paused) {
            if (IsKeyPressed(KEY_N)) {
                stepsToRun = 1;
            }
        } else if (stepsPerFrame == 1) {
            game.elapsed += GetFrameTime();

            if (game.elapsed >= 0.15f) {
                stepsToRun = 1;
                game.elapsed -= 0.15f;
            }
        } else {
            stepsToRun = stepsPerFrame;
        }

        for (int i = 0; i < stepsToRun; i++) {
            if (!training && (game.gameOver || episodeSteps >= maxEpisodeSteps)) {
                histroy.clear();
                resetGame(game);
                episodeSteps = 0;
                hasDecision = false;
                hasSpace = false;
                break;
            }

            if (training) {
                trainOneStep(game, qTable, epsilon, alpha, gamma);
            } else {
                int state = getState(game);

                Action action = chooseLearningAction(qTable, state, 0.0f);

                lastState = state;
                lastAction = action;
                hasDecision = true;
                for (int a = 0; a < 3; a++) {
                    lastQ[a] = qTable[state][a];
                    lastDanger[a] = isDanger(game, static_cast<Action>(a));
                }

                hasSpace = paused || stepsPerFrame == 1;

                if (hasSpace) {
                    for (int a = 0; a < 3; a++) {
                        lastSpace[a] = reachableSpace(game, static_cast<Action>(a));
                    }
                }

                ReplayFrame frame{};
                frame.before = game;
                frame.step = episodeSteps + 1;
                frame.state = state;
                frame.action = action;

                for (int a = 0; a < 3; a++) {
                    frame.q[a] = qTable[state][a];
                    frame.updates[a] = updateCount[state][a];
                }
                
                applyAction(game, action);
                frame.reward = stepGame(game);
                frame.target = game.snake[0];
                frame.done = game.gameOver || frame.step >= maxEpisodeSteps;

                histroy.push_back(frame);

                if (static_cast<int>(histroy.size()) > replayLimit) {
                    histroy.pop_front();
                }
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
                
                if (training) {
                    resetGame(game);
                    episodeSteps = 0;
                } else {
                    paused = true;
                    game.elapsed = 0.0f;
                    break;
                }
            }
        }

        BeginDrawing();
        ClearBackground(RAYWHITE);
        DrawRectangle(game.food.x, game.food.y, cellSize - 2, cellSize - 2, RED);

        for (int i = 0; i < game.length; i++) {
            if (i == 0) {
                DrawRectangle(game.snake[i].x, game.snake[i].y, cellSize - 2, cellSize - 2, BLUE);
            } else if (i == 1) {
                DrawRectangle(game.snake[i].x, game.snake[i].y, cellSize - 2, cellSize - 2, BLUE);
            } else {
                DrawRectangle(game.snake[i].x, game.snake[i].y, cellSize - 2, cellSize - 2, GREEN);
            }
        }

        bool danger = isDanger(game, Action::Straight);
        DrawText(danger ? "Ahead: DANGER" : "Ahead: SAFE", 10, 35, 20, danger ? RED : DARKGREEN);

        DrawText(TextFormat("Score: %d", game.score), 10, 10, 20, BLACK);
        if (game.gameOver) {
            const char* reason = episodeSteps >= maxEpisodeSteps ? "Max steps reached" : "Snake died";
            DrawText(reason, windowWidth / 2 - MeasureText("Game Over!", 20) / 2, windowHeight / 2 - 10, 20, RED);
            DrawText("R: replay | N: restart when paused", windowWidth / 2 - MeasureText("R: replay | N: restart when paused", 20) / 2, windowHeight / 2 + 20, 20, RED);
        }

        DrawText(TextFormat("Episodes: %d Best: %d", episodes, bestScore), 10, 60, 20, BLACK);

        DrawText(TextFormat("%d - Space to change speed", stepsPerFrame), 10, 85, 20, DARKGRAY);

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

        if (!training && hasDecision) {
            DrawText(TextFormat("state: %d", lastState), 10, 220, 20, BLACK);

            const char* names[3] = {"Straight", "Left", "Right"};

            int selected = static_cast<int>(lastAction);
            for (int a = 0; a < 3; a++) {
                const char* line;

                if (hasSpace) {
                    line = TextFormat(
                        "%s %s: Q=%.4f  Space=%d  %s",
                        a == selected ? ">" : " ",
                        names[a], lastQ[a], lastSpace[a],
                        lastDanger[a] ? "DANGER" : "SAFE"
                    );
                }
                else {
                    line = TextFormat(
                        "%s %s: Q=%.4f  %s",
                        a == selected ? ">" : " ",
                        names[a], lastQ[a],
                        lastDanger[a] ? "DANGER" : "SAFE"
                    );
                }

                DrawText(
                    line, 10, 245 + a * 25, 20,
                    a == selected ? BLUE : DARKGRAY
                );
            }
        }
        DrawText(
            paused ? "PAUSED - N: one step, P: resume"
                : "P: pause",
            10, 330, 20, BLUE
        );
        
        if (!training && paused) {
            const char* reason = "Paused manually";

            if (game.gameOver) {
                reason = "Episode ended";
            } else if (episodeSteps >= maxEpisodeSteps) {
                reason = "Step limit reached";
            }

            DrawText(reason, 10, 360, 20, RED);
            DrawText(
                TextFormat("Steps: %d / %d", episodeSteps, maxEpisodeSteps),
                10, 385, 20, BLACK
            );
        }

        EndDrawing();
    }
    if (!saveQTable(qTable)) {
        TraceLog(LOG_WARNING, "保存qtable_v3.txt失败");
    }

    CloseWindow();
    return 0;
}

