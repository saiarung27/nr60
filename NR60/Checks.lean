import NR60.Enumeration
namespace NR60
set_option maxHeartbeats 30000000
set_option maxRecDepth 8000

private theorem more {n : Nat} {f : Nat → Bool}
    (l : upTo n f = true) (r : f (n+1) = true) : upTo (n+1) f = true := by
  simp only [upTo_spec] at *
  intro i hi
  by_cases h : i = n+1
  · rwa [h]
  · exact l i (by omega)

private theorem first {f : Nat → Bool} (h : f 0 = true) : upTo 0 f = true := by
  simp [upTo_spec, h]


private theorem cell00 : checkPair 0 0 = true := by decide +kernel
private theorem cell01 : checkPair 0 1 = true := by decide +kernel
private theorem cell02 : checkPair 0 2 = true := by decide +kernel
private theorem cell03 : checkPair 0 3 = true := by decide +kernel
private theorem cell04 : checkPair 0 4 = true := by decide +kernel
private theorem cell05 : checkPair 0 5 = true := by decide +kernel
private theorem cell06 : checkPair 0 6 = true := by decide +kernel
private theorem cell07 : checkPair 0 7 = true := by decide +kernel
private theorem cell08 : checkPair 0 8 = true := by decide +kernel

private theorem layer0 : checkFirst 0 = true :=
  more (more (more (more (more (more (more (more (first cell00) cell01) cell02) cell03) cell04) cell05) cell06) cell07) cell08

private theorem cell10 : checkPair 1 0 = true := by decide +kernel
private theorem cell11 : checkPair 1 1 = true := by decide +kernel
private theorem cell12 : checkPair 1 2 = true := by decide +kernel
private theorem cell13 : checkPair 1 3 = true := by decide +kernel
private theorem cell14 : checkPair 1 4 = true := by decide +kernel
private theorem cell15 : checkPair 1 5 = true := by decide +kernel
private theorem cell16 : checkPair 1 6 = true := by decide +kernel
private theorem cell17 : checkPair 1 7 = true := by decide +kernel

private theorem layer1 : checkFirst 1 = true :=
  more (more (more (more (more (more (more (first cell10) cell11) cell12) cell13) cell14) cell15) cell16) cell17

private theorem cell20 : checkPair 2 0 = true := by decide +kernel
private theorem cell21 : checkPair 2 1 = true := by decide +kernel
private theorem cell22 : checkPair 2 2 = true := by decide +kernel
private theorem cell23 : checkPair 2 3 = true := by decide +kernel
private theorem cell24 : checkPair 2 4 = true := by decide +kernel
private theorem cell25 : checkPair 2 5 = true := by decide +kernel
private theorem cell26 : checkPair 2 6 = true := by decide +kernel

private theorem layer2 : checkFirst 2 = true :=
  more (more (more (more (more (more (first cell20) cell21) cell22) cell23) cell24) cell25) cell26

private theorem cell30 : checkPair 3 0 = true := by decide +kernel
private theorem cell31 : checkPair 3 1 = true := by decide +kernel
private theorem cell32 : checkPair 3 2 = true := by decide +kernel
private theorem cell33 : checkPair 3 3 = true := by decide +kernel
private theorem cell34 : checkPair 3 4 = true := by decide +kernel
private theorem cell35 : checkPair 3 5 = true := by decide +kernel

private theorem layer3 : checkFirst 3 = true :=
  more (more (more (more (more (first cell30) cell31) cell32) cell33) cell34) cell35

private theorem cell40 : checkPair 4 0 = true := by decide +kernel
private theorem cell41 : checkPair 4 1 = true := by decide +kernel
private theorem cell42 : checkPair 4 2 = true := by decide +kernel
private theorem cell43 : checkPair 4 3 = true := by decide +kernel
private theorem cell44 : checkPair 4 4 = true := by decide +kernel

private theorem layer4 : checkFirst 4 = true :=
  more (more (more (more (first cell40) cell41) cell42) cell43) cell44

private theorem cell50 : checkPair 5 0 = true := by decide +kernel
private theorem cell51 : checkPair 5 1 = true := by decide +kernel
private theorem cell52 : checkPair 5 2 = true := by decide +kernel
private theorem cell53 : checkPair 5 3 = true := by decide +kernel

private theorem layer5 : checkFirst 5 = true :=
  more (more (more (first cell50) cell51) cell52) cell53

private theorem cell60 : checkPair 6 0 = true := by decide +kernel
private theorem cell61 : checkPair 6 1 = true := by decide +kernel
private theorem cell62 : checkPair 6 2 = true := by decide +kernel

private theorem layer6 : checkFirst 6 = true :=
  more (more (first cell60) cell61) cell62

private theorem cell70 : checkPair 7 0 = true := by decide +kernel
private theorem cell71 : checkPair 7 1 = true := by decide +kernel

private theorem layer7 : checkFirst 7 = true :=
  more (first cell70) cell71

private theorem cell80 : checkPair 8 0 = true := by decide +kernel

private theorem layer8 : checkFirst 8 = true :=
  first cell80

theorem verified : allTests = true :=
  more (more (more (more (more (more (more (more (first layer0) layer1) layer2) layer3) layer4) layer5) layer6) layer7) layer8

end NR60
