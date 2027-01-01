"""Convert a MangaJaNai V1 2x model (ESRGAN, pixel-unshuffle) to Core ML.

Usage: convert_mangajanai.py <model.pth> <output.mlpackage> <page.png>

Input and output are RGB float arrays in [0, 1], as MultiArrayModel.swift expects.
Needs macOS for the final checks: the graph must match PyTorch exactly at full precision,
and the published 16-bit model must stay close on page content. (Blurry noise is no use as
a sample: there even the original model changes completely with a 0.001 input change.)
"""
import sys

import coremltools as ct
import numpy as np
import torch
import torch.nn.functional as F
from PIL import Image
from torch import nn

BLOCK = 256


class RDB(nn.Module):
    def __init__(self, nf=64, gc=32):
        super().__init__()
        for i in range(5):
            out = nf if i == 4 else gc
            setattr(self, f"conv{i + 1}", nn.Sequential(nn.Conv2d(nf + i * gc, out, 3, 1, 1)))

    def forward(self, x):
        feats = [x]
        for i in range(1, 5):
            feats.append(F.leaky_relu(getattr(self, f"conv{i}")(torch.cat(feats, 1)), 0.2))
        return self.conv5(torch.cat(feats, 1)) * 0.2 + x


class RRDB(nn.Module):
    def __init__(self):
        super().__init__()
        self.RDB1, self.RDB2, self.RDB3 = RDB(), RDB(), RDB()

    def forward(self, x):
        return self.RDB3(self.RDB2(self.RDB1(x))) * 0.2 + x


class Trunk(nn.Module):
    def __init__(self, blocks=23):
        super().__init__()
        self.sub = nn.Sequential(*[RRDB() for _ in range(blocks)], nn.Conv2d(64, 64, 3, 1, 1))

    def forward(self, x):
        return x + self.sub(x)


class ESRGAN2x(nn.Module):
    """Same layer names as the original checkpoint (model.0, model.1.sub..., model.10)."""

    def __init__(self):
        super().__init__()
        up = lambda: nn.Upsample(scale_factor=2, mode="nearest")
        act = lambda: nn.LeakyReLU(0.2)
        conv = lambda i, o: nn.Conv2d(i, o, 3, 1, 1)
        self.model = nn.Sequential(
            conv(12, 64), Trunk(), up(), conv(64, 64), act(),
            up(), conv(64, 64), act(), conv(64, 64), act(), conv(64, 3),
        )

    def forward(self, x):
        # pixel unshuffle written with rank 5 tensors (the Core ML maximum)
        half = BLOCK // 2
        x = x.reshape(3, half, 2, half, 2).permute(0, 2, 4, 1, 3).reshape(1, 12, half, half)
        return self.model(x).clamp(0, 1)


def convert(traced, precision):
    return ct.convert(
        traced,
        inputs=[ct.TensorType(name="input", shape=(1, 3, BLOCK, BLOCK), dtype=np.float32)],
        outputs=[ct.TensorType(name="output", dtype=np.float32)],
        convert_to="mlprogram",
        minimum_deployment_target=ct.target.iOS15,
        compute_precision=precision,
    )


def check(path, samples, expected, mean_limit, p99_limit):
    model = ct.models.MLModel(path, compute_units=ct.ComputeUnit.CPU_ONLY)
    for name, sample in samples.items():
        got = model.predict({"input": sample.numpy()})["output"]
        assert got.shape == (1, 3, BLOCK * 2, BLOCK * 2), got.shape
        diff = np.abs(got - expected[name])
        p99 = np.quantile(diff, 0.99)
        print(f"{path} {name}: mean diff {diff.mean():.5f}, p99 {p99:.4f}, max {diff.max():.4f}")
        assert diff.mean() < mean_limit and p99 < p99_limit, "Core ML output differs from PyTorch"


def main(source, destination, page_path):
    state = torch.load(source, map_location="cpu", weights_only=True)
    net = ESRGAN2x()
    net.load_state_dict({k: v.float() for k, v in state.items()}, strict=True)
    net.eval()

    page = np.asarray(Image.open(page_path).convert("RGB")).copy()
    page = torch.from_numpy(page).permute(2, 0, 1)[None].float() / 255
    samples = {"halftone": page[..., 300:556, 40:296], "text": page[..., 90:346, 320:576]}
    probe = torch.rand(1, 3, BLOCK, BLOCK)
    manual = probe.reshape(3, 128, 2, 128, 2).permute(0, 2, 4, 1, 3).reshape(1, 12, 128, 128)
    assert torch.equal(manual, F.pixel_unshuffle(probe, 2))

    with torch.no_grad():
        expected = {name: net(sample).numpy() for name, sample in samples.items()}
        traced = torch.jit.trace(net, samples["text"])

    convert(traced, ct.precision.FLOAT32).save("full.mlpackage")
    check("full.mlpackage", samples, expected, 0.0001, 0.001)

    model = convert(traced, ct.precision.FLOAT16)
    model.author = "the-database (MangaJaNai); Core ML conversion by PiviManga"
    model.license = "CC BY-NC 4.0 - https://github.com/the-database/MangaJaNai"
    model.save(destination)

    check(destination, samples, expected, 0.005, 0.03)


if __name__ == "__main__":
    main(*sys.argv[1:])
