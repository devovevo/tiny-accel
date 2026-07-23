from pathlib import Path
import torch

class SimpleNN(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = torch.nn.Linear(16, 10, bias=False)
        self.linear.weight = torch.nn.Parameter(torch.ones(10, 16))
        self.relu = torch.nn.ReLU()
        self.train(False)

    def forward(self, input):
        return self.relu(self.linear(input))

model = SimpleNN()
tensor = torch.randn(2, 16)

from torch_mlir.fx import export_and_import
mlir_module = export_and_import(model, tensor, output_type="tosa")
print(mlir_module)
