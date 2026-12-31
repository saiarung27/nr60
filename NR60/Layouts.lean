import NR60.Checks
import NR60.Witness

namespace NR60

/-- A layout given by a bijection transporting the quarter-turn permutation.
The inverse turn acts on sample coordinates (pullback convention). -/
structure Layout (A : Type) where
  label : Cell → A
  index : A → Cell
  turn : A → A
  left : ∀ i, index (label i) = i
  right : ∀ a, label (index a) = a
  cycles : ∀ i, turn (label i) = label (rev i.2, i.1)

namespace Layout
variable {A : Type} (L : Layout A)
def readGrid (x : A → Bool) : Grid := fun i => x (L.label i)
def spin (x : A → Bool) := fun a => x (L.turn a)
def observations (D : List (A → Bool)) :=
  D.flatMap fun x => [x, L.spin (L.spin x), L.spin x, L.spin (L.spin (L.spin x))]
def distance (x y : A → Bool) :=
  ((cells.map L.label).map fun a => delta (x a) (y a)).sum
def valid (D : List (A → Bool)) :=
  (L.observations D).Pairwise (fun x y => 6 ≤ L.distance x y)

theorem spin_read (x : A → Bool) : L.readGrid (L.spin x) = rot (L.readGrid x) := by
  funext i
  simp only [readGrid, spin, rot, L.cycles]

theorem equivalent (D : List (A → Bool)) : L.valid D ↔ Valid (D.map L.readGrid) := by
  have e : views (D.map L.readGrid) = (L.observations D).map L.readGrid := by
    rw [views_rotations]
    simp only [observations, List.map_flatMap, List.flatMap_map, List.map_cons,
      List.map_nil, spin_read]
  unfold Valid valid
  rw [e, List.pairwise_map]
  simp only [distance, List.map_map, Function.comp_def, readGrid, dist]

theorem optimal :
    (∃ D, L.valid D ∧ D.length = 60) ∧ (∀ D, L.valid D → D.length ≤ 60) := by
  constructor
  · refine ⟨witness.map (fun x a => x (L.index a)), ?_, by simp [witness_length]⟩
    rw [equivalent, List.map_map]
    have he : L.readGrid ∘ (fun (x : Grid) a => x (L.index a)) = id := by
      funext x i
      simp [readGrid, L.left]
    rw [he, List.map_id]
    exact witness_valid
  · intro D h
    have hu := upper_given verified _ ((L.equivalent D).mp h)
    simpa only [List.length_map] using hu
end Layout

def reflectGrid (x : Grid) : Grid := fun p => x (p.1, rev p.2)

/-- Each ID contributes four original and four reflected observations. -/
def mirrorValid (D : List Grid) := Valid (D ++ D.map reflectGrid)

theorem mirror_upper (D : List Grid) (h : mirrorValid D) : D.length ≤ 30 := by
  have hu := upper_given verified _ h
  rw [List.length_append, List.length_map] at hu
  omega

def twoValid (X : List Grid) :=
  (X.flatMap fun x => [x, half x]).Pairwise (fun x y => 6 ≤ dist x y)

theorem two_metrics (D : List Grid) (h : twoValid D) :
    (∀ x ∈ D, 3 ≤ level top x) ∧
    D.Pairwise (fun x y =>
      (6 ≤ dist x y ∧ 6 ≤ dist x (half y)) ∧ (6 ≤ dist y x ∧ 6 ≤ dist y (half x))) := by
  unfold twoValid at h
  rw [List.pairwise_flatMap] at h
  constructor
  · intro x hx
    have hh := h.1 x hx
    rw [List.pairwise_cons] at hh
    have e := hh.1 (half x) (by simp)
    rw [self_dist] at e
    omega
  · apply h.2.imp
    intro x y hxy
    have m := hxy x (by simp) y (by simp)
    exact ⟨⟨m,hxy x (by simp) (half y) (by simp)⟩,
      ⟨by rw [dist_comm]; exact m,
       by rw [dist_comm]; exact hxy (half x) (by simp) y (by simp)⟩⟩

