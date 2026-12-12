# Woodard v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 74,080
- Decided: 20 October 2004
- CourtListener cluster: 2936214
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`,
  `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01)

## Facts (from the opinion)

After a robbery and two killings on 12 February 2000, witnesses named Woodard.
While an arrest-warrant affidavit was being prepared, officers watching his
apartment building saw him walking nearby at a steady pace and arrested him
without a warrant; the warrant effort was dropped. No magistrate acted. Woodard
consented in writing to a search of apartment 414, where he lived with Andrea
Nero; she opened the door, said it was her apartment, and also signed the
consent. A box of ammunition was found. Later that day a lineup was videotaped.

## What the court held

The arrest was not authorized by art. 14.04 (nothing showed he was about to
escape), and the lineup videotape that followed it should not have been
admitted (the error was harmless; affirmed). The ammunition was admissible
because Nero's consent was enough.

> "We hold that the trial court erred in admitting State's Exhibit 4"

Results checked:

1. Art. 14.01 did not authorize the arrest.
2. The lineup videotape is excluded under art. 38.23.
3. The ammunition found on Nero's consent is not excluded.

## Formalization notes

- The arrest and lineup are dated 18 February 2000, the lineup date.
- `suspiciousPlaceOrEscaping := false`: he was walking at a steady pace. The
  State argued escape, so this field carries the court's reading of the facts;
  the block has no rule of its own for art. 14.04. What it computes is that the
  unlawful arrest, with no intervening event, taints the lineup.
- The search is a separate item justified by Nero's consent (`consent := true`);
  the validity of Woodard's own consent was held moot.
- Harmless error is not computed.
- The art. 14.01 claim is reported *stale* because other articles in that block
  have since been amended.
- Not legal advice.
