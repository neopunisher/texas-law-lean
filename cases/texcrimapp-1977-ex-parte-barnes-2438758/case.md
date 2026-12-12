# Ex parte Barnes

- Court: Court of Criminal Appeals of Texas
- Docket: 53933
- Decided: 9 March 1977 (547 S.W.2d 631)
- CourtListener cluster: 2438758
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

On 4 October 1976 Barnes pleaded guilty to attempting to obtain a controlled
substance by fraud and was assessed three years; "imposition of sentence was
suspended and probation was granted". He applied for habeas corpus under art.
11.07. The controlled-substance offense is in the Controlled Substances Act
(art. 4476-15, Civil Statutes), outside the Penal Code.

## What the court held

Relief granted on *Moore v. State*: the attempt provision, Penal Code § 15.01,
does not apply to the Controlled Substances Act, so the indictment alleged no
offense and the conviction was void. The court did not discuss whether art.
11.07 was open to a probationer.

> "As such, the instant indictment does not allege an offense and the conviction
> based thereon is void."

Results checked:

1. The attempt charged is not an offense under § 15.01.
2. The application under art. 11.07 is one on which relief could be granted (the
   court granted it). **The block disagrees**; see below.

## Formalization notes

- Offense day not given; 1 June 1976 stands in.
- `outsidePenalCode := true` is the fact that the offense intended is defined in
  the Civil Statutes. Intent and a step beyond preparation are assumed, as
  charged; the grade of the offense intended (third degree here) does not matter.
- Probation: `disposition := .communitySupervision`, `inCustody := false`.

## Analysis of the disagreement

The words of art. 11.07 then, as amended in 1967: "After final conviction in any
felony case, the writ must be made returnable to the Court of Criminal Appeals".
An order suspending imposition of sentence and granting probation was not a
final conviction (stated as settled for enhancement in *Ex parte Langley*, 833
S.W.2d 141, citing *Ex parte Murchison* (1978)). The block therefore sends a
probationer elsewhere (`wrongArticle`, its art. 11.072 label, though art. 11.072
dates only from 2003). The court granted relief under art. 11.07 without
addressing the point, so the block is kept and the disagreement recorded.

To check: whether the Court of Criminal Appeals before *Ex parte Renier* (1987)
regularly took art. 11.07 applications from probationers. *Ex parte Arnold*
(1978, cluster 1569194) is a second instance. If it did as a matter of law, the
block's `vehicle` is wrong for that period. Not legal advice.
