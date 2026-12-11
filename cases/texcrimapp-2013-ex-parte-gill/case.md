# Ex parte Gill

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0596-13 & PD-0624-13 (Ex parte Charlie J. Gill; Ex parte Tommy John Gill)
- Decided: 20 November 2013 (413 S.W.3d 425)
- CourtListener cluster: 2947415
- Block: `TxLaw.Rules.CR.ReleaseBecauseOfDelay`

## Facts (from the opinion)

Tommy and Charlie Gill were arrested for the murder of Ryan Dockens on
1 September 2012 and held in custody; bail was reduced from $1,000,000 to
$50,000, which neither (both indigent) could make. In January 2013, "over
ninety days after their arrest", they sought release under art. 17.151. At
the 3 January 2013 hearing "neither was charged by indictment, and the State
conceded that it was not ready to proceed to trial." The judge denied relief,
implicitly on their criminal histories (community-safety concerns under
art. 17.15); the Beaumont court of appeals affirmed.

## What the court decided

Reversed. Art. 17.151 is mandatory once the State is not ready within the
period; the judge may not deny release for reasons outside the article:

> "In failing to comply with article 17.151 and order Appellants' release on a
> personal bond or reduce Appellants' bail to an amount they can make, the
> judge abused his discretion."

Results checked:

1. Release owed.
2. Either form of release (personal bond or reduced bail) is available.
3. The lower courts' result (no release owed): should fail.

## Formalization notes

- Governing date: the hearing, 3 January 2013 (art. 17.151 was amended in 2017
  and 2025; the checker lists them).
- `accusation := .felony` (murder). `day`: 1 September 2012 to 3 January 2013,
  124 days. `readyOn := none` (State conceded not ready).
- Nothing in the opinion engages Sec. 2 (no other sentence, accusation,
  incompetence, violation of a previous release, or civil commitment). The
  2017 Sec. 2(4) exclusion for detention on violation of safety-related
  release conditions did not exist in 2013 and its facts are absent anyway.
- The court's point—that art. 17.15 safety factors cannot defeat release—is
  built into the block, which has no field for them.

## Analysis

The court's claims hold and the lower courts' claim fails. They are marked
stale because art. 17.151 was amended by S.B. 1610 (2025) after the hearing
(the checker lists only that act; the 2017 addition of Sec. 2(4), S.B. 1849,
is not in its list). Neither amendment bears on a felony detainee held 124
days with the State unready and no Sec. 2 circumstance, so the current text
gives the court's result.
