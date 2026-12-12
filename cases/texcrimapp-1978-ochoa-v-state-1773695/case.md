# Ochoa v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 55669
- Decided: 8 November 1978 (573 S.W.2d 796); rehearing denied
- CourtListener cluster: 1773695
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (*Miranda*, invocation, former art. 38.22)

## Facts (from the opinion)

Appellant was arrested at about 11:30 p.m. on 11 July 1976 for shooting a police
officer, given *Miranda* warnings, handcuffed, jailed, and warned again by a
justice of the peace, signing a paper that he understood. At about 3:30 a.m. the
sheriff warned him again. He said, as the sheriff recalled, that he "probably
ought to talk to a lawyer" or did not want to sign anything until he had, then
that he would talk but not sign. The sheriff did not get a lawyer, gave him
coffee and cigarettes, talked of family and horses for 30 to 45 minutes, and
then of the killing. At 6:20 a.m. appellant signed a statement the sheriff
prepared and read to him. The trial court found it voluntary with a waiver.

## What the court held

His remarks were enough to invoke the right to counsel; questioning had to stop,
and the State did not show a waiver. The confession was inadmissible. Reversed
(one judge dissenting on waiver by testimony).

> "We hold that appellant's statements to Adams concerning an attorney were
> sufficient to invoke his right to counsel."

Results checked:

1. Continuing to question him after the remarks was a violation.
2. The confession was inadmissible.

## Formalization notes

- Governing date: the statement, 12 July 1976 (signed 6:20 a.m.).
- `invocation := .lawyerEquivocal`: "probably ought to talk to a lawyer" is the
  block's own example of an equivocal remark.
- `writing.showsWaiver := true`: the opinion does not describe the form.

## Analysis: both claims fail

The block raises no `invocation` bar and no other: an equivocal remark
invokes nothing (*Davis v. United States*, 512 U.S. 452 (1994); *Dinkins v.
State*, 894 S.W.2d 330). In 1978 the court read *Miranda*'s "in any manner"
literally, and that was the Texas rule for this statement. The court was right
under the law of its day; the block applies a later rule to all dates. The fault
is in the block: `invocationViolated` needs a day, as `mirandaViolated` has (see
also *Elliott v. State*, 1969, where the undated rule errs the other way).

## Block change since the analysis above (December 2026)

Invocation is now dated. Before *Davis v. United States* (24 June 1994) an
equivocal mention of counsel counts, so both claims hold. See the block's open
question `equivocalBeforeDavis`.
