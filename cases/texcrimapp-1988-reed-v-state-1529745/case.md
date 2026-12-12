# Reed v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 20 January 1988 (Onion, P.J.)
- CourtListener cluster: 1529745
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Murder of Reed's wife about 20 May 1978. Howard Hill, who pleaded guilty to
the murder, testified that Reed killed her and staged a burglary. Other
evidence: Reed was having an affair and had told a co-worker he would get rid
of his wife if he could get away with it; by his own statements he was in the
house at the time; his account of being knocked unconscious did not fit the
times or the doctor's findings and changed; he knew of a cut in a screen that
did not look like a point of entry; he identified the body from where its face
could not be seen.

## What the court held

Affirmed: the combined weight of the other evidence tends to connect Reed with
the murder.

> "we conclude that the combined cumulative weight of the incriminating evidence furnished by the non-accomplice testimony tends to connect the appellant with the commission of the offense"

Result checked: the conviction may rest on Hill's testimony.

## Formalization notes

- Hill: pleaded guilty to the same murder (`chargedSameOrLesser`).
- Items: Reed's presence in the house (his own account) is `presentNearScene`;
  the inconsistent account and his knowledge of the body and screen are
  `suspiciousConduct`; the affair and the remark are `motiveOrOpportunity`
  (the court treats the affair so). The remark was not listed as
  `ownAdmission`, since it was made before the offense; the result does not
  need it.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings.

Not legal advice.
