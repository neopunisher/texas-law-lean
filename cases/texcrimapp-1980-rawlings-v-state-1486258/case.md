# Rawlings v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 July 1980 (602 S.W.2d 268)
- CourtListener cluster: 1486258
- Blocks: `TxLaw.Rules.Theft`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Convicted of felony theft of property worth less than $200 under former
§ 31.03(d)(4)(C) (two or more prior theft convictions). The indictment also
alleged two prior felonies for enhancement under § 12.42: a theft and a murder.
The murder paragraph was abandoned at punishment; only the felony theft was
proved. The jury assessed twenty years.

## What the court held

Reversed and remanded:

> "prior felony theft convictions may not be used to enhance, pursuant to Sec.
> 12.42(a) or (d), the punishment for felony theft of property having a value of
> less than $200.00."

Section 31.03(d)(4)(C) is a special enhancement statute that controls over
§ 12.42. Had the murder conviction been proved instead, enhancement under
§ 12.42(a) would have been lawful.

## Formalization notes

- Offense date: not stated; 1 January 1977 assumed.
- Value: "less than $200"; $150 used. `priorTheftConvictions := 2`.
- The third degree grade in `asTried` is the statute as the opinion quotes it,
  not computed: the theft block has no text before 1 September 2011.
- `theftPrior` and `murderPrior` are the same value, because `Prior` records
  whether an earlier felony was a state jail felony, not what offense it was.
  That identity is the point of the two claims.
- Not legal advice.

## Analysis

The checker marks all four claims stale: §§ 31.03 and 12.42 have been amended
since 1977 and the dated rules do not reach back that far. Under today's text the
felony and murder-prior claims hold, while the holding and the `#rejected` line
fail: the block raises a third degree felony with any non-state-jail prior to
second degree. The amendments are not why they fail. The words of § 12.42(a)
name no exception for theft priors; the exception is the court's construction of
former § 31.03(d)(4)(C) against § 12.42 (special over general), and `Prior` has
no way to tell a theft prior from any other. Today the matching theft
(§ 31.03(e)(4)(D)) is a state jail felony, outside § 12.42(a), so the gap is
shown only for the former statute.
