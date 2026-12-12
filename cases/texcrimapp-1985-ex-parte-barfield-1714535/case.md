# Ex parte Barfield

- Court: Court of Criminal Appeals of Texas
- Decided: 9 October 1985
- CourtListener cluster: 1714535
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

In 1977 a jury convicted Barfield of burglary and found two prior felonies; the
court assessed life under Penal Code § 12.42(d). The conviction was affirmed.
By art. 11.07 he contended that he was denied due process because no evidence
showed that the second prior felony was committed after the first became final.
The pen packets showed the two convictions (final 22 March 1962 and 12 March
1965) but not when the second offense was committed.

## What the court held

A "no evidence" complaint, unlike an insufficiency complaint, may be raised by
habeas corpus. There was no evidence of the date; new trial granted.

> "Applicant correctly contends that since this is a “no evidence” case as opposed to one alleging “insufficient evidence,” he is entitled to raise his contention by way of collateral attack by writ of habeas corpus."

## Formalization notes

- `ground := .constitutional`: pleaded as a denial of due process. It is not
  `sufficiency`, which the block describes as "some evidence existed".
- `couldHaveAppealed := true`: the gap is in the trial record and there was an
  appeal. The opinion does not say the point was raised there.
- Filing day not stated; 1 January 1985 stands in.
- § 12.42(d) is not claimed. The date of the second offense is unknown, and
  `RepeatFelonyOffenders` computes from dates, not from whether they were
  proved; its dated rules also start in 1994.

## Analysis

**The claim fails (suspected block error).** `screen1107` returns
`notCognizable`: under the block a constitutional ground that could have been
raised on appeal is forfeited. The court held that a claim of no evidence may
be raised by collateral attack; the block has no ground or exception for it,
although its own description of `sufficiency` ("some evidence existed")
separates the two. Art. 11.07 has no words on cognizability, so this is a
question of case law. That later decisions still treat a no-evidence claim as
cognizable is recollection that was not verified here.

## Resolution (block review)

Recorded as `#disputed`: art. 11.07 has no words on cognizability. The block now lists no-evidence claims as not modelled.
