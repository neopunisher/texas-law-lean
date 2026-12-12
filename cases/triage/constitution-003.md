# Triage: constitution-003

Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, art. XI § 5).
Cluster 895390 (*Edwards Aquifer Authority v. Day*) was already done. Not legal
advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1394023 | State v. Bristol Hotel Asset Co. | tex | 2002-02-14 | none | no | Whether a return of service of a commissioners' hearing notice is prima facie evidence; no § 17 rule applied and no block computes it. |
| 894509 | Sheffield Development Co. v. City of Glenn Heights | tex | 2004-03-05 | BillOfRightsAndProperty | no | Outcome is Penn Central weighing, which `regulatoryTaking` leaves `none`; the substantial-advancement finding is a fact field holding the court's own conclusion. |
| 894541 | City of Dallas v. Jennings | tex | 2004-06-25 | BillOfRightsAndProperty | yes | tex-2004-dallas-v-jennings-894541: no knowledge of harm, no taking. |
| 894842 | State v. Holland | tex | 2007-04-20 | BillOfRightsAndProperty | no | The only issue was whether the State acted under colour of contract; `actedUnderContract` is that conclusion. |
| 1496482 | Southwestern Bell v. Harris County Toll Road Authority | tex | 2009-04-03 | BillOfRightsAndProperty | yes | tex-2009-sw-bell-v-harris-county-1496482: FAILS. No compensable property interest; `Harm` has no field for one. |
| 895114 | City of San Antonio v. Pollock | tex | 2009-05-01 | BillOfRightsAndProperty | yes | tex-2009-san-antonio-v-pollock-895114: no knowledge of harm, no taking. |
| 5281307 | Texas Parks & Wildlife Department v. Sawyer Trust | tex | 2011-08-26 | BillOfRightsAndProperty | no | A title dispute seeking no compensation is not a takings claim; no definition computes this. |
| 3008274 | Hearts Bluff Game Ranch v. State | tex | 2012-08-31 | BillOfRightsAndProperty | no | Turns on the State's lack of permitting authority and causation, which `Harm` does not model; the knowledge facts were not decided. |
| 5444958 | Porretto v. Texas General Land Office | tex | 2014-07-03 | BillOfRightsAndProperty | no | Turns on whether assertions of title and leases take property; no field for it, and intent and public use were not decided. |
| 4280737 | Schrock v. City of Baytown (court of appeals memorandum opinion, despite the `tex` label) | tex | 2015-12-10 | BillOfRightsAndProperty | no | Summary judgment burden only (takings claim not conclusively negated), immunity and limitations; no merits rule applied that a block computes. |
| 5447277 | Harris County Flood Control District v. Kerr | tex | 2016-06-17 | BillOfRightsAndProperty | yes | tex-2016-flood-control-v-kerr-5447277: general flood risk is not knowledge of specific damage. |
| 6618790 | Miles v. Texas Central Railroad | tex | 2022-06-24 | none | no | The sample text holds only Justice Young's concurrence; the case is about statutory eminent-domain authority, which no block computes. |
| 10603750 | The Commons of Lake Houston v. City of Houston | tex | 2025-03-21 | BillOfRightsAndProperty | no | Police power does not negate a takings claim (no definition takes it); ripeness and standing turn on points that are themselves the inputs of `justiciable`. |
| 4205944 | Cravens v. State | texcrimapp | 1909-10-27 | none | no | Validity of a special act under art. III §§ 56-57; art. XI § 5 only as background on special-act charters. |
| 5175443 | Le Gois v. State | texcrimapp | 1916-11-15 | BillOfRightsAndProperty | no | Charter saloon limits upheld. The conflict flags of `ordinanceValid` would be the court's own conclusions, and the no-grant-needed rule has no input that could change the answer. |
| 4204650 | Walker v. Meyers | tex | 1924-11-26 | none | no | Tax limit for a city under art. XI § 4 (5,000 or fewer); `taxWithinCap` is § 5's cap. |
| 4209138 | City of Houston v. City of Magnolia Park | tex | 1925-10-21 | BillOfRightsAndProperty | yes | tex-1925-houston-v-magnolia-park-4209138: more than 5,000 in fact may adopt a charter. |
| 4160155 | City of Beaumont v. Fall | tex | 1927-02-09 | BillOfRightsAndProperty | yes | tex-1927-beaumont-v-fall-4160155: charter limitation contrary to general statute is invalid. |
| 4184251 | City of Wichita Falls v. Continental Oil Co. | tex | 1928-01-18 | BillOfRightsAndProperty | no | Holds only that the charter's origin does not matter to validity; no conflict was decided and `ordinanceValid` has no origin input. |
