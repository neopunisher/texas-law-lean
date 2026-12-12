# Carrillo v. State

- Court: Court of Criminal Appeals of Texas (Panel No. 3)
- Decided: 19 December 1979 (591 S.W.2d 876)
- CourtListener cluster: 1792935
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Theft of school district postage, 4 May 1972, for Carrillo's state senate
campaign mail. Rodolfo Couling, the district tax assessor-collector, agreed to
provide the postage and ran the envelopes through the district's meter. Ruben
Chapa, employed by Carrillo, testified that Carrillo gave him a box of stuffed
envelopes to take to Couling, who would "know what to do with them", and that
he watched them metered; nothing showed he knew the use was unauthorized. Brian
Taylor, superintendent of another district, testified that Carrillo told him
the Benavides district was providing similar help; Taylor took no part in that
theft, though he took his own district's stamps for the campaign.

## What the court held

Affirmed on the accomplice points. Couling was charged to the jury as an
accomplice; Chapa's status was properly left to the jury; neither Chapa nor
Taylor was an accomplice as a matter of law; their testimony corroborates
Couling.

> "We hold that the testimony of Chapa and Taylor is sufficient to corroborate Couling with regard to appellant's involvement in the charged offense."

Results checked: the three points above on Chapa, Taylor and corroboration.

## Formalization notes

- Couling: agreed and ran the meter (`affirmativeAct`, `sharedIntent`).
- Chapa: delivered the envelopes (`affirmativeAct`); no evidence he knew
  (`sharedIntent := false`). The block then gives `notAccomplice`, so no jury
  submission. The court held only that submitting the question was not error,
  which does not say a charge was required, so no claim is made that the block
  should submit it.
- Taylor: knew, did nothing in this theft (`onlyPresentKnewOrHelpedAfter`).
- Items: Chapa's account of Carrillo sending the envelopes is `eyewitness` (a
  non-accomplice putting him in the commission of the offense); Carrillo's
  statement to Taylor is `ownAdmission`.
- The court's law-of-principals holding under the 1925 Penal Code is not
  modelled by this block.

## Stale marks

The checker marks 3 of 3 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings.

Not legal advice.
