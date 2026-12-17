import Lean
import Lean.Replay

/-!
Reviewer's independent replay harness for NR60 (not part of the repository).

* `census`  : count project declarations by full name, kind, module and exclusion reason.
* `single`  : reproduce the original blocker, one `Environment.replay` call for all modules.
* `kernel`  : replay every logical declaration directly into a `Kernel.Environment`
              (no elaborator wrapper, no `Environment.replay`), all modules in one pass.
* `corrupt` : in-memory corruptions that the kernel must reject.
-/
open Lean

def loadEnvs : IO (Environment × Environment) := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Init }, { module := `Std }] {} (trustLevel := 0)
  let proof ← importModules #[{ module := `NR60 }] {} (trustLevel := 0)
  return (base, proof)

def kindOf : ConstantInfo → String
  | .defnInfo _ => "def" | .thmInfo _ => "thm" | .axiomInfo _ => "axiom"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "induct"
  | .ctorInfo _ => "ctor" | .recInfo _ => "rec"

def project (base proof : Environment) : Array (Name × ConstantInfo) := Id.run do
  let mut out := #[]
  for (nm, ci) in proof.constants do
    unless base.constants.contains nm do out := out.push (nm, ci)
  return out

def modOf (proof : Environment) (nm : Name) : Name :=
  match proof.getModuleIdxFor? nm with
  | some i => proof.header.moduleNames[i]!
  | none => `none

def lastComponent (nm : Name) : String :=
  match nm with
  | .str _ s => s
  | .num p _ => lastComponent p
  | .anonymous => ""

def census (base proof : Environment) : IO Unit := do
  let all := project base proof
  IO.println s!"base constants (Init+Std): {base.constants.toList.length}"
  IO.println s!"proof environment constants: {proof.constants.toList.length}"
  IO.println s!"project constants (proof minus base, by full name): {all.size}"
  let names := all.map (·.1)
  let uniq := names.foldl (fun (s : NameSet) n => s.insert n) {}
  IO.println s!"distinct full names among them: {uniq.size}"
  let mut logical : Array (Name × ConstantInfo) := #[]
  let mut excluded : Array (Name × ConstantInfo) := #[]
  for (nm, ci) in all do
    if ci.isUnsafe || ci.isPartial then excluded := excluded.push (nm, ci)
    else logical := logical.push (nm, ci)
  IO.println s!"logical (safe, not partial): {logical.size}  excluded (unsafe or partial): {excluded.size}"
  -- kinds
  let mut kinds : Std.HashMap String Nat := {}
  for (_, ci) in logical do kinds := kinds.insert (kindOf ci) (kinds.getD (kindOf ci) 0 + 1)
  IO.println s!"logical kinds: {kinds.toList}"
  let mut ekinds : Std.HashMap String Nat := {}
  for (nm, ci) in excluded do
    let k := s!"{kindOf ci}/unsafe={ci.isUnsafe}/partial={ci.isPartial}/suffix={lastComponent nm |>.takeWhile (· != '_') |>.length}"
    ekinds := ekinds.insert (kindOf ci ++ (if ci.isUnsafe then "/unsafe" else "/partial")) (ekinds.getD (kindOf ci ++ (if ci.isUnsafe then "/unsafe" else "/partial")) 0 + 1)
    let _ := k
  IO.println s!"excluded kinds: {ekinds.toList}"
  -- excluded by name pattern
  let mut pats : Std.HashMap String Nat := {}
  for (nm, _) in excluded do
    let s := toString nm
    let p := if (s.splitOn "_cstage1").length > 1 then "_cstage1"
      else if (s.splitOn "_cstage2").length > 1 then "_cstage2"
      else if (s.splitOn "_closed").length > 1 then "_closed"
      else if (s.splitOn "_lambda").length > 1 then "_lambda"
      else if (s.splitOn "_boxed").length > 1 then "_boxed"
      else if (s.splitOn "_redArg").length > 1 then "_redArg"
      else if (s.splitOn "_rarg").length > 1 then "_rarg"
      else if (s.splitOn "_elam").length > 1 then "_elam"
      else if (s.splitOn "_spec").length > 1 then "_spec"
      else "other"
    pats := pats.insert p (pats.getD p 0 + 1)
  IO.println s!"excluded by name pattern: {pats.toList}"
  let others := excluded.filter fun (nm, _) =>
    let s := toString nm
    ["_cstage1","_cstage2","_closed","_lambda","_boxed","_redArg","_rarg","_elam","_spec"].all
      fun p => (s.splitOn p).length == 1
  IO.println s!"excluded with no compiler suffix ({others.size}):"
  for (nm, ci) in others.toList.take 40 do IO.println s!"  {nm} [{kindOf ci}]"
  let thmEx := excluded.filter fun (_, ci) => ci.isTheorem
  IO.println s!"excluded theorems: {thmEx.size}"
  -- Does any logical declaration mention an excluded one?
  let exSet := excluded.foldl (fun (s : NameSet) (n, _) => s.insert n) {}
  let mut refs := 0
  for (nm, ci) in logical do
    for u in ci.getUsedConstantsAsSet do
      if exSet.contains u then
        refs := refs + 1
        IO.println s!"  logical {nm} uses excluded {u}"
  IO.println s!"logical declarations that reference an excluded one: {refs}"
  -- per module counts
  let mut perMod : Std.HashMap Name Nat := {}
  for (nm, _) in logical do
    let m := modOf proof nm
    perMod := perMod.insert m (perMod.getD m 0 + 1)
  for m in proof.header.moduleNames do
    if let some c := perMod[m]? then IO.println s!"module {m}: {c} logical"
  let priv := logical.filter fun (nm, _) => isPrivateName nm
  IO.println s!"private logical declarations: {priv.size}"
  let privThm := priv.filter fun (_, ci) => ci.isTheorem
  IO.println s!"private logical theorems: {privThm.size}"
  -- collisions of user-facing names among private declarations
  let mut byUser : Std.HashMap Name (Array Name) := {}
  for (nm, _) in logical do
    let u := (privateToUserName? nm).getD nm
    byUser := byUser.insert u ((byUser.getD u #[]).push nm)
  let coll := byUser.toList.filter fun (_, v) => v.size > 1
  IO.println s!"user-facing names shared by more than one full name: {coll.length}"
  for (u, v) in coll do
    IO.println s!"  {u}:"
    for n in v do IO.println s!"    {n}  (module {modOf proof n}, {kindOf (proof.find? n).get!})"

def collectAxioms (env : Kernel.Environment) (root : Name) : Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut todo := #[root]
  let mut axs := #[]
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | some ci =>
      if let .axiomInfo _ := ci then axs := axs.push n
      for u in ci.getUsedConstantsAsSet do
        unless seen.contains u do todo := todo.push u
    | none => axs := axs.push (`MISSING ++ n)
  return axs

