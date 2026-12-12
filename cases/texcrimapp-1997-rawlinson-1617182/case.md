# Ex parte Rawlinson

- Court: Court of Criminal Appeals of Texas (en banc), 958 S.W.2d 198
- Docket: 72757
- Decided: 18 December 1997
- CourtListener cluster: 1617182
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Rawlinson was convicted of burglary of a habitation (99 years) on 6 October
1980; counsel filed notice of appeal and did no more. His first art. 11.07
application, received 30 April 1991, attacked an erroneous deadly weapon
finding; relief was granted on 15 May 1991. A second application, filed
17 September 1996, alleged ineffective assistance on appeal (abandonment
without notice). He said he could not have raised it before because he thought
the appeal was still pending.

## What the court held

The first application challenged the same conviction and all its issues were
decided on the merits, so § 4 applied, to an application filed after
1 September 1995 even though the first was filed in 1991. No exception was
shown; the application was dismissed. Four judges would have held that a
deadly weapon finding does not challenge the conviction.

> "Therefore, this Court may not consider the merits of his claim and the instant
> application is dismissed pursuant to § 4."

Results checked:

1. The application is barred under § 4 and dismissed.

## Formalization notes

- Governing date: the filing of the second application, 17 September 1996.
- The deadly weapon finding is part of the judgment, so the first application
  is entered as `attacks := .judgment`. This is the point the court split on,
  and the block takes it as an input: the claim does not test it. Entered as
  `.sentenceAdministration` (nearer the dissent) the first application would not
  count and the block would answer `merits`. What the claim does test: that the
  bar reaches a 1996 filing although the first application was 1991, that a
  granted application counts, and that nothing pleaded meets an exception.
- His belief that the appeal was pending is not a day on which the facts became
  ascertainable, and he gave none, so `factAscertainable := none`.
- The block's doc comment quotes, as *McPherson*, the words "limited to
  instances in which the initial application raises claims regarding the
  validity of the prosecution or the judgment of guilt". In this opinion those
  words are in the dissent. Whether a later case adopted them was not checked
  here.
