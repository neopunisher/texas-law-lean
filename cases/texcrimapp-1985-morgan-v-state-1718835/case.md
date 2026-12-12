# Morgan v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 770-83
- Decided: March 6, 1985 (688 S.W.2d 504)
- CourtListener cluster: 1718835
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Morgan's written pretrial motion to suppress was overruled. He waived a jury
and pleaded guilty before the court to possession of methamphetamine, with a
written judicial confession and stipulated exhibits that included the fruits of
the search. The punishment assessed (15 years) was within the recommendation he
had agreed to. The court of appeals held that under Haney the confession made
the search question unreviewable, so the plea (made on the understanding that
the question could be appealed) was involuntary, and reversed.

## What the court held

Haney and Ferguson were overruled: the confession does not bar review of a
pretrial ruling appealed under art. 44.02. Morgan had preserved the search
question; the cause was remanded to the court of appeals to decide it.

> "We hold appellant has adequately preserved his search and seizure claim for
> appellate review on its merits."

## Formalization notes

- Governing date: the plea. The opinion's text retrieved here does not fix its
  day; it was under art. 44.02 as amended in 1977, and September 1, 1977 stands
  in. The claim does not turn on the day.
- `pretrialWrittenMotion := true`, agreed recommendation followed, no
  permission recited.
- The block computes only whether the appeal needs permission. Whether a
  judicial confession moots the suppression ruling, the actual point overruled,
  is not modelled, so this is a narrow test.
- Voluntariness is not claimed: the court did not decide it (it fell away with
  Haney), and coding the promise as fulfillable or not would put the holding
  into the facts.
- Not legal advice.

## Analysis

The claims agree with the block. The appeal-permission claim is reported
*stale* because `needsPermission` takes no `Day` (the block models art. 44.02
with art. 26.13(a)(3), added from 1977 and 1979, and has no dated version of
it). This is a limit of the block, not a disagreement.
