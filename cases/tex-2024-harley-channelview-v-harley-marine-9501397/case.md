# Harley Channelview Properties, LLC v. Harley Marine Gulf, LLC

- Court: Supreme Court of Texas
- Docket: 23-0078
- Decided: 10 May 2024
- CourtListener cluster: 9501397
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Harley Marine sued in 2020 for breach of an option to buy leased property,
seeking specific performance, and moved for partial summary judgment. The trial
court granted it, ordered Channelview to convey fee simple title within thirty
days and Harley Marine to pay the price into escrow "until Final Judgment",
left other issues (fees, offset, money had and received) unresolved, and called
the order interlocutory. Channelview appealed, calling the order a temporary
injunction. The Houston (1st Dist.) Court of Appeals dismissed for want of
jurisdiction: the relief was not temporary.

## What the court held

The order is a temporary injunction from which an appeal lies under
§ 51.014(a)(4); the court of appeals is reversed.

> "Directing a party to immediately convey real property based on an interim ruling that a claim has merit is a temporary injunction, from which a party may appeal."

## Formalization notes

- Governing date: the day the order was signed. The opinion does not give it;
  2021 is assumed (suit 2020, mandamus opinion July 2022). Any day gives the
  same result for (a)(4) in a district or county court. The trial court is not
  named; `.district` is assumed.
- The motion is recorded as what was filed (`summaryJudgment`). The two facts
  that make it an (a)(4) order are observable features of the order:
  `ordersDemandedRelief` (it commands the conveyance the suit demands) and
  `operatesPendingSuit` (it takes effect in thirty days, before judgment).
  These are the two parts of the *Qwest* test, so the case tests that the
  block applies (a)(4) to a functional injunction, not that it finds one.
- The (b) stay: the opinion notes (footnote 2) that the parties may proceed to
  trial during such an appeal.

Not legal advice.
