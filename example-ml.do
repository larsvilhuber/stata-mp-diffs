clear all
set more off

* ----------------------------------------------------------------------
* 1. PREPARE THE ENVIRONMENT & GENERATE DATA
* ----------------------------------------------------------------------
* We create a dataset where floating-point rounding precision is pushed.
* Combining large base values with tiny decimals highlights non-associativity.

set obs 1000000
set seed 12345

gen double x1 = rnormal(100, 15)
gen double x2 = rnormal(0, 1)
gen double y_prob = 1 / (1 + exp(-( -5 + 0.05*x1 + 1.2*x2 )))
gen byte   y = (runiform() < y_prob)

* Save data to ensure both runs use the EXACT same underlying values
tempfile simdata
save `simdata'

* ----------------------------------------------------------------------
* 2. RUN 1: SINGLE-THREADED EXECUTION (1 PROCESSOR)
* ----------------------------------------------------------------------
set processors 1

use `simdata', clear

* A. Summation test
quietly summarize x1, meanonly
scalar sum_p1 = r(sum)

* B. Iterative ML Estimation test
quietly logit y x1 x2, iterate(20)
scalar b_x1_p1 = _b[x1]
scalar ll_p1   = e(ll)

* ----------------------------------------------------------------------
* 3. RUN 2: PARALLEL EXECUTION (4 PROCESSORS)
* ----------------------------------------------------------------------
* Change processor count (or set to max available processors)
set processors 4

use `simdata', clear

* A. Summation test
quietly summarize x1, meanonly
scalar sum_p4 = r(sum)

* B. Iterative ML Estimation test
quietly logit y x1 x2, iterate(20)
scalar b_x1_p4 = _b[x1]
scalar ll_p4   = e(ll)

* ----------------------------------------------------------------------
* 4. DISPLAY THE DISCREPANCIES
* ----------------------------------------------------------------------
display _newline(2)
display "=================================================================="
display " STATA/MP FLOATING-POINT PARALLEL EXECUTION DEMONSTRATION"
display "=================================================================="

display _newline "--- 1. SUMMATION RESULTS (Sum of x1) ---"
display "1 Processor Sum  : " %20.13f sum_p1
display "4 Processors Sum : " %20.13f sum_p4
display "Difference       : " %20.13e (sum_p4 - sum_p1)

display _newline "--- 2. LOGIT REGRESSION COEFFICIENT (_b[x1]) ---"
display "1 Processor _b   : " %20.15f b_x1_p1
display "4 Processors _b  : " %20.15f b_x1_p4
display "Difference       : " %20.15e (b_x1_p4 - b_x1_p1)

display _newline "--- 3. LOG-LIKELIHOOD VALUE (e(ll)) ---"
display "1 Processor LL   : " %20.12f ll_p1
display "4 Processors LL  : " %20.12f ll_p4
display "Difference       : " %20.12e (ll_p4 - ll_p1)
display "=================================================================="

