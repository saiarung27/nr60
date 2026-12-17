"""Generate proof splits only. Every result is reduced by the Lean kernel."""
from pathlib import Path
out = Path(__file__).resolve().parents[1] / "NR60" / "Checks.lean"
head = """import NR60.Enumeration
namespace NR60
set_option maxHeartbeats 30000000
set_option maxRecDepth 8000

private theorem more {n : Nat} {f : Nat → Bool}
    (l : upTo n f = true) (r : f (n+1) = true) : upTo (n+1) f = true := by
  simp only [upTo_spec] at *
  intro i hi
  by_cases h : i = n+1
  · rwa [h]
  · exact l i (by omega)

private theorem first {f : Nat → Bool} (h : f 0 = true) : upTo 0 f = true := by
  simp [upTo_spec, h]

"""
def chain(proofs):
    s = f"(first {proofs[0]})"
    for p in proofs[1:]:
        s = f"(more {s} {p})"
    return s[1:-1]
lines = [head]
for p in range(9):
    items = []
    for q in range(9-p):
        name = f"cell{p}{q}"
        lines.append(f"private theorem {name} : checkPair {p} {q} = true := by decide +kernel")
        items.append(name)
    lines += ["",f"private theorem layer{p} : checkFirst {p} = true :=", "  " + chain(items), ""]
lines += ["theorem verified : allTests = true :=", "  " + chain([f"layer{i}" for i in range(9)]), "", "end NR60", ""]
out.write_text("\n".join(lines))
