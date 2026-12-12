# Simmons v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 23 January 1974 (504 S.W.2d 465)
- CourtListener cluster: 1730938
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22 § 1(e), *Miranda*, art. 38.23)

## Facts (from the opinion)

Appellant was arrested on a warrant for burglary at 7:35 p.m. on 6 August 1971,
warned by the officers, by a magistrate (art. 15.17) and again by officers. He
said he did not want a lawyer. To a polygraph operator he orally admitted the
burglaries and drowning a girl, and then led officers to Green's Bayou, where
her body was found. About 1 a.m. he was warned again, waived, and gave a typed
statement with warnings and waiver, which he signed before witnesses. He
testified to heroin withdrawal and promises; the trial court found both
statements voluntary. He argued that the affidavit for the arrest warrant was
insufficient.

## What the court held

The oral confession was admissible because it led to the body; both statements
were voluntary and warned. A voluntary confession is not inadmissible because
the arrest was under invalid process, so the affidavit need not be examined.
Judgment affirmed.

> "the evidence discloses that the body of deceased was found as the result of
> the information furnished by appellant"

> "A confession otherwise shown to have been voluntary is not rendered
> inadmissible by the fact that its author was under arrest or in custody at the
> time, even though the arrest may have been under invalid process"

Results checked:

1. The oral confession was admissible.
2. The written confession was admissible.
3. Neither was to be excluded even if the arrest warrant was bad.

## Formalization notes

- Governing date: the oral confession, 6 August 1971.
- The trial court's credibility findings are followed: no force, threat or
  promise, and he knew what he was saying.
- `factFoundTrue`: the body; `factAlreadyKnown := false`.
- Claim 3 takes the court's premise, an affidavit that does not show cause
  (`statesFacts := false`). The court did not decide that it was so.

## Analysis of claim 3 (disputed)

Claims 1 and 2 hold. For claim 3 the block gives exclusion: art. 38.23(a) bars
evidence "obtained by an officer ... in violation of any provisions of the
Constitution or laws", and a confession that follows an unlawful arrest is kept
out unless the taint is broken (an intervening event or independent source).
The court's sentence is that voluntariness alone answers the objection. *Brown v.
Illinois*, 422 U.S. 590 (1975), decided the next year, held otherwise: neither
voluntariness nor warnings by themselves purge an illegal arrest. The block's
reading is the text's and the later law's, so the claim is recorded as
`#disputed`. A warning by a magistrate is one circumstance courts weigh for
attenuation; the block does not model it (not decided here).
