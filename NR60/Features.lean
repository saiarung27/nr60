import NR60.Counts
namespace NR60
open Col

def Good (f : Hist → Int) : Prop :=
  ∀ l : List Cell, Positive (fun x y : Grid => f (hist x y l))

def sign (b : Bool) : Int := if b then -1 else 1

def amp (one : Bool) (a : Bits) : Int :=
  if unequal a = one then sign a.1 else 0

/-- Zero counts should not force evaluation of the remaining choices. -/
def times (n : Nat) (a : Int) : Int := if n = 0 then 0 else n * a
theorem times_eq (n : Nat) (a : Int) : times n a = n * a := by
  unfold times; split
  · subst n; simp
  · rfl

/-- Select one index, with sign according to its first bit. -/
def select (one : Bool) (f : Hist → Int) (h : Hist) : Int :=
  if one then times h.p (f (h.drop P)) - times h.q (f (h.drop Q))
  else times h.r (f (h.drop R)) - times h.s (f (h.drop S))

def coeff (one : Bool) : Col → Int
  | P => if one then 1 else 0
  | Q => if one then -1 else 0
  | R => if one then 0 else 1
  | S => if one then 0 else -1
  | _ => 0

theorem amp_eq (one : Bool) (a b : Bits) :
    coeff one (classify a b) = amp one a * amp one b := by
  rcases a with ⟨a,b'⟩
  rcases b with ⟨c,d⟩
  cases a <;> cases b' <;> cases c <;> cases d <;> cases one <;> decide

theorem good_select {f : Hist → Int} (hf : Good f) (one : Bool) :
    Good (select one f) := by
  intro l
  have eq (h : Hist) : select one f h = pick h (fun c t => coeff one c * f t) := by
    cases one <;> simp [select, times_eq, pick, grouped, coeff, Int.sub_eq_add_neg, Int.mul_neg]
  simp only [eq, hist, pick_eq, color, amp_eq]
  apply pos_total l (fun i x y => amp one (bits x i) * amp one (bits y i) *
    f (hist x y (l.erase i)))
  intro i
  exact pos_mul (hf (l.erase i)) (fun x => amp one (bits x i))

def Col.left : Col → Int
  | P | Q | B => 1
  | _ => 0

def Col.right : Col → Int
  | P | Q | C => 1
  | _ => 0

def pol (a : Bits) : Int := if unequal a then 1 else 0

theorem left_eq (a b : Bits) : (classify a b).left = pol a := by
  unfold classify pol
  cases unequal a <;> cases unequal b <;> by_cases h : a.1 = b.1 <;> simp [h] <;> rfl

theorem right_eq (a b : Bits) : (classify a b).right = pol b := by
  unfold classify pol
  cases unequal a <;> cases unequal b <;> by_cases h : a.1 = b.1 <;> simp [h] <;> rfl

/-- Select two distinct positions, weighting by the product of their differences. -/
def edge (f : Hist → Int) (h : Hist) : Int :=
  pick h fun c t => pick t fun d r =>
    if (c.left-d.left)*(c.right-d.right) = 0 then 0
    else (c.left-d.left)*(c.right-d.right) * f r

def gap (i j : Cell) (x : Grid) := pol (bits x i) - pol (bits x j)

theorem good_edge {f : Hist → Int} (hf : Good f) : Good (edge f) := by
  intro l
  have elim (c z : Int) : (if c = 0 then 0 else c * z) = c * z := by
    split
    · subst c; simp
    · rfl
  simp only [edge, hist, pick_eq, color, left_eq, right_eq, elim]
  apply pos_total l (fun i x y => total (l.erase i) fun j =>
    gap i j x * gap i j y * f (hist x y ((l.erase i).erase j)))
  intro i
  apply pos_total (l.erase i) (fun j x y =>
    gap i j x * gap i j y * f (hist x y ((l.erase i).erase j)))
  intro j
  exact pos_mul (hf ((l.erase i).erase j)) (gap i j)

/-- Only P/R, P/S, Q/R, Q/S and B/C contribute to an edge.
Each choice has two orders. -/
def fastEdge (f : Hist → Int) (t : Hist) : Int :=
  2 * (times (t.p*t.r) (f ((t.drop P).drop R)) +
       times (t.p*t.s) (f ((t.drop P).drop S)) +
       times (t.q*t.r) (f ((t.drop Q).drop R)) +
       times (t.q*t.s) (f ((t.drop Q).drop S)) -
       times (t.b*t.c) (f ((t.drop B).drop C)))

theorem fastEdge_eq (f : Hist → Int) : fastEdge f = edge f := by
  funext t
  simp [fastEdge, times_eq, edge, pick, grouped, Hist.drop, Col.left, Col.right,
    Int.sub_eq_add_neg, Int.mul_neg, Int.natCast_mul, Int.mul_assoc, Int.mul_comm,
    Int.mul_left_comm, Int.mul_add, Int.add_mul,  (show ∀ z : Int, 2*z=z+z by intro z; omega), (show ∀ z : Int, z*2=z+z by intro z; omega)]
  omega

def edges : Nat → Hist → Int
  | 0 => fun _ => 1
  | h+1 => fastEdge (edges h)

def slots (one : Bool) (f : Hist → Int) : Nat → Hist → Int
  | 0 => f
  | n+1 => select one (slots one f n)

def basis (u v h : Nat) : Hist → Int := slots true (slots false (edges h) v) u

theorem basis_good (u v h : Nat) : Good (basis u v h) := by
  have es : Good (edges h) := by
    induction h with
    | zero => exact fun _ => pos_one
    | succ h ih => rw [edges, fastEdge_eq]; exact good_edge ih
  have ss (one : Bool) (f : Hist → Int) (n : Nat) (hf : Good f) : Good (slots one f n) := by
    induction n with
    | zero => exact hf
    | succ n ih => exact good_select ih one
  exact ss true _ u (ss false _ v es)

end NR60
