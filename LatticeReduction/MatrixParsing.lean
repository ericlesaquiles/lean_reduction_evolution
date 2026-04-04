import Mathlib.Data.Matrix.Basic


-- 1. Parse a single row (space or comma separated)
def parseRow (line : String) : List Int :=
  line.trimAscii.toString.splitOn " "
    |>.filter (· ≠ "")
    |>.filterMap (·.toInt?)

-- 2. Parse the whole file into a list of rows
def parseMatrix (contents : String) : List (List Int) :=
  contents.trimAscii.toString.splitOn "\n"
    |>.filter (· ≠ "")
    |>.map parseRow

-- 3. Convert to a Matrix (with explicit dimensions)
def toMatrix (data : List (List Int)) (m n : Nat)
    : Matrix (Fin m) (Fin n) Int :=
  Matrix.of (fun i j =>
    let row := data.getD i.val []
    row.getD j.val 0)

-- 4. Put it all together in IO
def loadMatrix (path : String) (m n : Nat) : IO (Matrix (Fin m) (Fin n) Int) := do
  try
    let contents ← IO.FS.readFile path
    let data := parseMatrix contents
    return toMatrix data m n
  catch e =>
    throw (IO.userError s!"Error loading matrix from {path}: {e}")

--def dumpMatrix (m : Matrix (Fin m) (Fin n) Int) : IO Unit := do
/-- Write a `Matrix (Fin m) (Fin n) Int` to a file.
    Each row is written on its own line, with elements separated by spaces. -/
def writeMatrixToFile {m n : ℕ} (matrix : Matrix (Fin m) (Fin n) Int) (fileName : String) : IO Unit := do
  let handle ← IO.FS.Handle.mk fileName IO.FS.Mode.write
  for i in List.finRange m do
    let row := List.finRange n |>.map (fun j => toString (matrix i j))
    handle.putStrLn (" ".intercalate row)
  handle.flush



instance {n : ℕ} : ToString (Matrix (Fin n) (Fin n) Int) where
  toString m :=
    let rows := List.finRange n |>.map (fun i =>
      let entries := List.finRange n |>.map (fun j => toString (m i j))
      "[" ++ String.intercalate ", " entries ++ "]")
    String.intercalate "\n" rows
