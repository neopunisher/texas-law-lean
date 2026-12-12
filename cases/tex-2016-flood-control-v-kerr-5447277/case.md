# Harris County Flood Control District v. Kerr

- Court: Supreme Court of Texas (opinion on rehearing)
- Decided: 17 June 2016 (499 S.W.3d 793)
- CourtListener cluster: 5447277
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

About 400 homes in the upper White Oak Bayou watershed flooded in 1998, 2001 and
2002. The County had approved private development upstream and had not fully
carried out a flood-control plan (the Pate Plan). The homeowners' expert said
unmitigated development was substantially certain to increase flooding along the
bayou. The trial court denied the County's plea to the jurisdiction and motion
for summary judgment on the takings claim, and the court of appeals affirmed.

## What the court decided

No taking. Approving development with a general awareness that some property in
the watershed might someday flood is not the intent art. I § 17 requires: the
government must know that specific damage is substantially certain. A failure to
complete the plan is not an affirmative act, and approving private development
did not put the homes to public use.

> "At most it was aware of a risk that properties in the White Oak watershed somewhere, someday would flood."

Results checked:

1. The flooding is not a compensable taking.
2. Rejected: the lower courts' view that the claim could go forward as a taking.

## Formalization notes

- Governing date: the first flood, 1998 (Tropical Storm Francis; 1 September 1998
  stands in). The words of § 17 that decide this were the same then.
- Knowledge fields are `false`: the County knew only of a general risk. The
  fields ask about "identifiable harm" and "the specific damage", which is the
  specificity rule the court applied. The homeowners' expert's "substantially
  certain" was about flooding in the area, not about particular homes; that
  reading is the judgment call here.
- `forPublicUse := true` is assumed against the court's own view on public use,
  so the result turns on knowledge alone. The affirmative-act element has no
  field; it was not needed for this result.
- The lower courts decided only that a fact question remained; "rejected" tests
  the takings result they left open. Not legal advice.
