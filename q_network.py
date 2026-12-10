import torch
from torch import nn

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
            nn.Linear(feature_count, 128),
            nn.ReLU(),
            nn.Linear(128, 3)
        )

    def forward(self, observation):
        features = self.features(observation)
        return self.head(features)


if __name__ == "__main__":
    network = QNetwork()

    example = torch.zeros(2, 6, 40, 50)
    output = network(example)

    print("Input shape:", example.shape)
    print("Output shape:", output.shape)
    print("Q values:", output.detach())

