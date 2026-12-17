import NR60.Packed

namespace NR60
set_option maxHeartbeats 30000000
set_option maxRecDepth 8000

def codes : List Nat := [
  0x01d3, 0x025e, 0x03aa, 0x04f8, 0x0566, 0x062d, 0x0794, 0x08ef, 0x093c, 0x0ab1,
  0x0b45, 0x0c17, 0x0d89, 0x0f7b, 0x109d, 0x1169, 0x12e4, 0x14a3, 0x151a, 0x17cf,
  0x1872, 0x1986, 0x1a0b, 0x1c4c, 0x1df5, 0x1ebe, 0x20b6, 0x210f, 0x23fd, 0x269b,
  0x2859, 0x2dde, 0x2fa7, 0x30ca, 0x3381, 0x347f, 0x37f2, 0x39bb, 0x3ad7, 0x3b6e,
  0x3ee9, 0x3f1d, 0x41a5, 0x455d, 0x4b9f, 0x51fe, 0x57b9, 0x5a7d, 0x5be3, 0x5cdb,
  0x5d2f, 0x5e85, 0x673e, 0x72af, 0x735b, 0x7409, 0x79cd, 0x92fb, 0x995f, 0x9bad]

def witness : List Grid := codes.map fromHex

theorem witness_length : witness.length = 60 := by decide +kernel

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

private def rest15 : List Nat := []
private theorem good15 : separated rest15 = true := rfl

private def batch14 : List Nat := [
  0x9ecd, 0xcd9e, 0xb71b, 0x1bb7, 0x49fb, 0xfb49, 0x2bed, 0xed2b,
  0x995f, 0x5f99, 0x3d8f, 0x8f3d, 0xd9ad, 0xadd9, 0x1f6b, 0x6b1f]
private def rest14 := batch14 ++ rest15
private theorem test14 : front batch14 rest15 = true := by decide +kernel
private theorem good14 : separated rest14 = true := join test14 good15

private def batch13 : List Nat := [
  0xe63e, 0x3ee6, 0xd1f6, 0xf6d1, 0x4eaf, 0xaf4e, 0x93f9, 0xf993,
  0xce5b, 0x5bce, 0xa1bf, 0xbfa1, 0x2e09, 0x092e, 0xc119, 0x19c1]
private def rest13 := batch13 ++ rest14
private theorem test13 : front batch13 rest14 = true := by decide +kernel
private theorem good13 : separated rest13 = true := join test13 good14

private def batch12 : List Nat := [
  0xdae3, 0xe3da, 0xa6eb, 0xeba6, 0x3adb, 0xdb3a, 0xe78d, 0x8de7,
  0xba2f, 0x2fba, 0xd5cb, 0xcbd5, 0x7a85, 0x857a, 0xd629, 0x29d6]
private def rest12 := batch12 ++ rest13
private theorem test12 : front batch12 rest13 = true := by decide +kernel
private theorem good12 : separated rest12 = true := join test12 good13

private def batch11 : List Nat := [
  0xd29f, 0x9fd2, 0x97ae, 0xae97, 0x8afe, 0xfe8a, 0xb3c7, 0xc7b3,
  0xeab9, 0xb9ea, 0xc36f, 0x6fc3, 0x5a7d, 0x7d5a, 0xb56d, 0x6db5]
private def rest11 := batch11 ++ rest12
private theorem test11 : front batch11 rest12 = true := by decide +kernel
private theorem good11 : separated rest11 = true := join test11 good12

private def batch10 : List Nat := [
  0x7ce9, 0xe97c, 0x6779, 0x7967, 0xfc1d, 0x1dfc, 0x553f, 0x3f55,
  0x82a5, 0xa582, 0x924a, 0x4a92, 0xa25d, 0x5da2, 0xf10e, 0x0ef1]
private def rest10 := batch10 ++ rest11
private theorem test10 : front batch10 rest11 = true := by decide +kernel
private theorem good10 : separated rest10 = true := join test10 good11

private def batch9 : List Nat := [
  0xecf2, 0xf2ec, 0x62f7, 0xf762, 0x9cbb, 0xbb9c, 0x07df, 0xdf07,
  0x5cd7, 0xd75c, 0x36bd, 0xbd36, 0xdc6e, 0x6edc, 0x35f3, 0xf335]
private def rest9 := batch9 ++ rest10
private theorem test9 : front batch9 rest10 = true := by decide +kernel
private theorem good9 : separated rest9 = true := join test9 good10

