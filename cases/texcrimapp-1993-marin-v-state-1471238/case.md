# Marin v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 10 March 1993 (851 S.W.2d 275)
- CourtListener cluster: 1471238
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Indicted 27 January 1988 for conspiracy to deliver cocaine. New appointed
counsel was substituted on 10 May 1988; six days later the case was called and
counsel announced ready. Appellant did not consent on the record or in writing
to giving up the ten days of preparation that art. 1.051(e) gives appointed
counsel, and nobody objected.

## What the court decided

The art. 1.051(e) right is "waivable only": it may be given up by the consent
the statute describes but is not forfeited by silence, so it may be raised for
the first time on appeal.

> "this language clearly does not contemplate a forfeiture of the statutory right from a mere failure to object at trial."

## Formalization notes

- Date: trial, 16 May 1988.
- `lostBySilence` takes no date, so the second claim states "waivable only"
  together with the dated `mayWaive`; otherwise the checker would call it stale
  for amendments (art. 1.14(a), capital jury waivers) that do not touch
  preservation.
- The preparation time is a right given by statute: `Right.otherStatutory`, whose
  docstring names "statutory time limits". `Right.counsel` would give the
  court's answer, but it stands for the right to counsel itself, and choosing it
  here would be choosing the category by the result.

## Analysis: the second claim fails (a finding about the block)

`lostBySilence .otherStatutory = true`: the block says every other statutory
right is forfeited by silence. Marin, the case `lostBySilence` cites, holds the
opposite for this very right: art. 1.051(e) says counsel "may waive the
preparation time with the consent of the defendant in writing or on the record
in open court", so it is waivable only. The block's docstring says "most other
rights are forfeited by silence", but its `Right` type has no constructor for a
waiver-only statutory right. The court is not off; the block's category is too
coarse. See also *Tates v. State* (2025), art. 33.03.

## Block review (later)

The analysis above describes the block before this review. Fixed. `Right.preparationTime` (art. 1.051(e)) is not forfeited by silence; the case uses it.
