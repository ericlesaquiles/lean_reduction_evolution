#!/usr/bin/env python3

import argparse
import os
import logging
import requests

def parse_arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("filename", type=str,
                        help="The name of the file to save the SVP challenge instance")
    parser.add_argument("dimension", type=int,
                        help="The dimension of the lattice challenge")
    parser.add_argument("seed", type=int,
                        help="Randomizing seed")
    args = parser.parse_args()
    return args.filename, args.dimension, args.seed

def load_svpchallenge(n, filename, s=None):
    s = 0 if s is None else s

    logging.info("Downloading {filename} ...".format(filename=filename))
    r = requests.post("https://www.latticechallenge.org/svp-challenge/generator.php",
                      data={"dimension": n, "seed": s, "sent": "True"},)

    print(f"Response: {r.status_code} {r.reason}")

    logging.info("%s %s" % (r.status_code, r.reason))
    fn = open(filename, "w")
    fn.write(r.text)
    fn.close()

if __name__ == "__main__":
    filename, n, s = parse_arguments()
    load_svpchallenge(n, filename, s)