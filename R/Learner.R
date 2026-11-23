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