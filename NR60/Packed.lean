import NR60.Spec
namespace NR60

def pack (x : Grid) : List Cell → Nat
  | [] => 0
  | p :: ps => (x p).toNat + 2 * pack x ps

def pop : Nat → Nat → Nat
  | 0, _ => 0
  | n+1, m => m%2 + pop n (m/2)

theorem low (s t : Bool) (u v : Nat) :
    ((s.toNat + 2*u) ^^^ (t.toNat + 2*v)) % 2 = delta s t := by
  have h := Nat.xor_mod_two_eq_one (a := s.toNat + 2*u) (b := t.toNat + 2*v)
  have bound : delta s t ≤ 1 := by unfold delta; split <;> decide
  have e : ((s.toNat + 2*u) ^^^ (t.toNat + 2*v)) % 2 = 1 ↔ delta s t = 1 := by
    rw [h]
    cases s <;> cases t <;> simp [delta]
  omega

theorem pack_dist (x y : Grid) (ps : List Cell) :
    pop ps.length (pack x ps ^^^ pack y ps) = (ps.map fun p => delta (x p) (y p)).sum := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    have h (z : Bool) (u : Nat) : (z.toNat + 2*u) / 2 = u := by cases z <;> simp <;> omega
    simp only [List.length_cons, pop, pack, low, Nat.xor_div_two, h,
      List.map_cons, List.sum_cons, ih]

def separated : List Nat → Bool
  | [] => true
  | n :: ns => (ns.all fun m => 6 ≤ pop 16 (n ^^^ m)) && separated ns

theorem separated_spec (ns : List Nat) :
    separated ns = true ↔ ns.Pairwise (fun n m => 6 ≤ pop 16 (n ^^^ m)) := by
  induction ns with
  | nil => simp [separated]
  | cons x xs ih => simp [separated, List.all_eq_true, List.pairwise_cons, ih]

theorem valid_of_separated (D : List Grid)
    (h : separated ((views D).map fun x => pack x cells) = true) : Valid D := by
  rw [separated_spec, List.pairwise_map] at h
  apply h.imp
  intro x y
  have e := pack_dist x y cells
  rw [all_cells.2.2] at e
  simp only [e, dist, imp_self]

end NR60
