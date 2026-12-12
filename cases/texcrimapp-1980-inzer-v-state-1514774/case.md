# Inzer v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 July 1980
- CourtListener cluster: 1514774
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.15)

## Facts (from the opinion)

Officers stopping appellant for a traffic violation near Hallsville found a
machete. He testified that he was taking it home from his father's house, after
his father had borrowed it, by his usual route. He submitted a requested
instruction to acquit if he was carrying it directly home after lending it, and
objected when it was refused. Conviction for carrying an illegal knife.

## What the court held

Reversed and remanded. Carrying a weapon home is a recognized case-law defense,
and his testimony raised it:

> "Appellant was entitled to the submission of this defense."

Results checked:

1. Refusing the requested instruction was error.
2. The trial court's refusal is rejected.

## Formalization notes

- `requested := true`: he submitted the instruction and objected.
- `raisedByEvidence := true`: his own testimony states each part of the defense.
  That the law recognizes the defense at all is the court's holding and is not
  tested; the block has no list of defenses.
- The offense of carrying a machete and the defense itself are not modelled by
  any block (`PE.UnlawfulCarryingWeapons` is the 2021 text).
- The court did not analyse preservation or harm, so `reversal` is not claimed.
- The trial date is not in the opinion; 1 January 1977 is assumed.
- Not legal advice.

## Analysis

Both claims hold. They are marked stale because other articles in the block's
heading (37.07 among them) were amended after the assumed date.
