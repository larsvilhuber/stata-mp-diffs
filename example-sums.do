clear all
set obs 50
set seed 42
gen double x = rnormal()

* ----------------------------------------------------------------------
* 1 Processor vs 2 Processors: total x sums the same 50 values, in a
* different order depending on how many cores it is split across.
* ----------------------------------------------------------------------
set processors 1
quietly total x
scalar total_p1 = _b[x]

set processors 2
quietly total x
scalar total_p2 = _b[x]

display "1 Processor Total  : " %21.17g total_p1
display "2 Processors Total : " %21.17g total_p2
display "Difference         : " %21.17g (total_p2 - total_p1)
