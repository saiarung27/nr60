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

#check NR60.Moment.unchanged_iff
#print axioms NR60.Moment.unchanged_iff

#check NR60.Moment.fixed_count
#print axioms NR60.Moment.fixed_count

#check NR60.no64
#print axioms NR60.no64

#check NR60.Layout.optimal
#print axioms NR60.Layout.optimal

#check NR60.two_lower
#print axioms NR60.two_lower

#check NR60.two_upper
#print axioms NR60.two_upper

#check NR60.mirror_upper
#print axioms NR60.mirror_upper

#check NR60.HalfLayout.bounds
#print axioms NR60.HalfLayout.bounds

#check NR60.Sharper.exact_upper
#print axioms NR60.Sharper.exact_upper

#check NR60.two_optimal
#print axioms NR60.two_optimal

#check NR60.Mirror.witness_length
#print axioms NR60.Mirror.witness_length

#check NR60.Mirror.witness_valid
#print axioms NR60.Mirror.witness_valid
