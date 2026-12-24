# Ex parte Matthews

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 176-95
- Decided: 23 October 1996 (933 S.W.2d 134); White, J., dissenting
- CourtListener cluster: 1517216
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Matthews, who lives in Arizona, testified in a Texas capital trial on 12 June
1981, allegedly lying about holding a Ph.D. She then left Texas and did not
return until after the grand jury indicted her for aggravated perjury on
8 January 1991. The State learned of the falsity in early 1990. No complaint,
arrest or other accusation preceded the indictment. The indictment alleged
tolling by her absence (art. 12.05(a)).

## What the court decided

The period is two years, the same as perjury (art. 12.03(d)). Absence tolls only
after a person has become "the accused"; she had not, so prosecution was barred.
Court of appeals affirmed:

> "Having failed to do so, the prosecution allowed the applicable statute of
> limitation to run unabated."

Results checked:

1. Aggravated perjury takes the two-year period.
2. Without tolling, an indictment presented after June 1983 is too late.
3. With her actual absence from Texas, the 1991 indictment was still barred.
   Failed under the block as first run; see the block change below.

## Formalization notes

- Governing date: the offense, 12 June 1981. The block reads today's arts.
  12.01, 12.03 and 12.05; art. 12.05(a) is word for word what the court
  construed.
- `kind := .aggPerjury`, `grade := .third`.
- The opinion says an indictment "filed after June 14, 1983" was barred. The
  claim uses 15 June 1983. The block's last day is 13 June 1983; the court's
  sentence is consistent with that but does not say 14 June was too late.
- `dates.absentDays` is her physical absence, the whole time between the
  testimony and the indictment. `dates.absentUnaccused` is the same number: no
  complaint, arrest or other accusation preceded the indictment, so all of the
  absence came before she was "the accused".
- Not legal advice.

## Finding

Claim 3 fails: with the absence counted, the block says the indictment was
timely. The court held it was barred. The checker labels the claim "stale,
fails under today's text" and leaves it out of its failing count, because the
block has no dated rules and art. 12.01 and others have been amended. Staleness
is not the reason here: the failure turns on art. 12.05(a), whose words are the
ones the court read, and on the two-year period, which claim 1 reproduces.

- Art. 12.05(a): "The time during which the accused is absent from the state
  shall not be computed in the period of limitation."
- The court read "the accused" to mean a person already effectively accused of
  the offense. The dissent read it to mean the person now accused.
- `Dates.absentDays` is documented as days "on which the accused was absent
  from the state" and the block subtracts whatever the caller enters. It has no
  field for when the person became accused, the block's "Not modelled" list does
  not mention this limit, and none of its `CaseLaw` entries records Matthews.
  A caller who enters physical absence gets the dissent's result.

This is a gap in the block, not a disagreement with the court: a highest-court
construction of 12.05(a) that the block does not carry. A fix would be an
"accused since" day in `Dates` (or a docstring saying `absentDays` counts only
absence after that day) with a `Ruling` citing this case. The block was not
edited. Before relying on the finding, check whether a later decision or act
displaced Matthews; the text of 12.05(a) in the project's corpus shows no
amendment since 1973.

## Block change since the analysis above (December 2026)

`CR.CriminalLimitations` now has `Dates.absentUnaccused` (days of absence before
the person had become "the accused"), which `excluded` subtracts, and records
Matthews in `CaseLaw.absenceBeforeAccusation_ruling`. The case sets it, and all
three claims hold under today's text. The gap described above is closed.
