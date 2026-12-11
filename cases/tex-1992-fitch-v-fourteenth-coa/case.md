# Fitch v. Fourteenth Court of Appeals

- Court: Supreme Court of Texas (original mandamus)
- Docket: D-2060
- Date: 1 July 1992
- CourtListener cluster: 1495000
- Citation: 834 S.W.2d 335 (Tex. 1992)

## Facts (from the opinion)

Bonnie Fitch applied for a place on the March 1992 Democratic primary ballot
as a candidate for judge of the 152nd District Court in Harris County. She did
not pay the filing fee and submitted a petition in lieu with 2,058 signatures.
The 152nd Judicial District is wholly contained in Harris County. The
Republican candidate, Harriet O'Neill, obtained mandamus in the Fourteenth
Court of Appeals removing Fitch from the ballot because of a defect in the
statement at the top of the petition pages. The Supreme Court held the defect
did not bar her candidacy and ordered the writ withdrawn.

## What the court said that the rules compute

- The petition bore "2,058 signatures — a number well beyond the statutory
  minimum of 750."
- Footnote 2: "the office of judge of the 152nd District Court falls within
  section 172.024(a)(10) ... the petition must have 250 signatures in addition
  to the 500 that would otherwise be required. See Tex.Elec.Code § 172.025."

The holding (the petition-heading defect was not fatal) is not computed by
the block.

## Formalization notes

- Block: `EL.PrimaryFilingFeeAndPetition`.
- Governing date: the filing of the application for the March 1992 primary
  (filing deadline 2 January 1992).
- Harris County population: 2,818,199 (1990 census), not in the opinion. The
  opinion's footnote gives the 1992 threshold as 850,000; today's (a)(10) and
  § 172.021(e) use 1.5 million. Harris County exceeds both.
- `V`, the gubernatorial vote in the county, is not in the opinion. The court's
  "500 that would otherwise be required" means 2% of it was at least 500; any
  `V` ≥ 25,000 gives 500, so 600,000 is used.
- The court of appeals' ruling turned on the wording of the petition heading,
  which the block does not model; no claim is made for it.

## Analysis

All four claims hold under today's text but are stale: the amendment history
the checker has starts in 2000 (the 1992 date is read as 1 January 2000), and
§ 172.024 was amended in 2003, 2005 (H.B. 1163, H.B. 964), 2009 (H.B. 328,
S.B. 1016), 2011 (H.B. 2702) and later. The opinion shows the population
thresholds were then 850,000, not today's 1.5 million (and 1.2 million for
(a)(8)). Harris County exceeds both, so a dated rule would give the same
results here. The 500/250 signature figures in §§ 172.025 and 172.021(e) are
the same as today's.
