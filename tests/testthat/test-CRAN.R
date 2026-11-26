library(testthat)

test_that("LearnerClassifTree predicts something on a given dataset (iris)", {
  task <- mlr3::tsk("iris")
  learner <- mlr3tree::LearnerClassifTree$new()
  learner$train(task)
  pred <- learner$predict(task)
  expect_identical(length(pred$response), task$nrow)
  expect_identical(levels(pred$response), task$class_names)
})

test_that("LearnerClassifTree predicts with other hyperparameters (predict_type = prob, split = gini)", {
  task <- mlr3::tsk("iris")
  learner <- mlr3tree::LearnerClassifTree$new()
  learner$predict_type <- "prob"
  learner$param_set$values <- list(split = "gini")
  learner$train(task)
  pred <- learner$predict(task)
  expect_identical(dim(pred$prob), c(task$nrow, length(task$class_names)))
  expect_identical(colnames(pred$prob), task$class_names)
})