theorem two_upper (D : List Grid) (hv : twoValid D) : D.length ≤ 121 := by
  have good := two_metrics D hv
  have ht (x y : Grid) : test (hist x y top) = true :=
    complete verified _ (count_size _ _)
  have diag (x : Grid) (hx : x ∈ D) : score (hist x x top) ≤ 702719999 := by
    have hk := (metrics x x top).1
    have d := diagonal x top
    have ha : onDiag (hist x x top) = true := by
      simp only [onDiag, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
      exact ⟨⟨⟨⟨hk.symm ▸ good.1 x hx, d.1⟩,d.2.1⟩,d.2.2.1⟩,d.2.2.2⟩
    have he := ht x x
    simp [test, ha] at he
    exact he.2
  have off (x y : Grid) (hx : x ∈ D) (hy : y ∈ D)
      (hd : 6 ≤ dist x y ∧ 6 ≤ dist x (half y)) : score (hist x y top) ≤ 0 := by
    have m := metrics x y top
    have ha : admissible (hist x y top) = true := by
      simp only [admissible, Bool.and_eq_true, decide_eq_true_eq, m.1, m.2.1, m.2.2.1,
        m.2.2.2, pairDist_top]
      exact ⟨⟨⟨good.1 x hx, good.1 y hy⟩,hd.1⟩,hd.2⟩
    have he := ht x y
    simp [test, ha] at he
    exact he.1
  have hx := bound _ D residual_pos diag
    (good.2.imp_of_mem fun ha hb hxy => ⟨off _ _ ha hb hxy.1, off _ _ hb ha hxy.2⟩)
  exact hx

theorem two_lower : ∃ D, twoValid D ∧ D.length = 120 :=
  ⟨reps witness, witness_valid, by rw [reps_length, witness_length]⟩

/-- An enumeration by opposite cells for any eight transpositions. -/
structure HalfLayout (A : Type) where
  label : Cell → A
  index : A → Cell
  turn : A → A
  left : ∀ i, index (label i) = i
  right : ∀ a, label (index a) = a
  cycles : ∀ i, turn (label i) = label (opposite i)

namespace HalfLayout
variable {A : Type} (L : HalfLayout A)
def readGrid (x : A → Bool) : Grid := fun i => x (L.label i)
def spin (x : A → Bool) := fun a => x (L.turn a)
def distance (x y : A → Bool) :=
  ((cells.map L.label).map fun a => delta (x a) (y a)).sum
def valid (D : List (A → Bool)) :=
  (D.flatMap fun x => [x, L.spin x]).Pairwise (fun x y => 6 ≤ L.distance x y)

theorem equivalent (D : List (A → Bool)) : L.valid D ↔ twoValid (D.map L.readGrid) := by
  have e : (D.map L.readGrid).flatMap (fun x => [x, half x]) =
      (D.flatMap fun x => [x, L.spin x]).map L.readGrid := by
    have spin_read (x : A → Bool) : L.readGrid (L.spin x) = half (L.readGrid x) := by
      funext i
      simp only [half_at, readGrid, spin, L.cycles]
    simp only [List.map_flatMap, List.flatMap_map, List.map_cons, List.map_nil, spin_read]
  unfold valid twoValid
  rw [e, List.pairwise_map]
  simp only [distance, List.map_map, Function.comp_def, readGrid, dist]

theorem bounds :
    (∃ D, L.valid D ∧ D.length = 120) ∧ (∀ D, L.valid D → D.length ≤ 121) := by
  constructor
  · obtain ⟨D, hd, hn⟩ := two_lower
    refine ⟨D.map (fun x a => x (L.index a)), ?_, by simp [hn]⟩
    rw [equivalent, List.map_map]
    have he : L.readGrid ∘ (fun (x : Grid) a => x (L.index a)) = id := by
      funext x i
      simp [readGrid, L.left]
    rw [he, List.map_id]
    exact hd
  · intro D h
    have hu := two_upper _ ((L.equivalent D).mp h)
    simpa only [List.length_map] using hu
end HalfLayout
end NR60
