
Authors: [Michele Sevegnani](http://www.dcs.gla.ac.uk/~michele), [Blair Archibald](http://www.blairarchibald.co.uk)

![Bitbucket Pipelines](https://img.shields.io/bitbucket/pipelines/uog-bigraph/bigraph-tools/master)

This repository contains a collection of tools for writing and
anlysing Bigraph models. It contains:

1. *bigraph* - a library to programmaticaly manipulate bigraphs,
reaction rules and Bigraphical Reactive Systems (BRS). It supports
both bigraphs and bigraphs with sharing, probabilistic and
stochastic reaction rules, rule priorities, rules with instantiation
maps, conditional rules, parameterised controls, simulation,
exhaustive state space exploration, export to probabilistic model
checker [PRISM][prism], and predicate checking. It is based on an
efficient matching engine based on SAT.

2. *bigrapher* - BigraphER (Bigraph Evaluator & Rewriting) is a
command-line tool to compute the transition system of a BRS and
export it to the stochastic model checker [PRISM](prism) or to
graphical form.

It also provides bindings to the following solvers:

1. *minisat* - bindings to the [MiniSAT](minisat) SAT solver.

2. *minicard* - bindings to the [MiniCARD](minicard) cardinality
solver.

3. *gbs* - custom bindings to the [Glasgow Subgraph Solver](gbs).

----------------------------------------------------------------------------

## Building

The tools can be built using dune (min version 3) as follows:

```
dune build --profile=release
```

To install the tools to a local opam repository you can use:

```
dune install --profile=release
```

### Building with Nix

You can use ![Nix](https://nixos.org/) to improve the workflow. You can build bigrapher with:

```
nix-build -A bigrapher
```

Or get a development shell with

```
nix-shell
```

Static binaries (only tested on linux) can be built with

```
nix-build -A bigrapher_static
```

### Building a Docker Version

To build a docker image we again use Nix. You can build the image using:

``` bash
nix-build -A bigrapher_docker
```

Which will create a `result` file in the current directory.

This can be loaded with:

```bash
docker load <result
```

And the container can be run, e.g.

```bash
docker run bigrapher full --help
```

## References

- [Robin Milner. *The space and motion of communicating agents*. Cambridge
University Press (2009).][milner]
- [Michele Sevegnani and Muffy Calder. *Bigraphs with sharing*. Theoretical
Computer Science 577 (2015): 43-73.][share]
- [Michele Sevegnani and Muffy Calder. *BigraphER: rewriting and analysis engine for bigraphs*. Proceedings of Computer Aided Verification (CAV 2016), Lecture Notes in Computer Science 9780 (2016): 494-501.][tech]
- [T. Bray Ed. *The JavaScript Object Notation (JSON) Data Interchange Format*. (2014)][json]
- [OPAM: OCaml package manager][opam]
- [PRISM: probabilistic model checker][prism]
- [MiniSAT: a minimalistic and high-performance SAT solver][minisat]
- [MiniCARD cardinality solver][minicard]
- [Glasgow Subgraph Solver][gbs]

[milner]:  <http://dl.acm.org/citation.cfm?id=1540607> "Robin Milner. *The space and motion of communicating agents*. Cambridge University Press (2009)."
[share]:   <http://doi.org/10.1016/j.tcs.2015.02.011> "Michele Sevegnani and Muffy Calder. *Bigraphs with sharing*. Theoretical Computer Science 577 (2015): 43-73."
[tech]:    <http://doi.org/10.1007/978-3-319-41540-6_27> "Michele Sevegnani and Muffy Calder. *BigraphER: rewriting and analysis engine for bigraphs*. Proceedings of Computer Aided Verification (CAV 2016), Lecture Notes in Computer Science 9780 (2016): 494-501"
[json]:    <http://tools.ietf.org/html/rfc7159>
"T. Bray Ed. The JavaScript Object Notation (JSON) Data Interchange Format, 2014"
[prism]:   <http://www.prismmodelchecker.org/> "PRISM: probabilistic model checker"
[minisat]: <https://github.com/niklasso/minisat> "MiniSAT: a minimalistic and high-performance SAT solver"
[minicard]: <https://github.com/liffiton/minicard> "MiniCARD is a cardinality solver based on MiniSAT"
[opam]:    <https://opam.ocaml.org/> "OPAM: OCaml package manager"
[gbs]: <https://github.com/ciaranm/glasgow-subgraph-solver> "Glasgow Subgraph Solver"


### Copyright and license

Copyright 2012-2023 Glasgow Bigraph Team

All rights reserved. Tools distributed under the terms of the Simplified
BSD License that can be found in the [LICENSE file](LICENSE.md).
