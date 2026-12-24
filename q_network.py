import torch
from torch import nn
from snake_features import count_next_safe_moves

class QNetwork(nn.Module):
    def __init__(self):
        super().__init__()

        self.features = nn.Sequential(
            nn.Conv2d(6, 16, kernel_size=3, padding=1),
            nn.ReLU(),
            nn.Conv2d(16, 32, kernel_size=3, stride=2, padding=1),
            nn.ReLU(),
            nn.Conv2d(32, 32, kernel_size=3, stride=2, padding=1),
            nn.ReLU(),
            nn.Flatten(),
        )

        with torch.no_grad():
            example = torch.zeros(1, 6, 40, 50)
            feature_count = self.features(example).shape[1]

        self.head = nn.Sequential(
            nn.Linear(feature_count + 2, 128),
            nn.ReLU(),
            nn.Linear(128, 3)
        )

    def relative_food(self, observation):
        _, _, rows, cols = observation.shape

        head = observation[:, 0].flatten(1).argmax(dim=1)
        food = observation[:, 2].flatten(1).argmax(dim=1)
        delta_x = food % cols - head % cols
        delta_y = food // cols - head // cols

        dx = observation[:, 3, 0, 0]
        dy = observation[:, 4, 0, 0]

        forward = delta_x * dx + delta_y * dy
        right = delta_x * dy - delta_y * dx
        scale = max(rows - 1, cols - 1)

        return torch.stack([forward, right], dim=1) / scale

    def forward(self, observation):
        features = self.features(observation)
        relative = self.relative_food(observation)
        return self.head(torch.cat([features, relative], dim=1))


class CompactQNetwork(nn.Module):
    def __init__(self, input_size = 5):
        super().__init__()
        self.input_size = input_size

        self.layers = nn.Sequential(
            nn.Linear(input_size, 64), nn.ReLU(),
            nn.Linear(64, 64), nn.ReLU(),
            nn.Linear(64, 3),
        )

    def encode(self, observation):
        _, _, rows, cols = observation.shape
        head = observation[:, 0].flatten(1).argmax(1)
        food = observation[:, 2].flatten(1).argmax(1)
        head_y, head_x = head // cols, head % cols
        food_y, food_x = food // cols, food % cols
        dx = observation[:, 3, 0, 0].long()
        dy = observation[:, 4, 0, 0].long()

        delta_x, delta_y = food_x - head_x, food_y - head_y
        forward = delta_x * dx + delta_y * dy
        right = -delta_x * dy + delta_y * dx

        # 三列依次是直走、左转、右转后，蛇头将到达的格子。
        next_x = head_x[:, None] + torch.stack((dx, dy, -dy), dim=1)
        next_y = head_y[:, None] + torch.stack((dy, -dx, dx), dim=1)
        wall = (next_x < 0) | (next_x >= cols) | (next_y < 0) | (next_y >= rows)

        body = observation[:, 1].flatten(1)
        # 身体通道里，尾格是最小的正值。走进旧尾格是合法的。
        tail_value = body.masked_fill(body <= 0, torch.inf).amin(1, keepdim=True)
        next_index = next_y.clamp(0, rows - 1) * cols + next_x.clamp(0, cols - 1)
        body_hit = body.gather(1, next_index) > tail_value
        danger = wall | body_hit

        food_relative = torch.stack((forward, right), dim=1) / max(rows - 1, cols - 1)
        return torch.cat((food_relative, danger.to(observation.dtype)), dim=1)

    def forward(self, observation):
        if observation.ndim == 2:
            return self.layers(observation)

        features = self.encode(observation)

        if self.input_size == 8:
            boards = observation.detach().cpu().numpy()
            dead_ends = [
                [float(value == "0") for value in count_next_safe_moves(board)]
                for board in boards
            ]
            features = torch.cat((features, features.new_tensor(dead_ends)), dim=1)
        
        return self.layers(features)


if __name__ == "__main__":
    network = QNetwork()

    example = torch.zeros(2, 6, 40, 50)
    output = network(example)

    print("Input shape:", example.shape)
    print("Output shape:", output.shape)
    print("Q values:", output.detach())

