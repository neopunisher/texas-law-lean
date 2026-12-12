# Sanchez v. State

- Court: Court of Criminal Appeals of Texas, No. PD-1289-12; Keller, P.J., for a unanimous Court
- Decided: 12 June 2013
- CourtListener cluster: 2948020
- The same opinion is also cluster 2948019 (another copy of the text).
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Sanchez, born 19 November 1985, met "Molly Shaw" (a detective) in a chat room
in April 2004. "Molly" said she was born on 25 October 1988. He asked her to
have sex with him. On 24 January 2006, the date the indictment alleged "on or
about", she agreed, said she was fifteen, and he went to meet her. He was
convicted of criminal solicitation of a minor (§ 15.031(b)), the solicited
offense being sexual assault of a child (§ 22.011(a)(2)). The judge refused an
instruction on the three-year defense of § 22.011(e).

## What the court held

The defense of § 22.011(e) applies to a solicitation prosecution, and the April
2004 conduct, on which the jury could have convicted, raised it: the two
birthdays were within three years. The court of appeals was reversed.

> "We hold that the affirmative defense in § 22.011(e) does apply to the criminal-solicitation-of-a-minor statute and that the jury should have been so instructed."

Results checked:

1. On the April 2004 facts as Sanchez was told them, the age defense is met.
2. So the solicited intercourse would not have been sexual assault of a child.
3. The court of appeals' result, that it would have been (no defense available),
   is rejected.

## Formalization notes

- Governing date: the April 2004 conversations (30 April 2004), the conduct the
  instruction turned on. The opinion says the 2004 and 2006 texts do not differ
  here.
- § 15.031 is not modelled. The facts are the solicited conduct "as the actor
  believes them to be", which is what § 15.031(b) looks to and what § 22.011(e)
  is applied to: `victimAge := 15`, `penetratedSexualOrgan := true`.
- `monthsActorOlder := 35`: 19 November 1985 to 25 October 1988 is 2 years,
  11 months and 6 days.
- `lifetimeRegistrant`, `priorReportableSameSection`, `kin`, marriage and
  bigamy facts: none appear; defaults.
- The court held only that the evidence raised the defense, not that it was
  proved; the claims take the two birthdays as true, as the jury could.
- On the 2006 facts (still "fifteen", Sanchez now 20) the defense would not be
  met. The court did not rest on that and no claim is made.

Not legal advice.
