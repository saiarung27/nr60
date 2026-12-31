import NR60.Layouts

namespace NR60.Mirror
set_option maxHeartbeats 30000000
set_option maxRecDepth 8000

def codes : List Nat := [
  0x93af, 0x78dd, 0x3f59, 0x3a6f, 0x39fa, 0x2d77, 0x2bbd, 0x281b, 0x27eb, 0x1ebb,
  0x1ded, 0x1d12, 0x1bd7, 0x1781, 0x14d8, 0x12e2, 0x11b4, 0x114b, 0x095c, 0x05c6,
  0x0539, 0x039a]

def witness : List Grid := codes.map fromHex

theorem witness_length : witness.length = 22 := by decide +kernel

/-- Check every comparison with its first endpoint in the front block. -/
private def front : List Nat → List Nat → Bool
  | [], _ => true
  | x :: xs, ys => ((xs ++ ys).all fun y => 6 ≤ pop 16 (x ^^^ y)) && front xs ys

private theorem join {xs ys : List Nat} (hx : front xs ys = true) (hy : separated ys = true) :
    separated (xs ++ ys) = true := by
  induction xs with
  | nil => exact hy
  | cons x xs ih =>
    rw [front, Bool.and_eq_true] at hx
    rw [List.cons_append, separated, Bool.and_eq_true]
    exact ⟨hx.1, ih hx.2⟩

private def rest11 : List Nat := []
private theorem good11 : separated rest11 = true := rfl

private def batch10 : List Nat := [
  0x90a3, 0xa390, 0x06ca, 0xca06, 0x5036, 0x3650, 0x14e4, 0xe414,
  0x50c9, 0xc950, 0x2728, 0x2827, 0x3095, 0x9530, 0x560c, 0x0c56]
private def rest10 := batch10 ++ rest11
private theorem test10 : front batch10 rest11 = true := by decide +kernel
private theorem good10 : separated rest10 = true := join test10 good11

private def batch9 : List Nat := [
  0x41b1, 0xb141, 0x0a6c, 0x6c0a, 0x2174, 0x7421, 0x7844, 0x4478,
  0x11d2, 0xd211, 0x2e84, 0x842e, 0x112d, 0x2d11, 0x1d48, 0x481d]
private def rest9 := batch9 ++ rest10
private theorem test9 : front batch9 rest10 = true := by decide +kernel
private theorem good9 : separated rest9 = true := join test9 good10

private def batch8 : List Nat := [
  0xd17b, 0x7bd1, 0x2dee, 0xee2d, 0xd184, 0x84d1, 0x1e22, 0x221e,
  0xb1be, 0xbeb1, 0x5fc6, 0xc65f, 0x7118, 0x1871, 0x4d24, 0x244d]
private def rest8 := batch8 ++ rest9
private theorem test8 : front batch8 rest9 = true := by decide +kernel
private theorem good8 : separated rest8 = true := join test8 good9

private def batch7 : List Nat := [
  0xb2db, 0xdbb2, 0xe78e, 0x8ee7, 0x828d, 0x8d82, 0x930a, 0x0a93,
  0x727d, 0x7d72, 0xf56c, 0x6cf5, 0xe1dd, 0xdde1, 0x7b2e, 0x2e7b]
private def rest7 := batch7 ++ rest8
private theorem test7 : front batch7 rest8 = true := by decide +kernel
private theorem good7 : separated rest7 = true := join test7 good8

private def batch6 : List Nat := [
  0xf3a9, 0xa9f3, 0xcf6a, 0x6acf, 0xa36f, 0x6fa3, 0xf9ca, 0xcaf9,
  0x93f5, 0xf593, 0xbe4e, 0x4ebe, 0xd2ee, 0xeed2, 0xb7e2, 0xe2b7]
private def rest6 := batch6 ++ rest7
private theorem test6 : front batch6 rest7 = true := by decide +kernel
private theorem good6 : separated rest6 = true := join test6 good7

private def batch5 : List Nat := [
  0xa039, 0x39a0, 0x414e, 0x4e41, 0xc09a, 0x9ac0, 0x03a6, 0xa603,
  0x395f, 0x5f39, 0x7d8d, 0x8d7d, 0x87bb, 0xbb87, 0x8bde, 0xde8b]
private def rest5 := batch5 ++ rest6
private theorem test5 : front batch5 rest6 = true := by decide +kernel
private theorem good5 : separated rest5 = true := join test5 good6

private def batch4 : List Nat := [
  0x88b4, 0xb488, 0x1247, 0x4712, 0x884b, 0x4b88, 0x218b, 0x8b21,
  0x905c, 0x5c90, 0x3506, 0x0635, 0xa0c6, 0xc6a0, 0x7282, 0x8272]
private def rest4 := batch4 ++ rest5
private theorem test4 : front batch4 rest5 = true := by decide +kernel
private theorem good4 : separated rest4 = true := join test4 good5

private def batch3 : List Nat := [
  0xd8d7, 0xd7d8, 0x36af, 0xaf36, 0xe881, 0x81e8, 0x422b, 0x2b42,
  0x28d8, 0xd828, 0x6305, 0x0563, 0x48e2, 0xe248, 0x22e1, 0xe122]
private def rest3 := batch3 ++ rest4
private theorem test3 : front batch3 rest4 = true := by decide +kernel
private theorem good3 : separated rest3 = true := join test3 good4

private def batch2 : List Nat := [
  0xe4eb, 0xebe4, 0x63fa, 0xfa63, 0x78bb, 0xbb78, 0x47ed, 0xed47,
  0xb8ed, 0xedb8, 0x774b, 0x4b77, 0xb812, 0x12b8, 0x4487, 0x8744]
private def rest2 := batch2 ++ rest3
private theorem test2 : front batch2 rest3 = true := by decide +kernel
private theorem good2 : separated rest2 = true := join test2 good3

private def batch1 : List Nat := [
  0x9cfa, 0xfa9c, 0x27d7, 0xd727, 0xb477, 0x77b4, 0x74de, 0xde74,
  0xd4bd, 0xbdd4, 0x177e, 0x7e17, 0x141b, 0x1b14, 0x059c, 0x9c05]
private def rest1 := batch1 ++ rest2
private theorem test1 : front batch1 rest2 = true := by decide +kernel
private theorem good1 : separated rest1 = true := join test1 good2

private def batch0 : List Nat := [
  0xc9af, 0xafc9, 0x1beb, 0xeb1b, 0x1edd, 0xdd1e, 0xb71d, 0x1db7,
  0xfc59, 0x59fc, 0x653f, 0x3f65, 0x5c6f, 0x6f5c, 0x35f9, 0xf935]
private def rest0 := batch0 ++ rest1
private theorem test0 : front batch0 rest1 = true := by decide +kernel
private theorem good0 : separated rest0 = true := join test0 good1

/-- Python proposes this list only. Lean checks it against the actual grid rotations. -/
theorem witness_valid : mirrorValid witness := by
  unfold mirrorValid
  apply valid_of_separated
  have e : (views (witness ++ witness.map reflectGrid)).map (fun x => pack x cells) = rest0 := by decide +kernel
  rw [e]
  exact good0

end NR60.Mirror
