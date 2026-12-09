#' @name hypermodular-package
#' @keywords internal
#'
#' @section What hypermodular is about:
#' This package implements the HyperMod algorithm to detect hypermodules and null models for comparisons. It also provides functions for plotting tripartite networks with highlighted hypermodules.
#' Hypermodules are cohesive groups of species emerging from congruent modules across two interconnected bipartite networks. HyperMod uses simulated annealing to find the correspondence between modules in the two bipartite networks that maximizes the adjusted congruence. For a full description of the algorithm, see Pinheiro et al. (2026).
#' 
#' @section How to prepare data for hypermodular:
#' The input to hypermodular are two bipartite networks. The level that is common to both **must** be the rows. For example, if you want to connect a plant-pollinator to a plant-herbivore network, the plant species must be in the rows of both matrices.
#' 
#' Note that when a tripartite networks with three trophic levels is analyzed, in the bipartite network (A-B) the higher trophic level will be in the rows (node set B) but in the bipartite network (B-C) the higher trophic level will be in the columns (node set C).
#' 
#' Next, you must identify the modules in each of these two bipartite networks, e.g. using expert opinion, magic or an appropriate algorithm (e.g. \code{\link[bipartite]{DIRT_LPA_wb_plus}} from the bipartite package).
#' 
#' @section Typical workflow: 
#' 1. Load your two bipartite networks as interaction matrices.
#' 2. Identify modules for each of those (e.g. using \code{\link[bipartite]{DIRT_LPA_wb_plus}}). Each species must be assigned to a module.
#' 2. Use \code{\link{make_trinet}} with 
#'    (i) the two interaction matrices (for plots: ab for bottom, and bc to top), with connected node set (b) being the rows of both matrices; 
#'    (ii) four vectors assigning species to bipartite modules: 
#'          mod_ab_b: number or name of module for each row of the matrix representing bipartite network (A-B); 
#'          mod_ab_a: number or name of module for each column of the matrix representing bipartite network (A-B); 
#'          mod_bc_b: number or name of module for each row of the matrix representing bipartite network (B-C); 
#'          mod_bc_c: number or name of module for each column of the matrix representing bipartite network (B-C); 
#'  This carries out sanity checks and yields a named list used by the next step. In addition to the above input it also identifies the connector species (species common to both networks).
#' 3. Use \code{\link{hypermod}} on the trinet-object. HyperMod uses simulated annealing to find the correspondence between modules in the two bipartite networks that maximizes the adjusted congruence and, thus, identifies the hypermodules. The result object stores the indices describing module congruence for the detected hypermodular configuration (baseline, realized and adjusted congruences; and hyperQ) and the files necessary for null model analyses and plotting.
#' For more information on how module congruence metrics are calculated see \code{\link{mod_congruence}} and for hyperQ see \code{\link{hyper_q}}.

#' 4. You can use the hypermodular package to generate two different null models for adjusted congruence. Null model 1 randomises/shuffles the hypermodule labels of the connector species (but not the other trophic level) and computes the new "null" congruence. Null model 2 shuffles the labels of the *bipartite* modules of the connector species, then re-applies the hypermod algorithm to compute the "null" congruences.
#'  Null model 1 (\code{\link{hypernull1}}) tests whether the observed congruence would emerge randomly from distributing the \eqn{k} connectors over the \eqn{m} hypermodules of size \eqn{s_m}. The mean realized congruence of null model 1 is the observed baseline congruence. Realized minus baseline gives adjusted congruence, and the distribution of null model 1 tests whether this adjusted congruence is significantly different from 0.
#'    Null model 2 (\code{\link{hypernull2}}) tests whether the size of the bipartite module yields the observed congruence (see function and paper for details of this more complex step).
#'    Use \code{\link{plot_null}} to visualise the outcome of the null models.
#'    5. You can plot the tripartite network highlighting the detected hypermodules using the function (\code{\link{tripartite_plot}}). This function is highly customizable, check the documentation for the arguments. The \code{\link{bipartite_plot}} can also be used to plot each bipartite network.
#' 
#' @section References:
#'  Pinheiro RBP, Peralta G, Lewinsohn TM, Cagnolo L. 2026. The hypermodular structure of tripartite ecological networks. Proc. R. Soc. B 293 : 20261348. \doi{10.1098/rspb.2026.1348}
#'
#' @examples
#' # loading bipartite networks
#'bn_ab <- hypermodular::dataset_01_ab
#'bn_bc <- hypermodular::dataset_01_bc
#' # bipartite modularity (using bipartite package)
#'MOD_ab <- bipartite::DIRT_LPA_wb_plus(bn_ab)
#'MOD_bc <- bipartite::DIRT_LPA_wb_plus(bn_bc)
#' # making trinet object
#' trinet <-  make_trinet (bn_ab= bn_ab,
#' bn_bc = bn_bc,
#' mod_ab_a = MOD_ab$Col_labels,
#' mod_ab_b = MOD_ab$Row_labels,
#' mod_bc_b = MOD_bc$Row_labels,
#' mod_bc_c = MOD_bc$Col_labels)
#'\donttest{
#' # running the hypermod algorithm to detect hypermodules
#'hypermod_net <- hypermod (x= trinet)
#'# tripartite plot
#'tripartite_plot(x= hypermod_net,
#'                binary = TRUE,
#'                align_node_sets = TRUE, 
#'                interface_order = "ab", 
#'                equal_sp_width = TRUE, 
#'                inter_sep_rect = .01,
#'                text_size = .7)
#'}
"_PACKAGE"

