# Wehrenberg v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1702-12, PD-1703-12
- Decided: 11 December 2013 (416 S.W.3d 458)
- CourtListener cluster: 2947299
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

After about thirty days of surveillance, officers were told by a confidential
informant that the occupants of a house were about to make methamphetamine. At
about 12:30 a.m. they entered without a warrant or consent, detained the people
inside and saw that nothing was being cooked. Investigators then prepared an
affidavit that relied only on the informant and did not mention the entry. A
magistrate signed a warrant at 1:50 a.m., and the search found methamphetamine
and implements. The trial court suppressed what came from the initial entry but
not what was seized under the warrant.

## What the court decided

The court of appeals held that Texas has no independent source doctrine. The
CCA reversed and remanded:

> "We, therefore, hold that the court of appeals erred by holding that the
> independent source doctrine is inapplicable in Texas."

## Formalization notes

- The search date is not in the opinion. 1 January 2010 stands in; any date from
  1 September 1987 gives the same results.
- `independentSource := true` encodes the trial court's finding that the warrant
  owed nothing to the entry (the court of appeals agreed the affidavit came from
  facts known before it). The CCA did not review that finding; it left it to the
  court of appeals on remand. What is tested is the legal holding: given an
  independent source, art. 38.23 does not exclude.
- `underWarrant` is the entry record with the independent source added, with no
  warrant value, so that the doctrine and not the warrant's validity decides the
  claim. Whether the affidavit showed probable cause (the dissent says it did
  not) is not decided by the majority and not modelled here.
- `emergency` is false because the trial court found no exigent circumstances.
- Not legal advice.
