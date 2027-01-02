#!/usr/bin/env python3
"""Packs what the photo recognition knows, into assets/food/eyes.onnx and assets/food/dishes.gz.

    python3 tool/build_dishes.py <folder for downloads and the model>

The model is PE-Core-S-16-384 by Meta (Apache-2.0), from huggingface.co/timm/PE-Core-S-16-384. Needs torch, open_clip_torch, onnx and numpy.
Its picture part ships with the app, with every weight as one byte. Its text part only runs here: it turns the names in tool/dishes.txt
into directions, and the app looks which of them a picture points to.

dishes.gz: "DDV1", two u16 (dishes, length of a direction), a u32 and that many bytes of UTF-8 text with a line "name<tab>words to search for"
for each dish, then the directions as signed bytes, 127 standing for 1/2.
"""
import gzip, struct, sys
from pathlib import Path

import numpy as np

HUB = 'hf-hub:timm/PE-Core-S-16-384'
NAMED = ['a photo of {}, a type of food.', 'a photo of a plate of {}.', 'a close-up photo of {}.', 'homemade {}.']
LOOKS = ['{}: {}.', 'a photo of {}, {}.']


def dishes(path):
    for line in path.read_text().splitlines():
        if line and line[0] != '#':
            name, looks, *words = [p.strip() for p in line.split('|')]
            yield name, looks, words[0] if words else name.lower()


def directions(model, tokenizer, found):
    import torch

    def one(texts):
        with torch.inference_mode():
            v = model.encode_text(tokenizer(texts)).numpy()
        return v / np.linalg.norm(v, axis=1, keepdims=True)

    all_ = []
    for name, looks, _ in found:
        v = one([p.format(name.lower()) for p in NAMED] + [p.format(name.lower(), looks) for p in LOOKS])
        # The name and the looks count the same.
        v = v[: len(NAMED)].mean(0) + v[len(NAMED):].mean(0)
        all_.append(v / np.linalg.norm(v))
    return np.array(all_)


def small(model, path):
    """Saves the picture part with a byte for every weight. They are spread out again when the model is loaded."""
    import onnx, torch
    from onnx import helper, numpy_helper

    class Eye(torch.nn.Module):
        def __init__(self):
            super().__init__()
            self.model = model

        def forward(self, x):
            y = self.model.encode_image(x)
            return y / y.norm(dim=-1, keepdim=True)

    raw = path.with_suffix('.raw')
    torch.onnx.export(Eye().eval(), (torch.rand(1, 3, 384, 384),), str(raw), input_names=['x'], output_names=['y'], opset_version=18, dynamo=True, external_data=False)
    m = onnx.load(str(raw))
    raw.unlink()
    kept, first = [], []
    for t in m.graph.initializer:
        a = numpy_helper.to_array(t)
        if a.dtype != np.float32 or a.ndim < 2 or a.size < 4096:
            kept.append(t)
            continue
        axis = a.shape.index(max(a.shape)) if a.ndim == 2 else 0
        scale = np.maximum(np.abs(a).max(axis=tuple(d for d in range(a.ndim) if d != axis)), 1e-9) / 127
        shape = [1] * a.ndim
        shape[axis] = -1
        bytes_ = np.clip(np.round(a / scale.reshape(shape)), -127, 127).astype(np.int8)
        kept += [numpy_helper.from_array(bytes_, t.name + '_q'), numpy_helper.from_array(scale.astype(np.float32), t.name + '_s')]
        first.append(helper.make_node('DequantizeLinear', [t.name + '_q', t.name + '_s'], [t.name], axis=axis))
    nodes = first + list(m.graph.node)
    del m.graph.initializer[:], m.graph.node[:]
    m.graph.initializer.extend(kept)
    m.graph.node.extend(nodes)
    onnx.save(m, str(path))


def main(out):
    import open_clip

    model, _, _ = open_clip.create_model_and_transforms(HUB)
    model.eval()
    found = list(dishes(Path(__file__).with_name('dishes.txt')))
    v = directions(model, open_clip.get_tokenizer(HUB), found)
    text = '\n'.join(f'{name}\t{words}' for name, _, words in found).encode()
    packed = np.clip(np.round(v * 254), -127, 127).astype(np.int8)
    data = b'DDV1' + struct.pack('<HHI', *v.shape, len(text)) + text + packed.tobytes()
    out.mkdir(parents=True, exist_ok=True)
    (out / 'dishes.gz').write_bytes(gzip.compress(data, 9, mtime=0))
    print(f'{len(found)} dishes, largest number {np.abs(v).max():.2f}')
    if '--names-only' not in sys.argv:
        small(model, out / 'eyes.onnx')
        print(f"model {(out / 'eyes.onnx').stat().st_size / 1e6:.1f} MB")


if __name__ == '__main__':
    main(Path(sys.argv[1]))
