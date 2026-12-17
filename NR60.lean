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
