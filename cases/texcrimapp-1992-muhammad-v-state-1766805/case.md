# Muhammad v. State

- Court: Court of Criminal Appeals of Texas (en banc); opinion by McCormick, P.J.
- Decided: 6 May 1992
- CourtListener cluster: 1766805
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.07, § 4)

## Facts (from the opinion)

Convicted by a jury of aggravated robbery; one enhancement paragraph found true;
50 years. Tried on 16 May 1990. Over objection the jury was given the parole
instruction of art. 37.07, § 4(a), verbatim.

## What the court held

The instruction, given after § 4 was re-enacted under the 1989 amendment to art.
IV, § 11(a), violated neither the Texas due course of law clause (*Oakley*) nor
federal due process. Affirmed. Baird, J., dissented.

> "the trial court properly instructed the jury in appellant's case on the effect and operation of the parole law, pursuant to Article 37.07, Section 4(a), as amended"

Result checked: the § 4(a) instruction was owed at this trial.

## Formalization notes

- Governing date: the trial. The offense date is not given; 1 January 1990
  stands in (it matters only for organized crime under § 4(a)).
- `listed42A054 := true` stands for former art. 42.12, § 3g(a)(1) (aggravated
  robbery), as the statute quoted in footnote 1 refers to it.
- Not modelled: the constitutional challenges as such. The block records only
  that no instruction was lawful before 7 November 1989.

## A gap seen

The claim holds only as "the § 4(a) instruction was owed". The block's value for
it, `.halfOrThirty`, is the current fraction (half the sentence or 30 years).
The § 4(a) text the opinion quotes in footnote 1, the one given here, says "one-fourth
of the sentence imposed or 15 years, whichever is less". So for a 1990 trial the
block names the right subsection with the wrong fraction; `paroleText` has no
dated version for that change.

Not legal advice.

## Update: block revised

`paroleText` now dates § 4(a): for offenses before 1 September 1993 it gives `.quarterOrFifteenNoCredit` (S.B. 1067 §§ 5.02, 5.09), the fraction the opinion quotes. The gap described above is closed.
