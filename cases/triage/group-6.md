# Triage: group 6

Candidates from `data/raw/caselaw/selection/group-6.csv`, in CSV order.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 5447648 | Cary v. State | texcrimapp | 2016-12-14 | EL.JudicialContributionLimits | yes | `texcrimapp-2016-cary-v-state`: footnote states the $2,500 individual limit for a Collin County district race |
| 1495000 | Fitch v. Fourteenth Court of Appeals | tex | 1992-07-01 | EL.PrimaryFilingFeeAndPetition | yes | `tex-1992-fitch-v-fourteenth-coa`: (a)(10) office; 500 + 250 = 750 signatures |
| 10603737 | Stary v. Ethridge | tex | 2025-05-02 | FA.ProtectiveOrderDuration | no | Holds that due process requires clear and convincing evidence for a lifetime (a-1) order. That is a standard of proof; the block computes no result in dispute |
| 10614293 | Mehta v. Mehta | tex | 2025-06-20 | FA.SpousalMaintenance | yes | `tex-2025-mehta-v-mehta`: § 8.051(2)(C) eligibility (the evidentiary dispute itself is a block input) |
| 5286854 | Long v. Castle Texas Production | tex | 2014-03-28 | FI.JudgmentInterest | no | Decides which judgment's date postjudgment interest runs from after a remand that needs new evidence. That is the block's `rendered` input; the court computes no rate, amount or day count |
| 10603716 | American Pearl Group v. National Payment Systems | tex | 2025-05-23 | FI.UsuryCeilings | yes | `tex-2025-american-pearl-v-nps`: "maximum lawful interest rate is 28%" under § 303.009(c) |
| 1775696 | Palmer Well Services v. Mack Trucks | tex | 1989-07-12 | GV.JuryServiceQualificationsAndPay | yes | `tex-1989-palmer-well-v-mack-trucks`: juror under felony indictment disqualified (§ 62.102) |
| 895200 | City of Dallas v. Abbott | tex | 2010-02-19 | GV.PublicInformationDeadlines | yes | `tex-2010-city-of-dallas-v-abbott`: § 552.301(b) 10-business-day deadline measured from the clarified request |
| 4510289 | In re Xerox Corp. | tex | 2018-06-22 | HR.MedicaidFraudCivilRemedies | no | Mandamus on whether Chapter 33 proportionate responsibility and contribution apply to a TMFPA action; no § 36.052 amount is computed |
| 894821 | State Farm Life Ins. Co. v. Martinez | tex | 2007-02-09 | IN.InsurancePromptPayment | yes | `tex-2007-state-farm-life-v-martinez`: 60-day deadline missed before interpleader |
| 894900 | Lamar Homes v. Mid-Continent Cas. Co. | tex | 2007-08-31 | IN.InsurancePromptPayment | no | Certified questions: CGL "occurrence"/"property damage", and whether ch. 542 reaches a defense benefit (definition of "claim", § 542.051). No facts on deadlines |
| 4866177 | Hinojos v. State Farm Lloyds (majority) | tex | 2021-03-19 | IN.InsurancePromptPayment | yes | `tex-2021-hinojos-v-state-farm-lloyds`: partial payment before the deadline and full payment after |
| 4444052 | Abdalla v. Farmers Ins. Exchange | tex | 2017-07-05 | IN.InsurancePromptPayment | no | Not a high-court opinion: the text is the appellee's brief in the Amarillo court of appeals (07-17-00020-CV) |
| 4866178 | Hinojos v. State Farm Lloyds (dissent, Blacklock, J.) | tex | 2021-03-19 | IN.InsurancePromptPayment | no | Dissent in the same case; covered in `tex-2021-hinojos-v-state-farm-lloyds` |
| 6241761 | Tex. Workforce Comm'n v. Wichita County | tex | 2018-05-25 | LA.UnemploymentBenefitAmount | no | Holds that a worker on FMLA leave is "unemployed" (§ 201.091). The court expressly does not decide eligibility (§ 207.021) or the amount (§ 207.002) |
| 6241704 | ConocoPhillips Co. v. Koopmann | tex | 2018-03-23 | NR.OilGasProceedsTiming | no | Rule against perpetuities; holds § 91.402 does not preclude a common-law contract claim. No payment-timing computation |
| 1743667 | Newman v. State | texcrimapp | 1996-11-06 | PR.HomesteadSize | no | Whether homestead may be considered in an indigency determination; § 41.001 cited in passing, size never at issue |
| 9518710 | Bexar Appraisal District v. Johnson (majority) | tex | 2024-06-07 | PR.HomesteadSize | no | Disabled-veteran exemption under Tax Code § 11.131(b); Prop. Code § 41.002 (size) is not applied |
| 2431363 | Valdez v. Diamond Shamrock | tex | 1992-12-02 | PR.MechanicsLienDeadlines | yes | `tex-1992-valdez-v-diamond-shamrock`: affidavit filed 16 Sept 1986 was timely |
| 9393491 | Mosaic Baybrook One v. Cessor | tex | 2023-04-21 | PR.RentLateFees | no | Class certification (rigorous analysis; Rule 42(c)(1)(D) defenses). The court does not decide whether the $130 late fee violated § 92.019 |
| 6618792 | Miles v. Texas Central Railroad | tex | 2022-06-24 | SD.EminentDomainLetterTemplate | yes | `tex-2022-miles-v-texas-central`: § 2206.101 does not reach authority acquired in 2015 |
| 9400841 | Pecos County Appraisal Dist. v. Iraan-Sheffield ISD | tex | 2023-05-19 | TX.DelinquentTaxPenalty | no | Contingent-fee authority. § 31.02 is quoted only to say that taxes not yet imposed are not "delinquent"; no tax, payment date or penalty is at issue |
| 9518710 | Bexar Appraisal District v. Johnson (majority) | tex | 2024-06-07 | TX.ResidenceHomesteadExemption | no | Decided under § 11.131(b), which the block does not model; § 11.13(h) and (j) are discussed only to show that § 11.131 lies outside their limits |
| 9518709 | Bexar Appraisal District v. Johnson (dissent, Young, J.) | tex | 2024-06-07 | TX.ResidenceHomesteadExemption | no | Dissent; same § 11.131(b) question |
