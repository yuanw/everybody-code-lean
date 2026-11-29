/-
  Everybody Codes 2026 -- Quest 1: The Coneservation
  https://everybody.codes/event/2026/quests/1

  Part I is worked as the reference; II and III are yours (they unlock on the
  site once the previous answer is accepted). Same shape as `Template.lean`.

  `solve` is core Lean; `Mathlib` is imported only for the two spec theorems
  under Part I (`Nat.le_sqrt`, `omega`, `nlinarith`).
-/

import Mathlib

/-! ## Input

Outposts of the first defensive ring, each with how many enchanted pine cones it
still has. Each part has its own input file under `Inputs/2026/` (downloaded from
the site); `numbers` reads and parses it. Any run of digits is one note, so
comma- and newline-separated both work. -/

/-- Any run of digits is one note, so comma- and newline-separated both work. -/
def parseNumbers (raw : String) : (List Nat) :=
  (raw.split (fun c => !c.isDigit)).toList.filterMap (fun s => s.toString.toNat?)

/-! ## Part I

Every outpost must fill a square on a grid with *all* of its cones, so it needs
exactly enough fresh cones to reach the next perfect square: 10 -> 16 - 10 = 6. -/

namespace PartI

/-- Part I notes, read from the input file. -/
def numbers : IO (List Nat) := do
  let raw ← IO.FS.readFile "Inputs/2026/q01.txt"
  pure (parseNumbers raw)

/-- `Nat.sqrt` is core Lean: the largest `k` with `k * k ≤ n`. Shifting by one
    makes the square strictly above `n`, which is also correct when `n` already
    is a square (`Nat.sqrt 15 = 3`, so 16 needs 0 more). `solve 0 = 1`, i.e. a
    0-cone outpost is sent to the 1 x 1, the smallest legal formation. -/
def solve (n : Nat) : Nat := (Nat.sqrt (n - 1) + 1) ^ 2 - n

/-- The submitted answer is the total over every outpost. -/
def answer : IO Nat := do
  let ns ← numbers
  pure (ns.map solve |>.sum)

/-! These two theorems say what `solve` means for every `n`: the side
`Nat.sqrt (n-1) + 1` really is the least `k >= 1` with `k * k >= n`, so the cones
bought are exactly `k^2 - n`. -/

/-- Adding `solve n` cones lands exactly on a square. The `Nat.le_sqrt` bridge
    (`m <= Nat.sqrt n <-> m * m <= n`) is what lets `omega` reach past `Nat.sqrt`;
    `Nat.add_sub_of_le` is where the `k^2 >= n` bound pays for the truncated
    subtraction in `solve`. -/
theorem solve_is_square (n : Nat) : n + solve n = (Nat.sqrt (n - 1) + 1) ^ 2 := by
  have h : n ≤ (Nat.sqrt (n - 1) + 1) ^ 2 := by
    rw [Nat.pow_two]
    by_contra hlt
    -- a square above `n` would already fit inside `n - 1`, so it was never the next one
    have hsq : (Nat.sqrt (n - 1) + 1) * (Nat.sqrt (n - 1) + 1) ≤ n - 1 := by omega
    have hcontra : Nat.sqrt (n - 1) + 1 ≤ Nat.sqrt (n - 1) := Nat.le_sqrt.mpr hsq
    omega
  exact Nat.add_sub_of_le h

/-- No smaller side can hold `n` cones, so `solve` never buys a spare cone.
    `1 <= k` is a real hypothesis, not a formality: the smallest legal formation
    is the 1 x 1, and `n = 0, k = 0` is a counterexample without it. -/
theorem solve_is_smallest (n k : Nat) (hk1 : 1 ≤ k) (hk : n ≤ k * k) :
    Nat.sqrt (n - 1) + 1 ≤ k := by
  by_contra h
  have hle : k ≤ Nat.sqrt (n - 1) := by omega
  have hsq : k * k ≤ n - 1 := Nat.le_trans (Nat.mul_le_mul hle hle) (Nat.sqrt_le (n - 1))
  have hpos : 1 ≤ k * k := by nlinarith
  omega

#eval answer

end PartI

/-! ## Part II

Second defensive ring, second formation type. Read the quest page once Part I is
accepted. -/

namespace PartII

/-- Part II notes, read from the input file. -/
def numbers : IO (List Nat) := do
  let raw ← IO.FS.readFile "Inputs/2026/q01-part2.txt"
  pure (parseNumbers raw)

def solve (n : Nat) : Nat := if n ≤ 8 then 8 - n else (let r := Nat.mod n 4; if r == 0 then 0 else 4 - r)
def answer : IO Nat := do
  let ns ← numbers
  pure (ns.map solve |>.sum)
#eval answer

end PartII

/-! ## Part III -/

namespace PartIII

-- def solve (n : Nat) : Nat := sorry
-- def answer : IO Nat := do
--   let ns ← numbers
--   pure (ns.map solve |>.sum)

end PartIII
