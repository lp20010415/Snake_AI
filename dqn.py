import numpy as np
import torch
from torch import nn

def update_batch(policy_net, target_net, optimizer, batch, gamma=0.95):
    device = next(policy_net.parameters()).device

    observations = torch.from_numpy(np.stack([t.observation for t in batch])).to(device)
    next_observations = torch.from_numpy(np.stack([t.next_observation for t in batch])).to(device)
    
    actions = torch.tensor([t.action for t in batch], dtype=torch.long, device=device)
    rewards = torch.tensor([t.reward for t in batch], dtype=torch.float32, device=device)
    terminated = torch.tensor([t.terminated for t in batch], dtype=torch.bool, device=device)

    policy_net.train()
    all_q = policy_net(observations)
    chosen_q = all_q.gather(1, actions.unsqueeze(1)).squeeze(1)

    with torch.no_grad():
        next_best_q = target_net(next_observations).max(dim=1).values
        next_best_q = next_best_q.masked_fill(terminated, 0.0)

        discounts = torch.tensor(
            [gamma ** t.steps for t in batch],
            dtype=torch.float32,
            device=device
        )

        targets = rewards + discounts * next_best_q

    loss = nn.SmoothL1Loss()(chosen_q, targets)

    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
    return loss.item()

