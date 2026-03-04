import os
import logging
import requests
from fpylll import IntegerMatrix, GSO, LLL, BKZ, FPLLL
from fpylll.algorithms.bkz import BKZReduction

def load_matrix_file(filepath, float_type="double"):
    """
    Load matrix from file, LLL reduce (and randomize).

    :param filepath: Load matrix from this file    
    :returns: lattice basis and BKZ object

    """
    A = IntegerMatrix.from_file(filepath)
    A = LLL.reduction(A)
    A = IntegerMatrix.from_matrix(A, int_type="long")

    M = GSO.Mat(A, float_type=float_type)
    bkz = BKZReduction(M)

    bkz.lll_obj()  # to initialize bkz.M etc

    return A, bkz

def load_svpchallenge_and_randomize(n, 
                                    s=None, 
                                    float_type="double"):
    """
    Load SVP challenge (and randomize)

    :param n: dimension
    :param s: SVP challenge seed
    :returns: lattice basis and BKZ object
    """

    print("Loading SVP challenge with n=%d and s=%s" % (n, s))
    s = 0 if s is None else s

    filename = "svpchallenge/svpchallenge-dim-%03d-seed-%02d.txt" % (n, s)

    if not os.path.isdir("svpchallenge"):
        os.mkdir("svpchallenge")

    if os.path.isfile(filename) is False:
        print("Did not find '%s', downloading ..." % filename)
        logging.info("Did not find '{filename}', downloading ...".format(filename=filename))
        r = requests.post(
            "https://www.latticechallenge.org/svp-challenge/generator.php",
            data={"dimension": n, "seed": s, "sent": "True"},
        )
        print(f"r: {r.text}")
        logging.info("%s %s" % (r.status_code, r.reason))
        fn = open(filename, "w")
        fn.write(r.text)
        fn.close()

    return load_matrix_file(filename, float_type=float_type)
