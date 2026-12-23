import argparse

import torch

from q_network import QNetwork
from snake_env import SnakeEnv


def evaluate(executable, weights, episodes):
    network = QNetwork()
    network.load_state_dict(torch.load(weights, map_location="cpu", weights_only=True))
    network.eval()

    scores = []
    timeouts = 0
    env = SnakeEnv(executable)

    try:
        with torch.no_grad():
            for episode in range(1, episodes + 1):
                observation = env.reset(seed=100000 + episode)
                score = 0

                for step in range(1, 20001):
                    x = torch.as_tensor(
                        observation, dtype=torch.float32
                    ).reshape(1, 6, 40, 50)

                    action = network(x).argmax(dim=1).item()
                    observation, reward, terminated = env.step(action)

                    # 当前环境中，吃到食物会给正奖励
                    if reward > 0:
                        score += 1
                    if terminated:
                        break
                else:
                    timeouts += 1

                scores.append(score)
                print(f"episode={episode} food={score} steps={step}", flush=True)

        print(f"Average food: {sum(scores) / len(scores):.2f}")
        print(f"Best food: {max(scores)}")
        print(f"Step limit reached: {timeouts}/{episodes}")
    finally:
        env.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("executable")
    parser.add_argument("weights")
    parser.add_argument("--episodes", type=int, default=5)
    args = parser.parse_args()
    if args.episodes < 1:
        parser.error("--episodes must be at least 1")
    evaluate(args.executable, args.weights, args.episodes)