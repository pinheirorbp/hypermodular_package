#' @name hypermodular-package
#' @keywords internal
#'
#' @section What hypermodular is about:
#' Hypermodules are cohesive groups of species emerging from congruent modules across two interconnected bipartite networks. HyperMod uses simulated annealing to find the correspondence between modules in the two bipartite networks that maximizes the adjusted congruence. For a full description of the algorithm, see Pinheiro et al. (2026).
#' 
#' @section How to prepare data for hypermodular:
#' The input to hypermodular are two bipartite networks. The level that is common to both **must** be the rows. For example, if you want to connect a plant-pollinator to a plant-herbivore network, the plant species must be in the rows of both matrices.
#' 
#' Next, you must identify the modules in each of these two bipartite networks, e.g. using expert opinion, magic or bipartite (e.g. using \code{\link[bipartite]{DIRT_LPA_wb_plus}}).
#' 
#' @section Typical workflow: 
#' 1. Load your two bipartite networks.
#' 2. Identify modules for each of those (e.g. using \code{\link[bipartite]{DIRT_LPA_wb_plus}}) or by assigning a module to each species).
#' 2. Use \code{\link{make_trinet}} with 
#'    (i) the two interaction matrices (ba to go to bottom, and bc going to top), with connected layer (b) being the rows of both matrices; 
#'    (ii) four vectors assigning species to bipartite modules: 
#'          mod_ba_b: number or name of module for each row of matrix ba; 
#'          mod_ba_a: number or name of module for each column of matrix ba; 
#'          mod_bc_b: number or name of module for each row of matrix bc; 
#'          mod_bc_c: number or name of module for each column of matrix bc; 
#'  This carries out sanity checks and yields a named list used by the next step. In addition to the above input it also identifies the connectors common to both networks.
#' 3. Use \code{\link{hypermod}} on the trinet-object. This identifies the hypermodules, and their correspondence between them and the bipartite input. The result object stores the information required for plotting and indices describing adjusted congruence, i.e. proportion of connectors in the same hypermodule, corrected for expected overlap given hypermodule sizes; and hyper-q, i.e. proportional to the interactions in hypermodules.
#' 4. You can plot the resulting trinet using tripartite_plot (as well as the bipartite_plot for each of the contributing networks). Also, you can compare the result to two null models. Null model 1 randomises/shuffles the hypermodule labels of the connector species (but not the other trophic level) and computes the new "null" congruence. Null model 2 shuffles the labels of the *bipartite* networks of the connector species, then re-applies the hypermod algorithm to each and computes the new "null" congruences.
#'    Null model 1 (\code{\link{hypernull1}}) tests whether the observed congruence would emerge randomly from distributing the \eqn{k} connectors over the \eqn{m} hypermodules of size \eqn{s_m}. The mean of null model 1 is the "baseline" of hypermodule congruence. Observed minus baseline gives adjusted congruence, and the distribution of null model 1 tests whether this adjusted congruence is significantly different from 0.
#'    Null model 2 (\code{\link{hypernull2}}) tests whether the size of the bipartite module yields the observed congruence (see function and paper for details of this more complex step).
#'    A potential null model 3 could test whether the input bipartite modules affect hypermodularity. This could be implemented as randomisation of bipartite modularity for both networks and all species. This is not implemented in hypermodular, meaning we assume the bipartite modularity to be identified without error.
#'    Use \code{\link{plot_null}} to visualise the outcome of the null models.
#' 
#' @section References:
#'  Pinheiro RBP, Peralta G, Lewinsohn TM, Cagnolo L. 2026. The hypermodular structure of tripartite ecological networks. Proc. R. Soc. B 293 : 20261348. \doi{10.1098/rspb.2026.1348}
#'
"_PACKAGE"

