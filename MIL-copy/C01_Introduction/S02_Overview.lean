
-- This introduction is written by Éricles Lima, and is heavily inspired by the first chapter
-- of the book "Mathematics in Lean" by Jeremy Avigad and Patrick Massot, which is available online at https://leanprover.github.io/mathematics_in_lean/.

import MIL.Common

open Nat










-- We use `#check` to... check, the type of an expression.
#check 2 + 2

def f (x : ℕ) :=
  x + 3

#check f


















-- These are propositions, of type `Prop`.
-- It's a special type, that can be inhabited by either `true` or `false`,
-- but we don't have to worry about that for now.
#check 2 + 2 = 4

#check 2 + 2 = 5

def FermatLastTheorem :=
  ∀ x y z n : ℕ, n > 2 ∧ x * y * z ≠ 0 → x ^ n + y ^ n ≠ z ^ n

#check FermatLastTheorem




















-- These are proofs of propositions.
-- The `theorem` keyword is just like `def`, but it indicates that the definition is a proof of a proposition.
-- The name just after `theorem` is the name of the theorem, and the part after the colon is the statement of the theorem.
-- After the `:=` is the proof of the theorem.
theorem easy : 2 + 2 = 4 :=
  rfl

def easyy : 2 + 2 = 4 :=
  rfl

#check easy
#check easyy

-- See, defining a theorem is just like defining a function whose type is a proposition,
-- and the body of the function is a proof of that proposition.


















-- I have a magnificent proof of the following theorem, but it doesn't fit in this file,
-- so I'll just state it as a theorem and apologize for not giving the proof, by using `sorry`,
theorem hard : FermatLastTheorem :=
  sorry

#check hard























-- There's often 2 ways of going about proving something in Lean.
-- The first one is to write a term that has the correct type, which is a proof of the theorem.

-- `example` is just like `theorem`, but it doesn't give a name to the theorem,
-- it's useful for proving things that we don't care about naming.
example : ∀ m n : Nat, Even n → Even (m * n) := fun m n ⟨k, (hk : n = k + k)⟩ ↦
  have hmn : m * n = m * k + m * k := by rw [hk, mul_add]
  show ∃ l, m * n = l + l from ⟨_, hmn⟩
-- that can be shortened to
example : ∀ m n : Nat, Even n → Even (m * n) :=
fun m n ⟨k, hk⟩ ↦ ⟨m * k, by rw [hk, mul_add]⟩

-- The second way is to use tactics, which are commands that manipulate the proof state,
-- namely the list of goals that we need to prove.
-- One enters tactic mode by using the `by` keyword.
example : ∀ m n : Nat, Even n → Even (m * n) := by
  -- Say `m` and `n` are natural numbers, and assume `n = 2 * k`.
  rintro m n ⟨k, hk⟩
  -- We need to prove `m * n` is twice a natural number. Let's show it's twice `m * k`.
  use m * k
  -- Substitute for `n`,
  rw [hk]
  -- and simplify it with the ring axioms.
  ring

-- The second proof can be shortened to
example : ∀ m n : Nat, Even n → Even (m * n) := by
  rintro m n ⟨k, hk⟩; use m * k; rw [hk]; ring

-- or to
example : ∀ m n : Nat, Even n → Even (m * n) := by
  intros; simp [*, parity_simps]




-- There's no sharp distinction between the two styles of proofs, and you can mix them as you like.
-- But tactics, allowing us to build a proof in small, incremental steps, are often more convenient
-- and easier to read than writing a big term that proves the theorem in one go.