partial def kernelReplay (base : Environment) (items : Std.HashMap Name ConstantInfo)
    (verbose := true) : IO (Except String Kernel.Environment) := do
  let envRef ← IO.mkRef base.toKernelEnv
  let doneRef ← IO.mkRef ({} : NameSet)
  let errRef ← IO.mkRef (none : Option String)
  let rec visit (n : Name) : IO Unit := do
    if (← errRef.get).isSome then return
    if (← doneRef.get).contains n then return
    let some ci := items[n]? | return
    doneRef.modify (·.insert n)
    for u in ci.getUsedConstantsAsSet do visit u
    let decl? : Option Declaration := match ci with
      | .defnInfo i => some (.defnDecl i)
      | .thmInfo i => some (.thmDecl i)
      | .opaqueInfo i => some (.opaqueDecl i)
      | .axiomInfo i => some (.axiomDecl i)
      | .inductInfo _ => none
      | .ctorInfo _ | .recInfo _ | .quotInfo _ => none
    match ci with
    | .inductInfo info =>
      let all := info.all.map fun m => items[m]!
      for o in all do doneRef.modify (·.insert o.name)
      for o in all do
        for c in o.inductiveVal!.ctors do
          for u in (items[c]!).getUsedConstantsAsSet do visit u
      let mkCtor (c : Name) : Constructor := { name := c, type := (items[c]!).type }
      let mkType (o : ConstantInfo) : InductiveType :=
        { name := o.name, type := o.type, ctors := o.inductiveVal!.ctors.map mkCtor }
      let types := all.map mkType
      match (← envRef.get).addDeclCore 0 (.inductDecl info.levelParams info.numParams types info.isUnsafe) none with
      | .ok e => envRef.set e
      | .error ex => if (← errRef.get).isNone then errRef.set (some s!"kernel rejected inductive {n}: {← (ex.toMessageData {}).toString}")
    | _ =>
      if let some d := decl? then
        match (← envRef.get).addDeclCore 0 d none with
        | .ok e => envRef.set e
        | .error ex => if (← errRef.get).isNone then errRef.set (some s!"kernel rejected {n}: {← (ex.toMessageData {}).toString}")
  for (n, _) in items do visit n
  if let some e ← errRef.get then return .error e
  let env ← envRef.get
  -- every item must be present with identical content (constructors / recursors generated by the kernel)
  let mut ok := 0
  for (n, ci) in items do
    match env.find? n with
    | none => return .error s!"missing after replay: {n}"
    | some a =>
      let same := match a, ci with
        | .ctorInfo x, .ctorInfo y => x == y
        | .recInfo x, .recInfo y => x == y
        | _, _ => a.type == ci.type && a.levelParams == ci.levelParams && a.value? true == ci.value? true
          && kindOf a == kindOf ci
      unless same do return .error s!"content differs after replay: {n}"
      ok := ok + 1
  if verbose then IO.println s!"kernel-only replay: {ok} declarations present with identical content"
  return .ok env

