import torch

from q_network import CompactQNetwork
from snake_env import SnakeEnv

model = CompactQNetwork()
model.load_state_dict(torch.load(
    "models/snake_dqn_compact_dyna0_30000.pt",
    map_location="cpu",
    weights_only=True,
))
model.eval()

exe = r".\build-vscode\Snake.exe"
env5 = SnakeEnv(exe, compact=True)
env8 = SnakeEnv(exe, lookahead=True)

try:
    obs5 = env5.reset(seed=100022)
    obs8 = env8.reset(seed=100022)

    with torch.no_grad():
        for move in range(1, 1066):
            assert len(obs8) == 8
            assert obs5 == obs8[:5], f"第 {move} 步前五个特征不同"

            action = model(torch.tensor([obs5])).argmax(dim=1).item()

            if move == 1064:
                print("即时危险:", obs8[2:5])
                print("走完就无路:", obs8[5:8])
                print("旧模型选择:", action)
                assert obs8[2:5] == [0, 0, 0]
                assert obs8[5:8] == [0, 0, 1]
                assert action == 2

            obs5, reward5, done5 = env5.step(action)
            obs8, reward8, done8 = env8.step(action)
            assert (reward5, done5) == (reward8, done8)

            if done5:
                assert move == 1065
                break
        else:
            raise AssertionError("没有复现第 1065 步的死亡")

    print("Lookahead check passed")
finally:
    env5.close()
    env8.close()
