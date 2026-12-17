import NR60
open NR60

-- These are *negative controls*. The valid and invalid grids below differ by one cell.
example : separated ((views [fromHex 0x01d3, fromHex 0x025e]).map (fun x => pack x cells)) = true :=
  by decide +kernel

theorem separated_iff (D : List Grid) :
    separated ((views D).map (fun x => pack x cells)) = true ↔ Valid D := by
  rw [separated_spec, List.pairwise_map]
  have he (x y : Grid) : pop 16 (pack x cells ^^^ pack y cells) = dist x y := by
    have e := pack_dist x y cells
    rw [all_cells.2.2] at e
    exact e
  simp only [he, Valid]

example : ¬ Valid [fromHex 0x01d2, fromHex 0x025e] := by
  rw [← separated_iff]; decide +kernel

example : ¬ Valid [fromHex 0x01d3, fromHex 0x01d3] := by
  rw [← separated_iff]; decide +kernel

example : ¬ Valid [fromHex 0xffff] := by
  rw [← separated_iff]; decide +kernel

-- This class is close to the maximum allowed score. Remove one negative contribution.
def target : Hist := ⟨1,1,2,2,0,2⟩
example : admissible target = true := by decide +kernel
example : score target = -3456 := by decide +kernel
def damaged : List Row := rows.take 7 ++ rows.drop 8
example : 0 < (5760000 : Int) + total damaged (fun r => r.eval target) := by decide +kernel
