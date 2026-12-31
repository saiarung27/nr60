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
    if base.constants.contains nm then continue
    -- Lean's native replay skips compiler-only declarations. Omit them from
    -- the target environment altogether, and fail on any logical axiom.
    if ci.isUnsafe || ci.isPartial then
      if ci.isTheorem then throw (IO.userError s!"unexpected theorem {nm}")
      compilerOnly := compilerOnly + 1
      continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"unexpected axiom {nm}")
    items := items.insert nm ci
  IO.println s!"compiler-only declarations excluded: {compilerOnly}"
  -- Replay modules in import order. Each module has its own namespace for
  -- generated private match lemmas. Lean's asynchronous name index
  -- strips the module prefix, so it cannot span module boundaries. Rebuild
  -- that wrapper only from the kernel state checked so far, never from proof.
  let mut checked := base
  let mut replayed := 0
  let mut batches : Std.HashMap Name (Std.HashMap Name ConstantInfo) := {}
  for (nm, ci) in items do
    let some idx := proof.getModuleIdxFor? nm
      | throw (IO.userError s!"no source module for {nm}")
    let modName := proof.header.moduleNames[idx]!
    let batch := batches.getD modName {}
    batches := batches.insert modName (batch.insert nm ci)
  for modName in proof.header.moduleNames do
    let some batch := batches[modName]? | continue
    let next ← Lean.Kernel.Environment.replay batch checked.toKernelEnv
    checked := Lean.Environment.ofKernelEnv next
    for (nm, _) in batch do
      unless checked.constants.contains nm do
        throw (IO.userError s!"failed to replay {nm} from {modName}")
    replayed := replayed + batch.size
    IO.println s!"{modName}: {batch.size} declarations checked"
  unless replayed == items.size do throw (IO.userError "incomplete replay")
  -- After rebuilding a wrapper, async lookup alone does not see earlier
  -- local additions. Inspect the actual kernel map, including their bodies.
  let kernel := checked.toKernelEnv
  for (nm, original) in items do
    let some actual := kernel.find? nm
      | throw (IO.userError s!"unreplayed declaration {nm}")
    unless actual.type == original.type && actual.levelParams == original.levelParams &&
        actual.value? true == original.value? true do
      throw (IO.userError s!"replay changed declaration {nm}")
  for nm in [`NR60.witness_valid, `NR60.verified, `NR60.upper, `NR60.optimal, `NR60.no_larger,
      `NR60.Moment.unchanged_iff, `NR60.Moment.fixed_count, `NR60.no64, `NR60.Layout.optimal, `NR60.two_lower, `NR60.two_upper, `NR60.mirror_upper, `NR60.HalfLayout.bounds,
      `NR60.Sharper.exact_upper, `NR60.two_optimal, `NR60.Mirror.witness_length,
      `NR60.Mirror.witness_valid] do
    unless (kernel.find? nm).any (fun c => c.isTheorem) do
      throw (IO.userError s!"missing theorem {nm}")
    IO.println s!"kernel replay passed for {nm}"
  IO.println s!"project declarations collected: {items.size}"
