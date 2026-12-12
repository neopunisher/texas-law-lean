# Ex parte Roy

- Court: Court of Criminal Appeals of Texas
- Docket: WR-41,654-05 and -07
- Decided: 27 April 2022
- CourtListener cluster: 6464741 (the text held is Yeary, J., concurring and dissenting)
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Roy (also known as Moore) was convicted in 1998 of two attempted murders and two
organized-crime counts: three twenty-year sentences and one life sentence. His
initial application was denied in 2001. A first subsequent application was
dismissed in 2006. On 11 May 2020 the county's Conviction Integrity Unit
presented new evidence that he was not the shooter. On 26 May 2020 he filed the
-05 application (actual innocence only), which the court denied. A pro se -06
was later dismissed without prejudice. On 23 March 2021 he filed -07, saying
false evidence affected his punishment.

## What the court held

The court dismissed -07 without written order; separately, on its own motion,
it reopened -05 and ordered a new punishment trial. The opinion says:

> "The Court today dismisses the -07 writ application without written order."

and that this is because he could have raised the claim in -05 and the new
evidence does not show he could not rationally be found guilty.

Result checked: the -07 application is dismissed as subsequent under art. 11.07 § 4.

## Formalization notes

- Governing date: the -07 filing, 23 March 2021.
- Earlier applications: the initial one (filing day not stated; 2000 stands in;
  decided on the merits), the one dismissed in 2006 (filing day not stated; 2005
  stands in; does not count), -05 (26 May 2020, merits), -06 (dismissed without
  prejudice; its filing day is not stated, 1 January 2021 stands in).
- `factAscertainable := 11 May 2020`: the day the not-the-shooter evidence on
  which the punishment claim rests was presented to the parole board for Roy,
  two weeks before -05. The convicting court had treated the Governor's refusal
  to commute as the new fact; the Court of Criminal Appeals necessarily rejected
  that, and which event is the "factual basis" is a judgment the block does not
  make.
- `pleadsViolation := true` (false evidence is a due process claim),
  `pleadsInnocence := false`: the claim goes to punishment, not guilt.
- The reason is taken from the separate opinion; the dismissing order gives none.
- Not modelled: the court reopening -05 on its own motion and granting relief on
  a claim not pleaded in it.
- Not legal advice.
