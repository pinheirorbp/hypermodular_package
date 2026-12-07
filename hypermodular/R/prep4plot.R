#' Prepares a `trinet` object for plotting
#'
#' Sorts the two bipartite networks of a `trinet` object by module and replaces
#' species and module names with short codes, so that bipartite_plot() and
#' tripartite_plot() functions can draw them.
#'
#' @param x A trinet object made by the `make_trinet()` function.
#' @param sort_by Passed to \code{\link[bipartite]{sortmatrix}}: `"weights"` (weighted
#' marginal totals) or `"degrees"` (binary marginal totals).
#' Defaults to `"weights"`.
#'
#' @return A named numeric list containing:
#' * `ab`: the (A-B) network, as a list with:
#'    * `matrix`: sorted matrix, with B on rows and A on columns. Row and
#'      column names are species codes.
#'    * `modules`: data frame with columns `old` (original module label) and
#'      `new` (letter label).
#'    * `mod_a`, `mod_b`: named vectors with the module label of each species
#'      of A and B, in sorted order.
#'    * `order_a`, `order_b`: order in which the species of A and B were
#'      arranged by \code{\link[bipartite]{sortmatrix}}.
#'  * `bc`: the (B-C) network, with the same elements as `ab` but with `mod_b`,
#'    `mod_c`, `order_b` and `order_c`. The matrix is transposed relative to
#'    `x$bn_bc`: C is on rows and B is on columns.
#'  * `species`: a list of three data frames, `a`, `b` and `c`, each with
#'    columns `sp` (species name) and `code` (integer code used in the matrices
#'    above). The data frame `b` also has the Boolean column `connector`.
#'
#' @keywords internal
prep4plot <- function(x,
                      sort_by = "weights"
) {
  if (!inherits(x, "trinet")) {
    stop("This is no trinet object! ",
         "Please use the function make_trinet to create one.",
         call. = FALSE)
  }

  sp <- list(a = colnames(x$bn_ab),
             b = union(rownames(x$bn_ab), rownames(x$bn_bc)),
             c = colnames(x$bn_bc))

  codes_sp <- lapply(sp, function(s) {
    data.frame(sp = s, code = seq_along(s))
  })
  codes_sp$b$connector <- codes_sp$b$sp %in% names(x$connector$ab)

  ab <- .sort_net(x$bn_ab,
                  sp$b,
                  sp$a,
                  x$mod_ab$rows,
                  x$mod_ab$cols,
                  sort_by)
  bc <- .sort_net(t(x$bn_bc),
                  sp$c, sp$b,
                  x$mod_bc$cols,
                  x$mod_bc$rows,
                  sort_by)

  # Changes old module labels for codes based in the alphabet (capitalized),
  # starting with D, to avoid A, B and C (node sets labels). When it reaches Z,
  # the next label is D1, E1, and so on.

  old_ab <- unique(c(ab$col_partitions, ab$row_partitions))
  old_bc <- unique(c(bc$col_partitions, bc$row_partitions))

  new <- .module_labels(length(old_ab) + length(old_bc))

  codes_mod_ab <- data.frame(old = old_ab,
                             new = new[seq_along(old_ab)])
  codes_mod_bc <- data.frame(old = old_bc,
                             new = new[length(old_ab) + seq_along(old_bc)])


  list(ab = list(matrix = ab$matrix,
                 modules = codes_mod_ab,
                 mod_a = .label(ab$col_partitions,
                                codes_mod_ab,
                                colnames(ab$matrix)),
                 mod_b = .label(ab$row_partitions,
                                codes_mod_ab,
                                rownames(ab$matrix)),
                 order_a = ab$order_col,
                 order_b = ab$order_row),
       bc = list(matrix = bc$matrix,
                 modules = codes_mod_bc,
                 mod_b = .label(bc$col_partitions,
                                codes_mod_bc,
                                colnames(bc$matrix)),
                 mod_c = .label(bc$row_partitions,
                                codes_mod_bc,
                                rownames(bc$matrix)),
                 order_b = bc$order_col,
                 order_c = bc$order_row),
       species = codes_sp)
}



#' Sorts a bipartite network by module, using species codes as names
#' @noRd
.sort_net <- function(mat,
                     row_sp,
                     col_sp,
                     row_mod,
                     col_mod,
                     sort_by
) {
  row_mod <- unname(row_mod[rownames(mat)])
  col_mod <- unname(col_mod[colnames(mat)])

  dimnames(mat) <- list(match(rownames(mat), row_sp),
                        match(colnames(mat), col_sp))

  bipartite::sortmatrix(mat,
                        sort_by = sort_by,
                        row_partitions = row_mod,
                        col_partitions = col_mod,
                        mod_similarity = TRUE)
}



#' Generates module labels going D..Z, then D1..Z1, D2..Z2, ... (no collisions)
#' @noRd
.module_labels <- function(n
) {
  pool <- LETTERS[-(1:3)]
  i <- seq_len(n) - 1
  paste0(pool[i %% length(pool) + 1], ifelse(i %/% length(pool) == 0, "", i %/% length(pool)))
}



#' Replaces old module labels with their codes
#' @noRd
.label <- function(part,
                   codes,
                   nms
) {
  stats::setNames(codes$new[match(part, codes$old)], nms)
}
