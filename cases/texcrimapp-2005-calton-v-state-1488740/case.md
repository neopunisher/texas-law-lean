# Calton v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: PD-441-04 (176 S.W.3d 231)
- Decided: 2 November 2005
- CourtListener cluster: 1488740
- Blocks: `TxLaw.Rules.PE.EvadingArrest`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Calton fled from police in his Corvette and drove into Lake Lewisville. The
indictment alleged evading arrest using a vehicle, a prior conviction for
evading arrest (paragraph two), and two further prior felony convictions as
habitual offender notices. No evidence of any prior was offered at guilt, and
the charge asked only whether he fled, using a vehicle, from a peace officer.
At punishment the jury found the paragraphs true and assessed 50 years.

## What the court held

Affirmed the court of appeals, which had reformed the judgment to a state jail
felony and remanded for a new punishment hearing:

> "The plain language of § 38.04 reveals that a prior conviction for evading
> arrest is an element of the offense of third-degree evading arrest. It,
> therefore, must be proved at the guilt phase of trial."

Calton's point was that a state jail felony, even with enhancements, carries at
most 20 years, so 50 years was illegal.

Results checked:

1. With a vehicle and a prior evading conviction, evading is third degree.
2. On what the jury found at guilt (vehicle, no prior), it is a state jail felony.
3. That state jail felony, with two prior felonies, is punished as second degree
   (at most 20 years), so 50 years is out of range.
4. As a third degree felony with the same priors, the habitual range (25 to 99
   years or life) would have allowed 50 years: the State's side of what turned on
   the question.

## Formalization notes

- **Offense date.** Not stated. 1 June 2002 stands in. The quoted text of
  § 38.04(b) (with serious bodily injury) and the former § 12.42 give the same
  result for any offense from September 2001 to August 2007.
- **Element or enhancement** is a question of the stage of proof that no block
  computes. `found` is what the guilt charge asked the jury (a vehicle, nothing
  about a prior); the grade and punishment rules are tested on it.
- **The two habitual priors.** Their dates, grades and offenses are not given.
  They are taken as two felonies, the second committed after the first became
  final (the sequence a habitual notice alleges); the days are stand-ins. The
  prior evading conviction is not counted as one of them.
- `TxLaw.Rules.PE.EvadingArrest` has no dated version: its claims read today's
  text. The first printed (b) has the structure the opinion quotes; the second
  would make a first vehicle flight third degree, a 2011 change.
- Not legal advice.
