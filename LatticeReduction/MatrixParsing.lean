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
  let contents ← IO.FS.readFile path
  let data := parseMatrix contents
  return toMatrix data m n

instance {n : ℕ} : ToString (Matrix (Fin n) (Fin n) Int) where
  toString m :=
    let rows := List.finRange n |>.map (fun i =>
      let entries := List.finRange n |>.map (fun j => toString (m i j))
      "[" ++ String.intercalate ", " entries ++ "]")
    String.intercalate "\n" rows
