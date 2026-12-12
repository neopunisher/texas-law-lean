# Ex parte Arreaga

- Court: Court of Criminal Appeals of Texas (per curiam, not designated for publication)
- Docket: AP-76,095
- Decided: 4 February 2009
- CourtListener cluster: 2942480
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Arreaga was convicted of injury to an elderly individual and sentenced to
twenty years; he did not appeal. He said he had been indicted for and pleaded
guilty to a third degree felony, whose maximum is ten years. He had filed an
earlier application challenging the same conviction without this claim, then
one with it, which was dismissed as subsequent under § 4. This is a further
application.

## What the court held

The unauthorized sentence falls within the exception of § 4(a)(2): but for a
denial of due process no rational juror could have found him guilty of the
first degree offense. Relief was granted.

> "In this case, but for a denial of due process, no rational juror could have
> found Applicant guilty of a first degree injury to an elderly individual"

Results checked:

1. Twenty years is more than a third degree felony allows.
2. The application is a subsequent one, so an exception to § 4 is needed.
3. A complaint of an illegal sentence is cognizable though there was no appeal.

## Formalization notes

- Dates are not given. Offense: 1 January 2000 stands in (any date gives the
  same range). Filing days: 2006, 2007 and 1 June 2008 stand in.
- The first application's result is not stated. It is entered as decided on the
  merits, as the bar on the second one implies.
- No enhancement is mentioned, so `priors := []` for the range.

## Not tested: the exception itself

`innocenceException` is `pleadsViolation && (pleadsInnocence ||
pleadsInnocenceOfDegree)`. The opinion reports a pleading that the sentence
exceeds the third degree range; calling that a pleaded constitutional violation
and innocence of the greater degree is the court's own step. Setting the two
fields would put the holding into the facts, so no claim is made on
`screen1107`. With both fields false, as the `#rules` table shows, the block
answers `barred`; with both true it answers `merits` (the block's own worked
example). Its open question `innocenceOfDegree` takes its assumed answer from
this very case, so agreement would not be independent evidence.
