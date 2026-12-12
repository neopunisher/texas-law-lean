# Mitchell v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 51140
- Decided: 1 December 1976 (543 S.W.2d 637)
- CourtListener cluster: 2430785
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Mitchell was indicted for aggravated robbery: in the course of committing theft,
with intent to obtain control of the property, he intentionally and knowingly
threatened and placed Serafin Calo in fear of imminent bodily injury and death
by using and exhibiting a deadly weapon, a chain. He pleaded guilty to
aggravated assault. The only evidence was his stipulation that he "did
intentionally and knowingly cause serious bodily injury to Serafin Calo."

## What the court decided

Aggravated assault by causing serious bodily injury is not included in the
robbery as charged; only aggravated assault by threat with a deadly weapon is.
The stipulation did not support the conviction. Reversed and remanded.

> "The only aggravated assault that is a lesser included offense to the offense charged in the indictment is aggravated assault committed by intentionally and knowingly threatening Serafin Calo with imminent bodily injury by using a deadly weapon."

## Formalization notes

- The offense date is not given. The indictment is under the 1974 Penal Code, so
  it was committed on or after 1 January 1974, the date used. Art. 37.09 has not
  been amended since then.
- The charged offense takes its facts from the indictment (the pleadings
  approach): theft, intent to control the property, the threat, the fear, the
  deadly weapon. It alleges no injury actually caused (`injury := 0`).
- "Using and exhibiting a deadly weapon" includes using one, so both offenses
  use the words "uses a deadly weapon".
- The serious-bodily-injury form requires injury level 2 to the complainant;
  its mental state is the statute's least, reckless (§§ 22.01(a)(1),
  22.02(a)(1), 1974).
- Not modelled: sufficiency of a stipulation to support a plea.

## Stale marks

The checker marks both claims *stale* because the block's other primary
sections (arts. 36.14, 37.07) were amended after 1974 and these rules take no
`Day`. Art. 37.09, the only article these claims rest on, has not been amended
since 1974.

Not legal advice.
