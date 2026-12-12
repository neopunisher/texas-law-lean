# Menefee v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1530-08
- Decided: 1 July 2009 (287 S.W.3d 9)
- CourtListener cluster: 1489720
- Same opinion at clusters 2941784 and 2941789
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers` (art. 1.15),
  `TxLaw.Rules.HS.ControlledSubstanceDelivery` (§ 481.112),
  `TxLaw.Rules.PE.RepeatFelonyOffenders` (§ 12.42(c)(1))

## Facts (from the opinion)

Menefee pleaded guilty, in an open plea to the court, to possession of cocaine
with intent to deliver, one gram or more but less than four grams. He pleaded
true to two enhancements: the offense was within a thousand feet of an
institution of higher learning, and he had one previous felony conviction
(possession of a controlled substance).

His written stipulation of evidence admitted that he "did then and there with
intent to deliver, a controlled substance, namely, cocaine, in an amount of one
(1) gram or more but less than four (4) grams": the word "possess" was missing.
In the plea colloquy he agreed he understood the range of punishment, and,
asked how he pleaded to the charge in the indictment, answered "Guilty, Your
Honor."

## What the court decided

The Twelfth Court of Appeals held that the colloquy supplied the missing element
of possession. The CCA reversed: answering "guilty" is entering the plea, not a
judicial confession, so it is not evidence under art. 1.15. The case was
remanded for the other issues.

> "he was merely entering his plea, not confessing to the truth and correctness
> of the indictment or otherwise providing substance to the plea."

Results checked:

1. The evidence does not satisfy art. 1.15; the one element not shown is
   possession.
2. Rejected (court of appeals): the colloquy made up the missing element.
3. Possession with intent to deliver one to four grams of cocaine is a second
   degree felony.
4. With the school-zone allegation making it first degree and one previous
   felony, the range is that of an enhanced first degree felony (15 to 99 years
   or life).

## Formalization notes

- Dates. The opinion states neither the offense date nor the plea date. The
  court of appeals cause number (12-07-00001-CR) puts the judgment about 2006.
  1 June 2006 stands in for the plea and 1 January 2006 for the offense. Nothing
  here turns on the day: art. 1.15's treatment of a written stipulation and of a
  plea, the ladder of § 481.112(c), and § 12.42(c)(1) read the same for any date
  from 1997 to 2009.
- Elements: "possession", "intent to deliver", "cocaine", "one to four grams",
  as the indictment alleged them.
- The stipulation covers all but "possession". Its formalities (waiver, court
  approval, filing) are not in dispute and are taken as met.
- The answer "Guilty, Your Honor" is entered as `.pleaItself`, covering every
  element of the indictment. So the claim tests that the block refuses to count
  it. **This classification is the judgment the CCA made** (the court of appeals
  and the dissent read the colloquy otherwise); the block does not compute
  whether a sworn answer is a confession or only the plea. What is tested is
  that a plea counts for nothing and the stipulation alone is short one element.
- The block is not independent of this case: its docstrings and one of its
  examples cite *Menefee*.
- § 481.134 (drug-free zones) is not modelled. The first degree category that
  the school-zone allegation gives is entered as a fact (`grade := .first`) for
  the § 12.42(c)(1) claim; the claim tests only the range that follows.
- 2 grams stands for "one gram or more but less than four"; the second claim
  also checks both ends of the band.
- The 56-year sentence is within the range; no block computes whether a sentence
  is within it, and nothing turned on it.
