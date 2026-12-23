import argparse
from collections import deque
import random

import torch

from dqn import update_batch
from q_network import QNetwork, CompactQNetwork
from replay_buffer import ReplayBuffer
from snake_env import SnakeEnv


def choose_action(policy_net, observation, epsilon, device):
    if random.random() < epsilon:
        return random.randrange(3)

    x = torch.as_tensor(observation, dtype=torch.float32, device=device).reshape(1, 6, 40, 50)

    with torch.no_grad():
        return policy_net(x).argmax(dim=1).item()


def food_potential(observation, scale):
    rows, cols = 40, 50
    cells = rows * cols

    # 第 0 个通道是蛇头，第 2 个通道是食物
    head = observation.index(1.0, 0, cells)
    food = observation.index(1.0, 2 * cells, 3 * cells) - 2 * cells

    head_y, head_x = divmod(head, cols)
    food_y, food_x = divmod(food, cols)
    distance = abs(head_x - food_x) + abs(head_y - food_y)

    return -scale * distance / (rows + cols - 2)


def train(executable, total_steps, output, gamma, shaping_scale=0.0, init_weights=None, epsilon_start=1.0, compact=False):
    random.seed(12345)
    torch.manual_seed(12345)
    env_rng = random.Random(12345)
    mirror_rng = random.Random(54321)

    device = torch.device("cpu")
    network_type = CompactQNetwork if compact else QNetwork
    policy_net = network_type().to(device)

    if init_weights is not None:
        weights = torch.load(init_weights, map_location=device, weights_only=True)
        policy_net.load_state_dict(weights)

    target_net = network_type().to(device)
    target_net.load_state_dict(policy_net.state_dict())
    target_net.eval()

    optimizer = torch.optim.Adam(policy_net.parameters(), lr=0.0001)
    buffer = ReplayBuffer(capacity=1000)

    warmup_steps = 256
    batch_size = 32
    train_every = 4
    sync_every = 250
    max_episode_steps = 20000

    recent_returns = deque(maxlen=20)
    episode_return = 0.0
    episode_steps = 0
    episodes = 0
    updates = 0
    foods_seen = 0
    food_collected = [0, 0, 0]
    food_sampled = [0, 0, 0]
    last_loss = None

    env = SnakeEnv(executable)
    try:
        observation = env.reset(seed=env_rng.randrange(2**32))

        for step in range(1, total_steps + 1):
            progress = max(0, step - warmup_steps) / 20000
            epsilon = max(0.05, epsilon_start - (epsilon_start - 0.05) * progress)
            # epsilon = epsilon_start

            action = choose_action(policy_net, observation, epsilon, device)
            next_observation, reward, terminated = env.step(action)

            if reward > 0:
                foods_seen += 1
                food_collected[action] += 1

            training_reward = reward

            if shaping_scale > 0.0:
                current_phi = food_potential(observation, shaping_scale)
                next_phi = (
                    0.0 if terminated
                    else food_potential(next_observation, shaping_scale)
                )
                training_reward += gamma * next_phi - current_phi

            buffer.add(
                observation, action, training_reward, next_observation, terminated
            )

            episode_return += reward
            episode_steps += 1

            if len(buffer) >= warmup_steps and step % train_every == 0:
                batch = buffer.sample(batch_size)
                
                for transition in batch:
                  # 进食给 +10，当前这组奖励塑形参数下可用 > 5 识别
                  if transition.reward > 5:
                      food_sampled[transition.action] += 1
                
                last_loss = update_batch(policy_net, target_net, optimizer, batch, gamma=gamma)
                updates += 1

                if updates % sync_every == 0:
                    target_net.load_state_dict(policy_net.state_dict())

            if terminated or episode_steps >= max_episode_steps:
                recent_returns.append(episode_return)
                episodes += 1
                observation = env.reset(seed=env_rng.randrange(2**32))
                episode_return = 0.0
                episode_steps = 0
            else:
                observation = next_observation

            if step % 1000 == 0 or step == total_steps:
                avg = (
                    f"{sum(recent_returns) / len(recent_returns):.2f}"
                    if recent_returns else "-"
                )
                loss = f"{last_loss:.4f}" if last_loss is not None else "-"
                print(
                    f"steps={step} updates={updates} episodes={episodes} "
                    f"epsilon={epsilon:.3f} loss={loss} avg_return={avg} foods_seen={foods_seen}",
                    f" food_collected={food_collected} food_sampled={food_sampled}",
                    flush=True,
                )

    finally:
        env.close()

    torch.save(policy_net.state_dict(), output)
    print(f"Saved {output}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("executable")
    parser.add_argument("--steps", type=int, default=5000)
    parser.add_argument("--gamma", type=float, default=0.95)
    parser.add_argument("--shaping-scale", type=float, default=0.0)
    parser.add_argument("--init-weights")
    parser.add_argument("--epsilon-start", type=float, default=1.0)
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--output", default="snake_dqn_first.pt")
    args = parser.parse_args()

    if args.steps < 256:
        parser.error("--steps must be at least 256 to perform an update")

    if not 0.05 <= args.epsilon_start <= 1.0:
        parser.error("--epsilon-start must be between 0.05 and 1.0")

    train(
        args.executable, args.steps, args.output, args.gamma, args.shaping_scale,
        init_weights=args.init_weights,
        epsilon_start=args.epsilon_start,
        compact=args.compact
    )
