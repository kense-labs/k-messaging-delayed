---- MODULE Contract ----
\* sync: 4a66d6ea91b9050d0786ab7216240c8bbe3a7244
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4a66d6e
\* anchor accepted: verification/model.k:5@4a66d6e
\* anchor post: verification/model.k:5@4a66d6e
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,9}
Observed == {7,8,9}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4a66d6e
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
