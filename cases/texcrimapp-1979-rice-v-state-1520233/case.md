# Rice v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 21 March 1979; on rehearing 17 October 1979 (587 S.W.2d 689)
- CourtListener cluster: 1520233
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Aggravated robbery of a home on 24 March 1976. Rucker, Bishop and Caldwell
testified as accomplices. Other witnesses: Rice made a long-distance call at a
cafe near the robbers' trailer the evening before ("Everything is lovely. Made
contact."); he was with them while radios were being put in the white van, a
stolen van later used in the robbery; he left the trailer with them shortly
before the robbery, returned with them shortly after, and was there when bags
of loot were carried in. Rucker was one of the men who entered the house with a
pistol.

## What the court held

On original submission a panel held this mere presence and ordered an
acquittal. On rehearing that was withdrawn and the judgment affirmed.

> "We hold that the presence of appellant with the accomplices before and after the robbery, coupled with the other cited circumstances, is sufficient to corroborate the testimony of the accomplices."

Result checked: corroboration sufficient (the rehearing opinion governs).

## Formalization notes

- Rucker: entered with a pistol (`affirmativeAct`, `sharedIntent`).
- Items: leaving and returning with the robbers around the time of the offense
  is `withAccompliceNearOffense`; the call and the radio work on the stolen van
  are `suspiciousConduct` (the court calls the call "highly suspicious"; the
  panel thought the conduct not incriminating). The proof of the robbery is
  `offenseOccurred`.
- The loot was found in another man's trailer, so it is not `fruitsOrWeapon`.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings.

Not legal advice.
