# Fleming v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1250-12
- Decided: 18 June 2014
- CourtListener cluster: 2949438
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

In April and May 2007 Fleming, then 25, had sex with K.M., who was 13. He
testified she and a friend told him she was 22, and her web page said 20. She
was willing on his account. He was charged with four counts of aggravated
sexual assault under § 22.021(a)(1)(B)(iii), (2)(B) (contact of the child's
sexual organ), pleaded no contest after his motion to quash was denied, and
argued the statute is unconstitutional without a mistake-of-age defense.

## What the court held

Affirmed. The statute requires no culpable mental state about age and allows no
mistake-of-age defense, and that does not violate due process or due course of
law.

> "Because Section 22.021 requires no culpability as to the age of the victim,
> there is nothing for the defendant’s mistaken belief to negate"

Results checked:

1. Aggravated sexual assault, first degree, despite the belief and her
   willingness.
2. The belief that she was an adult makes no difference.
3. Also sexual assault of a child under § 22.011(a)(2).
4. Rejected (Fleming): a reasonable mistake of age bars conviction.

## Formalization notes

- Governing date: 15 April 2007 (the conduct ran from April to May 2007).
- `victimOrganContact := true` (the charged subdivision), `consented := true`,
  `actorBelievedVictimAdult := true`, `monthsActorOlder := 144` (25 and 13).
- One `Facts` value stands for each of the four counts.
- The constitutional questions are not modelled; the claims test the reading of
  the statute the court upheld. The block's answer on mistake of age rests on
  *Roof* and *Johnson*, decided before this case.
