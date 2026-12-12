# Ex parte Firo

- Court: Court of Criminal Appeals of Texas
- Decided: 15 May 1991
- CourtListener cluster: 5253048
- Blocks: `TxLaw.Rules.Theft`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

On plea bargains Firo pled guilty to two informations for third degree felony
theft of property worth less than $750 under former § 31.03(e)(4)(E) (two or
more prior theft convictions). Each was enhanced by a prior felony theft
conviction under § 12.42(a), and he received fifteen years on each.

## What the court held

The enhancement was not authorized, following *Rawlings v. State*; the judgment
is vacated and he answers the informations again.

> "it was plainly error for the State to enhance applicant’s punishment with a
> prior felony theft conviction."

Results checked:

1. Theft under $750 with two prior theft convictions is a felony.
2. A prior felony theft does not raise it: it is punished as third degree.
3. The second degree punishment (fifteen years) is rejected.

## Formalization notes

- Offense date: not stated; 1 January 1988 assumed.
- Value: "less than $750"; $500 used. `priorTheftConvictions := 2`.
- The third degree grade in `asPled` is the statute as the opinion quotes it,
  not computed: the theft block has no text before 1 September 2011.
- `Prior` records whether an earlier felony was a state jail felony, not what
  offense it was, so a theft prior cannot be marked.
- Plea withdrawal and the habeas remedy are not formalized.
- Not legal advice.

## Analysis

The felony claim holds. The holding fails, and so does the `#rejected` line: the
block raises a third degree felony with any non-state-jail prior to second
degree. The words of § 12.42(a), as the opinion quotes them ("convicted of any
felony"), name no exception for theft priors; the exception is the court's
construction of former § 31.03(e)(4) against § 12.42 (special over general),
first made in *Rawlings* (cluster 1486258, which fails the same way). The block
has no field or rule for it. The harness calls the claims stale, since § 12.42
has been amended since 1988 and its dated rules start on 1 September 1994, but
the amendments are not why the claim fails. Today the matching theft
(§ 31.03(e)(4)(D)) is a state jail felony, outside § 12.42(a), so the gap is
shown only for the former statute.
