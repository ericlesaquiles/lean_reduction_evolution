# Lattice reduction

This is the code of an experiment for using OpenEvolve to find a reduction algorithm for lattices.

The goal was to do it in Lean 4, but there's also a subdirectory `python-reduction` with a sort of python version.

As with any other [open evolve](https://github.com/algorithmicsuperintelligence/openevolve/tree/main) project, in order to run this as intended, you need to set your `llm` in `config.yaml` and then to export `OPENAI_API_KEY` path variable with your particular key.

In order to run the evolution, you need to do `python [path-to-your-openevolve-library]/openevolve-run.py Main.lean eval_reduce_lattice.py --config config.yaml` at the root of this folder.

In order to run the vizualizer, run `python [path-to-your-openevolve-library]/scripts/visualizer.py --path openevolve_output`.
