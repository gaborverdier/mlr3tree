\name{LearnerClassifTree}
\alias{LearnerClassifTree}
\title{Learner for Classification Tree}
\description{
  Classification tree learner calling tree::tree in mlr3.}
\author{Gabor Verdier}
\examples{
task = mlr3::tsk("iris")
learner = LearnerClassifTree$new()
learner$train(task)
pred = learner$predict(task)
pred$score()
}
