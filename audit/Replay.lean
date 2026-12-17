import Lean
import Lean.Replay

open Lean
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Init }, { module := `Std }] {}
  let proof ← importModules #[{ module := `NR60 }] {}
  let mut items : Std.HashMap Name ConstantInfo := {}
  let mut compilerOnly := 0
  for (nm, ci) in proof.constants do
    if base.contains nm then continue
    -- Lean's native replay skips compiler-only declarations. Omit them from
    -- the target environment altogether, and fail on any logical axiom.
    if ci.isUnsafe || ci.isPartial then
      if ci.isTheorem then throw (IO.userError s!"unexpected theorem {nm}")
      compilerOnly := compilerOnly + 1
      continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"unexpected axiom {nm}")
    items := items.insert nm ci
  IO.println s!"compiler-only declarations excluded: {compilerOnly}"
  let checked ← Lean.Environment.replay items base
  for (nm, _) in items do
    unless checked.contains nm do throw (IO.userError s!"unreplayed declaration {nm}")
  for nm in [`NR60.witness_valid, `NR60.verified, `NR60.upper, `NR60.optimal, `NR60.no_larger] do
    unless (checked.find? nm).any (fun c => c.isTheorem) do
      throw (IO.userError s!"missing theorem {nm}")
    IO.println s!"kernel replay passed for {nm}"
  IO.println s!"project declarations collected: {items.size}"
