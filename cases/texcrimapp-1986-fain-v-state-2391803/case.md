# Fain v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 610-85
- Decided: 17 December 1986 (725 S.W.2d 200)
- CourtListener cluster: 2391803
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Fain was convicted of rape. The indictment alleged two prior felonies in proper
sequence (rape, 1972; false imprisonment, 1977). The punishment charge garbled
the sequence requirement, asking whether the 1972 conviction became final
before the offense it punished. He did not object. No issue about sequence was
raised at trial, and the undisputed evidence showed the second offense was
committed after the first conviction became final. The jury found the
allegations true and life was mandatory under former § 12.42(d).

## What the court held

Affirmed: the complaint is one of charge error, not of insufficient evidence,
and under *Almanza* there was no egregious harm.

> "We find that the Court of Appeals was correct in holding that appellant suffered no harm leading to a denial of a fair and impartial trial."

Results checked:

1. Misstating the law to be applied is charge error.
2. Unobjected and about an uncontested matter: no reversal.

## Formalization notes

- Governing date: the trial. Its day is not stated (the 1983 amendment to
  § 12.42(d) postdates the offense); 1 January 1983 stands in. With no
  objection it affects nothing.
- `givenWrongly` records the garbled sequence paragraph, which no party called
  correct. `contested := false` is the record fact that sequence was never put
  in issue. `minimumPunishment` is left false so that the result does not rest
  on life also being the only punishment.
- The block's `reversal` answers from those facts without weighing the record.
  The dissent's view that the error was fundamental has no counterpart after
  *Almanza*.

Not legal advice.
