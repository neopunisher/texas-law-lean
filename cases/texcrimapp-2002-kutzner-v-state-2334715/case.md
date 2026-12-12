# Kutzner v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 74135
- Decided: 10 April 2002 (75 S.W.3d 427)
- CourtListener cluster: 2334715
- Blocks: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. V § 6),
  `TxLaw.Rules.CR.DnaTesting` (art. 64.05)

## Facts (from the opinion)

A man sentenced to death for capital murder moved on 16 July 2001 for DNA
testing under C.C.P. ch. 64. The convicting court declined to order it and he
appealed to the Court of Criminal Appeals. The State argued that the court had
no jurisdiction: the proceeding was not a criminal case, or if it was, the
appeal lay in a court of appeals under art. V § 5.

## What the court held

The court has jurisdiction. A chapter 64 proceeding is a criminal case, and
art. V § 6 makes the courts of appeals' jurisdiction subject to restrictions
prescribed by law, so the Legislature could send this appeal to the Court of
Criminal Appeals. Affirmed on the merits.

> "empowered the Legislature to make a Chapter 64 DNA proceeding appealable here"

Results checked:

1. The court of appeals has no jurisdiction of the appeal.
2. Art. 64.05 sends it to the Court of Criminal Appeals.
3. The State's position that it lies in a court of appeals is rejected.

## Formalization notes

- `restrictedByLaw := true`: art. 64.05 gives a person convicted in a capital
  case a direct appeal to the Court of Criminal Appeals.
- `kind`: the court held the proceeding criminal. The result does not turn on
  it here, since a restriction by law ends the courts of appeals' jurisdiction
  for either kind; the third claim records this.
- `appealGoesTo true true`: capital case, sentenced to death.
- The merits of the testing request are not checked.
- Not legal advice.
