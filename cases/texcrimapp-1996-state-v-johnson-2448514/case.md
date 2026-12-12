# State v. Johnson

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0610-95
- Decided: 20 November 1996 (939 S.W.2d 586)
- CourtListener cluster: 2448514
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Johnson and the decedent jointly ran a funeral home and lived upstairs. He
reported her shot on 29 September 1991. Over three days the decedent's sons,
private persons not acting for the police, took evidence from the funeral home
and gave it to the police. The trial court found it was obtained in violation
of Texas law (Penal Code § 30.02, burglary) and suppressed it. The State argued
that "other person" in art. 38.23(a) means only officers' agents.

## What the court held

Art. 38.23(a) reaches evidence illegally obtained by private persons; the
suppression was affirmed.

> "evidence illegally obtained by an \"officer or other person\" ought be suppressed."

Results checked:

1. The evidence the sons took is excluded.
2. Rejected: the State's reading, under which it would come in.

## Formalization notes

- Obtained 29 September 1991 (the day of the report; the sons' three days of
  removal all follow it).
- `brokeStatute := true` is the trial court's finding of burglary, which was not
  under review; the question decided was whether a private person is within the
  article.
- Not checked: suppression of the fruits of a later warrant search that rested
  on what the sons took. The block has no warrant field for an affidavit resting
  on an unlawful (as opposed to unsettled) earlier step. The State's good-faith
  argument for that search was not reached.
- Not legal advice.

## Block change since the analysis above (December 2026)

`Warrant` now has `restsOnUnlawfulPriorStep`, so the fruits of the later warrant
search could be entered. No claim for them was added.
