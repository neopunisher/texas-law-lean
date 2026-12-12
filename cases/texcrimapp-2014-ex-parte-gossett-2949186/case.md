# Ex parte Gossett

- Court: Court of Criminal Appeals of Texas (per curiam, not designated for publication)
- Docket: WR-82,032-05 and -06
- Decided: 24 September 2014
- CourtListener cluster: 2949186
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Gossett was convicted of evading arrest twice: two years (the -05 application)
and eighteen years (the -06 application). The Eighth Court of Appeals affirmed
both. He filed art. 11.07 applications claiming double jeopardy among other
things. The two-year sentence had discharged and he raised no collateral
consequence from it.

## What the court held

The -05 application was dismissed for want of jurisdiction:

> "Applicant’s sentence in this case has discharged, and he does not raise collateral consequences."

The -06 application was also dismissed, because its double jeopardy claim is
tied to the -05 one and the court declined to review it "at this time". A
footnote says he may file again raising collateral consequences and will not be
barred by art. 11.07 § 4.

Results checked:

1. -05 is dismissed for lack of confinement.
2. A later application after that dismissal is not barred by § 4.
3. Such an application, alleging a collateral consequence, reaches the merits.

## Formalization notes

- Governing date: the filing. It is not stated; 1 January 2014 is a stand-in
  (the appeals were decided in 2013 and the order is September 2014). Any date
  from 1 September 1995 gives the same results.
- -05: `inCustody := false`, `collateralConsequence := false`, as the order says.
- The later application is the hypothetical of footnote 1, dated 1 January 2015,
  with the dismissed -05 as its only earlier application.
- Not modelled: the court's refusal to review -06 because its claim is tied to
  -05. No claim is made about -06.
- Not legal advice.
