# Ex parte Mabry

- Court: Court of Criminal Appeals of Texas
- Docket: 74,864
- Decided: 9 June 2004
- CourtListener cluster: 2936385
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

The indictment alleged that on or about 30 May 1990 Mabry entered a habitation
with intent to commit theft, and entered a habitation and attempted to commit
and committed theft. It alleged no weapons and no injury. He was convicted of
burglary of a habitation and sought release to mandatory supervision.

## What the court held

The offense was a first degree felony because the premises were a habitation,
not because of weapons or injury, so the bar to mandatory supervision in former
art. 42.18, § 8(c), which reached only burglaries punished under § 30.02(d)(2)
or (3), did not apply.

> "By its terms, the indictment alleges burglary as a first-degree felony
> because the premises were a habitation and does not allege weapons or injury."

The court also noted that the current Penal Code makes a habitation burglary
first degree only with a felony other than felony theft.

Results checked:

1. Burglary on both theories pleaded (§ 30.02(a)(1) and (a)(3)), first degree
   on 30 May 1990.
2. The same conduct on the day of the decision would be second degree.

## Formalization notes

- Governing date: the offense, 30 May 1990.
- "Habitation" is entered as `adaptedForOvernight`; the owner, consent and
  entry come from the indictment (`consentGiven` false, `bodyInside` true).
  The opinion does not say what part of the body or what object went in.
- The theft's grade is not stated: `theft` only, not `felony`.
- `armed` and `injuredOrTried` are false: neither is alleged.
- Not modelled: mandatory supervision (former Code Crim. Proc. art. 42.18,
  § 8(c); Gov't Code § 508.149), which is the question the court decided. The
  test is of the premise it rested on, the degree and its ground.
- Cluster 2936383 is Judge Keasler's concurrence in this case.

Not legal advice.
