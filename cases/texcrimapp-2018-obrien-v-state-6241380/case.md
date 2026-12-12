# O'Brien v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 2 May 2018
- CourtListener cluster: 6241380
- Blocks: `TxLaw.Rules.Theft` (§ 31.03(e)), `TxLaw.Rules.PE.MoneyLaundering` (§ 34.02(e))

## Facts (from the opinion)

On the night of 5 February 2011 O'Brien and two others broke into Karat 22, a
Houston jewelry store, and took gold jewelry and diamonds. The gold was melted
and sold to a refiner, which sent two wires of $1.6 million and $1.3 million.
On 18 February 2011 $1.2 million went to O'Brien's bank. He was tried for
engaging in organized criminal activity with theft or money laundering as the
predicate offense, and sentenced to life.

## What the court decided

The predicate offenses are manner and means of one offense, so the jury need
not be unanimous about which was committed. In rejecting the due process
complaint the court said the two predicates were of the same degree:

> "the degree of offense for both theft and money laundering is tied to the same value ladder rendering both offenses first degree felonies."

Results checked:

1. Theft of property of this value is a first degree felony.
2. Laundering funds of this value is a first degree felony.

## Formalization notes

- Value: $2.9 million, the two wires, stands for the value of the property
  stolen and of the funds. The $1.2 million passed to O'Brien is also checked
  for laundering. Any figure from $300,000 up gives first degree under every
  text of either section since 1993.
- Theft: `TxLaw.Rules.Theft` has no text before 1 September 2011, so the theft
  claim reads today's § 31.03(e). The report does not mark it stale, but it is
  today's text: in February 2011 the first degree line was $200,000 and today
  it is $300,000. $2.9 million is above either.
- Laundering: the dated text in force in February 2011 is `v2005`. The block's
  offense predicate (`s34_02a2`) covers only proceeds of a corporate political
  contribution, so only the value grade `s34_02e` is used.
- The court's opening account of the indictment calls the predicates "second
  degree theft or second degree money laundering", while its due process
  passage calls them first degree. The footnote to the latter compares the
  $300,000 lines of today's texts. This test follows the values.
- Not modelled: § 71.02 (the offense charged and its grade), jury unanimity
  (the question of the case), and §§ 12.42, 12.425.
