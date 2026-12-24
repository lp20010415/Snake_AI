import argparse

import torch

from q_network import QNetwork, CompactQNetwork
from snake_env import SnakeEnv


def evaluate(executable, weights, episodes, compact=False, lookahead=False, lookahead5=False, seed_start=100001):
    
    network = CompactQNetwork(8 if lookahead else 5) if compact else QNetwork()
    network.load_state_dict(torch.load(weights, map_location="cpu", weights_only=True))
    network.eval()

    scores = []
    timeouts = 0
    cycles = 0
    env = SnakeEnv(executable)
    features_env = None

    try:
        if lookahead5:
            features_env = SnakeEnv(executable, lookahead5=True)

        with torch.no_grad():
            for episode in range(1, episodes + 1):
                seed = seed_start + episode - 1
                observation = env.reset(seed=seed)
                if features_env is not None:
                    features = features_env.reset(seed=seed)
                score = 0
                moves = 0
                seen = {}

                for step in range(1, 20001):
                    board = torch.as_tensor(
                        observation, dtype=torch.float32
                    ).reshape(1, 6, 40, 50)
                    key = board.numpy().tobytes()

                    if key in seen:
                        cycles += 1
                        print(f"  cycle period={step - seen[key]}", flush=True)
                        break

                    seen[key] = step

                    # 普通字典按插入顺序保存键，最多保留最近 256 步
                    if len(seen) > 256:
                        del seen[next(iter(seen))]

                    model_input = board
                    if features_env is not None:
                        model_input = torch.tensor(features, dtype=torch.float32).reshape(1, 8)

                    action = network(model_input).argmax(dim=1).item()
                    observation, reward, terminated = env.step(action)
                    if features_env is not None:
                        features, reward2, terminated2 = features_env.step(action)
                        if (reward, terminated) != (reward2, terminated2):
                            raise RuntimeError(f"Features environment diverged at seed={seed}, step={step}")
                    moves += 1

                    # 当前环境中，吃到食物会给正奖励
                    if reward > 0:
                        score += 1
                        seen.clear()
                    if terminated:
                        break
                else:
                    timeouts += 1

                scores.append(score)
                print(f"episode={episode} food={score} steps={moves}", flush=True)

        print(f"Average food: {sum(scores) / len(scores):.2f}")
        print(f"Best food: {max(scores)}")
        print(f"Step limit reached: {timeouts}/{episodes}")
        print(f"Cycles: {cycles}/{episodes}")
    finally:
        env.close()
        if features_env is not None:
            features_env.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("executable")
    parser.add_argument("weights")
    parser.add_argument("--episodes", type=int, default=5)
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--lookahead", action="store_true")
    parser.add_argument("--lookahead5", action="store_true")
    parser.add_argument("--seed-start", type=int, default=100001)

    args = parser.parse_args()
    if args.episodes < 1:
        parser.error("--episodes must be at least 1")

    if not args.compact and not args.lookahead and args.lookahead5:
        parser.error("--lookahead5 requires --compact and --lookahead")

    evaluate(args.executable, args.weights, args.episodes, compact=args.compact,
             lookahead=args.lookahead, lookahead5=args.lookahead5, seed_start=args.seed_start)