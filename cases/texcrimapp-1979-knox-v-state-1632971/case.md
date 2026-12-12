# Knox v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 1, No. 56363 (586 S.W.2d 504)
- Decided: 19 September 1979
- CourtListener cluster: 1632971
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 5 May 1976 a complaint and information charged Knox with misdemeanor theft.
The complaint said only that the complainant "has good reasons to believe and
does believe" that Knox took a tire and rim; it gave no basis. The clerk issued
a capias the same day. On 6 May a detective arrested Knox on it outside a
grocery, took him from his car and frisked him, finding a needle and syringe,
then entered the car and found a cup holding heroin.

## What the court decided

Reversed. The complaint showed no probable cause, so the arrest on the capias
was illegal, the search of Knox and his car was illegal and tainted by it, and
admitting the fruits was error.

> "There being no probable cause set forth in the complaint, the arrest of appellant by capias was illegal and the search of appellant and his car was also illegal and tainted thereby."

Results checked:

1. The arrest was unlawful.
2. The heroin from the car was inadmissible.
3. The needle and syringe from his person were inadmissible.

## Formalization notes

- Governing date: the arrest, 6 May 1976 (before the good-faith exception of
  1987).
- The capias is entered as a `Warrant` with `statesFacts := false` (the
  complaint's words are quoted above) and `neutralMagistrate := false` (the
  clerk issued it; the concurrence stresses this, the majority the missing
  facts). Either feature alone makes it invalid under the block.
- Whether each search was incident to a *lawful* arrest is computed from the
  block's own answer on the arrest (`justified arrest`), not entered.
- The needle and syringe came from the frisk itself, so they are not offered to
  justify the search of the car.
