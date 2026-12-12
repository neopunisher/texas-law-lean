# Triage: batch constitution-001

Block written for the group: `TxLaw.Rules.CN.BillOfRightsAndProperty` (CNBP below). Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 4141198 | Ex parte Flake | texcrimapp | 1911-10-11 | CNBP | no | Upheld a cold-storage occupation tax and its fine as police regulation; excessive fines have no rule, and no term of years or takings claim was decided. |
| 2399266 | City of Corsicana v. Wren | tex | 1958-11-05 | CNBP | no | The whole question under § 13 was whether airport operation was a long and well established source of city liability, or could be classed governmental by statute. `ClaimSource` takes that as given; the block has no "well established" input. |
| 1709352 | McCrary v. City of Odessa | tex | 1972-06-07 | CNBP | yes | `noticeBars` with the days as a minor. `tex-1972-mccrary-v-city-of-odessa-1709352` |
| 1627824 | Ex parte Granviel | texcrimapp | 1978-02-01 | CNBP | no | Lethal injection not cruel as a method and no unlawful delegation to a public official; `deathPenaltyCruelPerSe` is a constant with no facts, `privateDelegationUpheld` is for private delegates. |
| 2407818 | Sax v. Votteler | tex | 1983-04-06 | CNBP | yes | `limitationsBars` for the minor and for the parents. `tex-1983-sax-v-votteler-2407818` |
| 2437131 | Nelson v. Krusen | tex | 1984-10-17 | CNBP | yes | `limitationsBars`, undiscoverable injury. `tex-1984-nelson-v-krusen-2437131` |
| 2432899 | LeCroy v. Hanlon | tex | 1986-07-02 | CNBP | yes | `filingFeeViolates`. `tex-1986-lecroy-v-hanlon-2432899` |
| 1768783 | Travelers Indemnity Co. of Illinois v. Fuller | tex | 1995-02-16 | CNBP | yes | `abrogationViolates` for a statutory wrongful death claim. `tex-1995-travelers-indemnity-v-fuller-1768783` |
| 2405699 | Sonnier v. State | texcrimapp | 1996-01-10 | CNBP | no | The § 13 point on art. 37.071 was overruled as inadequately briefed; the other points are evidence, jury selection and charge rulings no block computes on these facts. |
| 1686964 | Medina v. Herrera | tex | 1996-09-19 | CNBP | yes | `abrogationViolates` with no statute abolishing the claim; fails (gives `none`). `tex-1996-medina-v-herrera-1686964` |
| 2382125 | Federal Sign v. Texas Southern University | tex | 1997-10-02 | CNBP | yes | `abrogationViolates` against the State. `tex-1997-federal-sign-v-texas-southern-2382125` |
| 3008314 | Walters v. Cleveland Regional Medical Center | tex | 2010-03-12 | CNBP | yes | `limitationsBars`, fact issue on reasonable time. `tex-2010-walters-v-cleveland-regional-3008314` |
| 4263101 | Brown v. State | texcrimapp | 2015-01-26 | CNBP | no | Not an opinion: appointed counsel's Anders brief. No court applied anything. |
| 4272859 | Frels v. State | tex | 2015-06-25 | CNBP | no | Not an opinion: appellant's petition for discretionary review. |
| 4279275 | Ex parte Ainsworth | tex | 2015-09-24 | CNBP | no | Not an opinion: applicant's appellate brief. |
| 10018417 | EBS Solutions, Inc. v. Hegar | tex | 2020-05-08 | CNBP | yes | `prepaymentViolates` with the inability exception. `tex-2020-ebs-solutions-v-hegar-10018417` |
| 4872530 | Data Foundry, Inc. v. City of Austin | tex | 2021-04-09 | CNBP; Precedent.Standing | no | Standing turned only on whether a rate every ratepayer pays is a "particularized" injury; `justiciable`, `concreteParticularized` and `injuryIfClaimValid` take that answer as an input. |
| 10794311 | Ex parte Martinez | texcrimapp | 2026-02-12 | PE.CapitalMurder | yes | Nothing decided under § 13; the reformed sentence is `alternativeOn` (§ 12.31). `texcrimapp-2026-ex-parte-martinez-10794311` |
| 2464961 | Ashworth v. State | texcrimapp | 1967-07-19 | CNBP | no | Held a punishment instruction in the two-stage trial within the Legislature's power to regulate jury trial under § 15; no block computes that. |
| 2376388 | State v. Credit Bureau of Laredo, Inc. | tex | 1975-11-05 | CNBP | yes | `juryPreserved`, `judgeMayDecideFact` for civil penalties. `tex-1975-state-v-credit-bureau-of-laredo-2376388` |
