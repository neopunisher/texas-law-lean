# Littrell v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1555-07 (271 S.W.3d 273)
- Decided: 15 October 2008
- CourtListener cluster: 2939913
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09, `lesserIncluded`)

## Facts (from the opinion)

One jury convicted Littrell of felony murder and of aggravated robbery of the
same complainant on 10 November 2003. Count One alleged that he committed or
attempted to commit aggravated robbery and, in the course of it, intentionally
or knowingly committed an act clearly dangerous to human life (discharging a
firearm toward the complainant) that caused his death (§ 19.02(b)(3)). Count
Two alleged that, in the course of committing theft and with intent to obtain
and keep control of the property, he intentionally or knowingly threatened and
placed the same complainant in fear of imminent bodily injury and death, using
and exhibiting a firearm (§§ 29.02(a)(2), 29.03(a)(2)).

## What the court decided

The Amarillo Court of Appeals found no double jeopardy because murder and
aggravated robbery each have an element the other lacks. The CCA reversed: the
aggravated robbery as pleaded is a lesser included offense of the felony murder
as pleaded, and the legislature showed no intent to punish both.

> "As they are pled in the indictment, then, Count Two is clearly subsumed
> within, and therefore constitutes a lesser-included offense of, Count One,
> both as a matter of state law and for double-jeopardy purposes."

Results checked:

1. Aggravated robbery (Count Two) is a lesser included offense of felony murder
   (Count One).
2. Rejected: it is not, because each requires a fact the other does not.
3. The attempt alleged in Count One is itself included in the completed offense
   (footnote 18, art. 37.09(4)).
4. It would not be included in intentional or knowing murder under
   § 19.02(b)(1).

## Formalization notes

- The elements are transcribed from the two counts (the opinion's footnote 1).
  "Commit ... Aggravated Robbery" in Count One is expanded into the elements of
  that offense, as facts deducible from the averment. That expansion is a
  formalization choice, and claim 1 depends on it; the block then does the
  art. 37.09(1) comparison. The attempt alternative is handled by claim 3.
- `injury := 3` for felony murder (death); aggravated robbery by threat requires
  no injury (`0`).
- The double jeopardy consequence, the legislative-intent question and the
  remedy are not modelled.
- The other sampled records of this decision (clusters 1763986 and 2939914) are
  covered by this case.
