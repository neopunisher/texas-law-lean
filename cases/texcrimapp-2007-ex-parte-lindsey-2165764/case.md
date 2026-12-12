# Ex parte Lindsey

- Court: Court of Criminal Appeals of Texas (per curiam)
- Decided: 13 June 2007
- CourtListener cluster: 2165764
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

The burglary was committed on 26 October 1994. The indictment alleged that
Lindsey entered a habitation with intent to commit a felony other than theft,
sexual assault. He was convicted in 1997 and sought release to mandatory
supervision.

## What the court held

The 1994 mandatory supervision statute barred release for first degree burglary
only if punished under § 30.02(d)(2) or (d)(3). The trial court found Lindsey
was convicted under (d)(1), so he was eligible. As the 1994 text of § 30.02(d)
the court quoted:

> "(1) the premises are a habitation; or (2) any party to the offense is armed
> with explosives or a deadly weapon"

Results checked:

1. First degree burglary on 26 October 1994.
2. The court's text of (d): on that day a habitation was by itself enough for
   first degree (checked on the same entry with intent only to steal).

## Analysis: the court quoted superseded words

Claim 2 fails under the block, and the block is right. S.B. 1067 (73rd Leg.,
ch. 900), art. 1, amended § 30.02(d) to read that the offense is first degree
if "(1) the premises are a habitation; and (2) any party to the offense entered
the habitation with intent to commit a felony other than felony theft", and
struck the armed party and injury grounds (`data/raw/session-laws/73R/
SB01067F.htm`, p. 121-26 to 122-7). The article took effect on 1 September 1994
and applies to offenses committed on or after that day (§§ 1.18, 1.19). The
offense was committed on 26 October 1994. The words the court quoted as the
"1994 version" are the text in force until 31 August 1994.

The degree in this case does not change (the pleaded intent to commit sexual
assault makes it first degree under either text). What it may affect is the
premise of the relief: under the amended text (d)(1) and (d)(2) are joint
requirements, so there is no conviction under (d)(1) alone, and "(d)(2)" is the
intent clause, not the weapon clause. The same act's art. 6 wrote art. 42.18,
§ 8(c)(11) with the references "(d)(2) or (d)(3)". How those references apply
to the amended subsection is not modelled and is not decided here.

## Formalization notes

- Governing date: the offense, 26 October 1994 (trial court's finding).
- "Sexual assault" is `assault` and `felony`; entry and lack of consent come
  from the conviction.
- Claim 2 is recorded as `#disputed`. It changes only the intent on the same
  facts, to isolate the habitation ground the court's quotation relies on.
- Not modelled: art. 42.18 § 8(c) and Gov't Code § 508.149; the aggravated
  assault and street-time points.

Not legal advice.
