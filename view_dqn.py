import argparse
import tkinter as tk

import torch
import numpy as np

from q_network import QNetwork, CompactQNetwork
from snake_env import SnakeEnv
from snake_features import count_next_safe_moves



class SnakeViewer:
    def __init__(self, root, env, network, seed, delay):
        self.root = root
        self.env = env
        self.network = network
        self.seed = seed
        self.delay = delay

        self.cell_size = 16
        self.paused = False
        self.terminated = False

        self.canvas = tk.Canvas(
            root, width=800, height=640, bg="white"
        )
        self.canvas.pack()

        self.status = tk.Label(root, font=("Consolas", 12))
        self.status.pack()

        root.bind("<space>", self.toggle_pause)
        root.bind("<n>", self.single_step)
        root.bind("<r>", self.restart)

        self.reset()
        self.tick()

    def reset(self):
        self.observation = self.env.reset(seed=self.seed)
        self.score = 0
        self.steps = 0
        self.terminated = False
        self.last_decision = ""
        self.draw()

    def draw(self):
        self.canvas.delete("all")

        board = np.asarray(
            self.observation, dtype=np.float32
        ).reshape(6, 40, 50)

        # 蛇身、食物、蛇头
        for channel, color in [
            (1, "#36A269"),
            (2, "#E53935"),
            (0, "#1976D2"),
        ]:
            for y, x in np.argwhere(board[channel] > 0):
                size = self.cell_size

                self.canvas.create_rectangle(
                    x * size,
                    y * size,
                    (x + 1) * size - 1,
                    (y + 1) * size - 1,
                    fill=color,
                    outline=""
                )

        mode = "Game Over" if self.terminated else (
            "Paused" if self.paused else "Running"
        )

        self.status.config(
            text=f"Seed: {self.seed} | Score: {self.score} "
                 f"| Steps: {self.steps} | {mode}\n"
                 f"{self.last_decision}\n"
                 "Space: Pause | N: Step | R: Restart"
        )

    def advance(self):
        if self.terminated:
            return

        x = torch.as_tensor(
            self.observation, dtype=torch.float32
        ).reshape(1, 6, 40, 50)

        with torch.no_grad():
            q = self.network(x)[0]
            action = q.argmax().item()

        names = ["Straight", "Left", "Right"]

        straight, left, right = count_next_safe_moves(x[0].numpy())

        self.last_decision = (
            f"Move {self.steps + 1}: {names[action]} | "
            f"Q: {q[0]:.3f}, {q[1]:.3f}, {q[2]:.3f}\n"
            f"Next safe moves (S/L/R): {straight} / {left} / {right}"
        )

        self.observation, reward, self.terminated = (
            self.env.step(action)
        )

        self.steps += 1

        if reward > 0:
            self.score += 1

        self.draw()

    def tick(self):
        if not self.paused and not self.terminated:
            self.advance()

        self.root.after(self.delay, self.tick)

    def toggle_pause(self, event):
        self.paused = not self.paused
        self.draw()

    def single_step(self, event):
        if self.paused:
            self.advance()

    def restart(self, event):
        self.reset()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()

    parser.add_argument("executable")
    parser.add_argument("weights")
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--seed", type=int, default=100022)
    parser.add_argument("--delay", type=int, default=50)

    args = parser.parse_args()

    model_type = CompactQNetwork if args.compact else QNetwork

    network = model_type()
    network.load_state_dict(
        torch.load(
            args.weights,
            map_location="cpu",
            weights_only=True
        )
    )
    network.eval()

    env = SnakeEnv(args.executable)

    try:
        root = tk.Tk()
        root.title("Snake DQN Viewer")

        viewer = SnakeViewer(
            root, env, network, args.seed, args.delay
        )

        root.mainloop()
    finally:
        env.close()