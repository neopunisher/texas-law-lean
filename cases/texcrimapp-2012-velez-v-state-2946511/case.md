# Velez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,051 (direct appeal of a death sentence; not designated for publication)
- Decided: 13 June 2012
- CourtListener cluster: 2946511
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.CR.JuryChargeAndPunishment` (`accompliceHarm`),
  `TxLaw.Rules.PE.CapitalMurder`

## Facts (from the opinion)

On 31 October 2005 Angel Moreno, one day short of his first birthday, died of
blunt-force head trauma at home, where he lived with his mother Acela Moreno,
Velez and other children. Velez and Moreno were both indicted for capital
murder; Moreno pleaded guilty to injury to a child and testified against him.
No accomplice-witness instruction was given, and Velez did not object in a way
that preserved the error. Other evidence: the child showed no abuse before
Velez returned from Memphis and significant abuse in the thirteen days after;
Velez's statement put him in the home, admitted playing roughly with the child
and causing bruising, and that he was the one who found the child not
breathing; his behavior made a neighbor and responders suspicious.

## What the court decided

Guilt affirmed (punishment reversed on another point). Moreno was an accomplice
as a matter of law and the instruction should have been given:

> "Therefore, she was an accomplice as a matter of law, and the trial court
> should have instructed the jury to that effect."

The omission did not cause egregious harm, and the non-accomplice evidence was
enough to corroborate her.

> "While the non-accomplice testimony in this case is circumstantial, it is not
> so unconvincing as to render the State's case clearly and significantly less
> persuasive."

Results checked:

1. Moreno is an accomplice as a matter of law; the jury had to be so told.
2. The non-accomplice evidence tends to connect Velez, so art. 38.14 is met.
3. Presence alone would not be enough (stated by the court).
4. Rejected: the omitted instruction caused egregious harm.
5. On the jury's findings, the killing is capital murder (child under six).

## Formalization notes

- Governing date: the offense, 31 October 2005.
- `chargedSameOrLesser`: the fact that she was indicted for the same capital
  murder.
- Corroboration items: `presentNearScene` (in the home), `suspiciousConduct`,
  `ownAdmission` (rough play causing bruising). Calling that statement an
  incriminating admission is a judgment; claim 2 is also made without it.
- `accompliceHarm true true`: there was other evidence, and Moreno's plea deal
  gave the jury a reason to doubt her. The block then leaves the degree to the
  court (`none`), so claim 4 only shows the rules do not require egregious harm.
- Claim 5 takes the jury's finding that Velez caused the death intentionally or
  knowingly; identity, the disputed point, is not modelled. It tests only the
  age line of § 19.03(a)(8) then in force. `actorAge := 18` is a placeholder (the
  opinion gives no age; he was tried as an adult and sentenced to death).
- Not modelled: the other points of error, including the punishment-phase false
  testimony that reversed the death sentence, and the culpable-mental-state
  definitions in the charge (classifying the offense's elements would be the
  court's own conclusion).
- The other sampled record of this decision (cluster 2946510) is covered by
  this case.
