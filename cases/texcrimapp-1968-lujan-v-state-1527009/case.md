# Lujan v. State

- Court: Court of Criminal Appeals of Texas, No. 411249 (428 S.W.2d 336)
- Decided: 29 May 1968
- CourtListener cluster: 1527009
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Lujan's probation was revoked for stealing a television set on 23 August 1967.
Witnesses identified him at a lineup in August 1967 and again in court. He
argued that he had been illegally arrested (on a conclusory complaint) and that
the in-court identification, based in part on the lineup, was tainted. The
arrest warrant he offered was executed on 21 September 1967, after the lineup.
There was no claim that the lineup was unfair or that he lacked counsel.

## What the court decided

Affirmed. The complaint supported the warrant; the lineup was held before that
arrest; and, assuming he was identified while under an illegal arrest, that fact
alone did not make the in-court identification inadmissible.

> "Assuming, however, that appellant was identified in a lineup while under illegal arrest, we are aware of no authority holding that such fact alone would render the in-court identification by the same witnesses, based in part thereon, inadmissible."

Results checked:

1. The in-court identification is admissible even assuming the lineup was held
   during an illegal arrest.

## Formalization notes

- Governing date: the lineup, August 1967; 25 August stands in.
- The claim takes the court's assumption as fact: an arrest with no lawful
  ground, and testimony resting in part on the lineup held during it
  (`act := .arrest`, nothing justifying, `independentSource := false`).
- Not claimed: that the complaint was sufficient (whether it "states facts" is
  the very point in dispute, and `Warrant.statesFacts` takes the answer as
  input); and the timing ground (nothing is known of the August arrest).
- Two judges concurred only in the result, on the timing ground.

## Analysis

The claim fails: the block excludes. `excludedOn` treats anything obtained
during an unlawful arrest as its fruit unless an intervening event or an
independent source breaks the taint. It has no rule for a witness's in-court
identification, which courts do not suppress merely because the accused's
arrest was illegal (*Lujan*; see also *United States v. Crews*, 445 U.S. 463
(1980), from background knowledge, not read for this file). This is a gap in
the **block**: art. 38.23's words do not say what is "obtained" in violation.

## Block change since the analysis above (December 2026)

`Evidence` now has `inCourtIdentification`: an unlawful arrest alone does not
reach a witness's identification at trial. The claim holds.
