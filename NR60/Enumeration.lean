import NR60.Certificate
namespace NR60
/-- Generate all compositions of eight into six natural numbers.
At each level the next count is at most the unused total. -/
def upTo (n : Nat) (f : Nat → Bool) := (List.range (n+1)).all f

theorem upTo_spec (n : Nat) (f : Nat → Bool) :
    upTo n f = true ↔ ∀ i ≤ n, f i = true := by
  simp [upTo, List.all_eq_true, Nat.lt_succ_iff]

def checkCell (p q b : Nat) : Bool :=
  upTo (8-p-q-b) fun c => upTo (8-p-q-b-c) fun r =>
    test ⟨p,q,b,c,r,8-p-q-b-c-r⟩

def checkPair (p q : Nat) : Bool := upTo (8-p-q) (checkCell p q)
def checkFirst (p : Nat) : Bool := upTo (8-p) (checkPair p)
def allTests : Bool := upTo 8 checkFirst

theorem complete (h : allTests = true) (t : Hist) (ht : t.size = 8) : test t = true := by
  rcases t with ⟨p,q,b,c,r,s⟩
  change p+q+b+c+r+s=8 at ht
  simp only [allTests, checkFirst, checkPair, checkCell, upTo_spec] at h
  have e := h p (by omega) q (by omega) b (by omega) c (by omega) r (by omega)
  rwa [show 8-p-q-b-c-r=s by omega] at e

theorem upper_given (h : allTests = true) (D : List Grid) (hv : Valid D) :
    D.length ≤ 60 := by
  have good := valid_pairs D hv
  have ht (x y : Grid) : test (hist x y top) = true :=
    complete h _ (count_size _ _)
  have diag (x : Grid) (hx : x ∈ reps D) : score (hist x x top) ≤ 702719999 := by
    have hk := (metrics x x top).1
    have d := diagonal x top
    have ha : onDiag (hist x x top) = true := by
      simp only [onDiag, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
      exact ⟨⟨⟨⟨hk.symm ▸ good.1 x hx, d.1⟩,d.2.1⟩,d.2.2.1⟩,d.2.2.2⟩
    have he := ht x x
    simp [test, ha] at he
    exact he.2
  have off (x y : Grid) (hx : x ∈ reps D) (hy : y ∈ reps D)
      (hd : 6 ≤ dist x y ∧ 6 ≤ dist x (half y)) : score (hist x y top) ≤ 0 := by
    have m := metrics x y top
    have ha : admissible (hist x y top) = true := by
      simp only [admissible, Bool.and_eq_true, decide_eq_true_eq, m.1, m.2.1, m.2.2.1,
        m.2.2.2, pairDist_top]
      exact ⟨⟨⟨good.1 x hx, good.1 y hy⟩,hd.1⟩,hd.2⟩
    have he := ht x y
    simp [test, ha] at he
    exact he.1
  have hx := bound _ (reps D) residual_pos diag
    (good.2.imp_of_mem fun ha hb hxy => ⟨off _ _ ha hb hxy.1, off _ _ hb ha hxy.2⟩)
  rw [reps_length] at hx
  omega

end NR60
