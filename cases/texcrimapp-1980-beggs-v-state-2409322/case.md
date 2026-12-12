# Beggs v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 April 1980
- CourtListener cluster: 2409322
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Beggs and her step-daughter were charged with burning Beggs's granddaughter in
hot bathwater (injury to a child, § 22.04). Beggs admitted helping to give the
bath as a punishment. She testified that the step-daughter had drawn the water
before she came in, that she did not know it was hot enough to injure, and that
she thought the child was being given a normal bath. The trial court gave an
abstract instruction on mistake of fact, overruling her objection that it did
not apply the law to the facts and refusing her requested charge. The State
argued she was due no instruction at all, because § 22.04 punishes intentionally
"engag[ing] in conduct that causes serious bodily injury".

## What the court held

"We hold that, notwithstanding the phrase “engages in conduct that,” Section
22.04 is focussed on the result of the suspect’s conduct." Her testimony that
she believed the water was at a normal temperature was enough to entitle her to
a mistake-of-fact instruction, and the refusal to apply it to the facts was
reversible error. Reversed and remanded.

Results checked:

1. On her account she had neither intent nor knowledge as to the injury.
2. Her deliberately giving the bath would satisfy a nature-of-conduct reading
   (the State's), which the court rejected.
3. She was entitled, on request, to an instruction on mistake of fact.

## Formalization notes

- Governing date: the offense date is not stated; 1 January 1978 is a stand-in.
  No rule used is dated, so
  the checker marks the claims stale (it cites later amendments to § 15.01 and
  art. 37.07, neither of which these claims use).
- **What is input, not computed:** that § 22.04 is a result offense (the
  element the mental state goes to). The block does not say which conduct
  elements an offense has. The test is only of what follows: a belief that the
  bath was normal leaves no intent or knowledge as to injury, so the matter is
  raised, and a requested defensive instruction is then due.
- `aboutInjury` is empty: taking her testimony as true, she neither desired the
  injury nor was aware it was reasonably certain. `aboutBathing` is what she
  admitted about the act itself.
- § 8.02(a) is not itself computed for non-homicide offenses
  (`PE.SelfDefense`'s mistake rules are about homicides);
  `raisedByEvidence` is filled with the computed negation of § 6.03 knowledge.
- Not modelled: the reversible-error holding for a charge that states the law
  abstractly and does not apply it to the facts (decided before *Almanza*).
- Not legal advice.
