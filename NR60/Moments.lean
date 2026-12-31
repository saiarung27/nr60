import NR60.Enumeration
namespace NR60.Moment
set_option maxHeartbeats 5000000
set_option maxRecDepth 4096
-- Residual character kernel, indexed by remaining cells, selected cells and differences.
-- The local recurrence and all boundary values are checked below.
def table : Array (Array (Array Int)) := #[
  #[#[0], #[560], #[168], #[96], #[15], #[0], #[0], #[0], #[0], #[0], #[0], #[0], #[13], #[16], #[0], #[0], #[0]],
  #[#[560, -560], #[728, 392], #[264, 72], #[111, 81], #[15, 15], #[0, 0], #[0, 0], #[0, 0], #[0, 0], #[0, 0], #[0, 0], #[13, -13], #[29, -3], #[16, 16], #[0, 0], #[0, 0]],
  #[#[1288, -168, -952], #[992, 464, 320], #[375, 153, -9], #[126, 96, 66], #[15, 15, 15], #[0, 0, 0], #[0, 0, 0], #[0, 0, 0], #[0, 0, 0], #[0, 0, 0], #[13, -13, 13], #[42, -16, -10], #[45, 13, -19], #[16, 16, 16], #[0, 0, 0]],
  #[#[2280, 296, -632, -1272], #[1367, 617, 311, 329], #[501, 249, 57, -75], #[141, 111, 81, 51], #[15, 15, 15, 15], #[0, 0, 0, 0], #[0, 0, 0, 0], #[0, 0, 0, 0], #[0, 0, 0, 0], #[13, -13, 13, -13], #[55, -29, 3, 23], #[87, -3, -29, 9], #[61, 29, -3, -35], #[16, 16, 16, 16]],
  #[#[3647, 913, -321, -943, -1601], #[1868, 866, 368, 254, 404], #[642, 360, 138, -24, -126], #[156, 126, 96, 66, 36], #[15, 15, 15, 15, 15], #[0, 0, 0, 0, 0], #[0, 0, 0, 0, 0], #[0, 0, 0, 0, 0], #[13, -13, 13, -13, 13], #[68, -42, 16, 10, -36], #[142, -32, -26, 32, 14], #[148, 26, -32, -26, 44], #[77, 45, 13, -19, -51]],
  #[#[5515, 1779, 47, -689, -1197, -2005], #[2510, 1226, 506, 230, 278, 530], #[798, 486, 234, 42, -90, -162], #[171, 141, 111, 81, 51, 21], #[15, 15, 15, 15, 15, 15], #[0, 0, 0, 0, 0, 0], #[0, 0, 0, 0, 0, 0], #[13, -13, 13, -13, 13, -13], #[81, -55, 29, -3, -23, 49], #[210, -74, -10, 42, -22, -50], #[290, -6, -58, 6, 58, -30], #[225, 71, -19, -45, -7, 95]],
  #[#[8025, 3005, 553, -459, -919, -1475, -2535], #[3308, 1712, 740, 272, 188, 368, 692], #[969, 627, 345, 123, -39, -141, -183], #[186, 156, 126, 96, 66, 36, 6], #[15, 15, 15, 15, 15, 15, 15], #[0, 0, 0, 0, 0, 0, 0], #[13, -13, 13, -13, 13, -13, 13], #[94, -68, 42, -16, -10, 36, -62], #[291, -129, 19, 39, -45, -1, 99], #[500, -80, -68, 48, 36, -80, -20], #[515, 65, -77, -39, 51, 65, -125]],
  #[#[11333, 4717, 1293, -187, -731, -1107, -1843, -3227], #[4277, 2339, 1085, 395, 149, 227, 509, 875], #[1155, 783, 471, 219, 27, -105, -177, -189], #[201, 171, 141, 111, 81, 51, 21, -9], #[15, 15, 15, 15, 15, 15, 15, 15], #[13, -13, 13, -13, 13, -13, 13, -13], #[107, -81, 55, -29, 3, 23, -49, 75], #[385, -197, 61, 23, -55, 35, 37, -161], #[791, -209, -49, 87, -9, -81, 79, 119], #[1015, -15, -145, 9, 87, -15, -145, 105]],
  #[#[15610, 7056, 2378, 208, -582, -880, -1334, -2352, -4102], #[5432, 3122, 1556, 614, 176, 122, 332, 686, 1064], #[1356, 954, 612, 330, 108, -54, -156, -198, -180], #[216, 186, 156, 126, 96, 66, 36, 6, -24], #[28, 2, 28, 2, 28, 2, 28, 2, 28], #[120, -94, 68, -42, 16, 10, -36, 62, -88], #[492, -278, 116, -6, -52, 58, -12, -86, 236], #[1176, -406, 12, 110, -64, -46, 116, -42, -280], #[1806, -224, -194, 96, 78, -96, -66, 224, 14]],
  #[#[21042, 10178, 3934, 822, -406, -758, -1002, -1666, -3038, -5166], #[6788, 4076, 2168, 944, 284, 68, 176, 488, 884, 1244], #[1572, 1140, 768, 456, 204, 12, -120, -192, -204, -156], #[244, 188, 184, 128, 124, 68, 64, 8, 4, -52], #[148, -92, 96, -40, 44, 12, -8, 64, -60, 116], #[612, -372, 184, -48, -36, 68, -48, -24, 148, -324], #[1668, -684, 128, 104, -116, 12, 104, -128, -44, 516], #[2982, -630, -182, 206, 14, -142, 50, 182, -266, -294]],
  #[#[27830, 14254, 6102, 1766, -122, -690, -826, -1178, -2154, -3922, -6410], #[8360, 5216, 2936, 1400, 488, 80, 56, 296, 680, 1088, 1400], #[1816, 1328, 952, 584, 328, 80, -56, -184, -200, -208, -104], #[392, 96, 280, 88, 168, 80, 56, 72, -56, 64, -168], #[760, -464, 280, -88, 8, 80, -56, 40, 88, -208, 440], #[2280, -1056, 312, 56, -152, 80, 56, -152, 104, 192, -840], #[4650, -1314, -54, 310, -102, -130, 154, 54, -310, 222, 810]],
  #[#[36190, 19470, 9038, 3166, 366, -610, -770, -882, -1474, -2834, -5010, -7810], #[10176, 6544, 3888, 1984, 816, 160, 0, 112, 480, 880, 1296, 1504], #[2208, 1424, 1232, 672, 496, 160, 0, -112, -256, -144, -272, 64], #[1152, -368, 560, 0, 176, 160, 0, 112, 32, -144, 272, -608], #[3040, -1520, 592, -32, -144, 160, 0, -112, 192, -16, -400, 1280], #[6930, -2370, 258, 366, -254, -50, 210, -98, -206, 414, -30, -1650]],
  #[#[46366, 26014, 12926, 5150, 1182, -450, -770, -770, -994, -1954, -3714, -6306, -9314], #[12384, 7968, 5120, 2656, 1312, 320, 0, 0, 224, 736, 1024, 1568, 1440], #[3360, 1056, 1792, 672, 672, 320, 0, 0, -224, -288, 0, -544, 672], #[4192, -1888, 1152, -32, 32, 320, 0, 0, 224, -160, -128, 672, -1888], #[9970, -3890, 850, 334, -398, 110, 210, -210, -14, 398, -430, -370, 2930]],
  #[#[58750, 33982, 18046, 7806, 2494, -130, -770, -770, -770, -1218, -2690, -4738, -7874, -10754], #[15744, 9024, 6912, 3328, 1984, 640, 0, 0, 0, 448, 1024, 1024, 2112, 768], #[7552, -832, 2944, 640, 704, 640, 0, 0, 0, -448, -128, 128, -1216, 2560], #[14162, -5778, 2002, 302, -366, 430, 210, -210, 210, 238, -558, 302, 1042, -4818]],
  #[#[74494, 43006, 24958, 11134, 4478, 510, -770, -770, -770, -770, -1666, -3714, -5762, -9986, -11522], #[23296, 8192, 9856, 3968, 2688, 1280, 0, 0, 0, 0, 896, 1152, 896, 3328, -1792], #[21714, -6610, 4946, 942, 338, 1070, 210, -210, 210, -210, -686, 430, -174, -2258, 7378]],
  #[#[97790, 51198, 34814, 15102, 7166, 1790, -770, -770, -770, -770, -770, -2562, -4866, -6658, -13314, -9730], #[45010, 1582, 14802, 4910, 3026, 2350, 210, -210, 210, -210, 210, 1582, 722, 1070, 5586, -9170]],
  #[#[142800, 52780, 49616, 20012, 10192, 4140, -560, -980, -560, -980, -560, -980, -4144, -5588, -7728, -18900, -560]]]

