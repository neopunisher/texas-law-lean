# Johnson v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 64574
- Decided: January 28, 1981; on State's motion for rehearing April 8, 1981
  (614 S.W.2d 116)
- CourtListener cluster: 1724197
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Johnson was charged with possessing liquor for sale in a dry county, a
misdemeanor (punished with a $500 fine and 30 days in jail). On November 29,
1979 he waived jury and counsel in writing and pleaded guilty before the county
court. The court did not explain the range of punishment (it had done so at
earlier prosecutions).

## What the court held

A panel reversed for lack of Faretta warnings. On rehearing the court
affirmed: the waiver of counsel was knowing, and no admonishment under art.
26.13 is required for a misdemeanor, so the failure to explain the range was
not error. The jury-waiver complaint was overruled.

> "As to the admonishment provisions of Art. 26.13, C.C.P., these apply only to
> felony, not misdemeanor offenses."

## Formalization notes

- Governing date: the plea, November 29, 1979.
- `context` is a misdemeanor plea; `complaint` is the omitted range
  admonishment.
- The jury waiver: a misdemeanor guilty plea is outside art. 1.13 (art.
  27.14(a) lets the defendant waive), so the formalities are not tested and the
  waiver is no ground (`waiverReversed` false). Only "in writing" and a plea of
  guilty are stated; the other fields are defaults and do not matter here.
- The waiver of counsel (the main issue) and the sentencing date are not
  modelled.
- Not legal advice.
