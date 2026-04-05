import random
import subprocess
import time
from pathlib import Path
from fpylll import IntegerMatrix, GSO
from fpylll.tools.quality import basis_quality
from fpylll.tools.bkz_stats import pretty_dict

from openevolve.evaluation_result import EvaluationResult

from python_reduction.load_challenge import load_svpchallenge_and_randomize

PROJECT_ROOT = Path(__file__).resolve().parent

def EvaluationError(e: Exception, suggestion: str) -> EvaluationResult:
    error_artifacts = {
            "error_message": str(e),
            "suggestion": suggestion
        }
    print(suggestion)
    return EvaluationResult(
            metrics={
                "rhf": -1e10,
                "r_0": -1e10,
                "combined_score": -1e10,
                "time_complexity_score": -1e10,
                "error": str(e),
            },
            artifacts=error_artifacts)


def evaluate(program_path: str):
    seed = 42#random.randint(0, 1000)
    marker = random.randint(0, 10000)
    dimension = 80#random.randint(50, 100)
    basis, _ = load_svpchallenge_and_randomize(dimension, s=seed)
    basis_file_path = "svpchallenge/svpchallenge-dim-%03d-seed-%02d.txt" % (dimension, seed)


    # Save the `basis` matrix to a file, filename depends on seed and dimension
    #    basis_file_path =   f"basis_dim{dimension}_seed{seed}.txt"
    #    with open(basis_file_path, "w") as f:
    #        for i in range(basis.nrows):
    #            row = [str(basis[i, j]) for j in range(basis.ncols)]
    #            f.write(" ".join(row) + "\n")

    times = []
    try:
        start = time.perf_counter()
        print(f"Running the program with dimension={dimension}, seed={seed}, marker={marker} ...")
        build = subprocess.run(
            ["lake",
             "env",
             "lean",
             "--run",
             program_path,
             basis_file_path,
             f"{dimension}",
             f"{marker}" ],
            cwd=PROJECT_ROOT,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
        )
        print(f"Program finished with return code {build.returncode} and stderr: {build.stderr.decode('utf-8')} .")
        elapsed = time.perf_counter() - start
        times.append(elapsed)

        if build.returncode != 0:
            error_message = build.stderr.decode("utf-8")
            suggestion = "The program did not run successfully. Check the error message for details."
            return EvaluationError(Exception(error_message), suggestion)
        else:
            print(f"Program ran successfully in {elapsed:.2f} seconds.")

    except Exception as e:
        suggestion = "Make sure the program can be run without errors. Check for syntax errors or missing dependencies."
        return EvaluationError(e, suggestion)

    try:
        unimodularTransform = IntegerMatrix.from_file(f"latticeReducer-dim-{dimension}-{marker}.txt")

    except Exception as e:
        suggestion = "Couldn't load file with unimodular lattice reducer. Make sure the program outputs the unimodular transform to a file named 'latticeReducer-dim-{dimension}-{marker}.txt' and that the file is in the correct format."
        return  EvaluationError(e, suggestion)

    basis.apply_transform(unimodularTransform)

    # TODO check
    # basis_quality expects either a GSO.Mat object or a list/sequence of
    # squared Gram‑Schmidt norms. Construct a GSO object first and update it.
    M = GSO.Mat(basis)
    M.update_gso()
    quality = dict(basis_quality(M))
    quality = {k: -v for k, v in quality.items()}
    quality["combined_score"] = quality["rhf"]
    print(f"quality: {pretty_dict(quality)}")

    return EvaluationResult(
        metrics={
            "rhf": quality["rhf"],
            "r_0": quality["r_0"],
            "combined_score": quality["combined_score"],
            "time_complexity_score": -elapsed
        },
    )



if __name__ == "__main__":
    evaluate()