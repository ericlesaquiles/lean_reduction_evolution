import LatticeReduction.Basic
import Mathlib.LinearAlgebra.Determinant

open BigOperators
open Float

abbrev SqMatrix (n : Type*) (α : Type*) := Matrix n n α


-- Takes a lattice basis as argument and returns an unimodular matrix
-- that reduces the given lattice basis to a simpler form
def reduceLattice {n: ℕ}(M : SqMatrix (Fin n) Int) :
 Matrix (Fin n) (Fin n) Int :=
-- #EVOLVE-BLOCK START
  (1: Matrix (Fin n) (Fin n) Int) -- identity matrix
-- #EVOLVE-BLOCK END

def normOfColumn {n : ℕ} [NeZero n]
  (Basis : SqMatrix (Fin n) Int) (column: (Fin n)) : Float :=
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

def main : IO Unit := do
  let basis ← BasisIO.loadSVPChallenge 40 (some 42) -- Load the SVP challenge instance
  let latticeReducer := reduceLattice basis
  let res := evaluateReduction basis latticeReducer

  --let res2 := (←  BasisIO.loadSVPChallenge 40 (some 42)) |> reduceLattice |> (evaluateReduction basis)

  IO.println basis
