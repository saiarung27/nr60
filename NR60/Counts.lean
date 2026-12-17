import NR60.Spec
import NR60.Gram
namespace NR60

/-- P,Q are 11 with equal or different first bits. R,S are 00 with equal
or different first bits. B,C are 10,01. -/
inductive Col where | P | Q | B | C | R | S
open Col
structure Hist where
  p : Nat
  q : Nat
  b : Nat
  c : Nat
  r : Nat
  s : Nat

def Hist.inc (h : Hist) : Col → Hist
  | P => {h with p := h.p+1}
  | Q => {h with q := h.q+1}
  | B => {h with b := h.b+1}
  | C => {h with c := h.c+1}
  | R => {h with r := h.r+1}
  | S => {h with s := h.s+1}

def Hist.drop (h : Hist) : Col → Hist
  | P => {h with p := h.p-1}
  | Q => {h with q := h.q-1}
  | B => {h with b := h.b-1}
  | C => {h with c := h.c-1}
  | R => {h with r := h.r-1}
  | S => {h with s := h.s-1}

def count (f : Cell → Col) : List Cell → Hist
  | [] => ⟨0,0,0,0,0,0⟩
  | z :: l => (count f l).inc (f z)

theorem count_erase (f : Cell → Col) (l : List Cell) (i : Cell) (hi : i ∈ l) :
    count f (l.erase i) = (count f l).drop (f i) := by
  suffices h : (count f (l.erase i)).inc (f i) = count f l by
    rw [← h]
    cases f i <;> rfl
  induction l with
  | nil => simp at hi
  | cons j l ih =>
    by_cases e : j = i
    · subst j; rw [List.erase_cons_head, count]
    · rw [List.erase_cons_tail (by simpa using e), count, count]
      have k := ih ((List.mem_cons.mp hi).resolve_left (Ne.symm e))
      rw [← k]
      cases f i <;> cases f j <;> rfl

def grouped (h : Hist) (g : Col → Int) : Int :=
  h.p * g P + h.q * g Q + h.b * g B + h.c * g C + h.r * g R + h.s * g S

theorem group_count (f : Cell → Col) (l : List Cell) (g : Col → Int) :
    total l (fun i => g (f i)) = grouped (count f l) g := by
  induction l with
  | nil => simp [count, grouped]
  | cons i l ih =>
    rw [total_cons, ih, count]
    cases f i <;> simp only [Hist.inc, grouped, Int.natCast_succ, Int.add_mul, Int.one_mul] <;> omega

theorem total_eq {A : Type} (l : List A) (f g : A → Int) (e : ∀ i ∈ l, f i = g i) :
    total l f = total l g := by
  unfold total
  rw [List.map_congr_left e]

def pick (h : Hist) (g : Col → Hist → Int) : Int :=
  grouped h (fun c => g c (h.drop c))

theorem pick_eq (f : Cell → Col) (l : List Cell) (g : Col → Hist → Int) :
    pick (count f l) g = total l (fun i => g (f i) (count f (l.erase i))) := by
  unfold pick
  rw [← group_count]
  apply total_eq
  intro i hi
  rw [count_erase f l i hi]

abbrev Bits := Bool × Bool

def bits (x : Grid) (p : Cell) : Bits := (x p, x (opposite p))
def unequal (a : Bits) := xor a.1 a.2

def classify (a b : Bits) : Col :=
  match unequal a, unequal b with
  | true, true => if a.1 = b.1 then P else Q
  | true, false => B
  | false, true => C
  | false, false => if a.1 = b.1 then R else S

def color (x y : Grid) (i : Cell) := classify (bits x i) (bits y i)
def hist (x y : Grid) (l : List Cell) := count (color x y) l

def Hist.k (h : Hist) := h.p+h.q+h.b
def Hist.m (h : Hist) := h.p+h.q+h.c
def Hist.size (h : Hist) := h.p+h.q+h.b+h.c+h.r+h.s
def Hist.d1 (h : Hist) := h.b+h.c+2*(h.q+h.s)
def Hist.d2 (h : Hist) := h.b+h.c+2*(h.p+h.s)

theorem count_size (f : Cell → Col) (l : List Cell) : (count f l).size = l.length := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    rw [count, List.length_cons]
    cases f i <;> simp only [Hist.inc, Hist.size] at * <;> omega
end NR60
