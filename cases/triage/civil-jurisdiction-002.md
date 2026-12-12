# Triage: civil-jurisdiction-002

Block for the group: `TxLaw.Rules.CP.AppellateJurisdiction` (`AJ` below);
`CC` is `TxLaw.Rules.CP.CommonClaims`. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 895366 | Austin State Hospital v. Graham | tex | 2011-08-26 | AJ, CC | yes | (a)(5) by any vehicle; § 101.106(e) dismissal. `tex-2011-austin-state-hospital-v-graham-895366` |
| 5282933 | Loaisiga v. Cerda | tex | 2012-08-31 | AJ, CC | yes | (a)(9) appeal, conflict jurisdiction, cure extension; HCLC status itself not tested. `tex-2012-loaisiga-v-cerda-5282933` |
| 2831496 | Ross v. St. Luke's Episcopal Hospital | tex | 2015-05-01 | CC, AJ | yes | not an HCLC; one disputed statement about (a)(10). `tex-2015-ross-v-st-lukes-2831496` |
| 5447021 | Doctors Hospital at Renaissance v. Andrade | tex | 2016-05-27 | AJ | yes | § 22.225(d) review of a permissive appeal; merits (partnership liability) not modelled. `tex-2016-doctors-hospital-renaissance-v-andrade-5447021` |
| 5449394 | City of Magnolia 4A EDC v. Smedley | tex | 2017-10-27 | AJ | yes | both motions within (a)(8); the timeliness holding is not modelled. `tex-2017-city-of-magnolia-v-smedley-5449394` |
| 6241760 | Meyers v. JDC/Firethorne | tex | 2018-06-08 | none | no | holding is lack of redressability; `Precedent.Standing` takes that as an input. The (a)(8) appeal is only recited. |
| 4595753 | Burlington Resources v. Texas Crude Energy | tex | 2019-03-01 | none | no | construction of royalty assignments; the permissive appeal is recited, no jurisdiction rule applied. |
| 4598270 | Dallas Symphony Ass'n v. Reyes | tex | 2019-03-08 | AJ | yes | both defendants within (a)(6); scope of the appeal not computed. `tex-2019-dallas-symphony-v-reyes-4598270` |
| 4623439 | Scripps NP Operating v. Carter | tex | 2019-05-24 | AJ | yes | second (a)(6) appeal; "new and distinct motion" condition missing from block. `tex-2019-scripps-v-carter-4623439` |
| 4630007 | In re Geomet Recycling | tex | 2019-06-14 | AJ | yes | (b) stay of all proceedings. `tex-2019-in-re-geomet-recycling-4630007` |
| 4687178 | Town of Shady Shores v. Swanson | tex | 2019-12-13 | AJ | yes | (a)(8) and former § 22.225(c) conflict. `tex-2019-town-of-shady-shores-v-swanson-4687178` |
| 10018419 | University of the Incarnate Word v. Redus | tex | 2020-05-22 | none | no | whether a private university's police have sovereign immunity; no block computes it. Appealability was decided in 2017. |
| 10018444 | Bonsmara Natural Beef v. Hart of Texas Cattle Feeders | tex | 2020-06-26 | none | no | forfeiture of an arbitration appeal under § 51.016, which is not modelled; `a_forfeitedIfNotAppealed` is a constant about § 51.014. |
| 4866176 | In re Panda Power (ERCOT v. Panda) | tex | 2021-03-19 | none | no | mootness on merger into final judgment; no block computes it (the mootness modules take "no live injury" or a settlement as inputs). |
| 4866174 | In re Panda Power (dissent, separate cluster) | tex | 2021-03-19 | none | no | dissent only; the court's ruling is the mootness dismissal above. |
| 5292180 | In re American Airlines | tex | 2021-10-22 | none | no | apex-deposition mandamus; `Precedent.Mandamus` and `d_mayBePermitted` would take the court's conclusions as inputs. |
| 6462348 | Elephant Insurance v. Kenyon | tex | 2022-04-22 | none | no | duty; `Precedent.NegligentUndertaking` was written from this opinion and each deciding input would be the court's finding. The permissive appeal's scope is not computed. |
| 6473027 | Chen v. Razberi Technologies | tex | 2022-05-27 | AJ | yes | (a)(7) and the (b) stay (footnotes); the Rule 27.3 holding is not modelled. `tex-2022-chen-v-razberi-6473027` |
| 6476872 | Industrial Specialists v. Blanchard Refining | tex | 2022-06-10 | AJ | yes | refusal of a permissive appeal without specific reasons. `tex-2022-industrial-specialists-v-blanchard-6476872` |
| 9393492 | Mosaic Baybrook One v. Simien | tex | 2023-04-21 | AJ | yes | (a)(3) appeal and review of a refused permissive appeal. `tex-2023-mosaic-baybrook-v-simien-9393492` |
