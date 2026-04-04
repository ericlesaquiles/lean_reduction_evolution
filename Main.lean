import LatticeReduction.Basic
import LatticeReduction.MatrixParsing
import Mathlib.LinearAlgebra.Determinant

open BigOperators
open Float


def UnimodularMatrix (n : ℕ) :=
  { M : Matrix (Fin n) (Fin n) ℤ // M.det.natAbs = 1 }

abbrev SqMatrix (n : Type*) (α : Type*) := Matrix n n α


-- Takes a lattice basis as argument and returns an unimodular matrix
-- that reduces the given lattice basis to a simpler form
def reduceLattice {n: ℕ}(M : SqMatrix (Fin n) Int) :
  UnimodularMatrix n :=
-- #EVOLVE-BLOCK START
  ⟨(1 : Matrix (Fin n) (Fin n) ℤ), by simp⟩


-- #EVOLVE-BLOCK END


def main (args: List String): IO Unit := do
  IO.println "Starting lattice reduction..."
  match args with
  | [] =>  IO.println "No arguments provided! Provide a filename and a dimension."
  | filename :: n :: marker :: _ =>
      match n.toNat? with
      | none => IO.println s!"Invalid n: '{n}' (expected a Nat)"
      | some n' =>
          match n' with
          | 0 => IO.println "n cannot be 0!"
          | Nat.succ k => do
              let M ← loadMatrix filename (Nat.succ k) (Nat.succ k)
              let latticeReducer := reduceLattice M
              writeMatrixToFile latticeReducer.1 (s!"latticeReducer-dim-{n}-{marker}.txt")
              --IO.println s!"Reduction result: {latticeReducer.1}"
  | _ => IO.println "Invalid arguments!"



/- def normOfColumn {n : ℕ} [NeZero n]
  Float.sqrt (Float.ofInt (∑ i : Fin n, (Basis i column) ^ 2))

-- Reduction quality can be given by a couple different factors, including
-- the Hermite factor
-- the gaussian heuristic
def evaluateReduction {n : ℕ} [NeZero n]
    (originalBasis unimodularTransform : SqMatrix (Fin n) Int) : Float × Float :=
  let π: Float := 3.1415926536
  let e: Float := 2.7182818284
  let transformedBasis := originalBasis * unimodularTransform
  let rootDet := (ofInt (Matrix.det transformedBasis)) ^ (1.0 / ofNat n)

  -- Computes Gaussian heuristic
  let σL := (sqrt (Float.ofNat n) / 2.0 * π * e) * rootDet
  -- Computes Hermite factor := ∣b₁|/det(L)^{1/n}
  let hermiteFactor := (normOfColumn transformedBasis 0) / rootDet

  ⟨hermiteFactor, σL/normOfColumn transformedBasis 0⟩
 -/
