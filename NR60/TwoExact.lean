import NR60.Sharper
namespace NR60.Sharper

def lev (x : Grid) := level top x
def hits (x : Grid) : Int := if lev x = 8 then 1 else 0

theorem cross (D : List Grid) (f g : Grid → Int) :
    energy D (fun x y => f x * g y) = total D f * total D g := by
  simp only [energy, total_mul]
  rw [Int.mul_comm, ← total_mul]
  exact congrArg (total D) (funext fun x => Int.mul_comm _ _)

theorem lower (D : List Grid) (a : Cert)
    (hs : 0 ≤ total D (fun x => a.g (lev x)) * total D (fun x => a.z (lev x))) :
    0 ≤ energy D (fun x y => K a (hist x y top)) := by
  let R : Kernel Grid := fun x y => total a.terms (fun r => r.eval (hist x y top))
  have hp : Positive R :=
    pos_total a.terms (fun r x y => r.eval (hist x y top)) (fun r => row_pos r top)
  have hr := hp D (fun _ => 1)
  simp only [Int.one_mul] at hr
  have add (f g : Kernel Grid) :
      energy D (fun x y => f x y + g x y) = energy D f + energy D g := by
    simp only [energy, total_add]
  let f := fun x => a.g (lev x)
  let g := fun x => a.z (lev x)
  have eq : (fun x y => K a (hist x y top)) =
      (fun x y => R x y + (f x * g y + g x * f y)) := by
    funext x y
    simp only [K, R, f, g, lev, (metrics x y top).1, (metrics x y top).2.1]
  rw [eq, add R (fun x y => f x * g y + g x * f y),
    add (fun x y => f x * g y) (fun x y => g x * f y), cross, cross,
    Int.mul_comm (total D g)]
  exact Int.add_nonneg hr (Int.add_nonneg hs hs)

theorem exclude (a : Cert) (h : passes a = true) (D : List Grid)
    (hv : twoValid D) (hn : D.length = 121)
    (hs : 0 ≤ total D (fun x => a.g (lev x)) * total D (fun x => a.z (lev x))) : False := by
  have good := two_metrics D hv
  have ht (x y : Grid) : ok a (hist x y top) = true := by
    have aux (t : Hist) (size : t.size = 8) : ok a t = true := by
      rcases t with ⟨p,q,b,c,r,s⟩
      change p+q+b+c+r+s=8 at size
      simp only [passes, block, upTo_spec] at h
      have e := h p (by omega) q (by omega) b (by omega) c (by omega) r (by omega)
      rwa [show 8-p-q-b-c-r=s by omega] at e
    exact aux _ (count_size _ _)
  have diag (x : Grid) (hx : x ∈ D) : C + K a (hist x x top) ≤ 121*C-1 := by
    have hk := (metrics x x top).1
    have d := diagonal x top
    have ha : onDiag (hist x x top) = true := by
      simp only [onDiag, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
      exact ⟨⟨⟨⟨hk.symm ▸ good.1 x hx, d.1⟩,d.2.1⟩,d.2.2.1⟩,d.2.2.2⟩
    have he := ht x x
    simp [ok, ha] at he
    exact he.2
  have off (x y : Grid) (hx : x ∈ D) (hy : y ∈ D)
      (hd : 6 ≤ dist x y ∧ 6 ≤ dist x (half y)) : C + K a (hist x y top) ≤ 0 := by
    have m := metrics x y top
    have ha : admissible (hist x y top) = true := by
      simp only [admissible, Bool.and_eq_true, decide_eq_true_eq, m.1, m.2.1, m.2.2.1,
        m.2.2.2, pairDist_top]
      exact ⟨⟨⟨good.1 x hx, good.1 y hy⟩,hd.1⟩,hd.2⟩
    have he := ht x y
    simp [ok, ha] at he
    exact he.1
  have hi := energy_le (fun x y => C + K a (hist x y top)) D (121*C-1) diag
    (good.2.imp_of_mem fun ha hb hxy => ⟨off _ _ ha hb hxy.1, off _ _ hb ha hxy.2⟩)
  have lo := lower D a hs
  simp only [energy, total_add, total_const, hn, C] at hi lo
  omega

theorem nonneg (D : List Grid) (f : Grid → Int) (h : ∀ x, 0 ≤ f x) : 0 ≤ total D f := by
  induction D with
  | nil => simp
  | cons x l ih => rw [total_cons]; exact Int.add_nonneg (h x) ih

theorem exact_upper (D : List Grid) (hv : twoValid D) : D.length ≤ 120 := by
  have hu := two_upper D hv
  by_cases hn : D.length = 121
  · exfalso
    by_cases hm : total D hits ≤ 5
    · apply exclude a5 pass5 D hv hn
      apply Int.mul_nonneg
      · apply nonneg
        intro x
        simp only [a5]
        repeat' first | omega | split
      · have eq : (fun x => a5.z (lev x)) = (fun x => 5 + (-121)*hits x) := by
          funext x
          simp only [a5, hits]
          split <;> decide
        rw [eq, total_add, total_const, total_mul, hn]
        omega
    by_cases he : total D hits = 6
    · apply exclude a6 pass6 D hv hn
      have eq : (fun x => a6.z (lev x)) = (fun x => -6 + 121*hits x) := by
        funext x
        simp only [a6, hits]
        split <;> decide
      rw [eq, total_add, total_const, total_mul, hn, he]
      simp
    apply exclude a7 pass7 D hv hn
    apply Int.mul_nonneg
    · apply nonneg
      intro x
      simp only [a7]
      repeat' first | omega | split
    · have eq : (fun x => a7.z (lev x)) = (fun x => -7 + 121*hits x) := by
        funext x
        simp only [a7, hits]
        split <;> decide
      rw [eq, total_add, total_const, total_mul, hn]
      omega

  · omega
end NR60.Sharper

namespace NR60
theorem two_optimal {A : Type} (L : HalfLayout A) :
    (∃ D, L.valid D ∧ D.length = 120) ∧ (∀ D, L.valid D → D.length ≤ 120) := by
  refine ⟨L.bounds.1, ?_⟩
  intro D h
  have hu := Sharper.exact_upper _ ((L.equivalent D).mp h)
  simpa only [List.length_map] using hu
end NR60
