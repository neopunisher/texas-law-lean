# Severance v. Patterson

- Court: Supreme Court of Texas (certified questions from the Fifth Circuit)
- Citation: 370 S.W.3d 705 (Tex. 2012); No. 09-0387
- Date: 30 March 2012 (opinion on rehearing; the 2010 opinion was withdrawn)
- CourtListener cluster: 5282053
- Why it is contested: it decides whether the public's right to use a Gulf
  beach follows the line of vegetation onto private lots after a storm.

## Facts

From the opinion of the Court (Wainwright, J.).

- Carol Severance bought three properties on Galveston Island's West Beach in
  April 2005, including a rental house on Kennedy Drive.
- "The parties do not dispute that no easement has ever been established on the
  Kennedy Drive property."
- A public easement over a parcel seaward of hers was established by a default
  judgment of 1 August 1975 (Hill v. West Beach Encroachment, No. 108,156).
  Justice Guzman's dissent says it was established by prescription, dedication
  and continuous use.
- Hurricane Rita, in September 2005, moved the line of vegetation landward. The
  seaward parcel was submerged or became wet beach. All of the house was then
  in the dry beach.
- The State claimed a portion of the property was on a public beachfront
  easement and that the house interfered with it.

The record as the opinion tells it is not wholly consistent. It says that before
Rita the house was landward of the vegetation line, and also that in 1999, after
Tropical Storm Frances, it was on a General Land Office list of houses seaward
of that line, and in 2004 was "wholly or in part" on the dry beach. The case
file follows the certified question and the Court's statement about Rita.

## What the court held (results checked)

"We hold that Texas does not recognize a “rolling” easement." Easements over
private dry beach change size and shape with gradual and imperceptible erosion
or accretion; avulsive events "do not have the effect of allowing a public use
easement to migrate onto previously unencumbered property". The State may prove
a new easement. The constitutionality of the presumptions of § 61.020(a) was
expressly not before the Court. Three Justices dissented.

The court answered certified questions; it did not enter judgment on the house.
The first two checks below apply its answer to the facts it recited.

- The house is not on a public beach after the storm, and is not removable on
  the strength of the old easement. Holds.
- The State's position that the house is now on a public beach is rejected.
  Agrees.
- Under a rolling-easement reading the same facts would give the State its
  result. Holds: the reading, not the facts, decides.
- Gradual movement would carry the easement; the wet beach stays public. Hold.

## Formalization notes

- Block: `NR.OpenBeaches` (ch. 61), new for this case.
- **The first two claims hold because the block adopts Severance's own answer**
  to a question the statute leaves open (`CaseLaw.rollingEasement`). Under
  `Carry.rolling` the same facts make the house a public beach. These claims
  test that the block applies the holding consistently with the statute's
  definition; they do not show that the text alone produces it.
- `change := .avulsive`: that a hurricane moved the line suddenly is the
  premise of the holding.
- `houseIfEroded` is a hypothetical. The opinion says easement boundaries "may
  move according to gradual and imperceptible changes in the mean high tide and
  vegetation lines"; that they so move from one owner's parcel onto a
  neighbor's, as this claim assumes, was not a question on these facts.
- `provenSeaward` lists the three grounds Justice Guzman's dissent attributes to
  the 1975 judgment; any one of them gives the same results.
- That the State may still prove an easement over the new dry beach (the court
  says it "must prove it") is the block's `proven_here_counts`, not a separate
  claim: putting a proven ground into the facts would only echo the result.
- `accessible` (a public road or ferry, § 61.001(8)) is not discussed in the
  opinion and is assumed.
- The dates: § 61.001(8) has read the same since 1991, so the same text governed
  in 2005 and on the day of the opinion.
- § 61.018(a-1), which bars suits to remove certain houses on a peninsula, is
  in the block but does not reach this lot: it is on Galveston Island's West
  Beach, not on a peninsula.
- Not modelled: takings (the third certified question was not reached), the
  § 61.025 disclosure Severance received, the moratorium orders, the sale of
  the house to the City in 2011.

## Analysis

Every claim agrees with the rules as read. What the block shows about the
statute itself:

- The ways the public can acquire the right are listed three different ways
  (§ 61.001(8) includes presumption; §§ 61.011(a), 61.013(a) and art. I § 33(a)
  do not; § 61.013(c) has estoppel and no presumption).
- § 61.020(a) makes the lot's location prima facie evidence of an easement even
  though no easement had been proven over it. The court said the
  constitutionality of that presumption was not before it.
- § 61.0171(a), added in 2013, lets the Land Commissioner suspend determination
  of an obliterated vegetation line, and says that for the order's duration the
  public beach extends 200 feet inland from mean low tide, without asking for a
  proven right.
