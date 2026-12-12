# Glover v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0514-24
- Decided: 16 April 2025
- CourtListener cluster: 10381419
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

About 6 a.m. on 10 January 2022 Glover filled a soft-side cooler in a Buc-ee's
with cigarette packs and other items and left without paying for them or the
cooler. An employee, Parks, followed him out, asked for the goods back and
grabbed the cooler. While they struggled Glover pulled a folding pocketknife
(blade two to three inches) from his pocket, and, keeping it close to him, cut
the cooler strap. He did not swing or point it at Parks. Parks, afraid of the
knife, let go and backed away. The jury convicted of aggravated robbery: use or
exhibition of a deadly weapon while, in the course of theft, intentionally or
knowingly threatening or placing Parks in fear (§§ 29.02(a)(2), 29.03(a)(2)).

## What the court held

The Fifth Court of Appeals held the evidence insufficient that the knife was a
deadly weapon and reformed the judgment to robbery. The CCA reversed: a
rational jury could find the knife capable of causing serious bodily injury in
its intended use, and that Glover used or exhibited it.

> "The court of appeals erred to conclude that the evidence was insufficient to
> prove the aggravating element of Appellant’s conviction for aggravated
> robbery."

Results checked:

1. Robbery by threat or fear under § 29.02(a)(2), in immediate flight.
2. The knife was "used or exhibited".
3. With the jury's deadly-weapon finding, first degree aggravated robbery.
4. Rejected: the reformed judgment (second degree robbery).

## Formalization notes

- Governing date: the offense, 10 January 2022.
- **The main disputed point is not tested.** Whether the knife "in the manner of
  its use or intended use is capable of causing death or serious bodily injury"
  is the field `capableAsUsed`, a jury finding. It is taken from the jury as the
  court upheld it, so claims 3 and 4 test only the rest: robbery, use or
  exhibition, and the step from those to first degree.
- `timing := .immediateFlight` (he had left the store).
- `shown`: he pulled the knife out. `wielded`: he applied it to the strap (not to
  Parks). `spokenOf := false`.
- `threatened` and `putInFear` true; `threatMental := .intentional` (the jury
  found intentionally or knowingly).
- No bodily injury alleged.
- Enhancements and the life sentence are not modelled.
