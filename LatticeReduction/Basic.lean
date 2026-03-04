import Std.Data.HashMap
import Mathlib.Data.Matrix.Basic
import LatticeReduction.MatrixParsing

/--
  Load the SVP challenge instance and return the matrix and BKZ object.
  If the file does not exist, fetch it from the external website and save it locally.
-/
def BasisIO.loadSVPChallenge
  (n : Nat)
  (s : Option Nat := none)
: IO (Matrix (Fin n) (Fin n) Int) := do
  let sVal := s.getD 0
  let filename := s!"svpchallenge/svpchallenge-dim-{n}-seed-{sVal}.txt"

  -- If directory does not exist, create it
  let dir := "svpchallenge"
  let dirExists ← System.FilePath.isDir dir
  if ¬dirExists then
    IO.FS.createDir dir

  -- If file does not exist, fetch from website
  let fileExists ← System.FilePath.pathExists filename
  if ¬fileExists then
    IO.println s!"Did not find '{filename}', downloading ..."
    _ ← IO.Process.run { cmd := "python3", args := #["./lattice-challenge-sampler.py",
                                                     filename, s!"{n}", s!"{sVal}"] }
  --else
  --  IO.println s!"Found '{filename}'. Loading ..."

  let mat ← loadMatrix filename n n

  pure mat
