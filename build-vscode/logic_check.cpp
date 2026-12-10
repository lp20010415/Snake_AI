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
