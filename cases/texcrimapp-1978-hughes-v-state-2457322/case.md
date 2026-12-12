# Hughes v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 15 March 1978 (562 S.W.2d 857)
- CourtListener cluster: 2457322
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a police officer on 23 September 1974; death sentence.
Appellant complained of excused veniremen. Lawrence Shaw said he could not vote
for the death penalty under any circumstances and that there could not be an
iota of doubt before he could answer the punishment questions yes; the trial
court excused him without a challenge. Zonetta Beachum would not vote for death
under any circumstances. Others were excused because the mandatory penalty
would affect their deliberations (Penal Code § 12.31(b)).

## What the court held

No error; affirmed. Shaw was subject to a challenge for cause under art.
35.16(b)(3). The court should not excuse a juror nobody challenged unless the
juror is absolutely disqualified, but appellant had not objected on that ground.

> "It is clear from the record that Shaw was biased or prejudiced against a
> phase of the law upon which the State was entitled to rely for punishment"

Results checked:

1. Shaw met art. 35.16(b)(3).
2. Shaw was not absolutely disqualified (the State could have waived the ground).
3. Beachum was excused properly under *Witherspoon*.

## Formalization notes

- `neverDeath` for both: neither would vote for death under any circumstances.
- Block gap: Shaw also held the State to more than proof beyond a reasonable
  doubt. `Stance` has no value for that (`wantsMoreProofOfDangerousness` is the
  *Garrett* non-ground, about the amount of evidence). His refusal to vote for
  death carries claim 1.
- Veniremen excused only under § 12.31(b) (now repealed) are not claimed; the
  block does not compute it. Jurors excused without objection turn on waiver.
- The voir dire limit on psychiatric testimony and the confession are not
  modelled.
- The art. 35.16 rules are the current ones; `challengeableOn` starts in 1991.
- Not legal advice.
