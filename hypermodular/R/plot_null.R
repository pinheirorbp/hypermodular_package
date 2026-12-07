#' Plots for null models of module congruence
#'
#' Generate plots for comparing null model values with observed results of
#' module congruence.
#'
#' Can be applied to null model 1 and/or to null model 2.
#' Null model objects, `hypernull`, are produced by \code{\link{hypernull1}} and \code{\link{hypernull2}} functions.
#'
#' @param x A `hypermod` object made by the \code{\link{hypermod}} function, which
#'  contains the observed value of module congruence.
#' @param null1 A `hypernull` object produced by the \code{\link{hypernull1}} function.
#'  Defaults to `NULL`.
#' @param null2 A `hypernull` object produced by the \code{\link{hypernull2}} function.
#'  Defaults to `NULL`.
#' @param prob Upper quantile of the null distributions, shown as the right end
#'  of the bars. Defaults to `0.95`.
#' @param null1_col Color of the null model 1 bars. Defaults to `"red"`.
#' @param null2_col Color of the null model 2 bars. Defaults to `"red"`.
#' @param observed_real_col Color of the observed realized congruence.
#'  Defaults to `"blue"`
#' @param observed_base_col Color of the observed baseline congruence.
#'  Defaults to `"black"`.
#' @param observed_adj_col Color of the observed adjusted congruence.
#'  Defaults to `"black"`.
#'
#' @return Invisibly, the input `hypermod` object.
#'
#' @export
plot_null <- function(x,
                      null1 = NULL,
                      null2 = NULL,
                      prob = 0.95,
                      null1_col = "red",
                      null2_col = "red",
                      observed_real_col = "blue",
                      observed_base_col = "black",
                      observed_adj_col = "black"
) {
  if (!inherits(x, "hypermod")) {
    stop("This is no hypermod object! ",
         "Please use the function hypermod to create one.",
         call. = FALSE)
  }

  if (is.null(null1) && is.null(null2)) {
    stop("Please supply at least one hypernull object (`null1` or `null2`).",
         call. = FALSE)
  }

  if (!is.null(null1) && !inherits(null1, "hypernull")) {
    stop("`null1` must be a hypernull object produced by hypernull1().",
         call. = FALSE)
  }

  if (!is.null(null2) && !inherits(null2, "hypernull")) {
    stop("`null2` must be a hypernull object produced by hypernull2().",
         call. = FALSE)
   }

  base <- x$final[["baseline"]]
  real <- x$final[["realized"]]
  adj <- x$final[["adjusted"]]

  n1_real <- if (!is.null(null1)) .summarize_null(null1$realized, prob)
  n1_adj <- if (!is.null(null1)) .summarize_null(null1$adjusted, prob)
  n2_adj <- if (!is.null(null2)) .summarize_null(null2$adjusted, prob)


  # Separate plot for null 1
  # Baseline, realized and adjusted congruences
  if (!is.null(null1)) {
    if (!inherits(null1, "hypernull")) {
      stop("`null1` must be a hypernull object produced by hypernull1().",
           call. = FALSE)
    }

    graphics::plot(NA,
                   xlim = c(0, 1),
                   ylim = c(0, 0.5),
                   axes = FALSE,
                   xlab = "congruence",
                   ylab = NA,
                   main = "Null Model 1")

    graphics::axis(1, lwd = 0)
    graphics::lines(x = c(0, 1), y = c(0.2, 0.2))
    graphics::points(x = real, y = 0.2, col = observed_real_col,
                     pch = 16, cex = 2)
    graphics::points(x = base, y = 0.2, col = observed_base_col,
                     pch = 16, cex = 2)

    .draw_bracket(base, real, y = 0.3, col = observed_adj_col)

    graphics::text(x = mean(c(base, real)),
                   y = 0.35,
                   labels = sprintf("C.adj = %.2f", adj),
                   font = 1,
                   pos = 3,
                   col = observed_adj_col)

    .draw_range(n1_real, 0.1, null1_col)
  }

  # Separate plot for null 2
  # Adjusted congruence
  if (!is.null(null2)) {
    graphics::plot(NA,
                   xlim = c(0, 1),
                   ylim = c(0, 0.5),
                   axes = FALSE,
                   xlab = "adjusted congruence",
                   ylab = NA,
                   main = "Null Model 2")

    graphics::axis(1, lwd = 0)
    graphics::lines(x = c(0, 1), y = c(0.2, 0.2))

    graphics::points(x = adj, y = 0.2, col = observed_adj_col,
                     pch = 16, cex = 2)

    .draw_range(n2_adj, 0.1, null2_col)
  }

  # Combined plot
  graphics::plot(NA,
                 xlim = c(-0.5, 1),
                 ylim = c(0, 0.6),
                 axes = FALSE,
                 xlab = "adjusted congruence",
                 ylab = NA)

  graphics::axis(1, lwd = 0)
  graphics::lines(x = c(adj, adj), y = c(0, 0.5),
                  lty = 2, col = observed_adj_col, lwd = 2)

  graphics::text(x = adj,
                 y = 0.55,
                 labels = "observed",
                 font = 1,
                 pos = 3)

  if (!is.null(null1)) {
    .draw_range(n1_adj, 0.4, null1_col)

    graphics::text(x = n1_adj$mean,
                   y = 0.45,
                   labels = "Null Model 1",
                   font = 1,
                   pos = 3)
  }

  if (!is.null(null2)) {
    .draw_range(n2_adj, 0.1, null2_col)

    graphics::text(x = n2_adj$mean,
                   y = 0.15,
                   labels = "Null Model 2",
                   font = 1,
                   pos = 3)
  }

  invisible(x)
}



#' Helper function to summarize a null distribution:
#' minimum, upper quantile and mean (non-finite values are ignored)
#' @noRd
.summarize_null <- function(values,
                            prob
) {
  values <- values[is.finite(values)]
  list(lo = min(values),
       hi = unname(stats::quantile(values, prob)),
       mean = mean(values))
}



#' Helper function to draw pannel
#' @noRd
.draw_bracket <- function(from,
                          to,
                          mean_val,
                          y,
                          col,
                          cap = 0.03
) {
  graphics::lines(c(from, to), c(y, y), lty = 2, lwd = 2, col = col)
  graphics::lines(c(from, from), y + c(-cap, cap), lwd = 2, col = col)
  graphics::lines(c(to, to), y + c(-cap, cap), lwd = 2, col = col)
}



#' Helper function to draw range bar
#' @noRd
.draw_range <- function(s,
                        y,
                        col,
                        cap = 0.03
) {
  graphics::lines(c(s$lo, s$hi), c(y, y), lwd = 2, lty = 1, col = col)
  graphics::lines(c(s$lo, s$lo), y + c(-cap, cap), lwd = 2, col = col)
  graphics::lines(c(s$hi, s$hi), y + c(-cap, cap), lwd = 2, col = col)
  graphics::points(s$mean, y, pch = 16, col = col, cex = 1)
}
