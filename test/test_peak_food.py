from snake_env import SnakeEnv

executable = r".\build-vscode\Snake.exe"
env_a = SnakeEnv(executable)
env_b = SnakeEnv(executable)

try:
    # 固定开局，蛇头在 (5, 5)，食物在 (10, 10)。
    assert env_a.reset() == env_b.reset()

    # 往右五格，右转朝下，再往下三格。
    for action in [0] * 5 + [2] + [0] * 3:
        before_a, reward_a, done_a = env_a.step(action)
        before_b, reward_b, done_b = env_b.step(action)
        assert (before_a, reward_a, done_a) == (before_b, reward_b, done_b)
        assert not done_a and reward_a < 0

    # 此时食物就在前面。只有 A 提前模拟了一次。
    predicted = env_a.peek(0)
    assert predicted is not None
    predicted_board, predicted_reward, predicted_done = predicted

    actual_a = env_a.step(0)
    actual_b = env_b.step(0)
    assert actual_a == actual_b, "peek 改变了真实游戏"

    actual_board, actual_reward, actual_done = actual_a
    assert predicted_reward == actual_reward == 10.0
    assert predicted_done == actual_done == False

    cells = 40 * 50
    assert sum(v > 0 for v in before_a[cells:2 * cells]) == 4
    assert sum(v > 0 for v in predicted_board[cells:2 * cells]) == 5

    # 头、身体、朝向、长度应相同。食物通道允许不同。
    assert predicted_board[:2 * cells] == actual_board[:2 * cells]
    assert predicted_board[3 * cells:] == actual_board[3 * cells:]

    print("Eating peek check passed")
finally:
    env_a.close()
    env_b.close()
