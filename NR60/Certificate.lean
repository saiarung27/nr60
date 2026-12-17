import NR60.Features
import NR60.Geometry
namespace NR60

structure Row where
  u : Nat
  v : Nat
  h : Nat
  x3 : Int
  x4 : Int
  x5 : Int
  x6 : Int
  x7 : Int
  x8 : Int
  scale : Nat

def Row.w (r : Row) (n : Nat) : Int :=
  if n = 4 then r.x4 else if n = 3 then r.x3 else if n = 5 then r.x5
  else if n = 6 then r.x6 else if n = 7 then r.x7 else r.x8

def Row.eval (r : Row) (t : Hist) : Int :=
  (r.scale : Int) * ((r.w t.k * r.w t.m) * basis r.u r.v r.h t)

theorem row_pos (r : Row) (l : List Cell) :
    Positive (fun x y => r.eval (hist x y l)) := by
  have e (x y : Grid) : (hist x y l).k = level l x ∧ (hist x y l).m = level l y :=
    ⟨(metrics x y l).1, (metrics x y l).2.1⟩
  simp only [Row.eval, fun x y => (e x y).1, fun x y => (e x y).2]
  exact pos_scale (pos_mul (basis_good r.u r.v r.h l) (fun x => r.w (level l x))) r.scale

/-- The ordered choices count each matching and each subset in every order.
The integer scales absorb these multiplicities with a common factor 576.
The universal argument works for any list of rows with nonnegative scales. -/
def rows : List Row := [
  ⟨0, 0, 0, 1, 0, -2, -1, -1, 0, 28224⟩,
  ⟨0, 0, 0, 1, 0, -1, 1, -2, 0, 753984⟩,
  ⟨0, 0, 1, 0, 1, -1, 1, -2, 0, 70560⟩,
  ⟨0, 0, 1, 1, -1, 2, 0, 2, 0, 17568⟩,
  ⟨0, 0, 1, 1, 1, 1, 0, 2, 0, 157536⟩,
  ⟨0, 0, 1, 1, 1, 1, 2, 2, 0, 142848⟩,
  ⟨0, 0, 1, 2, 1, 1, 0, 2, 0, 39456⟩,
  ⟨0, 0, 2, 1, -1, 1, 0, 0, 0, 8136⟩,
  ⟨0, 0, 2, 1, 1, 1, -1, 0, 0, 5616⟩,
  ⟨0, 1, 0, 0, 1, 2, 2, 2, 0, 863424⟩,
  ⟨0, 1, 0, 1, 0, 0, 0, -2, 0, 1579968⟩,
  ⟨0, 1, 0, 1, 1, 1, 1, 2, 0, 6367680⟩,
  ⟨0, 1, 0, 1, 1, 1, 2, -1, 0, 1051200⟩,
  ⟨0, 1, 0, 2, 2, 2, 2, 1, 0, 391680⟩,
  ⟨0, 1, 1, 0, 1, -1, 1, 0, 0, 16416⟩,
  ⟨0, 1, 1, 1, 1, 1, 1, 0, 0, 525888⟩,
  ⟨0, 1, 1, 2, 0, 2, -1, 0, 0, 15264⟩,
  ⟨0, 2, 0, 1, 1, 0, 2, 0, 0, 393696⟩,
  ⟨0, 2, 0, 1, 2, 2, 2, 0, 0, 986400⟩,
  ⟨0, 2, 0, 2, 0, 2, 1, 0, 0, 496512⟩,
  ⟨0, 2, 1, 2, -1, 1, 0, 0, 0, 12384⟩,
  ⟨0, 2, 1, 2, 1, 0, 0, 0, 0, 34128⟩,
  ⟨0, 3, 0, 1, 0, 1, 0, 0, 0, 1177632⟩,
  ⟨0, 3, 0, 1, 2, 1, 0, 0, 0, 191808⟩,
  ⟨2, 0, 0, 2, 0, 1, -1, 0, 0, 284256⟩,
  ⟨2, 0, 0, 2, 1, 2, 2, 2, 2, 266400⟩,
  ⟨2, 0, 0, 2, 2, 1, 1, 1, 2, 923040⟩,
  ⟨2, 0, 0, 2, 2, 2, 2, 2, -1, 287712⟩,
  ⟨2, 0, 1, 1, -1, 1, -1, 2, 0, 46368⟩,
  ⟨2, 0, 1, 1, 0, 1, 0, 2, 0, 37728⟩,
  ⟨2, 0, 1, 1, 2, 2, 2, 2, 0, 26352⟩,
  ⟨2, 0, 2, 0, 1, 0, -2, 0, 0, 4500⟩,
  ⟨2, 1, 0, 1, 1, 0, 0, 2, 0, 308736⟩,
  ⟨2, 1, 0, 1, 1, 1, 1, 1, 0, 3479040⟩,
  ⟨2, 1, 0, 1, 2, 1, 1, 1, 0, 89280⟩,
  ⟨2, 1, 0, 2, -1, 2, -2, 2, 0, 114912⟩,
  ⟨2, 1, 1, 1, 0, 2, 2, 0, 0, 3600⟩,
  ⟨2, 1, 1, 1, 2, 1, -2, 0, 0, 13104⟩,
  ⟨2, 2, 0, 2, -1, 2, 2, 0, 0, 19872⟩,
  ⟨2, 2, 0, 2, 2, 2, 1, 0, 0, 272880⟩,
  ⟨2, 3, 0, 2, -1, 2, 0, 0, 0, 8064⟩,
  ⟨4, 0, 0, 0, 1, 1, 1, 1, 1, 82776⟩,
  ⟨4, 0, 0, 0, 2, 0, -1, 0, 2, 25176⟩,
  ⟨4, 0, 0, 0, 2, 0, 1, 0, 2, 14184⟩,
  ⟨4, 1, 0, 0, 2, -1, -2, -1, 0, 11376⟩,
  ⟨4, 4, 0, 0, 1, 0, 0, 0, 0, 2232⟩]

def residual (t : Hist) := total rows (fun r => r.eval t)

theorem residual_pos : Positive (fun x y => residual (hist x y top)) :=
  pos_total rows (fun r x y => r.eval (hist x y top)) (fun r => row_pos r top)

def score (t : Hist) := 5760000 + residual t

def admissible (t : Hist) : Bool :=
  3 ≤ t.k && 3 ≤ t.m && 6 ≤ t.d1 && 6 ≤ t.d2

def onDiag (t : Hist) : Bool :=
  3 ≤ t.k && t.q == 0 && t.b == 0 && t.c == 0 && t.s == 0

def test (t : Hist) : Bool :=
  (if admissible t then decide (score t ≤ 0) else true) &&
  (if onDiag t then decide (score t ≤ 702719999) else true)

end NR60
