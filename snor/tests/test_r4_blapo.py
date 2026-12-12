import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from snor import BLAPO, DeferredLayerwise, GraphReplayOptimizer  # noqa: E402


def main():
    torch.manual_seed(7)
    p = torch.nn.Parameter(torch.randn(32, 32) * 0.2)
    v = torch.nn.Parameter(torch.randn(64) * 0.2)
    opt = BLAPO([p, v], lr=1e-2, block_min=64)
    p0, v0 = p.detach().clone(), v.detach().clone()
    p.grad = torch.randn_like(p) * 0.1
    v.grad = torch.randn_like(v) * 0.1
    opt.step()
    assert torch.isfinite(p).all() and torch.isfinite(v).all()
    assert not torch.allclose(p.detach(), p0)
    assert not torch.allclose(v.detach(), v0)
    print("[R4] basic finite/changed OK", opt.enabled_report())

    # quality candidates all execute without adding large states
    opt2 = BLAPO([torch.nn.Parameter(torch.randn(8, 8))], lr=1e-3,
                 adaptive_beta=True, hybrid_rank1=True, beta_schedule=True,
                 relative_eps=True, smooth_bound=True, block_min=16)
    q = list(opt2.param_groups[0]["params"])[0]
    q.grad = torch.randn_like(q) * 0.2
    opt2.step()
    assert torch.isfinite(q).all()
    print("[R4] candidate flags OK", opt2.enabled_report())

    # deferred layerwise: only ready param updates
    a = torch.nn.Parameter(torch.randn(16))
    b = torch.nn.Parameter(torch.randn(16))
    a0, b0 = a.detach().clone(), b.detach().clone()
    a.grad = torch.ones_like(a) * 0.1
    b.grad = torch.ones_like(b) * 0.1
    d = DeferredLayerwise(BLAPO([a, b], lr=0.1, block_min=8))
    d.mark_ready([a])
    d.step()
    assert not torch.allclose(a.detach(), a0)
    assert torch.allclose(b.detach(), b0)
    print("[R4] deferred OK", d.status())

    # graph replay must fall back safely on CPU
    g = GraphReplayOptimizer(BLAPO([torch.nn.Parameter(torch.randn(4))]))
    assert g.capture() is False
    print("[R4] graph fallback OK", g.status())
    print("[R4] ALL_R4_TESTS_OK")


if __name__ == "__main__":
    main()
