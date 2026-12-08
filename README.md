# hypermodular: Tools for Hypermodularity Analysis in Tripartite Networks

This package implements the HyperMod algorithm to detect hypermodules and null models for comparisons. It also provides functions for plotting tripartite networks with highlighted hypermodules.

Hypermodules are cohesive groups of species emerging from congruent modules across two interconnected bipartite networks. HyperMod uses simulated annealing to find the correspondence between modules in the two bipartite networks that maximizes the adjusted congruence. 

For a full description of these methods, see Pinheiro RBP, Peralta G, Lewinsohn TM, Cagnolo L. 2026. The hypermodular structure of tripartite ecological networks. Proc. R. Soc. B 293 : 20261348. https://doi.org/10.1098/rspb.2026.1348.

## Installation

In your R console, install the `remotes` library from CRAN.

```bash
install_packages("remotes")
```

Then, install the `hypermodular` package.

```bash
remotes::install_github("pinheirorbp/hypermodular_package/hypermodular")
```

And, you are all set!
