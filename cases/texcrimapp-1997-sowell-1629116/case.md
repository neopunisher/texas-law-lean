# Ex parte Sowell

- Court: Court of Criminal Appeals of Texas
- Decided: 26 November 1997
- CourtListener cluster: 1629116
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Sowell pleaded guilty to possession of cocaine and was sentenced to twenty
years; he did not appeal. His first art. 11.07 application, alleging
ineffective assistance (counsel told him he could not appeal the ruling on a
motion to suppress), was denied on 30 August 1995. He filed a second
application on 25 September 1996, alleging that he was not told of his right to
appeal and that the court too had told him he had none. It recited the words of
§ 4(a)(1) but pleaded no facts showing why the basis was unavailable. The
court noted that the statement he now attributed to the trial court was made at
trial.

## What the court held

The application was dismissed under § 4: a recital of the statute is not
"sufficient specific facts", and a statement made at trial was available at the
time of the first application.

> "The above quoted excerpt is merely a recitation of the statute, it is not self
> proving."

Results checked:

1. The application is subsequent and barred: dismissed.

## Formalization notes

- Governing date: the filing of the second application, 25 September 1996.
- The first application's filing day is not given; its denial day, 30 August
  1995, stands in. It was denied, so `result := .merits`.
- The first application is entered as attacking the judgment (ineffective
  assistance; the court calls the second one a "second habeas corpus attack on
  this conviction"). This matters: had it been entered as seeking only a lost
  appeal (`.outOfTimeAppeal`), the block would not count it and would answer
  `merits`. The court did not discuss the point.
- The trial date is not given. `factAscertainable` is 1 January 1995, a
  stand-in for "at trial": any day before the first application gives the same
  result. The legal recitation in the application is not a fact and is not
  entered.
- Not modelled: the pleading requirement itself ("sufficient specific facts");
  the block takes the facts pleaded as its inputs.
