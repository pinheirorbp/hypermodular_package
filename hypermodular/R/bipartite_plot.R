#' Plots one of the bipartite networks of a hypermod object
#'
#' Draws one of the two bipartite networks of a `hypermod` object, (A-B) or
#' (B-C), as two rows of boxes connected by lines. Species are sorted by module
#' (see \code{\link[bipartite]{sortmatrix}}) and both species and modules are replaced
#' with short codes: integers for species and capital letters for modules.
#'
#' Node set B is on the top row of network (A-B), and node set C is on the top
#' row of network (B-C); the bottom row holds node set A and node set B,
#' respectively. Each species is drawn as a box with its code, next to a box
#' with the code of its module (the one facing the lines).
#'
#' The correspondence between codes and species or module names is returned
#' invisibly, and printed if `report = TRUE`.
#'
#' If `bottom_sep_rect` is not `NULL`, the separation of the boxes in the top
#' row is computed from it so that boxes of both rows have the same width, and
#' `top_sep_rect` is ignored. Otherwise, `bottom_sep_rect` is computed from
#' `top_sep_rect`.
#'
#' @param x A hypermod object made by the \code{\link{hypermod}} function.
#' @param bipartite_network A string, `"ab"` or `"bc"`, indicating which
#'  bipartite network will be plotted. Defaults to `"ab"`.
#' @param sort_by Passed to \code{\link[bipartite]{sortmatrix}}: `"weights"` (weighted
#'  marginal totals) or `"degrees"` (binary marginal totals).
#'  Defaults to `"weights"`.
#' @param binary A Boolean that determines whether all lines have the same
#'  width (`TRUE`) or a width proportional to the interaction weight
#'  (`FALSE`). Defaults to `TRUE`.
#' @param modified_lwd A matrix with the same dimensions and the same order of
#'  rows and columns as the network being plotted in the `trinet` object (see
#'  \code{\link{make_trinet}}). It replaces the interaction weights when drawing the
#'  lines (only interactions greater than zero are drawn). Defaults to `NULL`,
#'  which uses the weights of the network itself.
#' @param lwd_factor Numeric scalar by which line widths are multiplied.
#'  Defaults to `2`.
#' @param plotlim Numeric scalar between 0 and 1 giving the proportion of the
#'  plot width occupied by the boxes. Defaults to `1`.
#' @param bottom_rect_height Numeric scalar giving the height of the boxes of
#'  the bottom row. Defaults to `0.1`.
#' @param top_rect_height Numeric scalar giving the height of the boxes of the
#'  top row. Defaults to `0.1`.
#' @param bottom_sep_rect Numeric scalar between 0 and 0.5 giving the
#'  separation between boxes of the bottom row, as a proportion of the width
#'  available to each box. Defaults to `0.2`.
#' @param top_sep_rect Numeric scalar between 0 and 0.5 giving the separation
#'  between boxes of the top row. Only used if `bottom_sep_rect` is `NULL`.
#'  Defaults to `NULL`.
#' @param line_color Color of the lines. Defaults to `"gray60"`.
#' @param color_modules Color(s) of the module boxes. A single color is used
#'  for all modules; a vector is matched to the modules in the order of the
#'  `modules` table that is returned. Defaults to `"gray95"`.
#' @param color_sp_bot Color of the species boxes of the bottom row.
#'  Defaults to `"white"`.
#' @param color_sp_top Color of the species boxes of the top row.
#'  Defaults to `"white"`.
#' @param text_size Numeric scalar giving the size of all texts.
#'  Defaults to `1`.
#' @param text_color_mod Color of the module codes. Defaults to `"black"`.
#' @param text_color_sp_bot Color of the species codes of the bottom row.
#'  Defaults to `"black"`.
#' @param text_color_sp_top Color of the species codes of the top row.
#'  Defaults to `"black"`.
#' @param text_font_sp_bot Font of the species codes of the bottom row (see
#'  the `font` argument of \code{\link[graphics]{text}}. Defaults to `3` (italic).
#' @param text_font_sp_top Font of the species codes of the top row.
#'  Defaults to `2` (bold).
#' @param report A Boolean that determines whether the tables of species and
#'  module codes will be printed. Defaults to `TRUE`.
#'
#' @return Invisibly, a named list containing:
#'  * `species`: a list of three data frames, `a`, `b` and `c`, with the
#'    species names (`sp`) and their integer `code` (see `prep4plot()`).
#'  * `modules`: a list of two data frames, `ab` and `bc`, with the original
#'    module labels (`old`) and the letter codes shown in the plot (`new`).
#'
#' @seealso \code{\link{tripartite_plot}}
#'
#' @export
bipartite_plot <- function(x,
                           bipartite_network = "ab",
                           sort_by = "weights",
                           binary = TRUE,
                           modified_lwd = NULL,
                           lwd_factor = 2,
                           plotlim = 1,
                           bottom_rect_height = 0.1,
                           top_rect_height = 0.1,
                           bottom_sep_rect = 0.2,
                           top_sep_rect = NULL,
                           line_color = "gray60",
                           color_modules = "gray95",
                           color_sp_bot = "white",
                           color_sp_top = "white",
                           text_size = 1,
                           text_color_mod = "black",
                           text_color_sp_bot = "black",
                           text_color_sp_top = "black",
                           text_font_sp_bot = 3,
                           text_font_sp_top = 2,
                           report = TRUE
) {
  if (!inherits(x, "hypermod")) {
    stop("This is no hypermod object! ",
         "Please use the function hypermod to create one.",
         call. = FALSE)
  }

  if (!bipartite_network %in% c("ab", "bc")) {
    stop("`bipartite_network` must be \"ab\" or \"bc\".",
         call. = FALSE)
  }

  if (is.null(top_sep_rect) && is.null(bottom_sep_rect)) {
    stop("Must indicate `top_sep_rect` or `bottom_sep_rect`.",
         call. = FALSE)
  }

  prep <- prep4plot(x$trinet, sort_by = sort_by)
  net <- prep[[bipartite_network]]

  # rows of the matrix are on the top and columns are on the bottom
  if (bipartite_network == "ab") {
    mod_top <- net$mod_b
    mod_bottom <- net$mod_a
    order_top <- net$order_b
    order_bottom <- net$order_a
  }
  else {
    mod_top <- net$mod_c
    mod_bottom <- net$mod_b
    order_top <- net$order_c
    order_bottom <- net$order_b
  }

  bnet <- net$matrix
  if (!is.null(modified_lwd)) {
    bnet <- .sort_modified_lwd(modified_lwd,
                               template = net$matrix,
                               order_row = order_top,
                               order_col = order_bottom,
                               transpose = (bipartite_network == "bc"),
                               arg_name = "modified_lwd")
  }

  codes_mod <- net$modules$new
  color_modules <- rep_len(color_modules, length(codes_mod))

  n_top <- nrow(bnet)
  n_bottom <- ncol(bnet)

  # boxes of both rows have the same width
  if (!is.null(bottom_sep_rect)) {
    top_sep_rect <- .sep_for_width(.box_width(n_bottom, plotlim, bottom_sep_rect),
                                   n_top,
                                   plotlim)
  }
  else {
    bottom_sep_rect <- .sep_for_width(.box_width(n_top, plotlim, top_sep_rect),
                                      n_bottom,
                                      plotlim)
  }

  y_bottom <- 0.2
  y_top <- 0.8

  # PLOT
  graphics::plot(NA,
                 xlim = c(0, 1),
                 ylim = c(0, 1),
                 axes = FALSE,
                 xlab = NA,
                 ylab = NA)

  # Interactions
  .draw_links(net = bnet,
              x_upper = .slot_centers(n_top, plotlim),
              x_lower = .slot_centers(n_bottom, plotlim),
              y_upper = y_top - top_rect_height,
              y_lower = y_bottom + bottom_rect_height,
              binary = binary,
              line_color = line_color,
              lwd_factor = lwd_factor)

  # Bottom: modules and species
  .draw_boxes(labels = mod_bottom,
              n = n_bottom,
              lim = plotlim,
              sep = bottom_sep_rect,
              ybottom = y_bottom,
              ytop = y_bottom + bottom_rect_height,
              fill = color_modules[match(mod_bottom, codes_mod)],
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  .draw_boxes(labels = colnames(bnet),
              n = n_bottom,
              lim = plotlim,
              sep = bottom_sep_rect,
              ybottom = y_bottom - bottom_rect_height,
              ytop = y_bottom,
              fill = color_sp_bot,
              text_color = text_color_sp_bot,
              font = text_font_sp_bot,
              text_size = text_size)

  # Top: modules and species
  .draw_boxes(labels = mod_top,
              n = n_top,
              lim = plotlim,
              sep = top_sep_rect,
              ybottom = y_top - top_rect_height,
              ytop = y_top,
              fill = color_modules[match(mod_top, codes_mod)],
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  .draw_boxes(labels = rownames(bnet),
              n = n_top,
              lim = plotlim,
              sep = top_sep_rect,
              ybottom = y_top,
              ytop = y_top + top_rect_height,
              fill = color_sp_top,
              text_color = text_color_sp_top,
              font = text_font_sp_top,
              text_size = text_size)

  codes <- .plot_codes(prep)

  if (report) {
    print(codes)
  }

  invisible(codes)
}
