#' @title Learner for Classification Tree
#' @description Classification tree learner calling `tree::tree()` in mlr3.
#' The regularization parameter `mindev` (passed to `tree::tree.control()`)
#' controls the size of the tree and can be tuned with an auto_tuner.
#' @author Gabor Verdier
#' @importFrom R6 R6Class
#' @importFrom mlr3 LearnerClassif
#' @importFrom mlr3misc invoke
#' @importFrom paradox ps
#' @importFrom stats predict
#' @importFrom tree tree
#' @export
#' @examples
#' if (requireNamespace("mlr3tuning", quietly = TRUE)) {
#'   library(mlr3)
#'   library(mlr3tuning)
#'   task = tsk("spam")
#'
#'   # default tree (mindev = 0.01)
#'   default_tree = LearnerClassifTree$new()
#'
#'   # tuned tree: search mindev on a log scale
#'   tree_learner = LearnerClassifTree$new()
#'   tree_learner$param_set$values$mindev = paradox::to_tune(1e-4, 1, logscale = TRUE)
#'   tree_tuned = auto_tuner(
#'     tuner = tnr("grid_search", resolution = 10),
#'     learner = tree_learner,
#'     resampling = rsmp("cv", folds = 3),
#'     measure = msr("classif.ce")
#'   )
#'
#'   set.seed(1)
#'   grid = benchmark_grid(task, list(default_tree, tree_tuned), rsmp("cv", folds = 3))
#'   bmr = benchmark(grid)
#'   # the tuned tree has a lower error than the default tree
#'   bmr$aggregate(msr("classif.ce"))
#' }
LearnerClassifTree = R6Class(
    "LearnerClassifTree",
    inherit = LearnerClassif,
    public = list(
    #' @description
    #' Creates a new instance of this [R6][R6::R6Class] class.
    initialize = function() {
        ps = paradox::ps(
        split = paradox::p_fct(
            c("deviance", "gini"),
            default = "deviance",
            tags = "train"
        ),
        mindev = paradox::p_dbl(
          lower = 0,
          upper = 1,
          default = 0.01,
          tags = "train"
        )
        )

        super$initialize(
        id = "classif.tree",
        param_set = ps,
        predict_types = c("response", "prob"),
        feature_types = c("logical", "integer", "numeric"),
        properties = c("twoclass", "multiclass"),
        packages = c("mlr3tree", "tree"),
        label = "Classification Tree",
        man = "mlr3tree::LearnerClassifTree"
        )
    }
    ),
    private = list(
    .train = function(task) {
        pv = self$param_set$get_values(tags = "train")
        mlr3misc::invoke(
            tree::tree,
            formula = task$formula(),
            data = task$data(),
            .args = pv
      )
    },

    .predict = function(task) {
      newdata = task$data(cols = task$feature_names)
      if (self$predict_type == "response") {
        response = mlr3misc::invoke(stats::predict, self$model, newdata = newdata, type = "class")
        raw = response
        result = list(response = drop(response))
      } else {
        prob = mlr3misc::invoke(stats::predict, self$model, newdata = newdata, type = "vector")
        raw = prob
        result = list(prob = prob)
      }
    }
    )
)