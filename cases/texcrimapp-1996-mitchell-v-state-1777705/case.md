# Mitchell v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0300-95 (931 S.W.2d 950)
- Decided: 2 October 1996
- CourtListener cluster: 1777705
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Delivery of less than 28 grams of cocaine, on or about 20 February 1992. In
January 1994 the defendant pleaded guilty before a jury, which assessed 77
years. At punishment the State offered four extraneous offenses; the trial court
found them proved beyond a reasonable doubt and admitted them. The defendant
asked for a charge telling the jury the State must prove them beyond a
reasonable doubt. The court refused. The objection was timely and error was
preserved.

## What the court decided

The jury, not only the judge, decides whether the extraneous offenses are proved
beyond a reasonable doubt, and must be so instructed on request. The court of
appeals, which had held it a question for the judge alone, was reversed and the
case remanded for a harm analysis.

> "determine whether or not the State has proved the extraneous offenses beyond
> a reasonable doubt and should be so instructed when requested."

Results checked:

1. A reasonable-doubt instruction was owed for the unadjudicated offenses.
2. Refusing the requested instruction was error.
3. Rejected: the court of appeals' view that no instruction was owed.
4. Harm is left to be weighed on remand.

## Formalization notes

- Governing date: the offense, 20 February 1992.
- The four offenses are treated as unadjudicated (`convictedOrProbated :=
  false`); the opinion calls them extraneous offenses and does not say any ended
  in a conviction.
- The complaint is a requested instruction refused. The opinion does not say
  whether it was written or dictated; either preserves, and `.writing` is used.
- 77 years is not treated as a minimum punishment.
- **To verify, not claimed:** for an offense committed before 1 September 1993
  the block gives `extraneousAdmissible ... = false` for an unadjudicated act
  (S.B. 1067 §§ 5.05, 5.09; *Grunsfeld*). This offense was committed in 1992, yet
  the trial court admitted the acts and the opinion quotes the 1993 wording of
  § 3(a). Admissibility was not the question granted, so no claim is made either
  way.
- Not modelled: the requested definition of reasonable doubt and the limiting
  instruction, which the court did not decide separately.
- Not legal advice.

The report marks the claims *stale* because art. 37.07 was amended after the
offense; none of the functions used takes a date.
