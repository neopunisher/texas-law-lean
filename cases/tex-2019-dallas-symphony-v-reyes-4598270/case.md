# Dallas Symphony Association, Inc. v. Reyes

- Court: Supreme Court of Texas, No. 17-0835
- Decided: 8 March 2019
- CourtListener cluster: 4598270
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Reyes, a volunteer and donor, sued D Magazine and the Dallas Symphony Orchestra
over the Orchestra's media advisory and the magazine's article. Each moved for
summary judgment on all claims, relying in part on free speech and Chapter 73.
The trial court granted each motion in part and denied it in part, and each
appealed under § 51.014(a)(6). A divided court of appeals held that the appeal
reached only the constitutional grounds.

## What the court held

The defendants are within (a)(6):

> "Unquestionably, D Magazine is in the first category, and the Orchestra is in the second."

and the appealable order is the whole ruling:

> "We hold that “order” means the ruling on the entire motion"

Both defendants were entitled to summary judgment on all claims.

## Formalization notes

- Governing date: the trial court's orders, date not stated (1 June 2015 and a
  filing date of 1 June 2014 stand in).
- `movant := .media` for D Magazine, `.quotedByMedia` for the Orchestra;
  `grounds.mediaFreeSpeech := true`, which the opinion calls undisputed.
- **The scope holding is not computed.** The block returns which subdivisions
  an order falls within, not which grounds the court of appeals may then
  review; its comment on `a6` states the holding. The claims test only that
  each order is appealable.
- Not modelled: the defamation and related merits.

Claims reported stale read amendments to GV 22.001 and 22.225 that do not bear
on them. Not legal advice.