private def batch8 : List Nat := [
  0xf4a7, 0xa7f4, 0x56fa, 0xfa56, 0x0cca, 0xca0c, 0x2391, 0x9123,
  0xcc81, 0x81cc, 0x023b, 0x3b02, 0x2c7f, 0x7f2c, 0x71dd, 0xdd71]
private def rest8 := batch8 ++ rest9
private theorem test8 : front batch8 rest9 = true := by decide +kernel
private theorem good8 : separated rest8 = true := join test8 good9

private def batch7 : List Nat := [
  0xc4fd, 0xfdc4, 0x337e, 0x7e33, 0x649b, 0x9b64, 0x43bc, 0xbc43,
  0x1459, 0x5914, 0x251c, 0x1c25, 0xb4de, 0xdeb4, 0x7796, 0x9677]
private def rest7 := batch7 ++ rest8
private theorem test7 : front batch7 rest8 = true := by decide +kernel
private theorem good7 : separated rest7 = true := join test7 good8

private def batch6 : List Nat := [
  0xb8f5, 0xf5b8, 0x764f, 0x4f76, 0x78be, 0xbe78, 0x57e5, 0xe557,
  0x04b6, 0xb604, 0x12d4, 0xd412, 0x840f, 0x0f84, 0x119a, 0x9a11]
private def rest6 := batch6 ++ rest7
private theorem test6 : front batch6 rest7 = true := by decide +kernel
private theorem good6 : separated rest6 = true := join test6 good7

private def batch5 : List Nat := [
  0x1872, 0x7218, 0x24c5, 0xc524, 0x9886, 0x8698, 0x1683, 0x8316,
  0x580b, 0x0b58, 0x05a9, 0xa905, 0x384c, 0x4c38, 0x7501, 0x0175]
private def rest5 := batch5 ++ rest6
private theorem test5 : front batch5 rest6 = true := by decide +kernel
private theorem good5 : separated rest5 = true := join test5 good6

private def batch4 : List Nat := [
  0x48e4, 0xe448, 0x3261, 0x6132, 0x28a3, 0xa328, 0x42c9, 0xc942,
  0xa81a, 0x1aa8, 0x4187, 0x8741, 0xe8cf, 0xcfe8, 0x73ab, 0xab73]
private def rest4 := batch4 ++ rest5
private theorem test4 : front batch4 rest5 = true := by decide +kernel
private theorem good4 : separated rest4 = true := join test4 good5

private def batch3 : List Nat := [
  0xb089, 0x89b0, 0x470a, 0x0a47, 0xf07b, 0x7bf0, 0x65ee, 0xee65,
  0x089d, 0x9d08, 0x130d, 0x0d13, 0x8869, 0x6988, 0x214b, 0x4b21]
private def rest3 := batch3 ++ rest4
private theorem test3 : front batch3 rest4 = true := by decide +kernel
private theorem good3 : separated rest3 = true := join test3 good4

private def batch2 : List Nat := [
  0x903c, 0x3c90, 0x1546, 0x4615, 0x50b1, 0xb150, 0x066c, 0x6c06,
  0xd045, 0x45d0, 0x342a, 0x2a34, 0x3017, 0x1730, 0x548c, 0x8c54]
private def rest2 := batch2 ++ rest3
private theorem test2 : front batch2 rest3 = true := by decide +kernel
private theorem good2 : separated rest2 = true := join test2 good3

private def batch1 : List Nat := [
  0xa066, 0x66a0, 0x70c2, 0xc270, 0x602d, 0x2d60, 0x5168, 0x6851,
  0xe094, 0x94e0, 0x5226, 0x2652, 0x10ef, 0xef10, 0x37c8, 0xc837]
private def rest1 := batch1 ++ rest2
private theorem test1 : front batch1 rest2 = true := by decide +kernel
private theorem good1 : separated rest1 = true := join test1 good2

private def batch0 : List Nat := [
  0x80d3, 0xd380, 0x228e, 0x8e22, 0x405e, 0x5e40, 0x31a4, 0xa431,
  0xc0aa, 0xaac0, 0x03e2, 0xe203, 0x20f8, 0xf820, 0x6344, 0x4463]
private def rest0 := batch0 ++ rest1
private theorem test0 : front batch0 rest1 = true := by decide +kernel
private theorem good0 : separated rest0 = true := join test0 good1

/-- Python proposes this list only. Lean checks it against the actual grid rotations. -/
theorem witness_valid : Valid witness := by
  apply valid_of_separated
  have e : (views witness).map (fun x => pack x cells) = rest0 := by decide +kernel
  rw [e]
  exact good0

end NR60
