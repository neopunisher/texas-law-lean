# Hernandez v. State

- Court: Court of Criminal Appeals of Texas (per curiam, summary grant)
- Decided: 18 September 1996
- CourtListener cluster: 5263998
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

On 15 October 1994 Hernandez committed a state jail felony (possession of less
than one gram of cocaine). He had two prior felony convictions, delivery of a
controlled substance and robbery, both final before the charged offense; the
robbery judgment has a deadly weapon finding. The jury was charged under
§ 12.42(d) and assessed life.

## What the court held

The robbery made the offense punishable as a third degree felony under
§ 12.35(c)(2)(B), but the same conviction could not be used again under
§ 12.42(d). Court of appeals reversed; new punishment hearing.

> "The State is not permitted to use the same prior conviction more than once in
> the same prosecution."

## Formalization notes

- Governing date: the offense, 15 October 1994 (version `v1994`).
- The opinion does not give the priors' offense dates. They are taken as
  sequential (delivery, then robbery), which § 12.42(d) requires and the charge
  to the jury assumed.
- `aggravated := true` is the robbery judgment's deadly weapon finding.

## Result: one claim fails (finding)

The block gives 25 to 99 years or life: it counts the robbery both for
§ 12.35(c)(2) ("previously been finally convicted of any felony" with a deadly
weapon finding) and as one of the "two felony offenses" of § 12.42(d). The words
of neither section forbid that. The bar is the court's own rule (*McWilliams*,
1990; *Ramirez*, 1975), which the block does not have; its theorem
`one_prior_serves_twice` says "the model follows the words". The court is binding
on the point, so the block should record it (as a `Ruling`) or take, for each
enhancement, only convictions not already used. The same gap shows in
*Deen* (2017), footnote 8 of *Pelache* (2010) and *Ramirez* (1975).

Not legal advice.
