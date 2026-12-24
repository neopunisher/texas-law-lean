# Bowles v. State

- Court: Court of Criminal Appeals of Texas
- Reporter: 550 S.W.2d 84
- Decided: 3 May 1977
- CourtListener cluster: 2418812
- Blocks: `TxLaw.Rules.PE.SexualOffenses`,
  `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

On 2 December 1974 a ten year old girl walking home from school passed Bowles,
sitting in a parked car. He said "Look here"; when she was about six feet away
he raised the lower part of his body and exposed his penis to her. He did not
testify and called no witness. Convicted of indecency with a child under
§ 21.11(a)(2), punishment enhanced under § 12.42(d) to life.

## What the court held

The evidence supported exposure of the genitals, knowing the child was present,
with intent to arouse or gratify. The trial court did not err in refusing
charges on indecent exposure and disorderly conduct:

> "There is no testimony that appellant was reckless"

(about the presence of another). The judgment was affirmed.

Results checked:

1. The facts are indecency with a child by exposure.
2. No instruction on indecent exposure was owed: no testimony would make him
   guilty only of the lesser offense.

## Formalization notes

- Governing date: the offense, 2 December 1974.
- `intentToArouse := true` is the jury's finding, which the court held the
  evidence supported; the claim does not test the sufficiency of that evidence.
- `monthsActorOlder := 240`: an adult (he had two earlier convictions); no age
  defense was raised.
- The lesser-offense test: the offense charged has `mental := .knowing` (the
  child's presence), indecent exposure § 21.08(a) has `mental := .reckless`.
  The record's only version of events is the complainant's, so the one `Account`
  denies nothing. The court did not decide the first step (whether indecent
  exposure is included in the pleading); it decided the second. The claim
  therefore says only that the second step was not met. Disorderly conduct
  (§ 42.01) is left out; it fails for the same reason.
- The second claim rests on the court's description of the record (no testimony
  of recklessness). It would come out the other way on testimony that he was
  only reckless, which is the third statement below, made to show that.
- Not modelled: the circumstantial-evidence charge, the nunc pro tunc
  reformation of the prior sentence, and enhancement under § 12.42(d).

## The grade

The opinion quotes the former section in its first footnote: "(c) An offense
under this section is a felony of the third degree." `grade2111On` gives the
third degree for this offense date (an earlier version of the block answered
`none` for exposure before 1 September 1981). The court did not decide the
grade, so no claim is made about it.

## Report

The exposure claim holds under the dated rule. The two lesser-offense claims
hold but are marked stale: the jury-charge block's primary sections (arts.
36.14 and 37.07) were amended after 1974. The claims turn on the two-step test
for a lesser-included offense (art. 37.09 and case law), not on those articles.
