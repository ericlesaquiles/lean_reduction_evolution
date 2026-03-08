
import concurrent.futures
import importlib
import math
import random
import time
from statistics import mean

from fpylll import IntegerMatrix, GSO
from fpylll.tools.quality import basis_quality
from fpylll.tools.bkz_stats import pretty_dict

from openevolve.evaluation_result import EvaluationResult

from load_challenge import load_svpchallenge_and_randomize


def run_with_timeout(func, args=(), kwargs={}, timeout_seconds=5):
    """
    Run a function with a timeout using concurrent.futures

    Args:
        func: Function to run
        args: Arguments to pass to the function
        kwargs: Keyword arguments to pass to the function
        timeout_seconds: Timeout in seconds

    Returns:
        Result of the function or raises TimeoutError
    """ 
    with concurrent.futures.ThreadPoolExecutor(max_workers=1) as executor:
        future = executor.submit(func, *args, **kwargs)
        try:
            result = future.result(timeout=timeout_seconds)
            return result
        except concurrent.futures.TimeoutError:
            raise TimeoutError(f"Function timed out after {timeout_seconds} seconds")


def evaluate(program_path="/home/ricles/Documents/Projetos/lean/lattice-reduction/python-reduction/lattice_reduction.py",
             num_timeruns=8):
    try:
        # Load the program
        spec = importlib.util.spec_from_file_location("program", program_path)
        program = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(program)

        if not hasattr(program, "reduce"):
            error_artifacts = {
                "error_type": "FunctionNotFound",
                "error_message": "Reducer function not found in the program.",
                "suggestion": "Make sure the program defines a function named 'reduce' that takes an IntegerMatrix as input and returns an IntegerMatrix as output."
            }
            return EvaluationResult(
                metrics={
                    "rhf": -1e10,
                    "r_0": -1e10,
                    "combined_score": -1e10,
                    "time_complexity_score": -1e10,
                    "error": "Reducer function not found.",
                },
                artifacts=error_artifacts
            )
    except Exception as e:
        error_artifacts = {
            "error_type": "ProgramLoadError",
            "error_message": str(e),
            "suggestion": "Make sure the program can be loaded without errors. Check for syntax errors or missing dependencies."
        }
        return EvaluationResult(
            metrics={
                "rhf": -1e10,
                "r_0": -1e10,
                "combined_score": -1e10,
                "time_complexity_score": -1e10,
                "error": "Error loading program.",
            },
            artifacts=error_artifacts
        )

    try:
        unimodularTransforms = []
        basis = []
        for _ in range(num_timeruns):
            seed = random.randint(0, 100)
            dimension = random.randint(50, 100)
            print(f"Running reduction with dimension {dimension} and seed {seed}")
            basis, _ = load_svpchallenge_and_randomize(dimension, s=seed)
            print(f"Initial basis: {type(basis)}, {basis.nrows}x{basis.ncols}")
            if basis.nrows == 0:
                continue
            start = time.perf_counter()
            unimodularTransform = run_with_timeout(program.reduce, args=(basis,), timeout_seconds=1000)
            elapsed = time.perf_counter() - start
            
            # Calculating the determinant
            M = GSO.Mat(unimodularTransform)
            M.update_gso()
            det = math.prod([M.get_r(i,i) for i in range(M.d)])
            unimodularTransforms.append((unimodularTransform, det, elapsed, basis))

    except Exception as e:
        error_artifacts = {
            "error_type": type(e).__name__,
            "error_message": str(e),
            "full_traceback": str(e.__traceback__),
            "suggestion": "Make sure the reduce function can be executed without errors. Check for syntax errors or missing imports."
        }
        return EvaluationResult(
            metrics={
                "rhf": -1e10,
                "r_0": -1e10,
                "combined_score": -1e10,
                "time_complexity_score": -1e10,
                "error": str(e),
            },
            artifacts=error_artifacts
        )

    # Check whether unimodularTransform is integer and unimodular for all runs
    for unimodularTransform, det, elapsed, _ in unimodularTransforms:
        if not type(unimodularTransform) is IntegerMatrix:
            error_artifacts = {
                "error_type": "TransformType",
                "error_message": "Reducer transform in not integer",
                "suggestion": "Make sure the transform matrix being returned is of type IntegerMatrix."
            }
            return EvaluationResult(
                metrics={
                    "rhf": -1e10,
                    "r_0": -1e10,
                    "combined_score": -1e10,
                    "time_complexity_score": -1e10,
                    "error": "Matrix transform is not integer.",
                },
                artifacts=error_artifacts
            )
        # Check whether unimodularTransform is unimodular
        elif abs(det - 1.0) > 1e-9:
            error_artifacts = {
                "error_type": "TransformType",
                "error_message": "Reducer transform in not unimodular",
                "suggestion": "Make sure the transform matrix being returned is unimodular, that is, with determinant = 1 or determinant = -1. A good way to do that is ensuring the operations used to compose that matrix are all unimodular."
            }
            return EvaluationResult(
                metrics={
                    "rhf": -1e10,
                    "r_0": -1e10,
                    "combined_score": -1e10,
                    "time_complexity_score": -1e10,
                    "error": "Matrix transform is not unimodular.",
                },
                artifacts=error_artifacts
            )
    
    qualities = []
    for unimodularTransform, det, elapsed, basis in unimodularTransforms:
        basis.apply_transform(unimodularTransform)
        n = basis.nrows
        M = GSO.Mat(basis)
        M.update_gso()
        quality = dict(basis_quality(M))
        quality = {k: -v for k, v in quality.items()}
        quality["combined_score"] = quality["rhf"]
        quality["time_complexity_score"] = -elapsed 

        print(f"quality: {pretty_dict(quality)}")
        qualities.append((quality))

    #sums = {key: sum(q[key] for q in qualities) for key in qualities[0].keys()}
    averages = {key: mean(q[key] for q in qualities) for key in qualities[0].keys()}
    print(f"averages: {pretty_dict(averages)}")

    return EvaluationResult(
        metrics={
            "rhf": averages["rhf"],
            "r_0": averages["r_0"],
            "combined_score": averages["combined_score"],
            "time_complexity_score": averages["time_complexity_score"]
        },
    )

if __name__ == "__main__":
    evaluate()