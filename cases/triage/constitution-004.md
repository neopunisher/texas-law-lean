# Triage: constitution-004

Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`. 20 opinions, all read; 6 testable.
Five pass and one (French, 1977) fails.

In the preemption cases, `ordinanceValid` takes the conflict finding as its
input. Where the only question was whether the words of a statute reach the
ordinance, setting that input would be restating the holding, so those are
marked not testable. LCRA and French are kept because neither statute says
anything about what cities may not do, so the inputs follow from the texts.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 4142277 | City of Sherman v. Municipal Gas Co. | tex | 1939-04-19 | BillOfRightsAndProperty | no | Whether a home rule city is a city "incorporated under the general laws" for Art. 1119; no block computes it. |
| 1687771 | Dallas County WCID No. 3 v. City of Dallas | tex | 1950-10-11 | BillOfRightsAndProperty | no | Delegation of the annexation power to home rule cities and abolition of a water district; neither is computed (`privateDelegationUpheld` is for private delegates). |
| 1471627 | State ex rel. Pan American Production Co. v. City of Texas | tex | 1957-05-22 | BillOfRightsAndProperty | no | Annexation is legislative and its reasonableness is not reviewed; only the classification of the power could be fed to `usurps`, and that is the holding. |
| 5207654 | Deacon v. City of Euless (first record) | tex | 1966-07-06 | none | no | Summary-judgment proof and a taxpayer's right to attack a void annexation under art. 970a; not computed. |
| 2408766 | Deacon v. City of Euless (second record) | tex | 1966-07-06 | none | no | Same opinion as 5207654. |
| 2399876 | Sitton v. City of Lindale | tex | 1970-06-03 | none | no | General law city's annexation needs consent under art. 974; not a home rule or art. XI § 5 question. |
| 1769716 | Lower Colorado River Authority v. City of San Marcos | tex | 1975-05-07 | BillOfRightsAndProperty | yes | `tex-1975-lcra-v-city-of-san-marcos-1769716` (thin: see case.md). |
| 1571832 | French v. State (original submission) | texcrimapp | 1977-02-16 | BillOfRightsAndProperty | yes | `texcrimapp-1977-french-v-state-1571832`; claim fails: no implied inconsistency in `ordinanceValid`. |
| 1774086 | French v. State (rehearings) | texcrimapp | 1978-11-15 | BillOfRightsAndProperty | no | Decided on the art. XVI § 1 oath of office, which no block computes; the ordinance question is tested under 1571832. |
| 2375709 | City of Houston v. Torres | tex | 1981-09-23 | BillOfRightsAndProperty | yes | `tex-1981-city-of-houston-v-torres-2375709` |
| 1515181 | Dallas Merchant's & Concessionaire's Ass'n v. City of Dallas | tex | 1993-06-03 | BillOfRightsAndProperty | no | The only issue is whether Alco. Bev. Code § 109.57 preempts a 300-foot location rule; `expresslyPreempted` would be the holding itself. |
| 2441524 | Proctor v. Andrews | tex | 1998-07-03 | BillOfRightsAndProperty | no | One Boll Weevil factor went against and seven for, where `privateDelegationUpheld` returns `none`; the home rule point is a statute's power to limit a city, decided on its clarity. |
| 1451635 | Wilson v. Andrews | tex | 1999-12-23 | BillOfRightsAndProperty | no | Turns on whether later amendments bind a city that adopted the Civil Service Act; the conflict input assumes the answer. Delegation and home rule points follow Proctor. |
| 894940 | City of Rockwall v. Hughes | tex | 2008-01-25 | BillOfRightsAndProperty | no | No private right to compel annexation arbitration; `measureViolates .courtSuppliesStatutoryWords` was written from this case and choosing it is the holding. |
| 9393495 | Hotze v. Turner | tex | 2023-04-21 | BillOfRightsAndProperty | no | Whether § 9.005(a)'s majority rule forbids a primacy clause on effectiveness is the only issue and would be the `cannotObeyBoth` input. |
| 9484882 | City of Dallas v. Employees' Retirement Fund | tex | 2024-03-15 | BillOfRightsAndProperty | no | A board veto over future ordinances is unenforceable (nonentrenchment; no alienation of city lawmaking power); no definition computes it. |
| 5175180 | American Bonding Co. of Baltimore v. Logan | tex | 1914-05-06 | BillOfRightsAndProperty | yes | `tex-1914-american-bonding-v-logan-5175180` (first step only: survival to heirs is not modelled). |
| 4155350 | City of Wichita Falls ex rel. Whitham v. Williams | tex | 1930-04-09 | BillOfRightsAndProperty | yes | `tex-1930-wichita-falls-v-williams-4155350` (regression: the block was written from it). |
| 5082016 | Lincoln v. Bennett | tex | 1941-11-12 | BillOfRightsAndProperty | yes | `tex-1941-lincoln-v-bennett-5082016` |
| 1504853 | County of Harris v. Shepperd | tex | 1956-05-02 | none | no | Local-law road tax invalid under art. VIII § 3; not computed. |
