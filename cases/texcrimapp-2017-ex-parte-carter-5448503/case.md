# Ex parte Carter

- Court: Court of Criminal Appeals of Texas
- Decided: 7 June 2017
- CourtListener cluster: 5448503
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Carter pleaded guilty, without a plea bargain, to burglary of a habitation
(fifty years) and two counts of credit card abuse (five years each), the
latter stacked on the burglary sentence. The court of appeals affirmed. About
five years after mandate he filed art. 11.07 applications saying the
cumulation order violated Penal Code § 3.03(a). The habeas judge found the
claim is based on the record and could have been raised on direct appeal.

## What the court held

> "Because Carter could have appealed his bare statutory violation and record-based claims, we conclude they are not cognizable and deny Carter’s applications."

The court also overruled *LaPorte*, which had called an improper cumulation
order a void sentence.

Results checked:

1. The cumulation claim is not cognizable.
2. The applications are denied, not dismissed.
3. Rejected: that the claim may be decided on its merits (the dissent's view).

## Formalization notes

- Governing date: the filing. Not stated; 1 January 2016 is a stand-in. Any date
  from 1 September 1995 gives the same results.
- `ground := .constitutional`: the applicant's side (and the dissent) call it a
  due process violation. The block's answer then rests on the fact the habeas
  judge found, `couldHaveAppealed := true`, with no new evidence, which is the
  *Townsend* forfeiture rule. It does not rest on calling the claim
  `statutoryOnly`, which would have been the court's conclusion put in as a fact.
- Whether a cumulation order is an illegal sentence (`.illegalSentence`, which
  may always be raised) is a characterization the block does not compute; the
  court's overruling of *LaPorte* on that point is not tested.
- The block was written with this case among its authorities.
- Not legal advice.
