#' Plots a hypermod object as a tripartite network
#'
#' Draws the two bipartite networks of a `hypermod` object, (A-B) and (B-C),
#' stacked around their shared node set B (the interface): node set A is at the
#' bottom, node set B in the middle and node set C at the top. Species are
#' sorted by hypermodule and replaced with short codes (integers), as are the
#' modules (capital letters). Modules are colored according to the hypermodule
#' they belong to.
#'
#' Each species of the interface is drawn as a box with its code. Below it, a
#' box shows its module in network (A-B) and, above it, a box shows its module
#' in network (B-C). Interface species that belong to only one of the networks
#' have only one module box. Modules that were not assigned to a hypermodule
#' (e.g., those without connector species) are colored with `color_no_hmod`.
#'
#' The correspondence between codes and species or module names is returned
#' invisibly, and printed if `report = TRUE`.
#'
#' If `equal_sp_width = TRUE`, the separation of the boxes in the bottom and
#' top rows is computed from `inter_sep_rect` so that all boxes have the same
#' width, and `bottom_sep_rect` and `top_sep_rect` are ignored.
#'
#' @param x A hypermod object made by the \code{\link{hypermod}} function.
#' @param sort_by Passed to \code{\link[bipartite]{sortmatrix}}: `"weights"` (weighted
#'  marginal totals) or `"degrees"` (binary marginal totals).
#'  Defaults to `"weights"`.
#' @param interface_order A string, `"ab"` or `"bc"`, indicating which
#'  bipartite network determines the order of the species in the interface.
#'  Defaults to `"ab"`.
#' @param binary A Boolean that determines whether all lines have the same
#'  width (`TRUE`) or a width proportional to the interaction weight
#'  (`FALSE`). Defaults to `FALSE`.
#' @param modified_lwd_ab A matrix with the same dimensions and the same order
#'  of rows and columns as `bn_ab` in the `trinet` object. It replaces the
#'  interaction weights of network (A-B) when drawing the lines (only
#'  interactions greater than zero are drawn). Defaults to `NULL`, which uses
#'  the weights of the network itself.
#' @param modified_lwd_bc Same as `modified_lwd_ab`, for network (B-C) and
#'  `bn_bc`.
#' @param lwd_factor Numeric scalar by which line widths are multiplied.
#'  Defaults to `1`.
#' @param align_node_sets A Boolean that determines whether the width of the
#'  rows of node sets A and C is limited to the span of the interface species
#'  they connect to, so that hypermodules are vertically aligned across rows.
#'  Defaults to `TRUE`.
#' @param equal_sp_width A Boolean that determines whether boxes of all node
#'  sets have the same width. Defaults to `TRUE`.
#' @param bottom_rect_height Numeric scalar giving the height of the boxes of
#'  node set A. Defaults to `0.1`.
#' @param inter_rect_height Numeric scalar giving the height of the boxes of
#'  node set B (interface). Defaults to `0.05`.
#' @param top_rect_height Numeric scalar giving the height of the boxes of node
#'  set C. Defaults to `0.1`.
#' @param bottom_sep_rect Numeric scalar between 0 and 0.5 giving the
#'  separation between boxes of node set A, as a proportion of the width
#'  available to each box. Ignored if `equal_sp_width = TRUE`.
#'  Defaults to `0.1`.
#' @param inter_sep_rect Numeric scalar between 0 and 0.5 giving the separation
#'  between boxes of node set B. Defaults to `0.1`.
#' @param top_sep_rect Numeric scalar between 0 and 0.5 giving the separation
#'  between boxes of node set C. Ignored if `equal_sp_width = TRUE`.
#'  Defaults to `0.1`.
#' @param line_color Color of the lines. Defaults to `"gray60"`.
#' @param color_hmod Vector of colors for the hypermodules. Defaults to
#'  `NULL`, which uses a built-in palette of 18 colors. Colors are recycled if
#'  there are more hypermodules than colors.
#' @param color_no_hmod Color of modules that do not belong to a hypermodule.
#'  Defaults to `"gray90"`.
#' @param color_sp_bot Color of the species boxes of node set A.
#'  Defaults to `"white"`.
#' @param color_sp_inter Color of the species boxes of node set B.
#'  Defaults to `"white"`.
#' @param color_sp_top Color of the species boxes of node set C.
#'  Defaults to `"white"`.
#' @param text_size Numeric scalar giving the size of all texts.
#'  Defaults to `1`.
#' @param text_color_mod Color of the module codes. Defaults to `"black"`.
#' @param text_color_sp_bot Color of the species codes of node set A.
#'  Defaults to `"black"`.
#' @param text_color_sp_inter Color of the species codes of node set B.
#'  Defaults to `"black"`.
#' @param text_color_sp_top Color of the species codes of node set C.
#'  Defaults to `"black"`.
#' @param text_font_sp_bot Font of the species codes of node set A (see the
#'  `font` argument of [graphics::text()]). Defaults to `3` (italic).
#' @param text_font_sp_inter Font of the species codes of node set B.
#'  Defaults to `2` (bold).
#' @param text_font_sp_top Font of the species codes of node set C.
#'  Defaults to `3` (italic).
#' @param report A Boolean that determines whether the tables of species and
#'  module codes will be printed. Defaults to `TRUE`.
#'
#' @return Invisibly, a named list containing:
#'  * `species`: a list of three data frames, `a`, `b` and `c`, with the
#'    species names (`sp`) and their integer `code` (see `prep4plot()`).
#'  * `modules`: a list of two data frames, `ab` and `bc`, with the original
#'    module labels (`old`) and the letter codes shown in the plot (`new`).
#'
#' @seealso \code{\link{bipartite_plot}}
#'
#' @export
tripartite_plot <- function(x,
                            sort_by = "weights",
                            interface_order = "ab",
                            binary = FALSE,
                            modified_lwd_ab = NULL,
                            modified_lwd_bc = NULL,
                            lwd_factor = 1,
                            align_node_sets = TRUE,
                            equal_sp_width = TRUE,
                            bottom_rect_height = 0.1,
                            inter_rect_height = 0.05,
                            top_rect_height = 0.1,
                            bottom_sep_rect = 0.1,
                            inter_sep_rect = 0.1,
                            top_sep_rect = 0.1,
                            line_color = "gray60",
                            color_hmod = NULL,
                            color_no_hmod = "gray90",
                            color_sp_bot = "white",
                            color_sp_inter = "white",
                            color_sp_top = "white",
                            text_size = 1,
                            text_color_mod = "black",
                            text_color_sp_bot = "black",
                            text_color_sp_inter = "black",
                            text_color_sp_top = "black",
                            text_font_sp_bot = 3,
                            text_font_sp_inter = 2,
                            text_font_sp_top = 3,
                            report = TRUE
) {
  if (!inherits(x, "hypermod")) {
    stop("This is no hypermod object! ",
         "Please use the function hypermod to create one.",
         call. = FALSE)
  }

  if (!interface_order %in% c("ab", "bc")) {
    stop("`interface_order` must be \"ab\" or \"bc\".",
         call. = FALSE)
  }

  if (is.null(color_hmod)) {
    color_hmod <- .hmod_palette
  }

  prep <- prep4plot(x$trinet, sort_by = sort_by)
  ab <- prep$ab
  bc <- prep$bc

  bn_ab <- ab$matrix
  bn_bc <- bc$matrix

  if (!is.null(modified_lwd_ab)) {
    bn_ab <- .sort_modified_lwd(modified_lwd_ab,
                                template = ab$matrix,
                                order_row = ab$order_b,
                                order_col = ab$order_a,
                                arg_name = "modified_lwd_ab")
  }
  else {
    warning("No scaling provided for `modified_lwd_ab`. Paths may overlap or obscure the plot. Plotting connections as is.",
            call. = FALSE)
  }

  if (!is.null(modified_lwd_bc)) {
    bn_bc <- .sort_modified_lwd(modified_lwd_bc,
                                template = bc$matrix,
                                order_row = bc$order_c,
                                order_col = bc$order_b,
                                transpose = TRUE,
                                arg_name = "modified_lwd_bc")
  }
  else {
    warning("No scaling provided for `modified_lwd_bc`. Paths may overlap or obscure the plot. Plotting connections as is.",
            call. = FALSE)
  }

  # node set b - interface
  inter <- prep$species$b
  inter$mod_ab <- unname(ab$mod_b[as.character(inter$code)])
  inter$mod_bc <- unname(bc$mod_b[as.character(inter$code)])
  inter$hmod_ab <- .hmod_of(inter$mod_ab, ab$modules, x$mod_corresp, "row")
  inter$hmod_bc <- .hmod_of(inter$mod_bc, bc$modules, x$mod_corresp, "col")

  if (interface_order == "ab") {
    inter <- .order_interface(inter, ab$mod_b, "ab")
  }
  else {
    inter <- .order_interface(inter, bc$mod_b, "bc")
  }

  # node set a - bottom
  bottom <- prep$species$a
  bottom$mod <- unname(ab$mod_a[as.character(bottom$code)])
  bottom$hmod <- .hmod_of(bottom$mod, ab$modules, x$mod_corresp, "row")
  bottom <- .order_species(bottom, .module_order(inter$mod_ab))

  # node set c - top
  top <- prep$species$c
  top$mod <- unname(bc$mod_c[as.character(top$code)])
  top$hmod <- .hmod_of(top$mod, bc$modules, x$mod_corresp, "col")
  top <- .order_species(top, .module_order(inter$mod_bc))

  n_inter <- nrow(inter)
  n_bottom <- nrow(bottom)
  n_top <- nrow(top)

  # species of the interface present in each bipartite network
  in_ab <- !is.na(inter$mod_ab)
  in_bc <- !is.na(inter$mod_bc)

  # width of the rows of node sets a and c
  bottom_lim <- top_lim <- 1
  if (align_node_sets) {
    bottom_lim <- max(which(inter$hmod_bc %in% inter$hmod_ab | in_ab)) / n_inter
    top_lim <- max(which(inter$hmod_ab %in% inter$hmod_bc | in_bc)) / n_inter
  }

  # boxes of all node sets have the same width
  if (equal_sp_width) {
    inter_width <- .box_width(n_inter, 1, inter_sep_rect)
    bottom_sep_rect <- .sep_for_width(inter_width, n_bottom, bottom_lim)
    top_sep_rect <- .sep_for_width(inter_width, n_top, top_lim)
  }

  # vertical position of the boxes
  y_inter_bot <- 0.5 - inter_rect_height / 2
  y_inter_top <- 0.5 + inter_rect_height / 2

  # PLOT
  graphics::plot(NA,
                 xlim = c(0, 1),
                 ylim = c(0, 1),
                 axes = FALSE,
                 xlab = NA,
                 ylab = NA)

  x_inter <- .slot_centers(n_inter, 1)

  # Interactions bn_ab
  .draw_links(net = bn_ab[as.character(inter$code[in_ab]),
                          as.character(bottom$code),
                          drop = FALSE],
              x_upper = x_inter[in_ab],
              x_lower = .slot_centers(n_bottom, bottom_lim),
              y_upper = y_inter_bot - inter_rect_height,
              y_lower = 2 * bottom_rect_height,
              binary = binary,
              line_color = line_color,
              lwd_factor = lwd_factor)

  # Interactions bn_bc
  .draw_links(net = bn_bc[as.character(top$code),
                          as.character(inter$code[in_bc]),
                          drop = FALSE],
              x_upper = .slot_centers(n_top, top_lim),
              x_lower = x_inter[in_bc],
              y_upper = 1 - 2 * top_rect_height,
              y_lower = y_inter_top + inter_rect_height,
              binary = binary,
              line_color = line_color,
              lwd_factor = lwd_factor)

  # Node set b - Interface
  .draw_boxes(labels = inter$code,
              n = n_inter,
              lim = 1,
              sep = inter_sep_rect,
              ybottom = y_inter_bot,
              ytop = y_inter_top,
              fill = color_sp_inter,
              text_color = text_color_sp_inter,
              font = text_font_sp_inter,
              text_size = text_size)

  # Node set b - Modules in bn_ab
  .draw_boxes(labels = inter$mod_ab[in_ab],
              pos = which(in_ab),
              n = n_inter,
              lim = 1,
              sep = inter_sep_rect,
              ybottom = y_inter_bot - inter_rect_height,
              ytop = y_inter_bot,
              fill = .hmod_colors(inter$hmod_ab[in_ab],
                                  color_hmod,
                                  color_no_hmod),
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  # Node set b - Modules in bn_bc
  .draw_boxes(labels = inter$mod_bc[in_bc],
              pos = which(in_bc),
              n = n_inter,
              lim = 1,
              sep = inter_sep_rect,
              ybottom = y_inter_top,
              ytop = y_inter_top + inter_rect_height,
              fill = .hmod_colors(inter$hmod_bc[in_bc],
                                  color_hmod,
                                  color_no_hmod),
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  # Node set a - Bottom (species and modules)
  .draw_boxes(labels = bottom$code,
              n = n_bottom,
              lim = bottom_lim,
              sep = bottom_sep_rect,
              ybottom = 0,
              ytop = bottom_rect_height,
              fill = color_sp_bot,
              text_color = text_color_sp_bot,
              font = text_font_sp_bot,
              text_size = text_size)

  .draw_boxes(labels = bottom$mod,
              n = n_bottom,
              lim = bottom_lim,
              sep = bottom_sep_rect,
              ybottom = bottom_rect_height,
              ytop = 2 * bottom_rect_height,
              fill = .hmod_colors(bottom$hmod, color_hmod, color_no_hmod),
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  # Node set c - Top (species and modules)
  .draw_boxes(labels = top$code,
              n = n_top,
              lim = top_lim,
              sep = top_sep_rect,
              ybottom = 1 - top_rect_height,
              ytop = 1,
              fill = color_sp_top,
              text_color = text_color_sp_top,
              font = text_font_sp_top,
              text_size = text_size)

  .draw_boxes(labels = top$mod,
              n = n_top,
              lim = top_lim,
              sep = top_sep_rect,
              ybottom = 1 - 2 * top_rect_height,
              ytop = 1 - top_rect_height,
              fill = .hmod_colors(top$hmod, color_hmod, color_no_hmod),
              text_color = text_color_mod,
              font = 1,
              text_size = text_size)

  codes <- .plot_codes(prep)

  if (report) {
    print(codes)
  }

  invisible(codes)
}



#' Maps module labels to hypermodules through the module correspondence matrix
#'
#' Modules that are not in the correspondence matrix get `NA`. `side` is `"row"`
#' for modules of network (A-B) and `"col"` for modules of network (B-C).
#' @noRd
.hmod_of <- function(mod,
                     modules,
                     mod_corresp,
                     side
) {
  old_mod <- modules$old[match(mod, modules$new)]

  ids <- if (side == "row") rownames(mod_corresp) else colnames(mod_corresp)
  known <- old_mod %in% ids

  hmod <- rep(NA, length(mod))
  if (any(known)) {
    hmod[known] <- mod2hmod(mod = old_mod[known],
                            mod_corresp = mod_corresp,
                            side = side)
  }

  hmod
}



#' Orders the interface species by module (in the order of the sorted network)
#' and then by hypermodule
#'
#' `side` is the network (`"ab"` or `"bc"`) that gives the order. Species with
#' no hypermodule in that network are ordered by their hypermodule in the other.
#' @noRd
.order_interface <- function(inter,
                             mod_sorted,
                             side
) {
  other <- if (side == "ab") "bc" else "ab"

  inter <- inter[order(match(inter[[paste0("mod_", side)]],
                             unique(mod_sorted))), ]

  hmod <- ifelse(is.na(inter[[paste0("hmod_", side)]]),
                 inter[[paste0("hmod_", other)]],
                 inter[[paste0("hmod_", side)]])

  inter[order(hmod), ]
}



#' Orders modules by the mean position of their species in the interface
#' @noRd
.module_order <- function(inter_mod
) {
  pos <- tapply(seq_along(inter_mod), inter_mod, mean)
  names(pos)[order(pos)]
}



#' Orders species by module (following the interface) and then by hypermodule
#' @noRd
.order_species <- function(sp,
                           mod_order
) {
  sp <- sp[order(match(sp$mod, mod_order)), ]
  sp[order(sp$hmod), ]
}



#' Gets the color of each hypermodule (`NA` hypermodules get `color_no_hmod`)
#' @noRd
.hmod_colors <- function(hmod,
                         color_hmod,
                         color_no_hmod
) {
  idx <- (as.numeric(hmod) - 1) %% length(color_hmod) + 1

  ifelse(is.na(hmod), color_no_hmod, color_hmod[idx])
}
