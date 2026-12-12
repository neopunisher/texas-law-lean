# Arteaga v. State

- Court: Court of Criminal Appeals of Texas; Hervey, J., for the Court; Yeary, J., concurring (521 S.W.3d 329)
- Decided: 7 June 2017
- CourtListener cluster: 5448502
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Arteaga sexually abused his biological daughter over several years, beginning
when she was four. He was not married during that time. He was convicted of 21
counts of sexual assault of a child, and the jury found she was a person he was
"prohibited from marrying", on a charge that quoted the Family Code's
consanguinity statute. One indictment alleges conduct "on or about the 25th day
of September, 2011".

## What the court held

"Prohibited from marrying" in § 22.011(f) asks for facts that would be bigamy,
not for consanguinity. The charge was erroneous and the harm egregious; the
State could not have proved the enhancement. Reversed and remanded.

> "the State is required to prove facts constituting bigamy under all three provisions of 22.011(f)"

The Court remarked that aggravated sexual assault could have been charged, the
child being under fourteen for most of the abuse.

Results checked:

1. Sexual assault of a child, second degree, not first.
2. The court of appeals' result, first degree because she was his daughter, is
   rejected.
3. Had he been married to someone else, first degree.
4. With the child under fourteen, aggravated sexual assault, first degree.

## Formalization notes

- Governing date: 25 September 2011. The result is the same for any date from 1
  September 2005 to 31 August 2019. From 1 September 2019 § 22.011(f)(1)(B)
  makes the offense first degree by reason of § 25.02.
- `victimAge := 13` stands in: her age on that day is not stated. Claim 4 rests
  on the Court's statement that she was under fourteen for most of the abuse.
- `penetratedSexualOrgan := true` takes the convictions; the opinion does not
  describe the acts count by count.
- `kin := .ancestorOrDescendant`; `actorMarriedToAnother := false`, and nothing
  suggests she was married.
- Claim 3 is a supposition that tests the other side of the holding.
- Not modelled: the charge error and the egregious-harm analysis (the
  `JuryChargeAndPunishment` block takes the degree of harm as an input, so a
  claim would only repeat the court), and the pornography counts.

Not legal advice.
