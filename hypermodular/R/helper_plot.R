#' Default colors for hypermodules (recycled when there are more hypermodules)
#' @noRd
.hmod_palette <- c("#B39CDB", "#E3EB8F", "#A0DFFB", "#FBB8B3", "#CD93D7",
                   "#FFC56F", "#B7BDE3", "#FFDC73", "#A5D7A7", "#00bcd4",
                   "#C4B4AF", "#009688", "#ff5722", "grey30", "#FFF490",
                   "#8bc34a", "#e81e63", "#03a9f4")



#' Computes the x coordinate of the center of each slot of a row of boxes
#'
#' A row of `n` slots occupies the horizontal range `[0, lim]`.
#' @noRd
.slot_centers <- function(n,
                          lim
) {
  (seq_len(n) - 0.5) * lim / n
}



#' Computes the width of the boxes of a row, given the separation `sep` (a
#' fraction of the slot width left empty on each side of the box)
#' @noRd
.box_width <- function(n,
                       lim,
                       sep
) {
  (lim / n) * (1 - 2 * sep)
}



#' Computes the separation that gives the boxes of a row a target width
#' @noRd
.sep_for_width <- function(width,
                           n,
                           lim
) {
  (1 - width * n / lim) / 2
}



#' Draws labelled boxes along a row
#'
#' `pos` gives the slot occupied by each box, so that a row can have boxes in
#' only some of its `n` slots.
#' @noRd
.draw_boxes <- function(labels,
                        n,
                        lim,
                        sep,
                        ybottom,
                        ytop,
                        fill,
                        text_color,
                        font,
                        text_size,
                        pos = seq_along(labels)
) {
  if (length(pos) == 0) {
    return(invisible(NULL))
  }

  width <- lim / n
  xleft <- (pos - 1) * width + width * sep
  xright <- pos * width - width * sep

  graphics::rect(xleft = xleft,
                 ybottom = ybottom,
                 xright = xright,
                 ytop = ytop,
                 col = fill,
                 border = 1)

  graphics::text(x = (xleft + xright) / 2,
                 y = (ybottom + ytop) / 2,
                 labels = as.character(labels),
                 col = text_color,
                 font = font,
                 cex = text_size)
}



#' Draws the interactions of a bipartite network between two rows of boxes
#'
#' Rows of `net` are the upper node set and columns are the lower node set.
#' `x_upper` and `x_lower` give the x coordinate of each row and each column.
#' @noRd
.draw_links <- function(net,
                        x_upper,
                        x_lower,
                        y_upper,
                        y_lower,
                        binary,
                        line_color,
                        lwd_factor
) {
  idx <- which(net > 0, arr.ind = TRUE)

  if (nrow(idx) == 0) {
    return(invisible(NULL))
  }

  lwd <- if (binary) lwd_factor else net[idx] * lwd_factor

  graphics::segments(x0 = x_lower[idx[, 2]],
                     y0 = y_lower,
                     x1 = x_upper[idx[, 1]],
                     y1 = y_upper,
                     col = line_color,
                     lwd = lwd)
}



#' Sorts a user-supplied matrix of line widths like the prepared network
#' @noRd
.sort_modified_lwd <- function(modified_lwd,
                               template,
                               order_row,
                               order_col,
                               transpose = FALSE,
                               arg_name = "modified_lwd"
) {
  modified_lwd <- as.matrix(modified_lwd)

  if (!is.numeric(modified_lwd)) {
    stop(sprintf("`%s` must be numeric.", arg_name),
         call. = FALSE)
  }

  if (transpose) {
    modified_lwd <- t(modified_lwd)
  }

  if (!identical(dim(modified_lwd), dim(template))) {
    stop(sprintf("`%s` must have the same dimensions as the corresponding network of the trinet object.",
                 arg_name),
         call. = FALSE)
  }

  out <- modified_lwd[order_row, order_col, drop = FALSE]
  dimnames(out) <- dimnames(template)
  out
}



#' Assembles the species and module codes returned by the plot functions
#' @noRd
.plot_codes <- function(prep
) {
  list(species = prep$species,
       modules = list(ab = prep$ab$modules,
                      bc = prep$bc$modules))
}
