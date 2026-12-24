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
    steps: int = 1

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
    def __init__(self, capacity=1000, observation_shape=(6, 40, 50)):
        self.memory = deque(maxlen=capacity)
        self.observation_shape = observation_shape

    def add(self, observation, action, reward, next_observation, terminated, steps=1):
        transition=Transition(observation=np.asarray(observation, dtype=np.float32).reshape(self.observation_shape).copy(),
        action=int(action), reward=float(reward), 
        next_observation=np.asarray(next_observation, dtype=np.float32).reshape(self.observation_shape).copy(),
        terminated=bool(terminated), steps=int(steps))

        self.memory.append(transition)
        return transition

    def sample(self, batch_size):
        if batch_size > len(self.memory):
            raise ValueError("Not enough experiences")
        return random.sample(list(self.memory), batch_size)

    def __len__(self):
        return len(self.memory)


class NStepAccumulator:
    def __init__(self, replay_buffer, n, gamma):
        self.replay_buffer = replay_buffer
        self.n = n
        self.gamma = gamma
        self.pending = deque()

    def emit_one(self):
        # 计算当前队列中的折扣累计奖励
        reward_sum = 0.0

        for i, transition in enumerate(self.pending):
            reward_sum += self.gamma ** i * transition[2]

        first = self.pending[0]
        last = self.pending[-1]

        self.replay_buffer.add(
            observation=first[0],
            action=first[1],
            reward=reward_sum,
            next_observation=last[3],
            terminated=last[4],
            steps=len(self.pending),
        )

        self.pending.popleft()

    def add(self, observation, action, reward,
            next_observation, terminated, episode_end=False):

        self.pending.append((
            observation,
            action,
            reward,
            next_observation,
            terminated,
        ))

        if len(self.pending) == self.n:
            self.emit_one()

        if terminated or episode_end:
            while self.pending:
                self.emit_one()


