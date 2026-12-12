# Wehrenberg v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1702-12, PD-1703-12
- Decided: 11 December 2013
- CourtListener cluster: 2947300
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

After weeks of watching a Parker County house, officers were told by a
confidential informant that the occupants were about to make methamphetamine.
Around 12:30 a.m. they entered without a warrant or consent, held the people
outside and swept the house. They then applied for a search warrant on an
affidavit that relied only on the informant's information and did not mention
the entry. The magistrate signed it at 1:50 a.m. and the search found
methamphetamine and equipment.

## What the court decided

The trial court suppressed what came from the entry but not what was seized
under the warrant. The court of appeals held that the federal independent
source doctrine is not part of Texas law. The Court of Criminal Appeals
reversed: the doctrine is consistent with art. 38.23, and it remanded.

> "we conclude that the court of appeals erred by rejecting that doctrine as a
> basis for upholding the trial court's suppression ruling."

Results checked:

1. What was obtained by the warrantless entry alone is excluded.
2. Evidence also obtained from an independent lawful source is not excluded.
3. Rejected (court of appeals): art. 38.23 excludes it despite the independent
   source.

## Formalization notes

- Governing date: the opinion does not give the day of the search; 1 January
  2010 is assumed. Art. 38.23 did not change in the period.
- `laterSeizure` leaves the warrant out on purpose. With a valid warrant in the
  facts, the block would admit the evidence because there is no violation, and
  the doctrine would not be tested. The claim is about evidence first seen in
  the unlawful entry and later obtained independently.
- `independentSource := true` rests on the affidavit's content (informant's
  information only, all known before the entry), which the court of appeals
  accepted. The Court of Criminal Appeals decided that the doctrine applies and
  left its application here to the remand.
- The block's docstring for `taintBroken` already cites this case.
