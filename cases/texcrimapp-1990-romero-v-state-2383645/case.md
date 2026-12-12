# Romero v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 21 November 1990 (opinion by Miller, J.; 800 S.W.2d 539)
- CourtListener cluster: 2383645
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 20 July 1987, after a fatal stabbing, officers came to the appellant's home
at night and told him two men had identified him as the one who stabbed the
victim. By the State's account he said he had stabbed him and, asked where the
knife was, produced it and said it was the one. The appellant denied admitting
anything or identifying the knife; he testified that they said he had to go
downtown and that he felt under arrest. He was warned and arrested afterwards.
Nothing was recorded. The trial court suppressed the statements; the court of
appeals reversed because the production of the knife satisfied art. 38.22
§ 3(c).

## What the court decided

Reversed the court of appeals and upheld suppression. Nothing in the statements
was later found to be true: no evidence but the disputed statement showed the
knife was the weapon, and "found to be true" speaks of facts the police did not
know.

> "The record is devoid of any fact in the confession that the police later found
> to be true."

## Formalization notes

- Custody: the trial court found custodial interrogation and was entitled to
  believe the appellant that he was told he had to go downtown.
- `stabbedHim`: the fact was already known to the police from witnesses.
- `thatKnife`: `factFoundTrue := false` records that nothing independent linked
  the knife to the wound. The court of appeals' view, that surrendering the
  knife was enough, is what the rejected claim tests.
- The later interview at the station is not in the record.

Not legal advice.
