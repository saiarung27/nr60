import NR60.Counts

namespace NR60
open Col

def level (l : List Cell) (x : Grid) : Nat :=
  (l.map fun i => (unequal (bits x i)).toNat).sum

def countDiff (x y : Grid) (l : List Cell) : Nat :=
  (l.map fun i => delta (x i) (y i)).sum

def pairDist (x y : Grid) (l : List Cell) : Nat :=
  countDiff x y l + countDiff x y (l.map opposite)

theorem pairDist_top (x y : Grid) : pairDist x y top = dist x y := by
  simp only [dist, cells, pairDist, countDiff, top, List.map_cons, List.map_nil,
    List.sum_cons, List.sum_nil, List.cons_append, List.nil_append, Nat.add_assoc, Nat.zero_add]

theorem increments (h : Hist) (u v : Bits) :
    let g := h.inc (classify u v)
    g.k = (unequal u).toNat + h.k ∧ g.m = (unequal v).toNat + h.m ∧
    g.d1 = delta u.1 v.1 + delta u.2 v.2 + h.d1 ∧
    g.d2 = delta u.1 v.2 + delta u.2 v.1 + h.d2 := by
  rcases u with ⟨a,b⟩
  rcases v with ⟨c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;>
    simp [unequal, classify, Hist.inc, Hist.k, Hist.m, Hist.d1, Hist.d2, delta] <;> omega

theorem metrics (x y : Grid) (l : List Cell) :
    let h := hist x y l
    h.k = level l x ∧ h.m = level l y ∧
    h.d1 = pairDist x y l ∧ h.d2 = pairDist x (half y) l := by
  induction l with
  | nil => exact ⟨rfl,rfl,rfl,rfl⟩
  | cons i l ih =>
    have e := increments (hist x y l) (bits x i) (bits y i)
    simp only [hist, count, color, level, pairDist, countDiff,
      List.map_cons, List.sum_cons, half_at, opposite_twice, bits] at e ih ⊢
    omega

theorem diagonal (x : Grid) (l : List Cell) :
    let h := hist x x l
    h.q = 0 ∧ h.b = 0 ∧ h.c = 0 ∧ h.s = 0 := by
  induction l with
  | nil => exact ⟨rfl,rfl,rfl,rfl⟩
  | cons i l ih =>
    have t : color x x i = P ∨ color x x i = R := by
      simp only [color, classify]
      cases unequal (bits x i) <;> simp
    unfold hist at *
    rw [count]
    rcases t with e | e <;> rw [e] <;> exact ih

theorem self_dist (x : Grid) : dist x (half x) = 2 * level top x := by
  have m := metrics x x top
  have d := diagonal x top
  rw [← pairDist_top]
  simp only [Hist.k, Hist.d2] at m
  omega

theorem dist_comm (x y : Grid) : dist x y = dist y x := by
  have he : (fun p => delta (x p) (y p)) = (fun p => delta (y p) (x p)) := by
    funext p; simp [delta, eq_comm]
  unfold dist
  rw [he]

theorem valid_pairs (D : List Grid) (h : Valid D) :
    (∀ x ∈ reps D, 3 ≤ level top x) ∧
    (reps D).Pairwise (fun x y =>
      (6 ≤ dist x y ∧ 6 ≤ dist x (half y)) ∧ (6 ≤ dist y x ∧ 6 ≤ dist y (half x))) := by
  unfold Valid views at h
  rw [List.pairwise_flatMap] at h
  constructor
  · intro x hx
    have hh := h.1 x hx
    rw [List.pairwise_cons] at hh
    have e := hh.1 (half x) (by simp)
    rw [self_dist] at e
    omega
  · apply h.2.imp
    intro x y hxy
    have m := hxy x (by simp) y (by simp)
    exact ⟨⟨m,hxy x (by simp) (half y) (by simp)⟩,
      ⟨by rw [dist_comm]; exact m,
       by rw [dist_comm]; exact hxy (half x) (by simp) y (by simp)⟩⟩

end NR60
