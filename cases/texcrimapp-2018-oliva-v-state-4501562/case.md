# Oliva v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0398-17 · Decided: 23 May 2018
- CourtListener cluster: 4501562
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Oliva was charged by information with DWI, with a second paragraph alleging one
prior DWI conviction. The prior was not mentioned at the guilt stage. At
punishment the State read the allegation and offered evidence of the prior; the
jury found it true and assessed 180 days' confinement. The judgment labelled the
offense "DWI 2ND", a Class A misdemeanor.

## What the court held

The court of appeals held the prior conviction was an element of Class A DWI,
found no evidence of it at the guilt stage, and reformed the judgment to Class B.
The Court of Criminal Appeals reversed and affirmed the trial court: under
§ 49.09(a)

> "the existence of a single prior conviction for misdemeanor DWI is a
> punishment issue."

So the Class A judgment with a 180-day sentence
stands.

Results checked:

1. DWI with one prior conviction is a Class A misdemeanor under § 49.09(a).
2. The minimum term is 30 days; 180 days is within the Class A range.
3. Rejected: the reformation to Class B.

## Formalization notes

- Offense date not in the opinion. The court of appeals opinion is from 2017 and
  the judgment under review is earlier; 1 January 2015 is assumed. Any date from
  1 September 2005 gives the same result for one prior conviction.
- `priorOther := 1`: the jury found the single alleged prior true. Its dates are
  not given; the current rules have no remoteness limit.
- The holding itself, whether the prior is an element or a punishment issue
  (when it must be proved), is procedure that no block models. The test is only
  the grade the judgment carries once the prior is shown. The rejected Class B
  claim rejects it on these facts (prior shown), not the court of appeals'
  reasoning about the guilt stage.
- No finding about open container or analysis result is stated; both are left at
  their defaults.

## Analysis

All four claims hold. Three use the dated rules (`gradeOn`, `s4909aOn`). The
30-day minimum is read with `minHours`, which has no dated form, so the checker
marks it stale; § 49.09(a) stated the same 30 days when the offense was
committed, as the opinion quotes it.
