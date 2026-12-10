import random
import sys

from snake_env import SnakeEnv

if len(sys.argv) != 2:
    raise SystemExit("Usage: python test_env.py path/to/Snake.exe")

env = SnakeEnv(sys.argv[1])

try:
    observation = env.reset()
    print("Observation size:", len(observation))

    for step in range(50):
        action = random.randrange(3)

        observation, reward, terminated = env.step(action)

        print(
            f"Step={step + 1} Action={action} "
            f"Reward={reward:.2f} Ended={terminated}"
        )

        if terminated:
            observation = env.reset()
            print("New episode")
finally:
    env.close()

