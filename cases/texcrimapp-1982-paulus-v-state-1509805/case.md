# Paulus v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 28 October 1981 (panel); on rehearing en banc 26 May 1982 (633 S.W.2d 827)
- CourtListener cluster: 1509805
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Lilla Paulus was convicted as an accomplice (accessory before the fact) to the
murder of John Hill on 24 September 1972. Marcia McKittrick, convicted for her
part, testified that Paulus found her and Vandiver for the job. Other evidence:
McKittrick had lived at Paulus's house and had a key; Paulus knew Ash Robinson,
who had a motive; calls from Paulus's home went to Vandiver's sister's house and
to airlines and a Las Vegas hotel while the Hills were travelling; a slip in
her house carried, in her handwriting, the arrival times of flights from Las
Vegas for the day of the murder; her purse held Robinson's unlisted number and
a check on which was written a message naming him. She was not at the scene.

## What the court held

The panel held the corroboration insufficient and ordered an acquittal. On
rehearing the en banc court adopted the panel dissent and affirmed: the
independent evidence, taken together, tends to connect her with the murder.

> "The majority of the court sitting en banc on rehearing now finds the evidence sufficient to sustain the conviction."

Result checked: the conviction may rest on McKittrick's testimony.

## Formalization notes

- McKittrick: a principal, convicted (`chargedSameOrLesser`).
- Items. Living at the house is `associationOnly`; Robinson's motive and the
  number and check showing she knew him are `motiveOrOpportunity`; the calls
  and the handwritten flight times are `suspiciousConduct`, the nearest
  category; the killing is `offenseOccurred`.
- The consent search of her home, upheld on rehearing, turns on whether consent
  was voluntary, which the block takes as a fact. It is not tested.

## Analysis: the claim fails (a real finding)

`tendsToConnect` needs a direct link (eyewitness, physical trace, fruits or
weapon, own admission) or presence near the offense with suspicious conduct.
Someone who solicits a killing and stays away can never meet the second branch,
and the court's "combined and cumulative weight" of circumstances such as
telephone calls and a handwritten note of the victim's flights has no item. The
statute says only "other evidence tending to connect the defendant with the
offense committed", so the court is within the text and the block's reduction
is too narrow here. If the handwritten slip were forced into `physicalTrace`
("fingerprint, DNA, ballistics or the like") the claim would hold; that
category was not used because the slip was not a trace left in the crime.
Suggested change, for the block's author: an item for documentary or
communication evidence tying the accused to the planning of the offense.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings. The 1 failing claim above is therefore listed by the
checker as "stale, fails"; the disagreement does not depend on any later
amendment.

Not legal advice.

## Block change since the analysis above (December 2026)

The block has a new item, `tiedToPreparation`, for the accused's own calls and
writings that concern the arranging of the offense or the victim's movements.
The calls and the handwritten flight times are entered as that, and the claim
holds. The panel read the same items as innocent; the item records what they
concern, and whether they tend to connect is what the court divided on.
