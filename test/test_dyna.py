from snake_env import SnakeEnv
import random

executable = r".\build-vscode\Snake.exe"
env_a = SnakeEnv(executable, compact=True)
env_b = SnakeEnv(executable, compact=True)

try:
    env_a.reset(seed=100022)
    env_b.reset(seed=100022)

    for step in range(100):
        action = random.randrange(3)

        predicted = env_a.peek(action)

        actual_a = env_a.step(action)
        actual_b = env_b.step(action)

        assert actual_a == actual_b

        if predicted is not None:
            assert predicted == actual_a

        if actual_a[2]:
            seed = 100022 + step
            env_a.reset(seed=seed)
            env_b.reset(seed=seed)

    print("Simulation check passed")

finally:
    env_a.close()
    env_b.close()