import Lean
open Lean
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Init }, { module := `Std }] {}
  let proof ← importModules #[{ module := `NR60 }] {}
  for (nm, ci) in proof.constants do
    if base.constants.contains nm then continue
    if ci.isPartial then IO.println s!"partial: {nm}"
    if let .axiomInfo a := ci then IO.println s!"axiom(unsafe={a.isUnsafe}): {nm}"
