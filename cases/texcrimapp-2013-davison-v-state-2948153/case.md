# Davison v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1236-12 (405 S.W.3d 682)
- Decided: 22 May 2013
- CourtListener cluster: 2948153
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Davison entered an open plea of guilty to burglary of a building, a state jail
felony, and pleaded true to enhancements that made him punishable as a second
degree felon (two to twenty years). The court admonished him only on the state
jail range, 180 days to two years. The indictment alleged the enhancements and
he acknowledged reading them; he showed no surprise when the higher range was
mentioned at punishment, and received twenty years. He did not object.

## What the court held

The court of appeals found error under art. 26.13(a)(1), reviewable without an
objection, but harmless under Tex. R. App. P. 44.2(b); the CCA agreed on both.
It also held that a pure due-process (Boykin) claim is not defaulted and must be
judged for harm under rule 44.2(a), and rejected the constitutional claim on
the merits. Judgment affirmed.

> "the court of appeals did not err to follow our lead in concluding that the
> appellant's substantial rights were not affected by the trial court's faulty
> admonishment."

> "Therefore, a breach of the statute may be raised for the first time on appeal."

Results checked:

1. The range admonishment was owed.
2. The wrong range was harmless statutory error, since he was aware of the range.
3. Rejected: the error was harmful.
4. The complaint under art. 26.13 is not lost by failing to object.

## Formalization notes

- Governing date: the plea. The opinion says "December 4, 2009" but also that
  punishment was assessed some four months later on 1 April 2009; 4 December
  2008 is used. Either date gives the same results.
- `rangeTold`: actual 2 to 20 years, stated 0 (180 days, whole years) to 2,
  sentence 20.
- `knewAnyway := true` is the inference of actual awareness the court upheld.
- Forfeiture: the block has no `Right` for an admonishment, so `.otherStatutory`
  ("rights secured him by law") is used.
- The Boykin (constitutional) holdings are not modelled.

## Analysis: claim 4 fails; the block is wrong about waivable-only rights

The harm holding agrees. `lostBySilence .otherStatutory` says `true`, but the
court, following Bessey v. State, held that art. 26.13(a) puts a duty on the
trial court to act on its own, so the right is "waivable only" (Marin's second
category) and a breach may be raised first on appeal. The block puts only jury
and counsel in that category and has no constructor for the admonishments.
Art. 1.14(a) speaks only of waiving rights and says nothing about silence, so the
classification is case law. Suggested change: add `Right.admonishment` with
`lostBySilence .admonishment = false`. Moore v. State (cluster 2007385), where a
complaint about the court's intrusion into a bargain was lost by silence, also
uses `.otherStatutory`, so one answer for that constructor cannot fit both.

## Block review (later)

The analysis above describes the block before this review. Fixed. `Right.admonishment` is not forfeited by silence; the case uses it.
