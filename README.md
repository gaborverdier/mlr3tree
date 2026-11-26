# mlr3tree
An mlr3 classification learner calling tree::tree()

## Installation
```r
remotes::install_github("gaborverdier/mlr3tree")
```

## Usage
```r
task = mlr3::tsk("iris")
learner = mlr3tree::LearnerClassifTree$new()
learner$train(task)
pred = learner$predict(task)
pred$score()
```

## Related work
* [Course project wiki](https://github.com/tdhock/2026-01-aa-grande-echelle/wiki/projets)
* [Associated CRAN package](https://cran.r-project.org/web/packages/tree/index.html)