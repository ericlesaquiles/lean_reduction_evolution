import MIL.Common
import Mathlib.Data.Real.Basic























-- The rewriting tactic, `rw`, replaces the left-hand side of an identity by the right-hand side
-- in the goal.
-- If a, b, and c are real numbers, mul_assoc a b c is the identity a * b * c = a * (b * c) and
-- mul_comm a b is the identity a * b = b * a.
-- Lean provides automation that generally eliminates the need to refer the facts like these explicitly,
-- but they are useful for the purposes of illustration.
example (a b c : ℝ) : a * b * c = b * (a * c) := by
  rw [mul_comm a b]
  rw [mul_assoc b a c]




















-- Try these.
example (a b c : ℝ) : c * b * a = b * (a * c) := by
  sorry

example (a b c : ℝ) : a * (b * c) = b * (a * c) := by
  sorry

















-- An example.
example (a b c : ℝ) : a * b * c = b * c * a := by
  rw [mul_assoc]
  rw [mul_comm]


-- `rw` is a very useful tactic, and can be used in many different ways:
-- you can use it without arguments eg.   `rw [mul_assoc]`;
-- with partial arguments eg. `rw [mul_assoc a]` or `rw [mul_assoc a b]`;
-- with arguments "backwards" eg. `rw [← mul_assoc]`;

/- Try doing the first of these without providing any arguments at all,
   and the second with only one argument. -/
example (a b c : ℝ) : a * (b * c) = b * (c * a) := by
  sorry

example (a b c : ℝ) : a * (b * c) = b * (a * c) := by
  sorry
























-- Using facts from the local context.
example (a b c d e f : ℝ) (h : a * b = c * d) (h' : e = f) : a * (b * e) = c * (d * f) := by
  rw [h']
  rw [← mul_assoc]
  rw [h]
  rw [mul_assoc]

example (a b c d e f : ℝ) (h : b * c = e * f) : a * b * c * d = a * e * f * d := by
  sorry

example (a b c d : ℝ) (hyp : c = b * a - d) (hyp' : d = a * b) : c = 0 := by
  sorry
















-- And multiple rewrites can be combined into a single `rw` command, by putting the rewrite rules in a list.

example (a b c d e f : ℝ) (h : a * b = c * d) (h' : e = f) : a * (b * e) = c * (d * f) := by
  rw [h', ← mul_assoc, h, mul_assoc]






























section

-- A trick is that we can define, ou of the example or theorem,
-- variables that are available in the whole section, so we don't have to write them in every example.
variable (a b c d e f : ℝ)

example (h : a * b = c * d) (h' : e = f) : a * (b * e) = c * (d * f) := by
  rw [h', ← mul_assoc, h, mul_assoc]

end


















-- The `section` delimits the scope of the variables

section
variable (a b c : ℝ)

-- Recall the `#check` command, which tells us the type of an expression.
#check a
#check a + b
#check (a : ℝ)
#check mul_comm a b
#check (mul_comm a b : a * b = b * a)
#check mul_assoc c a b
#check mul_comm a
#check mul_comm

end














-- The theorem `two_mul` a says that `2 * a = a + a`
-- use `#check` to see precisely the precise statements such as `add_assoc`

section
variable (a b : ℝ)

example : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  rw [mul_add, add_mul, add_mul]
  rw [← add_assoc, add_assoc (a * a)]
  rw [mul_comm b a, ← two_mul]










-- Another, perhaps more elegant way of proving the same thing, is to use the `calc` block,
-- which allows us to write a chain of equalities:
example : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b :=
  calc
    (a + b) * (a + b) = a * a + b * a + (a * b + b * b) := by
      rw [mul_add, add_mul, add_mul]
    _ = a * a + (b * a + a * b) + b * b := by
      rw [← add_assoc, add_assoc (a * a)]
    _ = a * a + 2 * (a * b) + b * b := by
      rw [mul_comm b a, ← two_mul]

example : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b :=
  calc
    (a + b) * (a + b) = a * a + b * a + (a * b + b * b) := by
      sorry
    _ = a * a + (b * a + a * b) + b * b := by
      sorry
    _ = a * a + 2 * (a * b) + b * b := by
      sorry

end

-- `calc` is a proof term, not a tactic (notice it doesn't start with `by`).
-- The `calc` syntax is finicky. The indentation and underscoresmust be as shown above



















-- Try these. For the second, use the theorems listed underneath.
section
variable (a b c d : ℝ)

-- Try both with tactics and with `calc`.
example : (a + b) * (c + d) = a * c + a * d + b * c + b * d := by
  sorry




















-- For the following example you may want to use the following theorems:

#check pow_two a
#check mul_sub a b c
#check add_mul a b c
#check add_sub a b c
#check sub_sub a b c
#check add_zero a

example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  sorry
end






















-- Examples.

section
variable (a b c d : ℝ)

example (a b c d : ℝ) (hyp : c = d * a + b) (hyp' : b = a * d) : c = 2 * a * d := by
  rw [hyp'] at hyp
  rw [mul_comm d a] at hyp
  rw [← two_mul (a * d)] at hyp
  rw [← mul_assoc 2 a d] at hyp
  exact hyp

example : c * b * a = b * (a * c) := by
  ring

example : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  ring

example : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  ring

example (hyp : c = d * a + b) (hyp' : b = a * d) : c = 2 * a * d := by
  rw [hyp, hyp']
  ring

end

example (a b c : ℕ) (h : a + b = c) : (a + b) * (a + b) = a * c + b * c := by
  nth_rw 2 [h]
  rw [add_mul]
