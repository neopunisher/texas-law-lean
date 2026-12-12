# Contreras v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0490-09
- Decided: 9 June 2010
- CourtListener cluster: 2943418
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.CR.StatementsAndSuppression`,
  `TxLaw.Rules.CR.JuryChargeAndPunishment`, `TxLaw.Rules.PE.CapitalMurder`

## Facts (from the opinion)

On 28 November 2003 Contreras was alone at home with his niece Jazmine, 22
months old, who was later found dead of severe injuries. He was acquitted of
capital murder and convicted of felony murder (§ 19.02(b)(3)), the underlying
felony being injury to a child causing bodily injury, submitted in the
alternative as intentional, knowing, reckless or criminally negligent. At trial
he testified that detectives, among other things, threatened to arrest his wife
if he did not confess (the detective denied it), and that he had had little
sleep. The police had no probable cause to arrest the wife. The trial court
refused his requested art. 38.23 instruction; a general art. 38.22 voluntariness
instruction was given.

## What the court held

On the threat: "We conclude that the evidence did raise a fact issue regarding
whether a threat to arrest and prosecute his wife rendered appellant’s
confession involuntary under due process." Lack of sleep, by itself and not the
product of police misconduct, raised none. On unanimity: the underlying felony
need not supply a culpable mental state (*Lomax*), and "Proof of one of the
four culpable mental states recognized in Chapter 6 of the Penal Code
necessarily suffices to prove any lesser culpable mental state recognized in
that chapter." Reversed and remanded for a harm analysis. Womack, J.,
concurred.

Results checked:

1. An art. 38.23 instruction was due on the threat.
2. None was due on lack of sleep.
3. Each higher mental state proves criminal negligence, so negligent injury to a
   child is included in the other three.
4. § 19.02(b)(3) needs no culpable mental state; the offense is first degree murder.

## Formalization notes

- Governing date: 28 November 2003.
- Claims 1 and 2 are thin: the block's art. 38.23 rule is "the statement was
  before the jury and the evidence raised police force, threat or promise". That
  the threat evidence was affirmatively contested, and that the lack of sleep
  was not the police's doing, are how the two `JuryIssue` values are filled.
- Jury unanimity itself (that the alternative mental states did not violate it,
  and that "moral equivalence" is not required) is not modelled.
- `age := 1` (22 months). `actorAge := 25` is a stand-in; no result turns on it.
- Not modelled: harm analysis; the Miranda and counsel-request parts of the
  requested instruction.
- Not legal advice.
