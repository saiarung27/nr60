import NR60

open NR60
#check NR60.Valid
#check NR60.witness_valid
#check NR60.verified
#check NR60.upper
#check NR60.optimal
#check NR60.no_larger
#print axioms NR60.all_cells
#print axioms NR60.views_rotations
#print axioms NR60.witness_valid
#print axioms NR60.witness_length
#print axioms NR60.basis_good
#print axioms NR60.residual_pos
#print axioms NR60.complete
#print axioms NR60.verified
#print axioms NR60.upper
#print axioms NR60.optimal
#print axioms NR60.no_larger

example :
    (∃ D : List ((Fin 4 × Fin 4) → Bool), Valid D ∧ D.length = 60) ∧
    (∀ D : List ((Fin 4 × Fin 4) → Bool), Valid D → D.length ≤ 60) := NR60.optimal
