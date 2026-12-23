from collections import deque
from dataclasses import dataclass, replace
import random

import numpy as np

@dataclass
class Transition:
    observation: np.ndarray
    action: int
    reward: float
    next_observation: np.ndarray
    terminated: bool

def mirror_observation(observation):
    # 形状为 (通道, 行, 列)，沿列翻转
    mirrored = observation[:, :, ::-1].copy()
    mirrored[3] *= -1  # 第 3 通道是水平朝向
    return mirrored


def mirror_transition(transition):
    return replace(
        transition,
        observation=mirror_observation(transition.observation),
        action=(0, 2, 1)[transition.action],
        next_observation=mirror_observation(transition.next_observation),
    )

class ReplayBuffer:
    def __init__(self, capacity=1000):
        self.memory = deque(maxlen=capacity)

    def add(self, observation, action, reward, next_observation, terminated):
        transition=Transition(observation=np.asarray(observation, dtype=np.float32).reshape(6, 40, 50).copy(),
        action=int(action), reward=float(reward), 
        next_observation=np.asarray(next_observation, dtype=np.float32).reshape(6, 40, 50).copy(),
        terminated=bool(terminated))

        self.memory.append(transition)
        return transition

    def sample(self, batch_size):
        if batch_size > len(self.memory):
            raise ValueError("Not enough experiences")
        return random.sample(list(self.memory), batch_size)

    def __len__(self):
        return len(self.memory)
        