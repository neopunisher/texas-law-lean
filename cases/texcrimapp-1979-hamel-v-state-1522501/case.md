# Hamel v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 1, No. 55462 (582 S.W.2d 424)
- Decided: 28 March 1979; rehearing en banc denied 20 June 1979
- CourtListener cluster: 1522501
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 28 November 1975 officers watching Hamel, a suspected burglar and drug
seller, saw him and three companions go into a Woolco store empty-handed and
come out hurriedly, looking over their shoulders, carrying things. They stopped
his car, saw new unbagged goods with price tags, and arrested the four for
shoplifting. A justice of the peace gave Hamel the statutory warnings, which he
said he understood. Officers then told him they suspected his apartment held
narcotics and stolen property. He signed a consent to search and said they would
find it anyway: there was heroin in the bathroom linen closet, and it was his.
The heroin was found in the precise spot he named.

## What the court decided

Affirmed. The stop was justified, the warrantless arrest proper (art. 14.03),
the oral statement admissible, and the heroin found on consent admissible.

> "Where, as in this case, the requirements of Article 38.22, V.A.C.C.P., are complied with, the defendant acts of his own free will and his statement has not resulted from the arrest itself, his confession is not vitiated by an unlawful arrest."

Results checked:

1. The unrecorded oral statement was admissible under art. 38.22 as then in force.
2. It did not violate Miranda.

## Formalization notes

- Governing date: the statement, 28 November 1975, under art. 38.22 before the
  1977 amendment: a custodial oral confession was barred unless excepted. Here
  the exception is that the facts it asserted (heroin in the linen closet) were
  found true and were not already known.
- `prompt := .confrontation`: the officers told him what they suspected.
- `warnings.fromMagistrate := true`; he went on to speak.
- Not claimed: the stop (whether the conduct seen amounted to specific facts
  is itself the field `specificFacts`); the arrest (art. 14.03's "suspicious places" is itself the field
  `suspiciousPlaceOrEscaping`, the point the dissent disputes); the consent
  search (voluntariness of consent is an input to the block); and the
  alternative holding that even an unlawful arrest would not have tainted the
  statement without a causal connection.
