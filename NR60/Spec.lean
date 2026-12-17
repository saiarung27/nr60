import Std

/-!
Binary grids. The coordinates are zero-based (row, column).
We use lists and Pairwise so repeated observations cannot disappear by deduplication.
-/
namespace NR60

abbrev Cell := Fin 4 × Fin 4
abbrev Grid := Cell → Bool

def rev (i : Fin 4) : Fin 4 := ⟨3 - i.val, by omega⟩

/-- Pullback of the clockwise rotation (r,c) ↦ (c,3-r). -/
def rot (x : Grid) : Grid := fun p => x (rev p.2, p.1)

def opposite (p : Cell) : Cell := (rev p.1, rev p.2)
def half (x : Grid) : Grid := rot (rot x)

theorem half_at (x : Grid) (p : Cell) : half x p = x (opposite p) := rfl

@[simp] theorem opposite_twice (p : Cell) : opposite (opposite p) = p := by
  have h : ∀ i : Fin 4, rev (rev i) = i := by decide
  simp [opposite, h]

theorem four_turns (x : Grid) : rot (rot (rot (rot x))) = x := by
  funext p
  change x (opposite (opposite p)) = x p
  rw [opposite_twice]

def top : List Cell := [(0,0),(0,1),(0,2),(0,3),(1,0),(1,1),(1,2),(1,3)]
def cells : List Cell := top ++ top.map opposite

theorem all_cells : cells.Nodup ∧ (∀ p : Cell, p ∈ cells) ∧ cells.length = 16 := by
  refine ⟨by decide +kernel, ?_, by decide +kernel⟩
  have h : ∀ r c : Fin 4, (r, c) ∈ cells := by decide +kernel
  exact fun p => h p.1 p.2

def delta (x y : Bool) : Nat := if x = y then 0 else 1

def dist (x y : Grid) : Nat := (cells.map fun p => delta (x p) (y p)).sum

def reps (D : List Grid) := D.flatMap fun x => [x, rot x]
def views (D : List Grid) := (reps D).flatMap fun x => [x, half x]

theorem views_rotations (D : List Grid) :
    views D = D.flatMap (fun x => [x, rot (rot x), rot x, rot (rot (rot x))]) := by
  induction D with
  | nil => rfl
  | cons x D ih =>
    simp only [views, reps, List.flatMap_cons, List.flatMap_append, List.flatMap_nil,
      List.append_nil, List.cons_append, List.nil_append, half] at *
    rw [ih]

theorem reps_length (D : List Grid) : (reps D).length = 2 * D.length := by
  induction D with
  | nil => rfl
  | cons x D ih =>
    change (x :: rot x :: reps D).length = _
    simp only [List.length_cons]
    omega

/-- Every two distinct positions in the list of all four views must differ
    in at least six cells, even when they come from the same marker. -/
def Valid (D : List Grid) : Prop := (views D).Pairwise (fun x y => 6 ≤ dist x y)

def fromHex (n : Nat) : Grid := fun p => n.testBit (4*p.1.val + p.2.val)

end NR60