def logicalItems (base proof : Environment) : Std.HashMap Name ConstantInfo := Id.run do
  let mut m := {}
  for (nm, ci) in project base proof do
    unless ci.isUnsafe || ci.isPartial do m := m.insert nm ci
  return m

def main (args : List String) : IO UInt32 := do
  let (base, proof) ← loadEnvs
  match args with
  | ["census"] => census base proof; return 0
  | ["single"] =>
    let items := logicalItems base proof
    IO.println s!"single Environment.replay over {items.size} declarations"
    try
      let env ← Lean.Environment.replay items base
      let k := env.toKernelEnv
      let missing := items.toList.filter fun (n, _) => (k.find? n).isNone
      IO.println s!"single replay returned; missing from kernel map: {missing.length}"
      for (n, _) in missing.take 10 do IO.println s!"  missing {n}"
    catch e => IO.println s!"single replay threw: {e}"
    return 0
  | ["kernel"] =>
    let items := logicalItems base proof
    match ← kernelReplay base items with
    | .error e => IO.println s!"FAIL {e}"; return 1
    | .ok env =>
      for t in [`NR60.optimal, `NR60.upper, `NR60.no_larger, `NR60.verified, `NR60.witness_valid] do
        let axs := collectAxioms env t
        IO.println s!"axioms reachable from {t} (reviewer traversal): {axs.toList}"
      -- show the exact statement checked
      match env.find? `NR60.optimal with
      | some ci => IO.println s!"NR60.optimal type: {ci.type}"
      | none => pure ()
      return 0
  | ["corrupt"] =>
    let items := logicalItems base proof
    let get (n : Name) := items[n]!
    -- 1. swap the proof of NR60.verified with the proof of NR60.witness_length
    let tests : List (String × Std.HashMap Name ConstantInfo) := Id.run do
      let mut ts := []
      if let (.thmInfo v, .thmInfo w) := (get `NR60.verified, get `NR60.witness_length) then
        ts := ts ++ [("swap proof of NR60.verified", items.insert `NR60.verified (.thmInfo { v with value := w.value }))]
      -- 2. claim 59 instead of 60 in NR60.upper's statement, keep the proof
      if let .thmInfo v := get `NR60.upper then
        let ty := v.type.replace fun e => if e == mkRawNatLit 60 then some (mkRawNatLit 59) else none
        ts := ts ++ [("NR60.upper with bound 59", items.insert `NR60.upper (.thmInfo { v with type := ty }))]
      -- 3. drop one copy of a private match equation lemma
      let victims := items.toList.filter fun (n, _) =>
        isPrivateName n && (toString n).endsWith "Hist.inc.match_1.eq_3"
      for (n, _) in victims do
        ts := ts ++ [(s!"drop {n}", items.erase n)]
      -- 4. change one weight in a certificate row (body of NR60.rows): turn first Int.ofNat 28224 scale
      if let .defnInfo v := get `NR60.rows then
        let mut changed := false
        let body := v.value.replace fun e =>
          if !changed && e == mkRawNatLit 753984 then some (mkRawNatLit 753985) else none
        let _ := changed
        ts := ts ++ [("alter scale 753984 in NR60.rows", items.insert `NR60.rows (.defnInfo { v with value := body }))]
      -- 5. alter one witness code in NR60.codes (0x01d3 = 467 -> 466)
      if let .defnInfo v := get `NR60.codes then
        let body := v.value.replace fun e => if e == mkRawNatLit 467 then some (mkRawNatLit 466) else none
        ts := ts ++ [("alter witness code 0x01d3", items.insert `NR60.codes (.defnInfo { v with value := body }))]
      return ts
    let mut fails := 0
    for (label, its) in tests do
      match ← kernelReplay base its (verbose := false) with
      | .error e =>
        let short := (e.splitOn "\n").head!
        IO.println s!"REJECTED as expected: {label}: {short.take 160}"
      | .ok _ => IO.println s!"NOT REJECTED: {label}"; fails := fails + 1
    -- same corruptions through Lean.Environment.replay per module, as audit/Replay.lean does
    return (if fails == 0 then 0 else 1)
  | ["corrupt2"] =>
    let items := logicalItems base proof
    let get (n : Name) := items[n]!
    let mut tests : List (String × Std.HashMap Name ConstantInfo) := []
    if let (.thmInfo v, .thmInfo w) := (get `NR60.verified, get `NR60.witness_length) then
      tests := tests ++ [("swap proof of NR60.verified", items.insert `NR60.verified (.thmInfo { v with value := w.value }))]
    if let .defnInfo v := get `NR60.codes then
      let body := v.value.replace fun e => if e == mkRawNatLit 467 then some (mkRawNatLit 466) else none
      IO.println s!"codes body changed by edit: {body != v.value}"
      tests := tests ++ [("alter witness code 0x01d3", items.insert `NR60.codes (.defnInfo { v with value := body }))]
    if let .defnInfo v := get `NR60.rows then
      let b1 := v.value.replace fun e => if e == mkRawNatLit 753984 then some (mkRawNatLit 753985) else none
      IO.println s!"rows body changed by +1 edit: {b1 != v.value}"
      let b2 := v.value.replace fun e => if e == mkRawNatLit 753984 then some (mkRawNatLit 753984000) else none
      tests := tests ++ [("scale 753984 -> 753984000 in NR60.rows", items.insert `NR60.rows (.defnInfo { v with value := b2 }))]
    let mut fails := 0
    for (label, its) in tests do
      match ← kernelReplay base its (verbose := false) with
      | .error e => IO.println s!"REJECTED: {label}: {((e.splitOn "\n").head!).take 200}"
      | .ok _ => IO.println s!"NOT REJECTED: {label}"; fails := fails + 1
    return (if fails == 0 then 0 else 1)
  | _ => IO.println "usage: census | single | kernel | corrupt | corrupt2"; return 2