def val (n t d : Nat) : Int := (((table[n]?.getD #[])[t]?.getD #[])[d]?).getD 0

theorem split_val (n t d : Nat) (ht : t + n < 16) (hd : d ≤ n) :
    val (n+1) t d = val n t d + val n (t+1) d ∧
    val (n+1) t (d+1) = val n t d - val n (t+1) d := by
  have h : (upTo 15 fun a => upTo (15-a) fun b => upTo a fun c =>
    decide (val (a+1) b c = val a b c + val a (b+1) c ∧
      val (a+1) b (c+1) = val a b c - val a (b+1) c)) = true := by decide +kernel
  simp only [upTo_spec, decide_eq_true_eq] at h
  exact h n (by omega) t (by omega) d hd

theorem val0 (t : Nat) (ht : t ≤ 16) :
    0 ≤ val 0 t 0 ∧ (t=2 ∨ t=4 → val 0 t 0 ≠ 0) := by
  have h : (upTo 16 fun i => decide (0 ≤ val 0 i 0 ∧ (i=2 ∨ i=4 → val 0 i 0 ≠ 0))) = true := by decide +kernel
  simp only [upTo_spec, decide_eq_true_eq] at h
  exact h t ht

def Allowed (d : Nat) : Prop := d = 0 ∨ d = 6 ∨ d = 8 ∨ d = 10 ∨ d = 16
instance (d : Nat) : Decidable (Allowed d) := by unfold Allowed; infer_instance

theorem val16 (d : Nat) (hl : 6 ≤ d) (hh : d ≤ 16) :
    560 + val 16 0 d ≤ 0 ∧ (560 + val 16 0 d = 0 → Allowed d) := by
  have h : (upTo 16 fun i => decide (6 ≤ i →
    560 + val 16 0 i ≤ 0 ∧ (560 + val 16 0 i = 0 → Allowed i))) = true := by decide +kernel
  simp only [upTo_spec, decide_eq_true_eq] at h
  exact h d hh hl

theorem small (x y : Grid) (l : List Cell) : countDiff x y l ≤ l.length := by
  induction l with
  | nil => exact Nat.le_refl _
  | cons i l ih =>
    simp only [countDiff,List.map_cons,List.sum_cons,List.length_cons] at *
    have h : delta (x i) (y i) ≤ 1 := by unfold delta; split <;> omega
    omega

def E (C : List Grid) (l : List Cell) (t : Nat) (w : Grid → Int) : Int :=
  energy C (fun x y => w x * w y * val l.length t (countDiff x y l))

def timesBit (w : Grid → Int) (i : Cell) (x : Grid) := w x * sign (x i)

theorem split_E (C : List Grid) (l : List Cell) (t : Nat) (w : Grid → Int)
    (i : Cell) (ht : t + l.length < 16) :
    E C (i::l) t w = E C l t w + E C l (t+1) (timesBit w i) := by
  have he (x y : Grid) :
      w x * w y * val (i::l).length t (countDiff x y (i::l)) =
      w x * w y * val l.length t (countDiff x y l) +
      timesBit w i x * timesBit w i y * val l.length (t+1) (countDiff x y l) := by
    have h := split_val _ _ _ ht (small x y l)
    have ec : countDiff x y (i::l) = delta (x i) (y i) + countDiff x y l := by simp [countDiff]
    rw [ec,List.length_cons]
    unfold timesBit
    cases x i <;> cases y i <;>
      simp [delta,sign,Nat.one_add,h.1,h.2,Int.mul_add,Int.mul_neg,Int.neg_mul,Int.sub_eq_add_neg]
  simp only [E,energy,he,total_add]

theorem empty_E (C : List Grid) (t : Nat) (w : Grid → Int) :
    E C [] t w = val 0 t 0 * (total C w * total C w) := by
  have he : (fun x y => w x * w y * val 0 t 0) =
      (fun x y => val 0 t 0 * (w x * w y)) := by funext x y; ac_rfl
  change energy C (fun x y => w x * w y * val 0 t 0) = _
  rw [he]
  simp only [energy,total_mul]
  simp only [Int.mul_comm _ (total C w), total_mul]

theorem nonneg (C : List Grid) (l : List Cell) (t : Nat) (w : Grid → Int)
    (ht : t + l.length ≤ 16) : 0 ≤ E C l t w := by
  induction l generalizing t w with
  | nil =>
    rw [empty_E]
    apply Int.mul_nonneg (val0 t ht).1
    by_cases h : 0 ≤ total C w
    · exact Int.mul_nonneg h h
    · exact Int.mul_nonneg_of_nonpos_of_nonpos (by omega) (by omega)
  | cons i l ih =>
    rw [List.length_cons] at ht
    rw [split_E C l t w i (by omega)]
    exact Int.add_nonneg (ih _ _ (by omega)) (ih _ _ (by omega))

def penalty (x y : Grid) : Int := if Allowed (dist x y) then 0 else 1

theorem pen_pos (x y : Grid) : 0 ≤ penalty x y := by
  unfold penalty; split <;> decide

theorem pen_total (C : List Grid) (f : Grid → Int) (h : ∀ x, 0 ≤ f x) :
    0 ≤ total C f ∧ (total C f = 0 → ∀ x ∈ C, f x = 0) := by
  induction C with
  | nil => simp
  | cons x C ih =>
    simp only [total_cons,List.forall_mem_cons]
    have := h x
    exact ⟨by omega, fun e => ⟨by omega, ih.2 (by omega)⟩⟩

theorem tight (C : List Grid) (size : C.length = 256)
    (sep : C.Pairwise fun x y => 6 ≤ dist x y) :
    E C cells 0 (fun _ => 1) = 0 ∧ ∀ x ∈ C, ∀ y ∈ C, Allowed (dist x y) := by
  let K := fun x y => 560 + val 16 0 (dist x y) + penalty x y
  have hd (x : Grid) (_ : x ∈ C) : K x x ≤ 143360 := by
    have he : dist x x = 0 := by simp [dist,delta,cells,top]
    simp only [K,penalty,he]
    decide +kernel
  have ho (x y : Grid) (h : 6 ≤ dist x y) : K x y ≤ 0 := by
    have hp := val16 _ h (small x y cells)
    unfold K penalty
    split
    · omega
    · by_cases e : 560 + val 16 0 (dist x y) = 0
      · exact False.elim (by apply ‹¬Allowed _›; exact hp.2 e)
      · omega
  have hi := energy_le K C 143360 hd (sep.imp (fun {x y} h =>
    ⟨ho x y h, ho y x (by rw [dist_comm]; exact h)⟩))
  have lo := nonneg C cells 0 (fun _ => 1) (by decide)
  have hp (x : Grid) := pen_total C (penalty x) (pen_pos x)
  have hh := pen_total C (fun x => total C (penalty x)) (fun x => (hp x).1)
  have eq : E C cells 0 (fun _ => 1) =
      total C (fun x => total C (fun y => val 16 0 (dist x y))) := by
    simp only [E,energy,Int.one_mul]; rfl
  rw [eq] at lo ⊢
  simp only [energy,K,total_add,total_const,size] at hi
  change _ + total C (fun x => total C (penalty x)) ≤ _ at hi
  refine ⟨by omega, ?_⟩
  intro x hx y hy
  have hy' := (hp x).2 (hh.2 (by omega) x hx) y hy
  unfold penalty at hy'
  split at hy'
  · assumption
  · omega

def inter (l : List Cell) := l.flatMap fun i => [i,opposite i]

theorem inter_perm (l : List Cell) : (inter l).Perm (l ++ l.map opposite) := by
  induction l with
  | nil => exact .nil
  | cons i l ih =>
    change (i :: opposite i :: inter l).Perm (i :: (l ++ opposite i :: l.map opposite))
    exact .cons _ ((List.Perm.cons _ ih).trans List.perm_middle.symm)

theorem drop_E {C : List Grid} {l : List Cell} {i : Cell} {t : Nat} {w : Grid → Int}
    (ht : t + l.length < 16) (h : E C (i::l) t w = 0) :
    E C l t w = 0 ∧ E C l (t+1) (timesBit w i) = 0 := by
  rw [split_E _ _ _ _ _ ht] at h
  have := nonneg C l t w (by omega)
  have := nonneg C l (t+1) (timesBit w i) (by omega)
  omega

theorem erase_E {C : List Grid} {t : Nat} {w : Grid → Int}
    (l : List Cell) (ht : t + l.length ≤ 16) (h : E C l t w = 0)
    (ht' : t = 2 ∨ t = 4) : total C w = 0 := by
  induction l with
  | nil =>
    rw [empty_E] at h
    have hn := (val0 t ht).2 ht'
    simp only [Int.mul_eq_zero] at h
    omega
  | cons i l ih =>
    rw [List.length_cons] at ht
    exact ih (by omega) (drop_E (by omega) h).1

theorem ilen (l : List Cell) : (inter l).length = 2*l.length := by
  rw [(inter_perm l).length_eq,List.length_append,List.length_map]
  omega

def next (w : Grid → Int) (i : Cell) := timesBit (timesBit w i) (opposite i)

theorem pair_step {C : List Grid} {l : List Cell} {i : Cell} {t : Nat} {w : Grid → Int}
    (ht : t + 2*(l.length+1) ≤ 16) (h : E C (inter (i::l)) t w = 0) :
    E C (inter l) t w = 0 ∧ E C (inter l) (t+2) (next w i) = 0 := by
  change E C (i::opposite i::inter l) t w = 0 at h
  have := ilen l
  have p := drop_E (by rw [List.length_cons]; omega) h
  exact ⟨(drop_E (by omega) p.1).1, (drop_E (by omega) p.2).2⟩

def z (l : List Cell) (x : Grid) : Int := l.length - 2*(level l x : Int)
def sq (l : List Cell) (x : Grid) : Int := z l x * z l x - l.length

theorem z_cons (i : Cell) (l : List Cell) (x : Grid) :
    z (i::l) x = sign (x i) * sign (x (opposite i)) + z l x := by
  simp only [z,level,List.length_cons,List.map_cons,List.sum_cons,bits,unequal]
  cases x i <;> cases x (opposite i) <;> simp [sign] <;> omega

theorem one_moment (C : List Grid) (l : List Cell) (t : Nat) (w : Grid → Int)
    (ht : t + 2*l.length ≤ 16) (h : E C (inter l) t w = 0) (tt : t=0 ∨ t=2) :
    total C (fun x => w x * z l x) = 0 := by
  induction l with
  | nil => simp [z,level,total_const]
  | cons i l ih =>
    rw [List.length_cons] at ht
    have p := pair_step ht h
    have e := erase_E (inter l) (by rw [ilen]; omega) p.2 (by omega)
    have eq : (fun x => w x * z (i::l) x) = fun x => next w i x + w x * z l x := by
      funext x
      rw [z_cons,Int.mul_add]
      simp only [next,timesBit,Int.mul_assoc]
    rw [eq,total_add,e,ih (by omega) p.1,Int.zero_add]

theorem two_moment (C : List Grid) (l : List Cell)
    (ht : 2*l.length ≤ 16) (h : E C (inter l) 0 (fun _ => 1) = 0) :
    total C (sq l) = 0 := by
  induction l with
  | nil =>
    have : sq [] = (fun _ => 0) := by funext x; rfl
    rw [this,total_const,Int.zero_mul]
  | cons i l ih =>
    rw [List.length_cons] at ht
    have p := pair_step (by omega) h
    have e := one_moment C l _ _ (by omega) p.2 (by omega)
    have eq : sq (i::l) = fun x => sq l x + 2*(next (fun _ => 1) i x * z l x) := by
      funext x
      simp only [sq,z_cons,next,timesBit,List.length_cons,Int.natCast_succ]
      cases x i <;> cases x (opposite i) <;> simp only [sign] <;> simp <;> grind
    rw [eq,total_add,total_mul,e,ih (by omega) p.1]
    decide

theorem parity (x y : Grid) (l : List Cell) :
    (level l x + level l y) % 2 = pairDist x y l % 2 := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    have ex (a : Grid) : level (i::l) a = (unequal (bits a i)).toNat + level l a := by
      simp [level]
    have ed : pairDist x y (i::l) = delta (x i) (y i) +
        delta (x (opposite i)) (y (opposite i)) + pairDist x y l := by
      simp only [pairDist,countDiff,List.map_cons,List.sum_cons]; omega
    rw [ex,ex,ed]
    simp only [unequal,bits]
    cases x i <;> cases y i <;> cases x (opposite i) <;> cases y (opposite i) <;>
      simp only [delta,Bool.xor,Bool.toNat] <;> simp <;> omega

def unchanged (x : Grid) : Bool := dist x (half x) == 0

theorem zero_diff (x y : Grid) (l : List Cell) :
    countDiff x y l = 0 ↔ ∀ p ∈ l, x p = y p := by
  induction l with
  | nil => simp [countDiff]
  | cons i l ih =>
    have hd : countDiff x y (i::l) = delta (x i) (y i) + countDiff x y l := by simp [countDiff]
    rw [hd,Nat.add_eq_zero_iff,ih,List.forall_mem_cons]
    simp [delta]

theorem unchanged_iff (x : Grid) : unchanged x = true ↔ half x = x := by
  rw [unchanged,beq_iff_eq]
  change countDiff x (half x) cells = 0 ↔ _
  rw [zero_diff]
  exact ⟨fun h => funext fun p => (h p (all_cells.2.1 p)).symm, fun h p _ => by rw [h]⟩

theorem count_fixed (C : List Grid) :
    total C (fun x => if unchanged x then 128 else 0) =
       128 * ((C.filter unchanged).length : Int) := by
  induction C with
  | nil => rfl
  | cons x C ih =>
    rw [total_cons,ih,List.filter_cons]
    cases unchanged x <;> simp <;> omega

theorem fixed_count (C : List Grid) (size : C.length = 256)
    (sep : C.Pairwise fun x y => 6 ≤ dist x y)
    (closed : ∀ x ∈ C, half x ∈ C) : (C.filter unchanged).length = 16 := by
  obtain ⟨h,ha⟩ := tight C size sep
  have perm : (inter top).Perm cells := inter_perm top
  have he : E C (inter top) 0 (fun _ => 1) = 0 := by
    have eq (x y : Grid) : countDiff x y (inter top) = countDiff x y cells :=
      (perm.map (fun p => delta (x p) (y p))).sum_nat
    simpa only [E,energy,eq,perm.length_eq] using h
  have hi := two_moment C top (by decide) he
  have lo := one_moment C top 0 (fun _ => 1) (by decide) he (by decide)
  simp only [Int.one_mul] at lo
  have possibilities (x : Grid) (hx : x ∈ C) :
      level top x = 0 ∨ level top x = 3 ∨ level top x = 4 ∨
      level top x = 5 ∨ level top x = 8 := by
    have e := ha x hx _ (closed x hx)
    rw [self_dist] at e
    unfold Allowed at e
    omega
  have eight : top.length = 8 := rfl
  have even (x : Grid) (hx : x ∈ C) : level top x % 2 = 0 := by
    apply Classical.byContradiction
    intro ho
    have bad : total C (sq top) = total C (fun _ => -4) := by
      apply total_eq
      intro y hy
      have m := ha x hx y hy
      unfold Allowed at m
      have par := parity x y top
      rw [pairDist_top] at par
      have yy := possibilities y hy
      have odd : level top y = 3 ∨ level top y = 5 := by omega
      rcases odd with e | e <;> unfold sq z <;> rw [e,eight] <;> decide
    rw [total_const,size] at bad
    omega
  have iden : total C (fun x => if unchanged x then 128 else 0) =
      total C (fun x => sq top x + 8 * z top x + 8) := by
    apply total_eq
    intro x hx
    have := possibilities x hx
    have := even x hx
    have e : level top x = 0 ∨ level top x = 4 ∨ level top x = 8 := by omega
    rcases e with e | e | e <;> unfold unchanged sq z <;> rw [self_dist,e,eight] <;> decide
  rw [count_fixed,total_add,total_add,total_mul,total_const,hi,lo,size] at iden
  omega

end NR60.Moment
