import NR60.TwoExact
import NR60.MirrorWitness
import NR60.Moments
import NR60.Layouts
import NR60.Witness
import NR60.Checks

namespace NR60

/-- The bound is universal. In particular the grid values can have mixed parity. -/
theorem upper (D : List Grid) (h : Valid D) : D.length ≤ 60 :=
  upper_given verified D h

/-- A single statement of attainment and universal optimality. -/
theorem optimal :
    (∃ D : List Grid, Valid D ∧ D.length = 60) ∧
    (∀ D : List Grid, Valid D → D.length ≤ 60) :=
  ⟨⟨witness, witness_valid, witness_length⟩, upper⟩

theorem no_larger (D : List Grid) (h : 61 ≤ D.length) : ¬ Valid D := by
  intro hv
  have := upper D hv
  omega

end NR60

namespace NR60

/-- The fixed count provides a separate obstruction to filling all 256 views. -/
theorem no64 (D : List Grid) (h : Valid D) (n : D.length = 64) : False := by
  have hv : (views D).length = 256 := by
    have len (xs : List Grid) :
        (xs.flatMap fun x => [x,half x]).length = 2 * xs.length := by
      induction xs with
      | nil => rfl
      | cons x xs ih =>
        rw [List.flatMap_cons,List.length_append,ih]
        change 2 + 2 * xs.length = 2 * (xs.length+1)
        omega
    rw [views,len,reps_length,n]
  have closed (x : Grid) (hx : x ∈ views D) : half x ∈ views D := by
    rw [views,List.mem_flatMap] at hx ⊢
    obtain ⟨y, hy, hxy⟩ := hx
    refine ⟨y, hy, ?_⟩
    have hh : half (half y) = y := four_turns y
    simp at hxy
    rcases hxy with rfl | rfl <;> simp [hh]
  have hf := Moment.fixed_count _ hv h closed
  have empty : (views D).filter Moment.unchanged = [] := by
    rw [List.filter_eq_nil_iff]
    intro x hx
    rw [Moment.unchanged_iff]
    intro eq
    rw [views,List.mem_flatMap] at hx
    obtain ⟨y,hy,hxy⟩ := hx
    have hl := (valid_pairs D h).1 y hy
    have d := self_dist y
    have hh : half (half y) = y := four_turns y
    have e : half y = y := by
      simp at hxy
      rcases hxy with rfl | rfl
      · exact eq
      · exact eq.symm.trans hh
    rw [e] at d
    have z : dist y y = 0 := by simp [dist,cells,top,delta]
    omega
  rw [empty] at hf
  contradiction

end NR60
