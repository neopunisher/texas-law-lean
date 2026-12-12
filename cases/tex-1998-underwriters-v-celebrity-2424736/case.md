# Certain Underwriters at Lloyd's of London v. Celebrity, Inc.

- Court: Supreme Court of Texas (per curiam)
- Date: 24 September 1998
- CourtListener cluster: 2424736

## Facts (from the opinion)

- Celebrity sued its insurers. The trial court denied their motion to compel
  arbitration; they appealed under Civ. Prac. & Rem. Code § 171.098, and the
  court of appeals affirmed, with no dissent.
- They claimed a conflict with *Gaulden v. Johnson* and with the policy
  favoring arbitration.

## What the court held

The Arbitration Act grants no jurisdiction over such an interlocutory appeal
without a dissent or conflict, and there was neither. Writ dismissed.

> "we hold that we do not have jurisdiction over appeals under the Texas Arbitration Act in the absence of either a dissent in the court of appeals or the court of appeals holding differently than a prior decision of another court of appeals or this Court."

Results checked:

1. The order is not one appealable under § 51.014(a).
2. The court of appeals' judgment was final.
3. The Supreme Court had no jurisdiction.

## Formalization notes

- Block: `CP.AppellateJurisdiction`.
- The suit and signing days are not in the opinion; 1 June 1995 and 1 June 1996
  are placeholders (the court of appeals decided in 1997).
- `anotherStatuteGrants := false` is left at its default: the block cannot read
  § 171.098, and the court's reading of it (no grant) is not tested.
- What is tested: the finality of interlocutory appeals reaches appeals allowed
  by other statutes too. `wouldOverrule := false` is the court's finding on
  *Gaulden*.
- Not modelled: § 171.098; arbitrability.

## Analysis

All claims agree with the block.
