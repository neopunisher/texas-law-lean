# Leza v. State

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,157
- Decided: 12 October 2011
- CourtListener cluster: 2944348
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.22)

## Facts (from the opinion)

Leza and his girlfriend were arrested on traffic warrants within 48 hours of a
robbery-murder committed on 4 April 2007, and questioned at the San Antonio
police homicide office. He was read his warnings, signed a form showing he
understood them, and answered questions on video; he was not told at the start
that the subject was the murder. He said he had just used heroin. He later
admitted cutting the victim's throat. The officers testified that he did not
seem intoxicated, and the trial court denied the motion to suppress.

## What the court decided

The waiver was voluntary, knowing and intelligent under *Miranda* and art.
38.22. Not naming the subject of the questioning did not matter. No express
waiver on the recording was needed (the complaint was also not preserved):

> waiver of Article 38.22 rights "may be inferred from actions and words of the
> person interrogated."

Conviction and death sentence affirmed.

Results checked:

1. The recorded oral statement was admissible.
2. Waiver may be inferred from answering after understood warnings.

## Formalization notes

- Governing date: the statement. The opinion gives only "within forty-eight
  hours" of 4 April 2007; 5 April is used.
- `understood := true` is the trial court's finding on conflicting evidence
  about heroin. The block takes it as given, so the heroin and "not told the
  subject" rulings are not tested. The block has no field for the latter.
- `expresslyWaived := false` is the case appellant argued; the signed form
  shows understanding, not waiver.
- The recording is taken to meet § 3(a)(3)-(5) (none was contested), and the
  warnings to be the full set (appellant did not dispute their functional
  equivalence).
- Not modelled: the jury-unanimity ruling on principal and party theories
  (point five), which the parties block does not compute; the punishment-phase
  and constitutional points.
