import sys

import torch

from q_network import QNetwork
from snake_env import SnakeEnv

if len(sys.argv) != 2:
    raise SystemExit(
        "Usage: python test_network.py path/to/Snake.exe"
    )

network = QNetwork()
network.eval()

env = SnakeEnv(sys.argv[1])

try:
    observation = env.reset()

    tensor = torch.tensor(
        observation, dtype=torch.float32
    ).reshape(1, 6, 40, 50)

    with torch.no_grad():
        q_values = network(tensor)

    action = q_values.argmax(dim=1).item()

    print("Input shape:", tensor.shape)
    print("Q values:", q_values[0].tolist())
    print("Selected action:", action)

    _, reward, terminated = env.step(action)

    print("Reward:", reward)
    print("Terminated:", terminated)
finally:
    env.close()

