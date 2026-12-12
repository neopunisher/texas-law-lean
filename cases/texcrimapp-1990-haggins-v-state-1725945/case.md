# Haggins v. State

- Court: Court of Criminal Appeals of Texas (per curiam)
- Docket: petition from No. 05-88-005-3-CR (Tex. App., Dallas)
- Decided: 21 March 1990
- CourtListener cluster: 1725945
- Block: `TxLaw.Rules.PE.CulpabilityAndParties`

## Facts (from the opinion)

Haggins was convicted of injury to a child (§ 22.04) and sentenced to life. His
three-month-old daughter received a fatal blow to the head while he was
babysitting her and his four-year-old stepson; he said the boy may have caused
her fall. He asked that the definitions of the culpable mental states be limited
to the result of his conduct. The trial court instead quoted § 6.03(a) and (b)
in full, so the jury could convict on intent or knowledge as to the nature of
the conduct or knowledge that circumstances existed.

## What the court decided

The Fifth Court of Appeals found no error. The Court of Criminal Appeals
reversed and remanded for a harm analysis.

> "Because injury to a child is a result-oriented crime, the appellant was
> entitled to a definition in the jury charge which is limited to the kind of
> mental state which the injury to a child statute criminalizes."

Results checked:

1. The requested definitions (result only) were proper.
2. Quoting § 6.03(a) and (b) in full was error (court of appeals rejected).
3. Knowingly as to circumstances did not belong.
4. Awareness that circumstances exist is not knowledge as to the result.

## Formalization notes

- The day of the offense is not in the opinion. The decision date stands as the
  governing date; § 6.03 has read the same since 1974.
- `injuryToChild := [.result]` is the characterization of the offense the court
  took from its earlier cases (*Alvarado*, *Beggs*), not its ruling in this
  case. The block says the case must supply the offense's conduct elements, so
  the tests of the charge are only as strong as that input: what the block adds
  is which definitions § 6.03 has for that element (`chargeDefinitionProper`).
- "Quoted in full § 6.03(a) and (b)" is expanded into the five pairs of mental
  state and element those subsections define.
- Not modelled: harm under *Almanza*, and who caused the fall.

## Analysis

The rules agree with the court. The report marks the claims stale only because
the block's heading includes § 15.01 (amended 1994), which these claims do not
use.

Not legal advice.
