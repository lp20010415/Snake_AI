import torch
import random
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from replay_buffer import ReplayBuffer
from snake_env import SnakeEnv
from dqn import update_batch
from q_network import QNetwork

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

    torch.manual_seed(12345)

    policy_net = QNetwork()
    target_net = QNetwork()
    target_net.load_state_dict(policy_net.state_dict())
    target_net.eval()

    optimizer = torch.optim.Adam(policy_net.parameters(), lr=0.0001)

    policy_before = [p.detach().clone() for p in policy_net.parameters()]
    target_before = [p.detach().clone() for p in target_net.parameters()]

    loss = update_batch(policy_net, target_net, optimizer, batch)

    policy_changed = any(not torch.equal(before, after) for before, after in zip(policy_before, policy_net.parameters()))
    target_changed = any(not torch.equal(before, after) for before, after in zip(target_before, target_net.parameters()))

    print("Loss:", loss)
    print("Policy changed:", policy_changed)
    print("Target changed:", target_changed)
finally:
    env.close()
