import random
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from replay_buffer import ReplayBuffer
from snake_env import SnakeEnv

if len(sys.argv) != 2:
    raise SystemExit(
        "Usage: python test_buffer.py path/to/Snake.exe"
    )

env = SnakeEnv(sys.argv[1])
buffer = ReplayBuffer(capacity=1000)

try:
    observation = env.reset()

    for _ in range(100):
        action = random.randrange(3)

        next_observation, reward, terminated = env.step(action)

        buffer.add(
            observation,
            action,
            reward,
            next_observation,
            terminated,
        )

        if terminated:
            observation = env.reset()
        else:
            observation = next_observation

    batch = buffer.sample(8)

    print("Stored experiences:", len(buffer))
    print("Sampled experiences:", len(batch))
    print("Observation shape:", batch[0].observation.shape)
    print("Action:", batch[0].action)
    print("Reward:", batch[0].reward)
finally:
    env.close()
