import Std

namespace NR60
variable {A B : Type}

def total (xs : List A) (f : A → Int) : Int := (xs.map f).sum

@[simp] theorem total_nil (f : A → Int) : total [] f = 0 := rfl
@[simp] theorem total_cons (x : A) (xs : List A) (f : A → Int) :
    total (x::xs) f = f x + total xs f := by simp [total]

theorem total_add (xs : List A) (f g : A → Int) :
    total xs (fun x => f x + g x) = total xs f + total xs g := by
  induction xs with
  | nil => simp
  | cons x xs ih => rw [total_cons, total_cons, total_cons, ih]; omega

theorem total_mul (xs : List A) (n : Int) (f : A → Int) :
    total xs (fun x => n * f x) = n * total xs f := by
  induction xs with
  | nil => simp
  | cons x xs ih => rw [total_cons, total_cons, ih, Int.mul_add]

theorem total_const (xs : List A) (n : Int) :
    total xs (fun _ => n) = n * xs.length := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, Int.mul_add, Int.add_comm]

theorem total_nonpos (xs : List A) (f : A → Int)
    (h : ∀ x ∈ xs, f x ≤ 0) : total xs f ≤ 0 := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.forall_mem_cons] at h
    rw [total_cons]
    exact Int.add_nonpos h.1 (ih h.2)

abbrev Kernel (A : Type) := A → A → Int

def energy (xs : List A) (K : Kernel A) := total xs (fun x => total xs (K x))

def Positive (K : Kernel A) := ∀ (xs : List A) (w : A → Int),
    0 ≤ energy xs (fun x y => w x * w y * K x y)

theorem pos_one : Positive (fun _ _ : A => 1) := by
  intro xs w
  have eq : energy xs (fun x y => w x * w y * 1) = total xs w * total xs w := by
    simp only [energy, Int.mul_one, total_mul]
    simp only [Int.mul_comm _ (total xs w), total_mul]
  rw [eq]
  by_cases h : 0 ≤ total xs w
  · exact Int.mul_nonneg h h
  · exact Int.mul_nonneg_of_nonpos_of_nonpos (by omega) (by omega)

theorem pos_add {K F : Kernel A} (hK : Positive K) (hF : Positive F) :
    Positive (fun x y => K x y + F x y) := by
  intro xs w
  simp only [energy, Int.mul_add, total_add]
  exact Int.add_nonneg (hK xs w) (hF xs w)

theorem pos_mul {K : Kernel A} (hK : Positive K) (g : A → Int) :
    Positive (fun x y => (g x * g y) * K x y) := by
  intro xs w
  have h := hK xs (fun x => w x * g x)
  have eq : (fun x y => w x * w y * (g x * g y * K x y)) =
      (fun x y => w x * g x * (w y * g y) * K x y) := by
    funext x y; ac_rfl
  rw [eq]
  exact h

theorem pos_scale {K : Kernel A} (hK : Positive K) (n : Nat) :
    Positive (fun x y => (n : Int) * K x y) := by
  intro xs w
  have e : (fun x y => w x * w y * ((n : Int) * K x y)) =
      (fun x y => (n : Int) * (w x * w y * K x y)) := by
    funext x y; ac_rfl
  rw [e]
  simp only [energy, total_mul]
  exact Int.mul_nonneg (Int.natCast_nonneg _) (hK xs w)

theorem pos_total (l : List B) (f : B → Kernel A) (h : ∀ b, Positive (f b)) :
    Positive (fun x y => total l (fun b => f b x y)) := by
  induction l with
  | nil =>
    intro xs w
    simp [energy, total_const]
  | cons b bs ih =>
    simp only [total_cons]
    exact pos_add (h b) ih

theorem energy_le (K : Kernel A) (xs : List A) (D : Int)
    (hd : ∀ x ∈ xs, K x x ≤ D)
    (ho : xs.Pairwise (fun x y => K x y ≤ 0 ∧ K y x ≤ 0)) :
    energy xs K ≤ D * xs.length := by
  induction xs with
  | nil => simp [energy]
  | cons x xs ih =>
    rw [List.pairwise_cons] at ho
    simp only [List.forall_mem_cons] at hd
    have hh := ih hd.2 ho.2
    have h1 := total_nonpos xs (K x) (fun y hy => (ho.1 y hy).1)
    have h2 := total_nonpos xs (fun y => K y x) (fun y hy => (ho.1 y hy).2)
    simp only [energy, total_cons, total_add, List.length_cons, Int.natCast_succ,
      Int.mul_add, Int.mul_one] at hh ⊢
    omega

theorem bound (K : Kernel A) (xs : List A) (h : Positive K)
    (hd : ∀ x ∈ xs, 5760000 + K x x ≤ 702719999)
    (ho : xs.Pairwise (fun x y => 5760000 + K x y ≤ 0 ∧ 5760000 + K y x ≤ 0)) :
    xs.length ≤ 121 := by
  have hi := energy_le (fun x y => 5760000 + K x y) xs 702719999 hd ho
  have lo := h xs (fun _ => 1)
  simp only [energy, total_add, total_const, Int.one_mul] at hi lo
  change 0 ≤ total xs (fun x => total xs (K x)) at lo
  by_cases hn : xs.length = 0
  · omega
  have he : (5760000 * (xs.length : Int)) * xs.length ≤ 702719999 * xs.length := by omega
  have := Int.le_of_mul_le_mul_right he (by omega)
  omega
end NR60
