"""Reformat the supplied 60 words into small, independently checked Lean batches."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
words = [int(x,16) for x in (root/'evidence/markers.txt').read_text().split()]
assert len(words)==60 and all(0<=n<65536 for n in words)
def rotate(n):
    return sum(((n>>i)&1) << ((i%4)*4 + 3-i//4) for i in range(16))
def pack(n):
    return sum(((n>>s)&1)<<i for i,s in enumerate([*range(8), *range(15,7,-1)]))
views = [pack(z) for n in words for z in [n,rotate(rotate(n)),rotate(n),rotate(rotate(rotate(n)))]]
def fmt(ns, step):
    return '[\n'+',\n'.join('  '+', '.join(f'0x{n:04x}' for n in ns[i:i+step]) for i in range(0,len(ns),step))+']'
src = '''import NR60.Packed

namespace NR60
set_option maxHeartbeats 30000000
set_option maxRecDepth 8000

def codes : List Nat := '''+fmt(words,10)+'''

def witness : List Grid := codes.map fromHex

theorem witness_length : witness.length = 60 := by decide +kernel

/-- Check every comparison with its first endpoint in the front block. -/
private def front : List Nat → List Nat → Bool
  | [], _ => true
  | x :: xs, ys => ((xs ++ ys).all fun y => 6 ≤ pop 16 (x ^^^ y)) && front xs ys

private theorem join {xs ys : List Nat} (hx : front xs ys = true) (hy : separated ys = true) :
    separated (xs ++ ys) = true := by
  induction xs with
  | nil => exact hy
  | cons x xs ih =>
    rw [front, Bool.and_eq_true] at hx
    rw [List.cons_append, separated, Bool.and_eq_true]
    exact ⟨hx.1, ih hx.2⟩

private def rest15 : List Nat := []
private theorem good15 : separated rest15 = true := rfl
'''
for j in reversed(range(15)):
    src+=f'''
private def batch{j} : List Nat := {fmt(views[j*16:j*16+16],8)}
private def rest{j} := batch{j} ++ rest{j+1}
private theorem test{j} : front batch{j} rest{j+1} = true := by decide +kernel
private theorem good{j} : separated rest{j} = true := join test{j} good{j+1}
'''
src+='''
/-- Python proposes this list only. Lean checks it against the actual grid rotations. -/
theorem witness_valid : Valid witness := by
  apply valid_of_separated
  have e : (views witness).map (fun x => pack x cells) = rest0 := by decide +kernel
  rw [e]
  exact good0

end NR60
'''
(root/'NR60/Witness.lean').write_text(src)
