---- MODULE Contract ----
\* sync: 7e6c4eed39fb65c26a4b8ca73f16ae8671cc2f3a
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@7e6c4ee
\* anchor accepted: verification/model.k:5@7e6c4ee
\* anchor post: verification/model.k:5@7e6c4ee
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,9}
Observed == {7,8,9}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@7e6c4ee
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
