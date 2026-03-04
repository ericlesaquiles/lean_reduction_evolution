#EVOLVE-BLOCK START
from copy import deepcopy
from typing import List
from fpylll import IntegerMatrix


def _to_lists(b: IntegerMatrix) -> List[List[int]]:
    n = b.nrows
    m = b.ncols
    return [[int(b[i, j]) for j in range(m)] for i in range(n)]


def _from_lists_int(mat: List[List[int]]) -> IntegerMatrix:
    n = len(mat)
    if n == 0:
        return IntegerMatrix(0, 0)
    m = len(mat[0])
    M = IntegerMatrix(n, m)
    for i in range(n):
        for j in range(m):
            M[i, j] = int(mat[i][j])
    return M


def reduce(basis: IntegerMatrix, delta: float = 0.75) -> IntegerMatrix:
    """Perform a simple (naive) LLL reduction and return the unimodular
    transformation matrix `U` (as an `IntegerMatrix`) such that the reduced
    basis equals `U * basis`.

    This implementation focuses on clarity rather than performance and uses
    floating-point Gram–Schmidt computations. It supports small- to
    moderate-size examples.
    """

    # Convert to Python integer lists (rows are basis vectors)
    B_int = _to_lists(basis)
    n = len(B_int)
    if n == 0:
        return IntegerMatrix(0, 0)

    m = len(B_int[0])

    # Work copies: B as floats for GS, U as integer unimodular transform
    B = [[float(x) for x in row] for row in B_int]
    U = [[1 if i == j else 0 for j in range(n)] for i in range(n)]

    def dot(u, v):
        return sum(ui * vi for ui, vi in zip(u, v))

    def gs_compute(B):
        # Compute Gram-Schmidt orthogonal vectors and squared norms
        n = len(B)
        m = len(B[0]) if n > 0 else 0
        Bstar = [[0.0] * m for _ in range(n)]
        mu = [[0.0] * n for _ in range(n)]
        Bnorm = [0.0] * n
        for i in range(n):
            v = B[i][:]
            for j in range(i):
                mu[i][j] = dot(B[i], Bstar[j]) / (Bnorm[j] if Bnorm[j] != 0.0 else 1e-20)
                for t in range(m):
                    v[t] -= mu[i][j] * Bstar[j][t]
            Bstar[i] = v
            Bnorm[i] = dot(Bstar[i], Bstar[i])
        return mu, Bstar, Bnorm

    mu, Bstar, Bnorm = gs_compute(B)

    k = 1
    while k < n:
        # Size reduction
        for j in range(k - 1, -1, -1):
            q = int(round(mu[k][j]))
            if q != 0:
                # b_k := b_k - q * b_j
                for t in range(m):
                    B[k][t] -= q * B[j][t]
                # update integer transform U accordingly
                for t in range(n):
                    U[k][t] -= q * U[j][t]
        # Recompute GS after size-reduction
        mu, Bstar, Bnorm = gs_compute(B)

        # Lovász condition
        if Bnorm[k] >= (delta - mu[k][k - 1] ** 2) * Bnorm[k - 1] - 1e-12:
            k += 1
        else:
            # Swap b_k and b_{k-1}
            B[k], B[k - 1] = B[k - 1], B[k]
            # Also swap corresponding rows in U
            U[k], U[k - 1] = U[k - 1], U[k]
            # Recompute GS after swap
            mu, Bstar, Bnorm = gs_compute(B)
            k = max(k - 1, 1)

    # U is the integer unimodular matrix such that reduced = U * original
    return _from_lists_int(U)
#EVOLVE-BLOCK END
