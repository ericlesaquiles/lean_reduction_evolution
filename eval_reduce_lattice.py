import statistics
import subprocess
import sys
import time
from pathlib import Path
from openevolve.evaluation_result import EvaluationResult

PROJECT_ROOT = Path(__file__).resolve().parent


def main() -> None:
    try:
        start = time.perf_counter()
        build = subprocess.run(
            ["lake", "exe", "lattice-reduction"],
            cwd=PROJECT_ROOT,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
            capture_output=True,
            text=True,
        )
        elapsed = time.perf_counter() - start
        times.append(elapsed)

        if build.returncode != 0:
            sys.stderr.write("lake build failed\n")
            sys.stderr.write(build.stderr)
            sys.exit(1)

    except Exception as e:
        return {"score": 0}


if __name__ == "__main__":
    main()

