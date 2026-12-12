# Ex parte Sanders

- Court: Court of Criminal Appeals of Texas (en banc), on State's motion for rehearing
- Decided: 24 October 1979 (588 S.W.2d 383)
- CourtListener cluster: 1510103
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 1.14(a))

## Facts (from the opinion)

At a robbery trial in December 1968 the State used a prior felony conviction,
made final by a 1965 probation revocation at which Sanders had no counsel, to
enhance punishment to life. His trial counsel did not object when it was
offered. Mempa v. Rhay (1967), since held retroactive, required counsel at
such a hearing. He attacked the robbery conviction by art. 11.07. No proof was
offered at the habeas hearing of why the failure to object was not a waiver.

## What the court held

On rehearing, relief denied: the applicant had the burden, and the failure to
object waived the complaint.

> "petitioner's failure to object when the complained of prior conviction was offered into evidence constituted a waiver of the claimed right."

The panel had excused the objection because the law was unsettled; Clinton, J.,
dissented.

## Formalization notes

- The thing not done is an objection to evidence offered, so the right is
  entered as `objectionToEvidence`. This is a weak test: the block's answer is a
  table by right, and the choice of right carries the classification (the panel
  and the dissent saw the matter as one of the right to counsel).
- The block's table rests on *Marin* (1993), later than this case.
- The burden of proof and the excuse for a right not yet established are not
  modelled.

## Analysis

The claim agrees with the court. The checker marks it stale (art. 1.14 has been
amended since 1968 and `lostBySilence` takes no day), so it holds under today's
reading only. Compare *Ex parte Chambers* (cluster 1718845),
where the excuse for a novel right decides the point and the block has none.
