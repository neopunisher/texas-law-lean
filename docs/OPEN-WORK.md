# Open work

Generated 2027-01-01 by `python3 -I tools/open_work.py .` from the tools' outputs; do not edit by hand. Everything ambiguous, missing or left to do in one place: first what a lawyer should look at, then sources that are missing, then the engineering work.

| | |
|---|---|
| Case results the rules do not reproduce | 1 |
| Court readings that differ from a block, not yet applied | 2 |
| Court answers recorded (`Ruling`) | 54: 13 rewrote a block, 19 rest on a court of appeals |
| Open questions (`Settled` stubs), state law | 1,180 |
| Open questions, Houston ordinances | 464 |
| Interpretive choices marked "A choice", state law | 1,108 |
| Case claims (3638): hold / disputed / fail / stale / no dated version | 2178 / 37 / 1 / 1415 / 7 |
| Sections a rules block cites | 2,818 of 123,382 (2.3%) |

Every block was written by a model and checked by another model. The kernel proves each definition does what its comment says; it cannot prove the comment states Texas law. Read a block against the statute before relying on it.

## 1. For a lawyer to check

### 1.1 Case results the rules do not reproduce

A real opinion's result that a block, applied to the case's facts under the text in force on the case's date, does not give. Each case's `case.md` has an analysis.

- [tex-1941-state-v-hale-4190509](../cases/tex-1941-state-v-hale-4190509/case.md): The overflow damage is compensable under art. I § 17 — the rules give `false`, the court `true`.

### 1.2 A court read the text differently, and the block does not follow yet

Found by the case-law search; the rewrite was left undone because it was too large to make safely in that pass.

- **BC.DtpaDamagesAndNotice.CaseLaw.courtAbatementNeedsTimelyPlea** (Hines v. Hash, 843 S.W.2d 464, 469 (Tex. 1992)): Hines held that a defendant must request abatement with the answer or very soon after it, and that a late request waives the objection to lack of notice. That fits the assumed answer (no court abatement without a timely plea). But Hines read the pre-1995 § 17.505, which had no plea-in-abatement provisions at all. The 1995 amendment (Acts 1995, ch. 414, eff. 9/1/1995; results/section-amendments.csv BC,17.505,1995-09-01) added (c)'s 30-day plea window and (d)'s two kinds of abatement. Whether (d)'s first sentence depends on a timely (c) plea is a question about the new text, which Hines never …
- **CR.CriminalLimitations.CaseLaw.yearIs365Days** (Ex parte Vieira, No. PD-0690-22 (Tex. Crim. App. Sept. 27, 2023) (published)): The court counts calendar years, not 365-day years. It held the two-year period running from July 7, 2019 was 731 days because 2020 was a leap year, and set the last day at July 8, 2021, "regardless of whether there is a leap year". The file's `Period.days` (365 * y) puts the last day at July 7, 2021, one day early whenever the period contains Feb. 29. I did not apply this for two reasons. (1) The leap-day point did not decide the case: the July 9 indictment was late under either reading. (2) Calendar years cannot be expressed in the file's plain day-number `Dates` without a calendar or a …

### 1.3 Answers that rewrote a block

The block's first reading was wrong, and its definitions now follow the court. Check the court's answer still governs the current text (`currency`).

- **PE.RepeatFelonyOffenders.CaseLaw.oneConvictionTwoUses**: McWilliams v. State, 782 S.W.2d 871, 874-875 (Tex. Crim. App. 1990). No. McWilliams and Ramirez v. State, 527 S.W.2d 542 (1975), decide it for a conviction that is an element of the offense. Hernandez v. State (Tex. Crim. App. Sept. 18, 1996) (per curiam, CourtListener cluster 5263998, whose text is not among the candidate opinions) applies it to § 12.35(c)(2): 'The State is not permitted to use the same prior conviction more than once in the same prosecution.'
- **Theft.CaseLaw.whichGradeGoverns**: Earls v. State, 707 S.W.2d 82, 86-87 (Tex. Crim. App. 1986). When a theft meets more than one grading subdivision (there theft from a person, a felony regardless of value, and the value grades), no subdivision automatically governs: the State may charge under any subdivision the conduct meets, and the grade is the one charged and proved. The highest grade is what the State gets if it charges the highest.
- **PE.VoluntaryIntoxication.CaseLaw.involuntaryIntoxication**: Mendenhall v. State, 77 S.W.3d 815, 817-18 (Tex. Crim. App. 2002). Yes, as a form of insanity under § 8.01(a): as a result of a severe mental defect caused by involuntary intoxication, the actor did not know that his conduct was wrong. Intoxication is involuntary if the actor exercised no independent judgment or volition in taking the intoxicant. The defense is not available to one who was unconscious or semi-conscious, whose answer lies in the absence of a culpable mental state or of a voluntary act.
- **CR.CriminalLimitations.CaseLaw.calendarYears**: Ex parte Vieira, No. PD-0690-22 (Tex. Crim. App. Sept. 27, 2023). Calendar years, not 365 days each: two years from July 7, 2019, took in 29 February 2020, and the last day to indict was July 8, 2021. The court did not have a 29 February offense; `plusYears` ends such a year on 28 February, as § 311.014(c) counts months, which the opinion did not decide for limitations.
- **CR.CriminalLimitations.CaseLaw.absenceBeforeAccusation**: Ex parte Matthews, 933 S.W.2d 134 (Tex. Crim. App. 1996). No. "The accused" is one effectively accused; a person who left Texas before any complaint, arrest or charge was not, and limitations ran while she was away. One judge concurred only in the judgment (he would require an arrest); one dissented, reading "the accused" as the person now accused.
- **GV.OpenMeetingsNotice.CaseLaw.identifyingTheEmergencyIsCondition**: Cooksey v. State, 377 S.W.3d 901, 906–07 (Tex. App.—Eastland 2012). A notice that does not clearly identify the emergency or urgent public necessity does not get the emergency posting period of § 551.045(a). As Piazza v. City of Granger, 909 S.W.2d 529, 533 (Tex. App.—Austin 1995, no writ) (opinion 2452199) held under the former article.
- **CR.HabeasCorpus.laterAdministrationClaim**: Ex parte Whiteside, 12 S.W.3d 819, 821-22 (Tex. Crim. App. 2000) (en banc) (on reh'g). Yes. Once an application challenging the conviction has been finally disposed of, every later application about the same conviction is subject to § 4, including one that attacks only the administration of the sentence, such as a time-credit claim. (The reverse order does not trigger the bar: an earlier application that did not challenge the conviction, Ex parte Evans, 964 S.W.2d 643.)
- **CP.TcpaMotionTimeline.CaseLaw.lateRuling**: First Sabrepoint Capital Mgmt., L.P. v. Farmland Partners Inc., 712 S.W.3d 75 (Tex. 2025) (No. 23-0634, slip op. at 10-13, Apr. 25, 2025). Yes. A ruling after the § 27.005(a) deadline is not void: the trial court keeps its plenary power to reconsider the motion after it is denied by operation of law under § 27.008(a), and its later ruling takes effect. Granting the motion late is error, but harmless and not a ground for reversal if made within the 20 days in which the movant could have appealed the denial.
- **CP.TortClaimsNoticeAndCaps.CaseLaw.actualNoticeNeedsFault**: Univ. of Tex. Sw. Med. Ctr. at Dallas v. Estate of Arancibia, 324 S.W.3d 544, 548 & n.2 (Tex. 2010) (citing Cathey v. Booth, 900 S.W.2d 339, 341 (Tex. 1995)). No. The unit must also be subjectively aware of its alleged fault (at 549, following Tex. Dep't of Crim. Justice v. Simons) and know the identity of the parties (note 2).
- **CP.TcpaMotionTimeline.CaseLaw.counterclaimException**: John Doe v. Cruz, 683 S.W.3d 475 (Tex. App.—San Antonio 2023, no pet.) (op. on reh'g). Only the fee award. When a compulsory counterclaim is dismissed, court costs are still mandatory under § 27.009(a)(1) and sanctions still discretionary under (a)(2); attorney's fees are available only under (c).
- **CP.TheftLiabilityAct.CaseLaw.whoPrevails**: Glattly v. Air Starter Components, Inc., 332 S.W.3d 620, 641–42 (Tex. App.—Houston [1st Dist.] 2010, pet. denied). A plaintiff who obtains a finding that the defendant committed theft but is awarded $0 in damages has not 'prevailed' under § 134.005(b) and recovers no attorney's fees; prevailing requires liability plus relief (damages). Followed by Kellmann v. Workstation Integrations, Inc., 332 S.W.3d 679, 686–87 (Tex. App.—Houston [14th Dist.] 2010) (opinion 2286005).
- **PR.HomesteadSize.CaseLaw.priorEncumbrance**: Inwood North Homeowners' Ass'n v. Harris, 736 S.W.2d 632, 635 (Tex. 1987). A lien that attached before the property became homestead is not defeated by the homestead claim; the assessment lien of a declaration recorded before the owners took title could be foreclosed.
- **CN.BillOfRightsAndProperty.CaseLaw.timeAfterDisability**: Weiner v. Wasson, 900 S.W.2d 316, 321 (Tex. 1995). Where art. I § 13 keeps a limitations statute from running against a minor, the minor is not limited to a reasonable time after turning eighteen: the general tolling and limitations statutes (Civ. Prac. & Rem. Code §§ 16.001, 16.003) apply, which give two years for personal injury.

### 1.4 Answers that rest on a court of appeals

Binding in that district only; another district may disagree, and the Supreme Court of Texas or Court of Criminal Appeals has not decided.

- **CP.HealthCareLiabilityCaps.CaseLaw.bothCapsApplyToDeathClaims**: THI of Tex. at Lubbock I, LLC v. Perea, 329 S.W.3d 548, 587 (Tex. App.—Amarillo 2010)
- **CR.AppealsArrestAndStrikes.weekendExtends**: State v. White, 248 S.W.3d 310, 312-13 (Tex. App.—Austin 2007, no pet.)
- **GV.PublicInformationDeadlines.CaseLaw.dateRequested**: Olibas v. Gomez, 242 S.W.3d 527, 533 (Tex. App.—El Paso 2007)
- **FA.SpousalMaintenance.CaseLaw.marriageMeasuredWhen**: Hutcherson v. Hutcherson, No. 03-24-00297-CV, slip op. at 34–37 (Tex. App.—Austin Mar. 19, 2026)
- **GV.OpenMeetingsNotice.CaseLaw.identifyingTheEmergencyIsCondition**: Cooksey v. State, 377 S.W.3d 901, 906–07 (Tex. App.—Eastland 2012)
- **CP.CommonClaims.CaseLaw.preReportDepositions**: In re Huag, 175 S.W.3d 449, 456 (Tex. App.—Houston [1st Dist.] 2005, orig. proceeding)
- **CP.CivilLimitations.CaseLaw.concurrentDisabilitiesNotTacking**: Gribble v. Layton, 389 S.W.3d 882 (Tex. App.—Houston [14th Dist.] 2012, pet. denied)
- **GV.ComputationOfTime.CaseLaw.yearsCountedAsMonths**: Salahat v. Kincaid, 195 S.W.3d 342, 343-44 (Tex. App.—Fort Worth 2006, no pet.)
- **CP.CommonClaims.CaseLaw.oldCorporation**: Alta Mesa Holdings, L.P. v. Ives, 488 S.W.3d 438, 452-55 (Tex. App.—Houston [14th Dist.] 2016, pet. denied)
- **CP.TcpaMotionTimeline.CaseLaw.counterclaimException**: John Doe v. Cruz, 683 S.W.3d 475 (Tex. App.—San Antonio 2023, no pet.) (op. on reh'g)
- **GV.PromptPaymentAct.CaseLaw.politicalSubdivisionDispute**: State v. Mid-South Pavers, Inc., 246 S.W.3d 711, 732 (Tex. App.—Austin 2007)
- **CP.TheftLiabilityAct.CaseLaw.whoPrevails**: Glattly v. Air Starter Components, Inc., 332 S.W.3d 620, 641–42 (Tex. App.—Houston [1st Dist.] 2010, pet. denied)
- **CP.SupersedeasSecurityCap.CaseLaw.negativeNetWorth**: G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 846 (Tex. App.—Dallas 2006, no pet.)
- **CP.SupersedeasSecurityCap.CaseLaw.netWorthMeaning**: G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 840, 845–46 (Tex. App.—Dallas 2006, no pet.)
- **FI.UsuryCeilings.CaseLaw.writtenGetsWeekly**: Threlkeld v. Urech, 329 S.W.3d 84, 89 (Tex. App.—Dallas 2010)
- **PR.SecurityDeposit.CaseLaw.presumptionRebuttable**: Shamoun v. Shough, 377 S.W.3d 63, 72 (Tex. App.—Dallas 2012, pet. denied)
- **FA.SpousalMaintenance.CaseLaw.whoseIncome**: Wallace v. Wallace, No. 04-22-00419-CV, slip op. at 4–6 (Tex. App.—San Antonio Feb. 28, 2024)
- **BC.DtpaStateEnforcementPenalties.CaseLaw.restorationLookback**: Thomas v. State, 226 S.W.3d 697, 710 (Tex. App.—Corpus Christi 2007, pet. dism'd)
- **CP.TheftLiabilityAct.CaseLaw.excessAdditional**: Beaumont v. Basham, 205 S.W.3d 608, 620, 625 (Tex. App.—Waco 2006, pet. denied)

### 1.5 Open questions

Questions the text leaves open and no Texas court in the CourtListener slice has answered. Each block computes with the reading under **Assumed**; the stub `theorem …_settled : Settled … := sorry` marks it. **Search** says why the 2026-12-11 case-law search left it open, and **Wider search** what the 2026-12-23 one turned up. Readers saw short excerpts, so "none found to decide it" does not mean no opinion does. Criminal grading and punishment (PE, HS, CR), limitation periods, damages caps and deadlines carry the most weight.

<details><summary><b>AG.AgCivilPenaltySplitTemplate</b> (3) — <code>TxLaw/Rules/AG/AgCivilPenaltySplitTemplate.lean</code></summary>

- **fractionalCentSplit** (AG 71.059, AG 71.117, AG 74.008): Under (c), second sentence, when 50 percent of the recovery, or its equal division among the local governments first instituting the suit, is not a whole number of cents, how is the fraction allocated?
  - Assumed: The local half is rounded down, each local government's equal share is rounded down, and every leftover cent goes to the General Revenue Fund (`localEach`, `grShare`).
  - Search: No relevant opinion. The packet reports that no Texas opinion in the CourtListener slice cites Ag. Code §§ 71.059, 71.117 or 74.008. A grep of all 3,103 opinions for those section numbers found only unrelated sections with similar numbers (Health & Safety Code § 574.008, Local Gov't Code § 174.008, …
  - Wider search: no further candidate
- **partialGroupingOfDays** (AG 71.059, AG 71.117, AG 74.008): Under (a), second sentence ("Each day a violation continues may be considered a separate violation"), may a tribunal count some days of a continuing violation separately and group others, or must it count either one violation or one per day?
  - Assumed: Any number of violations from 1 to the number of days may be counted (`aCountAllowed`, `aTotalAllowed`).
  - Search: No relevant opinion. No opinion on disk cites §§ 71.059, 71.117 or 74.008, or construes the phrase "each day a violation continues may be considered a separate violation" in these sections. The Agriculture Code opinions that do turn up (2408490 and 9768158, Boll Weevil Subchapter 74D) concern …
  - Wider search: no further candidate
- **secondSentenceGoverns** (AG 71.059, AG 71.117, AG 74.008, GV 311.026): For penalties recovered in a suit first instituted by a local government, does (c)'s second sentence (50 percent to General Revenue, 50 percent to the local governments) displace the first sentence (all penalties collected deposited to General Revenue)?
  - Assumed: Yes: the second sentence is read as an exception to the first, under Gov't Code § 311.026 (`grShare`).
  - Search: No relevant opinion. All 15 packet candidates (for example Cantu v. State, 842 S.W.2d 667; In re Allcat Claims Service, 356 S.W.3d 455; Lomax v. State, 233 S.W.3d 302) cite Gov't Code § 311.026 only for the general rule that a specific provision prevails over a general one, and apply it to …
  - Wider search: no further candidate

</details>

<details><summary><b>AG.AquacultureTheftGrading</b> (3) — <code>TxLaw/Rules/AG/AquacultureTheftGrading.lean</code></summary>

- **ruleUnder134_020** (AG 134.023, AG 134.020): Is violating a rule adopted under § 134.020(a) a violation "of Section 134.020" made Class B by § 134.023(b), or a rule violation left at Class C by § 134.023(a)?
  - Assumed: Class C: (b) reaches § 134.020 itself only (`b`, `grade`), not rules under it (`bWithRules`, `gradeWithRules`).
  - Search: No opinion in the corpus cites § 134.020 together with § 134.023, and the packet lists no candidates. The only mention of § 134.023 anywhere is the passing Boll Weevil citation, which does not reach whether breaking a rule adopted under § 134.020(a) is Class B or Class C. Stub left unchanged.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **takingVsControl** (AG 134.023, AG 134.022): Do § 134.023(c) and (d), which reach a violation of § 134.022(b) committed "by taking" cultured species, also reach violations committed by otherwise acquiring or exercising control over them (e.g. receiving them knowing they were stolen)?
  - Assumed: No: "by taking" is a condition, so other violations of § 134.022(b) fall to Class C under § 134.023(a) (`c`, `d`, `grade`), not the broad reading (`gradeBroadTaking`).
  - Search: No Texas opinion in the corpus construes Agriculture Code § 134.022 or § 134.023. The packet lists no candidates for it. A grep of all 3,103 opinions finds § 134.023 only in Texas Boll Weevil Eradication Foundation v. Lewellen, 952 S.W.2d 454 (Tex. 1997), in the majority (2408490) and the Cornyn …
  - Wider search: no further candidate
- **agOrPenalCode** (AG 134.023, PE 31.03, GV 311.026): When an appropriation of cultured species is both a violation of Agriculture Code § 134.022(b) and theft under Penal Code § 31.03(a), must it be graded under § 134.023(c)–(d), or may it be prosecuted and graded under § 31.03(e)?
  - Assumed: Graded under § 134.023, the special provision, per Gov't Code § 311.026(b) (`chargedGrade`).
  - Search: The candidates are general in pari materia / Gov't Code § 311.026 cases: Burke v. State, 28 S.W.3d 545 (Tex. Crim. App. 2000); Cheney v. State, 755 S.W.2d 123 (Tex. Crim. App. 1988); Cantu; Mills-line cases; and Supreme Court of Texas cases. They state the test. When statutes are in pari materia …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>AG.InspectionFeeLatePenalties</b> (6) — <code>TxLaw/Rules/AG/InspectionFeeLatePenalties.lean</code></summary>

- **advanceMinimumCounts** (AG 63.072, AG 63.071, AG 141.072, AG 141.071): Does the $100 advance minimum annual inspection fee of §§ 63.071(d) and 141.071(d) count toward 'the total amount of inspection fees in a year' (§ 63.072(a)) or the 'tonnage fees' a facility generates (§ 141.072(a)-(b)), so that every tonnage payer reports quarterly?
  - Assumed: No: only the fees the year's distribution produces count (`total`, `s141_072_a`), not the minimum (`totalWithMinimum`, `tonnageWithMinimum`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **penaltyRounding** (AG 63.073, AG 141.073): When 15 percent of the inspection fee due under §§ 63.073(a), 141.073(a) is not a whole number of cents, how is it rounded?
  - Assumed: Down to a whole cent (`penaltyAmount`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **feedCancellationNotice** (AG 141.073): In § 141.073(b), 'fails to pay ... within that time period after notice': is notice a condition of cancellation for failing to pay before the 61st day, or does the time to pay run from notice?
  - Assumed: Notice is a condition of cancellation; the period still ends before the 61st day after the quarter (`s141_073_b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **feedPenaltyAnnualReporters** (AG 141.073, AG 141.072): Does § 141.073(a), which speaks of 'a quarterly report' and 'the last day of a quarter', impose a penalty on an annual reporter under § 141.072(b) who pays the fee late?
  - Assumed: No: § 141.073(a) reaches only quarterly reporters (`s141_073_a_applies`), not annual reporters paying late (`s141_073_a_appliesAlt`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **zeroFeeCountsAsPaid** (AG 63.072, AG 63.073, AG 141.072, AG 141.073): When the inspection fee due for a period is $0 (no tonnage, or a fee the advance minimum covers), is the fee 'paid' as §§ 63.072, 141.072 require, so that only the report's timing can trigger a penalty under §§ 63.073(a), 141.073(a) and nothing is 'delinquent' under (b)?
  - Assumed: Yes: a $0 fee counts as paid whatever the payment day (`feePaidBy`, `feePaidBefore`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **beforePeriodsExtend** (GV 311.014, AG 63.073, AG 141.073): §§ 63.073(b) and 141.073(a)-(b) speak of days 'before the 61st day' or 'before the 31st day' following the last day of a quarter. When the 60th or 30th day is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) extend the period to the next business day?
  - Assumed: Yes: the period's last day is the 60th or 30th, and it is extended (`extended`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>AG.PesticidePenalties</b> (3) — <code>TxLaw/Rules/AG/PesticidePenalties.lean</code></summary>

- **floorAgainstCap** (AG 76.156): Under § 76.156(b), when more than 500 violations relate to a single incident, does the $25,000 per-incident cap also lower the $50-per-violation minimum, or does the minimum (which would then exceed the cap) govern?
  - Assumed: The cap governs: the minimum is the lesser of $50 per violation and $25,000 (`S156.bLo`).
  - Search: No opinion answers it, so the stub is unchanged. The packet's only candidate is In re Google, LLC (Tex. App.—15th Dist. 2025, opinion 11198460). It names Agric. Code § 76.156 once, in footnote 23 of a separate opinion, as one entry in a list of statutes that let the Attorney General sue for civil …
  - Wider search: no further candidate
- **adminAfterCivil** (AG 76.1555, AG 76.156): After a civil penalty has been recovered under § 76.156, may the department still assess an administrative penalty under § 76.1555 for the same violation, so that the two add up?
  - Assumed: No. The most recoverable is the larger of the two maxima, not their sum.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **exemptionAndAdminPenalty** (AG 76.185, AG 76.1555): Does the § 76.185 exemption from a "criminal or civil penalty" also exempt the owner or lessee from an administrative penalty under § 76.1555?
  - Assumed: No. Chapter 76 names the administrative penalty separately from the civil penalty, so only the § 76.156 civil penalty and the criminal penalty are lifted.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>AL.AlcoholExciseTaxes</b> (5) — <code>TxLaw/Rules/AL/AlcoholExciseTaxes.lean</code></summary>

- **diligenceReachesBeer** (AL 201.011, AL 203.10): Does § 201.011, placed in chapter 201 but naming no chapter, reach a late malt beverage tax payment, so that it is not 'delinquent' for the discount under § 203.10?
  - Assumed: Yes (`Discount.beerDelinquent` uses `Discount.delinquent`, which applies § 201.011).
  - Search: The packet reports that no Texas opinion in the corpus cites Alcoholic Beverage Code §§ 201.011 or 203.10. A grep of the opinions directory found no court opinion on the beer tax discount.
  - Wider search: no further candidate
- **sparklingRate** (AL 201.04, GV 311.026): Is sparkling wine taxed at the § 201.04(c) rate alone, or, as the words 'A tax is imposed' in each subsection literally give, at the (c) rate in addition to the (a) or (b) rate its alcohol content meets?
  - Assumed: The (c) rate alone (`Wine'.rate`), reading § 201.04 as one rate schedule.
  - Search: No relevant opinion. All 15 packet candidates (State v. Rosenbaum, Butler, State v. Mancuso, City of Dallas v. Mitchell, Cantu, SWEPCO v. Grant, Dillehey, Reata, Lomax, In re Lee, In re Allcat) are matched only because they cite Gov't Code § 311.026 as a general rule of construction for other …
  - Wider search: no further candidate
- **minimumIsFloor** (AL 201.03): Is the 'minimum tax' of § 201.03(c) a floor under the (a) rate, or the tax itself on each package between two ounces and a half pint?
  - Assumed: A floor: the package pays the larger of the (a) rate and the minimum (`Spirits.packageTax`).
  - Search: The only candidates are two Texas Attorney General opinions from 1983 (3899540, 4131371). They are about the gallonage tax on sales to military installations, not about the § 201.03(c) minimum, and AG opinions never count. A grep of the opinions directory for 'minimum tax' and 'gallonage' found no …
  - Wider search: no further candidate
- **diligenceExcusesDelinquency** (AL 201.011, AL 201.06): Is a late liquor tax payment that § 201.011 treats as complying with the timeliness requirements still 'delinquent at the time of payment' under § 201.06(b), so that the 2% discount is lost?
  - Assumed: No: such a payment is not delinquent and keeps the discount (`Discount.delinquent`, not `Discount.delinquentByDate`).
  - Search: The packet reports that no Texas opinion in the corpus cites Alcoholic Beverage Code §§ 201.011 or 201.06. The '201.011' hits in the directory are Labor Code § 201.011 (unemployment definitions), which is unrelated.
  - Wider search: no further candidate
- **dueDateOnAWeekend** (TX 111.053, TX 111.0021, TX 111.0022, AL 201.07, AL 203.03, GV 311.014): If the 15th named by § 201.07(a) or § 203.03(b) is a Saturday, Sunday or legal holiday, does Tax Code § 111.053(a), which speaks of a payment 'of any state tax', make the next business day the due date of the Alcoholic Beverage Code excise taxes?
  - Assumed: Yes (`Due.liquorOn`, `Due.beerOn`), with the holidays of the comptroller's list. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>AL.AlcoholHoursOfSale</b> (9) — <code>TxLaw/Rules/AL/AlcoholHoursOfSale.lean</code></summary>

- **specialHoursSectionsPrevail** (AL 105.01, AL 105.05, AL 105.051, AL 105.081, AL 105.082, GV 311.026): §§ 105.081, 105.051 and 105.082 allow sales or deliveries at times §§ 105.01(a) and 105.05(a) forbid, and neither general section lists them as exceptions. Do the special sections prevail under § 311.026(b)?
  - Assumed: Yes, each prevails for the holder it names; the text shows no manifest intent that the general provision prevail. They are not folded into `Liquor.permitted` or `Malt.permitted`.
  - Search: The candidates are general Supreme Court of Texas and Court of Criminal Appeals opinions applying Gov't Code § 311.026, such as City of Waco v. Lopez and Horizon/CMS v. Auld. None of them mentions §§ 105.051, 105.081, 105.082, 105.01 or 105.05 (a grep for 105.0x found 0 hits in each). So none …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **sundaySellCarriesOtherVerbs** (AL 105.03, AL 105.05): The Sunday sentences of §§ 105.03(b) and 105.05(b), and § 105.05(b)(1)-(2), say only 'sell'. Do they also permit offering for sale (and, for malt beverages, delivering) in those Sunday hours?
  - Assumed: Yes: the Sunday 'sell' carries the other verbs (`Malt.permitted`, `Mixed.permitted`), not verb by verb (`Malt.permittedLiteral`, `Mixed.permittedLiteral`).
  - Search: The only candidates are three Attorney General opinions (1983, Nov. 1986, July 1986), which never count. No court opinion on disk construes the Sunday sentences of §§ 105.03(b) or 105.05(b).
  - Wider search: no further candidate
- **wineMaltBorrowsWhoseHours** (AL 105.04, AL 105.05, AL 29.01): § 105.04 gives wine and malt beverage retailers 'the same' hours as § 105.05, which prescribes different hours for different holders ((b)(1), (b)(2), (c), (d)). Whose § 105.05 hours does each § 105.04 permittee take?
  - Assumed: The on-premise permit takes a retail dealer's on-premise licence's hours and the off-premise permit a retail dealer's off-premise licence's, without late hours (`WineMalt.standIn`, `WineMalt.permitted`).
  - Search: The packet lists no candidate opinions, and no opinion on disk construes § 105.04.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **mixedBeverageDeliveryOfLiquor** (AL 105.01, AL 105.03): § 105.01(a) bars delivering liquor 'Except as provided in Section 105.03', but § 105.03 speaks only of selling and offering for sale. Does a mixed beverage permittee's delivery of liquor at a time § 105.03 permits sales fall within the exception?
  - Assumed: No: § 105.03 excepts only selling and offering, so delivery stays under § 105.01(a) (`Mixed.governs`, `Liquor.permittedWithExceptions`).
  - Search: Santikos v. State (opinions 1653416 and 9857936) cites § 105.01 only in passing, about the hours of a club inspection. It does not address whether a mixed beverage permittee's delivery falls within the § 105.03 exception. The remaining candidates are Attorney General opinions, which do not count.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **maltPartialLateHoursFromMidnight** (AL 105.05): When a commissioners court or city adopts 'any part of the extended hours' under § 105.05(d), which part may it adopt: must it run from midnight, or may it be any interval between midnight and 2 a.m.?
  - Assumed: A part runs from midnight to the adopted end (`Place.orderUntil`, `Place.ordinanceUntil`, `Malt.d`).
  - Search: The packet lists no candidate opinions, and a grep of the opinion directory found no court opinion construing the 'any part of the extended hours' language in § 105.05(d).
  - Wider search: no further candidate
- **mondayAfterSundayHoliday** (AL 105.01, GV 311.021): When Christmas Day or New Year's Day falls on a Sunday, does § 105.01(b) ('Subsection (a) ... applies to the following Monday') close the whole Monday as (a)(1) closes the holiday, or only apply (a)(3) hours as on any other Monday?
  - Assumed: The whole Monday is closed, as (a)(1) closes the holiday; otherwise (b) has no effect (§ 311.021(2)) (`Liquor.b`, `Liquor.prohibited`).
  - Search: Every candidate is a Supreme Court of Texas or Court of Criminal Appeals opinion that cites Gov't Code § 311.021 for general statutory construction. None mentions § 105.01(b). Not one of the files on disk cites § 105.01(b) or decides how it applies to the Monday after a Sunday Christmas or New …
  - Wider search: no further candidate
- **mixedPartialLateHours** (AL 105.03, AL 105.05): Under § 105.03(d), may a commissioners court or city adopt only part of the midnight-to-2 a.m. extended hours for mixed beverages, given that § 105.05(d) says 'or any part of the extended hours' and § 105.03(d) does not?
  - Assumed: No: only an adoption of all the extended hours makes any of them effective under § 105.03(d) (`Mixed.d`).
  - Search: The only candidates are Attorney General opinions, which never count. One of them, JM-577 (opinions 4130892 and 3897420), addresses partial adoption under § 105.03(d) directly. No court opinion on disk decides the question.
  - Wider search: no further candidate
  - Attorney General (agrees): Tex. Att'y Gen. Op. No. JM-577 (1986): A commissioners court under § 105.03(d)(1) may adopt only the whole of the (c) extended hours or none of them; it may not adopt midnight-to-2 a.m. sales on some mornings but not others. The Legislature said the smaller county may adopt 'the extended hours prescribed in Subsection (c)', and could …
- **largeCountyReachesSmallCity** (AL 105.03, AL 105.05): Are premises inside a city below the population thresholds of §§ 105.03(c) and 105.05(c), but in a county above them, 'in a city or county' (c) describes, so that late hours apply there without a (d) ordinance?
  - Assumed: Yes: a large county brings all premises in it within (c), whatever the city (`Place.describedByC`).
  - Search: The only candidates are Attorney General opinions, which never count. No court opinion on disk decides whether a large county brings premises in a small city within §§ 105.03(c) and 105.05(c).
  - Wider search: no further candidate
- **whereTimeWindowsEnd** (AL 105.01, AL 105.03, AL 105.05): Does a window 'between' two times in §§ 105.03(b)-(c) and 105.05(b)-(c) include its closing instant (so that a mixed beverage sale at exactly 1 a.m. Sunday, 2 a.m. under § 105.03(c), or a Sunday noon sale without food is in the earlier window), and is exactly 10 a.m. or 9 p.m. 'before 10 a.m. or after 9 p.m.' under § 105.01(a)(3)?
  - Assumed: Half-open windows: the opening instant is in, the closing instant out (`between`, not `betweenClosed`); exactly 10 a.m. and exactly 9 p.m. are permitted under § 105.01(a)(3) (`Liquor.a3`).
  - Search: The only court opinion among the candidates is Santikos v. State, 836 S.W.2d 631 (Tex. Crim. App. 1992), opinions 1653416 and 9857936. It cites § 105.01 only in passing, noting that an 8:30 p.m. inspection fell within the hours liquor could be served. It says nothing about whether a window includes …
  - Wider search: no further candidate

</details>

<details><summary><b>AL.FurnishingAlcoholAndDramShop</b> (5) — <code>TxLaw/Rules/AL/FurnishingAlcoholAndDramShop.lean</code></summary>

- **purchaseIsProviding** (AL 2.02, AL 106.06): Has an adult who purchases an alcoholic beverage for a minor under 18, which someone else then hands over, 'served or provided' it to the minor under § 2.02(c)(2)(A)? § 106.06(a) names 'purchases ... for' separately from 'gives'.
  - Assumed: No: only handing it over counts (`Facts.gave`, `c2_02`); purchasing alone (`Facts.purchasedFor`) does not.
  - Search: § 2.02(c) was added in 2005 (H.B. 2868). No opinion on disk uses the phrase 'served or provided', and none construes § 2.02(c)(2)(A). The social-host candidates (Smith v. Merritt 1997, Reeder v. Daniel 2001, Kovar 1997, Morris v. Coors 1987) predate § 2.02(c) and apply common law or § 106.06 …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **anotherPerson** (AL 106.06): In § 106.06(c-1), does 'caused another person to suffer serious bodily injury or death' cover any person other than the minor, including the person who furnished the beverage?
  - Assumed: Yes: anyone other than the minor (`Facts.injuredAnother`, `cMinus1`).
  - Search: § 106.06(c-1) was added by H.B. 420, effective Sept. 1, 2023. No opinion on disk cites or construes § 106.06(c-1). All candidates in the packet predate the subsection (Reeder, Smith v. Merritt, Cornish 2005, Graves 2010, Smith v. East 2013, Frick 2022) or deal with other parts of § 106.06.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **tastingJudgedByOutcome** (AL 106.06, AL 106.16): Is a person 'lawfully providing an alcoholic beverage to a minor under Section 106.16' (§ 106.06(b)(2)) only when the minor in fact only tastes it without swallowing (§ 106.16(a)(2)), or is the provision lawful if made for a tasting that meets § 106.16(b)(1)-(4) whatever the minor then does?
  - Assumed: Every condition of § 106.16(b) must hold, including that the minor only tasted (`b16`, `b2`), not merely (b)(1)-(4) (`b2Provision`).
  - Search: The § 106.16 tasting provision that § 106.06(b)(2) now points to was added in 2015 (H.B. 909) and amended in 2021 (H.B. 1545). No opinion on disk construes it. The only on-disk opinions that cite § 106.16 are the F.F.P. v. Duenez versions (1450285, 2833661), and they cite the older server-training …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **saleIsGiving** (AL 106.06, AL 106.03): Does a person who sells an alcoholic beverage to a minor also 'give' it to the minor under § 106.06(a), or is a sale punishable only under § 106.03, with its criminal negligence requirement and identification defense?
  - Assumed: A sale is not giving: `a06` does not reach a sale (`Facts.sold`), unless the actor also purchased the beverage for the minor (`Facts.purchasedFor`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **dangerConjunctive** (AL 2.02): Does § 2.02(b)(1)'s 'a clear danger to himself and others' require a danger both to the intoxicated individual and to others, or is a danger to either enough?
  - Assumed: Both, as the words read (`dangerAnd`, `b02`).
  - Search: No opinion decides whether 'himself and others' is conjunctive. I grepped all opinions on disk for 'himself and/or others' near 'conjunctive' or 'disjunctive' and found nothing. F.F.P. v. Duenez (Tex. 2007) quotes 'himself and others' only to say the Act allows both first-party and third-party …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>AL.MinorAlcoholOffenses</b> (5) — <code>TxLaw/Rules/AL/MinorAlcoholOffenses.lean</code></summary>

- **whenIsMinorityMeasuredInC** (AL 106.071, AL 106.01, FA 51.02): § 106.071(c) applies if "shown at the trial ... that the defendant is a minor who is not a child". Is minority (and not being a child) measured at trial or when the offense was committed?
  - Assumed: At trial (`c071`, using `ageAtTrial`), not at the offense (`c071AtOffense`).
  - Search: No opinion construes § 106.071(c). The candidates are In re N.J.A. (Tex. 1999), Ex parte Waggoner, Hidalgo, Mercado, Vasquez, In re B.W., Calvin, Bannister and Lovell. They deal with juvenile-court jurisdiction and transfer, the Family Code § 51.02 'child' definition, and age at offense versus age …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichDaysDoesASuspensionCover** (AL 106.071, GV 311.014, AL 1.02): § 106.071(h) has a suspension take effect "on the 11th day after the date the minor is convicted", and (d)(2) sets its length ("30 days" and so on). Is the 11th day itself the first day of the suspension, so that a 30-day suspension after conviction on day c runs from day c + 11 through day c + 40?
  - Assumed: Yes: the 11th day is c + 11 (first day excluded, Gov't Code § 311.014(a)) and the suspension covers len days beginning that day (`suspendedOn`).
  - Search: No opinion construes § 106.071(h). Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007), and Ex parte Reynoso, 257 S.W.3d 715 (Tex. Crim. App. 2008), apply Gov't Code § 311.014 to other statutes: the end of a community-supervision term under Art. 42.12, and an Art. 11.071 filing deadline. Nesbit …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **doesDReachOneNoLongerAMinor** (AL 106.071): § 106.071(d)(1) and (d)(2) order community service and a license suspension or denial for "a minor" placed on deferred disposition or convicted. Do they apply to a defendant who was a minor at the offense but is 21 or older at disposition?
  - Assumed: Yes: (d) is applied by the count of priors alone, without testing minority at disposition (`d1Hours`, `d2Days`), unlike (c) as read by `c071`.
  - Search: No relevant opinion. Fowler (op. 2900382) is about driving while suspended under the Transportation Code. Cortez (op. 11130631) is about whether 'deferred adjudication' in the Occupations Code includes Art. 45.051 deferred disposition. Neither addresses whether § 106.071(d) reaches a defendant who …
  - Wider search: no further candidate
- **whatIsThisSectionInF** (AL 106.071): § 106.071(f)(1) counts a Title 3 adjudication for "conduct described by this section" and (f)(2) a deferred order "for an offense alleged under this section", but § 106.071 itself describes no conduct and creates no offense. Do these reach every offense to which the section applies under (a) (§§ 106.02, 106.025, 106.04, 106.05, 106.07)?
  - Assumed: Yes: "this section" in (f) means an offense to which the section applies under (a), so every such prior disposition counts (`f071`, `priorCount`).
  - Search: No opinion answers it. Only two candidates exist, Fowler v. State (El Paso 2002, op. 2900382) and Cortez v. TCOLE (15th COA 2025, op. 11130631). Fowler quotes Transp. Code § 521.342, which mentions § 106.071 only to exclude it. Cortez mentions § 106.071(i)'s wording in a footnote in passing. …
  - Wider search: no further candidate
- **doesHGovernPermits** (AL 106.071): § 106.071(d)(2) suspends a "driver's license or permit", but (h) fixes the start only of "a driver's license suspension". Does a permit suspension also take effect on the 11th day after conviction?
  - Assumed: Yes: `suspendedOn` is used for a license or a permit alike.
  - Search: No relevant opinion. The only candidates are Fowler (op. 2900382) and Cortez (op. 11130631), which do not address whether (h)'s rule on when a suspension takes effect also covers a permit suspended under (d)(2).
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.BreachNotice</b> (6) — <code>TxLaw/Rules/BC/BreachNotice.lean</code></summary>

- **maintainerTellsAg** (BC 521.053): Is a person who only maintains the data, and owes notice to its owner under (c), "a person who is required to disclose or provide notification" who must also tell the attorney general under (i)?
  - Assumed: Yes, on the words.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **scopeOfTheCap** (BC 521.151): Does the $250,000 per breach cap in § 521.151(a-1), worded "civil penalties under this section", also limit the per-violation penalties of (a)?
  - Assumed: Both totals are reported (`maxTotalCapOnNoticeOnly`, `maxTotalCapOnSection`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **scopeExceptionAndSixtyDays** (BC 521.053): Does the exception "as necessary to determine the scope of the breach and restore the reasonable integrity of the data system" extend the 60-day outer limit, or only the "without unreasonable delay" standard?
  - Assumed: It does not extend the 60th day (`individualNoticeBy`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **encryptedWithKey** (BC 521.002, BC 521.053): Is it a breach when encrypted name-and-number data is taken by someone with the key, although § 521.002(a)(2)(A) excludes encrypted data from "sensitive personal information"?
  - Assumed: Yes: § 521.053(a)'s specific words control (`breach`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **whichDateGoverns** (BC 521.053): When the notice periods changed, did the new period govern by the date of the breach, the date it was determined, or the date notice was due?
  - Assumed: The date the person determines the breach occurred.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **oneOfNameOrItemEncrypted** (BC 521.002): "If the name and the items are not encrypted": is the data sensitive when only one of the name and the number is encrypted?
  - Assumed: No: both must be unencrypted.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.DataBrokers</b> (3) — <code>TxLaw/Rules/BC/DataBrokers.lean</code></summary>

- **pre2025Individuals** (BC 510.001, BC 510.003): Before 1 September 2025, could a business whose principal source of revenue was something else be a "data broker" through the 50,000-individual test alone?
  - Assumed: No: the definition is a condition before § 509.003(a) is reached.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **deidentifiedWithoutSafeguards** (BC 510.001, BC 510.002): Is deidentified data whose broker has not done what § 510.002(b)(1) asks inside the chapter, when § 510.001(11) says "personal data", which the chapter applies to, does not include deidentified data?
  - Assumed: Yes: otherwise the conditions of § 510.002(b)(1) would do nothing.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **publiclyAvailableAloneMakesBroker** (BC 510.001, BC 510.002, BC 510.003): Do revenue and individuals counted under § 510.003(a) include publicly available information, which § 510.002(b)(3) takes out of the chapter and § 510.001(11) out of "personal data"?
  - Assumed: No: the `indirectDataRevenue` and `individuals` facts count only personal data.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.DataPrivacyAct</b> (5) — <code>TxLaw/Rules/BC/DataPrivacyAct.lean</code></summary>

- **extensionAndRefusal** (BC 541.052): Does the 45-day extension of § 541.052(b) also extend the 45th-day limit for telling the consumer why the controller declines under (c)?
  - Assumed: No: (c) states its own 45th day with no extension.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **restrictedGovernmentRecord** (BC 541.001): In § 541.001(27), does "unless the consumer has restricted the information to a specific audience" also limit information made available through government records, or only information reasonably believed to be public through media or the consumer?
  - Assumed: Only the second branch: a government record is publicly available whatever the consumer's audience settings.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **filingInExtendedCurePeriod** (BC 541.154): When the 30th day after the notice is a Saturday, Sunday or legal holiday, and Gov't Code § 311.014(b) extends the cure period, may the attorney general file on or after that 30th day but before the extended period ends?
  - Assumed: No: filing opens on the last day of the cure period (`mayFile`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **chargeForUnfoundedFreeRequest** (BC 541.052): May a controller charge for a manifestly unfounded request that is one of the two a year § 541.052(d) says are free of charge?
  - Assumed: Yes: the second sentence of (d) is read as an exception to the first.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whenMustCureStatementArrive** (BC 541.154): Must the written statement of § 541.154(2) reach the attorney general within the 30-day cure period, or only before the action is filed?
  - Assumed: Not dated: the statement only has to exist; only the cure itself is tested against the 30 days.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.DtpaDamagesAndNotice</b> (14) — <code>TxLaw/Rules/BC/DtpaDamagesAndNotice.lean</code></summary>

- **untilSixtiethDayExclusive** (BC 17.505): Under § 17.505(e), an abatement 'continues until the 60th day after' service: may the suit proceed on that 60th day, or only on the day after?
  - Assumed: On the 60th day: the abatement runs through notice + 59 (`runsOn`).
  - Search: No opinion on disk decides whether the suit may go forward on the 60th day after service or only on the day after. The candidates only paraphrase (e) ('continues until the 60th day' / 'will run until').
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **offerDamagesFound** (BC 17.5052): In § 17.5052(g), are 'the damages found by the trier of fact' the economic and mental anguish damages alone, or do they include the additional damages the trier of fact awards under § 17.50(b)(1)?
  - Assumed: Economic and recoverable mental anguish damages alone, as (j) names them (`offerG` compares the tender with `b1Actual`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **courtAbatementNeedsTimelyPlea** (BC 17.505): Can a court abate under § 17.505(d)'s first sentence ('entitled to an abatement because notice was not provided') when no plea was filed within (c)'s 30-day window?
  - Assumed: No: the entitlement comes from a timely plea under (c) (`dByCourt` requires `cTimely`).
  - Search: Hines held that a defendant must request abatement with the answer or very soon after it, and that a late request waives the objection to lack of notice. That fits the assumed answer (no court abatement without a timely plea). But Hines read the pre-1995 § 17.505, which had no plea-in-abatement …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **automaticAbatementConditions** (BC 17.505): Does automatic abatement under § 17.505(d) ('a plea in abatement ... filed under Subsection (c)') require that the plea be filed within (c)'s 30-day window in a suit to which (c) applies, and does it occur on a verified, uncontroverted allegation of non-receipt even if the person did in fact receive notice?
  - Assumed: Yes to both: `dAutomatic` requires `cApplies`, `cTimely`, (d)(1) and (d)(2), and does not check actual receipt.
  - Search: K.J. v. USA Water Polo, 383 S.W.3d 593, 602-04 (Tex. App.-Houston [14th Dist.] 2012) involved a timely plea that the plaintiffs did not controvert. It held that the defendant could waive the automatic abatement. It did not decide whether automatic abatement needs a plea within (c)'s window, or …
  - Wider search: 8 more candidates, a lead not recorded: In re Hodge is a memorandum opinion.
- **knowingAnguishOutsideCeiling** (BC 17.50): On a knowing finding, § 17.50(b)(1) lets the consumer recover mental anguish and lets the trier of fact award 'not more than three times the amount of economic damages'. Is mental anguish recovered on top of that 3x-economic total, or must the whole award (economic plus mental anguish) stay within it?
  - Assumed: On top: the knowing maximum is 3 x economic + mental anguish (`maxAward`).
  - Search: Tony Gullo Motors I, L.P. v. Chapa, 212 S.W.3d 299 (Tex. 2006) (opinion 9811270) worked out the alternative recoveries on a knowing DTPA finding: economic damages ($7,213) plus mental anguish ($21,639) plus additional damages capped at $21,639, which is three times economic damages. So it treats …
  - Wider search: 8 more candidates, a lead not recorded: Tony Gullo Motors v. Chapa (Tex. 2006) is consistent with 'on top' of the ceiling, but the point was uncontested and passing.
- **multipleIsTotalOrAdditional** (BC 17.50): In § 17.50(b)(1), is 'not more than three times the amount of' damages a ceiling on the whole award, or on damages added on top of the actual damages? Tony Gullo v. Chapa (Tex. 2006) capped additional damages at three times economic damages; Valencia (Tex. 1985, on the 1979 text) and Gunn Infiniti v. O'Byrne (Tex. 1999) treated three times as the total.
  - Assumed: The total, under both texts (`maxAward`, `discretionary1979`); `maxAwardAdditive` is today's text on the other reading.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Gullo and Lin v. Metro read the multiple as additional; Ramsey v. Spray (memorandum) reads it as the total. Courts of appeals differ and no higher court decided it.
- **givingWithoutReceipt** (BC 17.505): Does a consumer 'give written notice to the person' under § 17.505(a) by sending a proper notice that the person never receives, given that (c) and (d)(1) speak of receipt?
  - Assumed: Yes: giving and receiving are separate facts; (a) is met by giving (`aGiven`), and receipt (`Notice.received`) matters only to (c).
  - Search: No opinion on disk decides whether (a)'s 'give written notice' is met by a notice that never arrives. Hines v. Hash (Tex. 1992) had facts like that (certified letter returned unclaimed) but decided the case on waiver for lack of a timely abatement request. It also read the pre-1995 text, before (c) …
  - Wider search: 8 more candidates, a lead not recorded: Moving Co. v. Whitten had no pre-suit attempt to serve notice, and is under older text.
- **offerMustBeFiled** (BC 17.5052): Do the limits of § 17.5052(g) and (h) require that the rejected offer have been filed with the rejection affidavit that (f) says 'may be filed'?
  - Assumed: Yes: only a filed offer reaches the (g) finding, since (k) otherwise keeps an offer out of evidence (`offerF`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **limitationsImpracticability** (BC 17.505): Under § 17.505(b), is 60 days' notice 'rendered impracticable by reason of the necessity of filing suit' to beat limitations measured from when the consumer was first able to give notice, or from when the consumer actually set out to sue, so that a consumer who waited until shortly before limitations ran is excused?
  - Assumed: From the first day the consumer could give notice (`Suit.readyDay`); a consumer who delays is not excused (`bLimitations`).
  - Search: Winkle Chevy-Olds-Pontiac v. Condon, 830 S.W.2d 740, 745 (Tex. App.-Corpus Christi 1992) applied the (b) limitations exception to a consumer who filed seven days before limitations ran. It did not ask whether he could have given notice earlier, and the defendant did not argue that he could. So it …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **hMultipleMentalState** (BC 17.50): Under § 17.50(h), does the 'total of not more than three times actual damages, in accordance with that subsection' still require a knowing or intentional finding, and is the same 3x total available on a knowing finding as on an intentional one?
  - Assumed: Yes to both: no multiple without a knowing or intentional finding, and 3 x actual damages for either (`hMax`).
  - Search: CA Partners v. Spears, 274 S.W.3d 51 (Tex. App.-Houston [14th Dist.] 2008) (opinion 1577745; it is not in this question's packet) rejected, in footnote 15, the argument that only economic damages may be multiplied on a knowing finding. It held that under § 17.50(h) the trial court 'was warranted in …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **pleaOnlyInB1Suits** (BC 17.505): Does a plea in abatement under § 17.505(c) lie only in a suit seeking (b)(1) damages, since it refers to notice 'as required by Subsection (a)', or in any suit under the subchapter where (b) does not apply?
  - Assumed: Only in a suit seeking § 17.50(b)(1) damages to which (b) does not apply (`cApplies` = `aRequired`).
  - Search: No opinion decides whether a plea in abatement under (c) lies in a suit that seeks no § 17.50(b)(1) damages. The candidates either predate the 1995 plea provisions or involve damages suits where this question did not come up.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **eComplianceMeansContents** (BC 17.505): In § 17.505(e), does notice 'served in compliance with Subsection (a)' mean a notice with (a)'s contents (written, reasonable detail, amounts), since (a)'s 60-days-before-suit timing cannot be met after suit is filed; and can a pre-suit notice that met (a) serve as that notice?
  - Assumed: Contents only (`eEnd` checks `aContents`); a complying pre-suit notice counts, and with no complying notice the abatement has no end.
  - Search: Hines v. Hash (Tex. 1992) said that during an abatement the plaintiff must give notice with (a)'s specific contents, and that if notice is not given while the action is abated, the action should be dismissed. That opinion predates § 17.505(e), which the 1995 amendment added. Its dismissal remedy …
  - Wider search: 8 more candidates, a lead not recorded: Richardson v. Foster & Sear reaches only the contents half of a compound question.
- **offerFeeLimit** (BC 17.5052): Does the fee limit of § 17.5052(h) require the (g) damages finding, and when (g) is found but the fee tender was short, may the consumer still recover fees incurred after the rejected offer?
  - Assumed: The limit needs both findings; otherwise fees are as under § 17.50(d), including those incurred after the offer (`offerH`, `maxFeesAfterOffer`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Padgett's v. Preston does not decide it.
- **providedMeansGiven** (BC 17.505): In § 17.505(d)'s first sentence, is 'notice was not provided as required by this section' about the consumer giving notice under (a), or about the person receiving it?
  - Assumed: Giving: a court abates only when notice was not given as (a) requires (`dByCourt` uses `aGiven`).
  - Search: No opinion reads 'provided' in § 17.505(d)'s first sentence as giving or as receiving. K.J. v. USA Water Polo (14th Dist. 2012) and Kyle v. Zepeda (1st Dist. 2013, memorandum) only paraphrase (c)-(e) ('if it determines that notice was not provided as required') and decide waiver. The other …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.DtpaStateEnforcementPenalties</b> (5) — <code>TxLaw/Rules/BC/DtpaStateEnforcementPenalties.lean</code></summary>

- **sevenDayCounting** (BC 17.47, GV 311.014): Is § 17.47(a)'s contact 'at least seven days prior to instituting such court action' counted by Gov't Code § 311.014(a), so that contact on one day allows suit seven days later, or must seven clear days pass between contact and suit?
  - Assumed: Counted by § 311.014(a): contact on day c allows filing on day c + 7 (`a_contactTimely`), not c + 8 (`a_contactTimelyClearDays`).
  - Search: No opinion decides how the seven days in (a) are counted. Kirk v. State, 651 S.W.2d 840 (El Paso 1983), found that meetings a month before suit satisfied the contact requirement and that any notice issue was waived, but it did not count days. Nesbit, Edwards Aquifer and the other candidates deal …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **injunctionCapPerOrder** (BC 17.47): Does the $50,000 limit in § 17.47(e) apply to each penalty order, renewed for violations after an order under (f), or to all violations of one injunction?
  - Assumed: To each penalty order (`fMaxTotal`), not over the injunction's life (`fMaxLifetime`).
  - Search: No opinion construes the $50,000 cap in (e) together with (f). State v. Patrick (CCA) only cites § 17.47(e) as an example of a statute that grants continuing jurisdiction. The other candidates are about different questions.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **calendarReckoning** (BC 17.47, GV 311.005, GV 311.014): Are the two years and three months of § 17.47(d), and the 65 years of age of (c)(2), counted by Gov't Code §§ 311.005(12) and 311.014(c), so that a period ending in a shorter month ends on its last day and a person born on 29 February is 65 on 28 February?
  - Assumed: Yes, for all three (`d_lookbackPoint`, `plusMonths`, `ageAtLeast`).
  - Search: The candidates (Nesbit, Edwards Aquifer, Reynoso, Barfield, City of Murphy and others) compute periods under other statutes, such as community supervision and filing deadlines. None decides how § 17.47(d)'s two years or three months, or (c)(2)'s age 65, are counted, or the February 29 birthday …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **elderlyAddOnPerProceeding** (BC 17.47): Is the additional amount of not more than $250,000 in § 17.47(c)(2) available once per proceeding, or once for each violation as (c)(1)'s $10,000 is?
  - Assumed: Once per proceeding (`c2Max`), not per violation (`cMaxPerViolation`).
  - Search: No opinion decides whether the $250,000 in (c)(2) is once per proceeding or once per violation. The candidates either only quote § 17.47(c) (State v. Emeritus, Bombardier, Gullo Motors) or deal with other subsections or other questions. All other opinions on disk that mention (c)(2) are filings, or …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **localProsecutorExceptions** (BC 17.47, BC 17.48): When a district or county attorney sues under § 17.48(b), may prior contact under § 17.47(a) be skipped on that attorney's own opinion of evasion, destruction or emergency, or only on the consumer protection division's?
  - Assumed: Only on the division's opinion (`a_contactExcused` ignores `localProsecutorFearsHarm`).
  - Search: No opinion addresses whether a district or county attorney suing under § 17.48(b) may excuse prior contact on that attorney's own opinion. The only file on disk that cites § 17.48 is a 15th COA filing (11130626), which does not count.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.GeneticTesting</b> (7) — <code>TxLaw/Rules/BC/GeneticTesting.lean</code></summary>

- **captureForTrainingExempt** (BC 503.001): § 503.001(e)(2) exempts the "training, processing, or storage" of biometric identifiers involved in AI, and does not say capture. Is capturing them to train AI exempt from the notice and consent of (b)?
  - Assumed: Yes: (f) speaks of an identifier "captured for the purpose of training" and brings it back only on later commercial use, and only for possession, destruction and penalties (`exempt`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **destructionDeadlineRolls** (BC 503.001, GV 311.014): § 503.001(c)(3) and (c-1) require destruction "not later than the first anniversary". When that day is a weekend or holiday, does Gov't Code § 311.014(b) allow the next business day?
  - Assumed: Yes (`destroyByOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **specificPermissionControls** (BC 503A.003, BC 503A.007, BC 503A.006): May a genetic testing company disclose results to law enforcement on a warrant, or to its vendors, without the express consent § 503A.003 requires to disclose results "to another person"? (§ 503A.001(8)'s "person" lists no governmental body, so § 503A.003 may not reach a disclosure to one at all.)
  - Assumed: To government on the terms of § 503A.007(a), the more specific rule; to vendors only with express consent (`unlawfulDisclosure`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **ownPostingIsNotConsent** (BC 503.001): § 503.001(b-1) says public media is no notice or consent "unless" the individual made it public. Does a person who posts their own photograph thereby consent to capture of their face geometry?
  - Assumed: No: (b) still asks that the capturer inform the person before capturing and receive consent.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **disclosureDuringTraining** (BC 503.001): § 503.001(e)(2) exempts the "training, processing, or storage" of biometric identifiers involved in AI. May a person holding identifiers for that purpose sell or disclose them without an exception under (c)(1)?
  - Assumed: No: a sale or disclosure is not training, processing or storage.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **heldIdentifierLaterAnniversary** (BC 503.001): H.B. 3186 (2009) § 2(b) says an identifier held before 1 September 2009 that the Act requires to be destroyed is destroyed by 1 October 2009. Does that cut short the time of § 503.001(c)(3) where the first anniversary of the purpose's expiry is later?
  - Assumed: No: it is not yet required to be destroyed, and the later day stands.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **marketingIsSecondaryUse** (BC 503A.006): Is marketing on a person's genetic data a use "for a purpose other than the primary purpose" of the testing product, so that § 503A.006(a)(1)(B) asks a separate express consent, whether the company or a third party markets? And are the customized offers that subsection (b) takes out of "marketing" such a use too?
  - Assumed: Marketing on the data is such a use (`needsSeparateExpress`); the first-party content of (b) is not.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>BC.HomeSolicitationCancellation</b> (5) — <code>TxLaw/Rules/BC/HomeSolicitationCancellation.lean</code></summary>

- **whichNoticeNeedsReply** (BC 601.154): Does § 601.154(1), which runs from receipt of "the notice of cancellation", require a reply to a late or otherwise invalid notice, when (3) speaks of "a valid notice"?
  - Assumed: Yes, read literally: (1) is owed on any notice received (`S154.complies`).
  - Search: The only candidates are the three copies of Ferachi v. Cady, a memorandum opinion that held the Act inapplicable. It never addresses a merchant's duty under § 601.154(1) (former § 39.008(a)) to reply to a late or invalid notice of cancellation. No other on-disk opinion construes § 601.154.
  - Wider search: no further candidate
- **whatMustBeWithinReasonableTime** (BC 601.103): In § 601.103(a), "Within a reasonable time after a cancellation ..., the consumer must, on demand, tender": must the demand, the tender, or both fall within the reasonable time?
  - Assumed: Both: the duty arises only on a demand in that time (as (c) suggests) and is met only by a tender in that time (`S103.a`).
  - Search: The only candidates are the copies of Ferachi v. Cady. They cite former ch. 39 only on whether the Act applies, and say nothing on whether the demand, the tender, or both must fall within a reasonable time under § 601.103(a). No on-disk opinion construes § 601.103.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **businessDayPeriodExtended** (BC 601.051, BC 601.154, GV 311.014, GV 311.002): If a Saturday or a legal holiday counts as a business day and the third business day of § 601.051, or the tenth of § 601.154, falls on one, does Gov't Code § 311.014(b) extend the period to the next day that is not a Saturday, Sunday or legal holiday?
  - Assumed: Yes: (b) speaks of "the last day of any period", and chapter 311 applies to chapter 601 (§ 311.002(2)) (`byNthBD`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whatIsABusinessDay** (BC 601.051, BC 601.154): Chapter 601 does not define "business day". Do Saturdays count, and which holidays are excluded, for § 601.051 and § 601.154(1) and (3)?
  - Assumed: Left as a parameter (`Calendar`); worked cases assume Monday–Friday without holidays (`monFri`).
  - Search: No candidate defines "business day" for chapter 601. Ferachi v. Cady (Fort Worth 2009; opinions 2856267/2856268/2856269) is a memorandum opinion. It held that the predecessor Act (former ch. 39) did not apply to the contract and never reached how to count days. Stone Contractors v. Striley …
  - Wider search: no further candidate
- **noticeWhenNothingDelivered** (BC 601.154): Must a merchant give the § 601.154(1) notice of whether it will "repossess or abandon any shipped or delivered goods" when no goods were shipped or delivered (a sale of services or of real property)?
  - Assumed: No: (1) is met when there are no such goods (`S154.n1`).
  - Search: The only candidates are the copies of Ferachi v. Cady. That memorandum opinion decided only that the Act did not apply. It does not discuss the § 601.154(1) repossess-or-abandon notice when no goods were shipped or delivered. No other on-disk opinion addresses it.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.ImpliedWarranties</b> (1) — <code>TxLaw/Rules/BC/ImpliedWarranties.lean</code></summary>

- **asIsConspicuous** (BC 2.316): § 2.316(b) asks a written exclusion to be conspicuous; (c)(1), 'Notwithstanding Subsection (b)', excludes implied warranties by expressions like 'as is' and says nothing about conspicuousness. Must a written 'as is' clause be conspicuous?
  - Assumed: No (`excludedByAsIs`), as the words of (c)(1) stand. The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.PyramidPromotionalScheme</b> (5) — <code>TxLaw/Rules/BC/PyramidPromotionalScheme.lean</code></summary>

- **priceFloor** (BC 17.461): In § 17.461(b), is the repurchase floor 90 percent of the amount paid, less consideration received, or 90 percent of (the amount paid less consideration received)?
  - Assumed: 90 percent of the amount paid, then less consideration received (`bPrice`), not 90 percent of the net (`priceOkNet`).
  - Search: No opinion addresses the § 17.461(b) repurchase-agreement price floor. The published candidates (King v. State, 174 S.W.3d 796 (13th 2005); Dockstader v. State, 233 S.W.3d 98 (14th 2007)) involve 'gift' clubs with no products, inventory, or repurchase agreements. The others (Burnom, 55 S.W.3d 752, …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **leapDayAnniversary** (BC 17.461, GV 311.005, GV 311.014): For a purchase on February 29, what is 'the first anniversary of the purchaser's date of purchase' under § 17.461(b)?
  - Assumed: February 28 of the next year (`anniversary`), by analogy to Gov't Code § 311.005(12) ('year' means 12 consecutive months) and § 311.014(c) (a period of months ends on the last day of a short month); not March 1 (`anniversaryMarch1`).
  - Search: No opinion construes 'first anniversary' in § 17.461(b). The candidates (Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007); Edwards Aquifer Auth.; Reynoso; Grunsfeld; Garza) are about computing time under other statutes. The only passages that touch February/leap-year anniversaries under Gov't …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **primarilyMeaning** (BC 17.461): Under § 17.461(a)(6), is compensation 'derived primarily from' recruiting when recruiting pays more than half of all compensation, or when it pays more than product sales by those introduced?
  - Assumed: More than half of all compensation (`primarily`), not more than product-sale compensation alone (`primarilyComparative`).
  - Search: King (174 S.W.3d 796) and Dockstader (233 S.W.3d 98) found 'derived primarily from' recruiting proved where the scheme sold no product at all ('No products or services are sold' in Dockstader). Neither court had to choose between a more-than-half-of-all-compensation test and a …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **retailSalesInComparison** (BC 17.461): Does payment for sales to persons buying for actual use or consumption, which § 17.461(a)(1) excludes from 'compensation', count on the 'sale of a product' side of the (a)(6) comparison?
  - Assumed: No: it is not compensation and is left out of the comparison (`primarily`), not counted on the product-sale side (`primarilyWithRetail`).
  - Search: No opinion decides whether payments for sales to end users, which § 17.461(a)(1) excludes from 'compensation', count on the product-sale side of the (a)(6) comparison. King and Dockstader only quote (a)(1)'s exclusion, and their schemes had no product sales.
  - Wider search: no further candidate
- **franchiseDefenseByImplication** (BC 17.461, PE 2.03, PE 1.03): Does § 17.461(d), by denying a defense when the emphasis is on selling additional franchises, imply a defense when the emphasis is elsewhere? Penal Code § 2.03(a) (applied by § 1.03(b)) labels defenses, but § 2.03(e) recognizes unlabelled grounds of defense in a penal law, so it does not settle the point.
  - Assumed: No: the section creates no franchise defense (`franchiseDefense`), not the implied one (`franchiseDefenseImplied`).
  - Search: No opinion construes § 17.461(d) or the franchise structure. The candidates (Saxton, Zuliani, Tita, Baumgart, Chase, Gribble, Colyandro, Shaw, Alonzo, Beck) are general Court of Criminal Appeals cases on Penal Code §§ 1.03/2.03 defenses and do not deal with this section. The only document on disk …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.SalesDepositAndLimitations</b> (6) — <code>TxLaw/Rules/BC/SalesDepositAndLimitations.lean</code></summary>

- **goodsCreditMeasure** (BC 2.718, BC 2.706): Under § 2.718(d), goods received as payment are credited at 'their reasonable value or the proceeds of their resale': who chooses, and which applies when the goods were resold?
  - Assumed: Resale proceeds when the goods were resold and the resale counts; reasonable value otherwise (`dCredit`).
  - Search: No relevant opinion. No opinion on disk construes § 2.718(d) (goods received as payment, reasonable value versus resale proceeds). The § 2.706 candidates (Plano Lincoln Mercury v. Roberts, Cook Composites, Wirth v. Panhandle Pipe, Texas Black Iron, Stettner) are about a seller's resale-damage …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **resaleFailing2706** (BC 2.718, BC 2.706): Under § 2.718(d), second clause, when a seller with notice of the buyer's breach resells goods without meeting the conditions of § 2.706, what follows for the credit given to the buyer?
  - Assumed: The resale is disregarded and the goods are credited at reasonable value (`dResaleCounts`, `dCreditBy`).
  - Search: No relevant opinion. Plano Lincoln Mercury (Tex. App.—Dallas 2005) and Cook Composites (Tex. App.—Houston [14th Dist.] 2000) hold that a seller that gives no notice under § 2.706(c) cannot recover § 2.706 resale damages (it is left with § 2.708). That is a different question from what a resale …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **savingsWindowOpens** (BC 2.725): Under § 2.725(c), is a second action filed after the (a) deadline but before the first action terminates saved, or does the six-month window open only at the termination of the first action?
  - Assumed: The window opens at termination and closes six months later, inclusive (`cSaved`: terminatedAt ≤ filedAt ≤ terminatedAt + 6).
  - Search: No relevant opinion. The only opinion on disk that cites § 2.725(c) is Oscar Renda Contracting v. H & S Supply (Tex. App.—Waco 2006, opinion 1507491). It only describes the party's argument that its suit was filed within six months of dismissal, and decides the case under CPRC § 16.064. No opinion …
  - Wider search: 8 more candidates, a lead not recorded: Oscar Renda v. H&S Supply raised § 2.725(c) but decided only § 16.064.
- **invalidLimitationTerm** (BC 2.725): Under § 2.725(a), when the original agreement sets a limitation period below one year or above four years, is the term wholly ineffective (four years applies), or is it enforced to the extent allowed (raised to one year, or cut to four)?
  - Assumed: The term is ineffective and four years applies (`period`, `aTermValid`), not the clamped reading (`periodClamped`).
  - Search: No relevant opinion. The candidates (Safeway Stores v. Certainteed, Tex. 1986; American Tobacco v. Grinnell, Tex. 1997; Big D Service v. Climatrol, Tex. 1975; Cooper v. RepublicBank Garland; Pecan Valley Nut; Tarrant County Hosp. Dist. v. GE Automation; Childs v. Taylor Cotton Oil; Clark v. Mustang …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **unreasonableTermIsAbsent** (BC 2.718): When a liquidated-damages term is void as a penalty under § 2.718(a), is the buyer's restitution measured under (b)(2) ('in the absence of such terms'), or does (b) give no retention figure at all?
  - Assumed: The void term counts as absent and (b)(2) applies (`retention`, `b1`).
  - Search: No relevant opinion. The candidates (Flores v. Millennium Interests, Tex. 2005; Phillips v. Phillips, Tex. 1991; Garden Ridge v. Advance Int'l, Tex. App.—Houston [14th Dist.] 2013; Dresser-Rand v. Bolick; Bunker v. Strandhagen; Triton 88; TXU Portfolio) only discuss § 2.718(a) and whether a …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **offsetsAdd** (BC 2.718): Under § 2.718(c), may the seller offset both its damages under (c)(1) and the buyer's benefits under (c)(2), added together, against the restitution?
  - Assumed: Yes: the two offsets add (`c`).
  - Search: No relevant opinion. No opinion on disk applies the § 2.718(c) offsets (seller's other damages and buyer's benefits) against restitution, whether separately or added together. Every candidate concerns § 2.718(a) liquidated damages only.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>BC.StatuteOfFrauds</b> (1) — <code>TxLaw/Rules/BC/StatuteOfFrauds.lean</code></summary>

- **pharmacistSentence** (BC 26.01): The last sentence of (b)(8) says 'This section shall not apply to pharmacists'. Does it take pharmacists out of all of § 26.01, or only out of subdivision (8)?
  - Assumed: Only out of (8), the medical warranty it follows.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>BC.TelephoneSolicitation</b> (6) — <code>TxLaw/Rules/BC/TelephoneSolicitation.lean</code></summary>

- **whichAppearanceStartsSixtyDays** (BC 304.052, BC 304.051): The list is republished each quarter. Do the 60 days of § 304.052 run from the number's first appearance, or afresh from each "current list" it appears on?
  - Assumed: From the first appearance.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **textsBeforeSb140** (BC 302.001): Before 1 September 2025, was a sales text message "a telephone call a seller or salesperson initiates"?
  - Assumed: No.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **serviceFirmExemptFor** (BC 302.060): Must 75 percent of the firm's contracts be for persons exempt "under this section" (other service firms), as written, or exempt under the chapter?
  - Assumed: Exempt under the chapter.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whatIsChargedForThatCall** (BC 305.001): Under a plan with unlimited or bucketed minutes, is a called person "charged for that specific call"?
  - Assumed: The charge is a fact the case supplies (`knownChargedMobile`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **firstViolationCounted** (BC 304.257): The suit is "based on the second or a subsequent violation". Do the damages of § 304.257(b), "for each violation", include the first call?
  - Assumed: The caller of `maxNoCallDamages` supplies the number counted.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **dtpaAroundNoCallPreconditions** (BC 304.2581, BC 304.257): May a consumer use the DTPA remedy of § 304.2581 for a no-call violation without meeting § 304.257(a)'s notice, complaint and waiting conditions?
  - Assumed: Not decided by the definitions: each route is computed separately.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>BO.EntityFilingFees</b> (6) — <code>TxLaw/Rules/BO/EntityFilingFees.lean</code></summary>

- **llcAgentBatchCap** (BO 4.154, BO 4.152): Through § 4.154's "similar instrument under Section 4.152", does the $750 cap of § 4.152(7) on simultaneous registered-agent filings apply to LLCs, and if so do LLCs have a cap of their own or share one with corporations in a mixed batch?
  - Assumed: LLCs get their own $750 cap, counting LLCs only (`s154 (.agentNameOrAddress n)`), matching § 4.155(5) for LPs; an LLC instrument with no § 4.152 counterpart is priced as § 4.152(16), $15.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **residualItemsAndS151** (BO 4.151, BO 4.152, BO 4.155): Do § 4.152(16) and § 4.155(13) ("any instrument ... for which this section does not expressly provide a fee, $15") add $15 to a corporation's or LP's filing whose fee is set only by § 4.151, such as a certificate of correction or exchange?
  - Assumed: No: § 4.151's specific fee controls and is the whole fee (`s151`); preclearance under § 4.151(7) is not filing an instrument and is not reached at all.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **lpThatIsLlpAmendment** (BO 4.155, BO 4.158): For a limited partnership that is also a limited liability partnership, is an amendment priced under § 4.155(2) ($150) or under § 4.155(12) through § 4.158(5) ($10 plus $200 per added partner)?
  - Assumed: By the instrument amended: an amendment of the certificate of formation is § 4.155(2) (`LPFiling.amendment`); an amendment of the LLP registration is § 4.155(12) (`.llpDocument (.domesticAmendment _)`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **s158_6Ceiling** (BO 4.158, BO 4.155): In § 4.158(6), "$10, plus $200 for each partner in this state added by amendment not to exceed $750": does the $750 ceiling cap only the per-partner part or the whole fee?
  - Assumed: Only the per-partner part, so the fee can reach $760 (`s158_6`), not `s158_6WholeCapped`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **nonprofitMergerFee** (BO 4.151, BO 4.153): A merger or conversion filing "on behalf of a nonprofit corporation" is excluded from § 4.151(5). Is it then priced under § 4.153(3) ("by or for" a nonprofit), and is "on behalf of" the same test as § 4.153's "by or for"?
  - Assumed: Yes to both: such a filing costs $50 under § 4.153(3) (`s151 true`, `s153_3`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **revivalMonthCount** (BO 4.155): How is § 4.155(10)(A)'s "each month or part of a month that elapses after the date of the notice of forfeiture" counted: calendar months from the notice date with any remainder counted as one more, or some other measure (e.g. 30-day periods)?
  - Assumed: Whole calendar months elapsed plus one if a part month has elapsed (`monthsOrPart`); calendar arithmetic is left to the caller.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>BO.ShareholderMeetingNotice</b> (3) — <code>TxLaw/Rules/BO/ShareholderMeetingNotice.lean</code></summary>

- **hybridNoticeContents** (BO 6.051, BO 21.353): For a meeting held partly by remote communication, must the notice under § 6.051(a)(2) state both the location (A) and the form of the communications system and means of access (B), or, the two being joined by 'or', is either enough?
  - Assumed: Both, since the meeting meets the condition of each (`a2_6051`), not either (`a2_6051Either`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **annualNotHeldOr** (BO 21.351): Under § 21.351(b), may a court order a meeting when the annual meeting was held within the 13-month period but no written consent was executed (the words 'is not held or written consent ... is not executed'), or only when neither occurred?
  - Assumed: Only when neither occurred, since the consent is 'instead of' the meeting (`noAnnualAction`), not the literal 'or' (`noAnnualActionLiteral`).
  - Search: The packet lists no Texas opinion citing BOC § 21.351. A grep of all opinions for § 21.351, '13-month period', 'thirteen month' and former TBCA art. 2.24 found only unrelated matches: Education Code § 21.352, and 'thirteen months' used in other settings. No court has construed the 'not held or ... …
  - Wider search: no further candidate
- **overFiftyPercent** (BO 21.352, BO 3.005): If a certificate of formation specifies more than 50 percent of the shares for a shareholder call under § 21.352(a)(2), is the percentage capped at 50 percent, or is the provision ineffective so that the 10 percent default applies? § 3.005(b) allows only provisions 'not inconsistent with law' but does not say whether an inconsistent provision is void or read down.
  - Assumed: Capped at 50 percent (`a2Specified`, `a2`), not the default (`a2Fallback`).
  - Search: No opinion on disk decides what happens when a certificate sets more than 50 percent for a shareholder call under BOC § 21.352(a)(2). All seven packet candidates cite § 3.005 for unrelated points (filing addresses, perpetual existence, LLC governance, church charters, HOA formation). The only one …
  - Wider search: no further candidate

</details>

<details><summary><b>BO.ShareholderVoteThresholds</b> (6) — <code>TxLaw/Rules/BO/ShareholderVoteThresholds.lean</code></summary>

- **quorumCountsClassShares** (BO 21.358, BO 21.364): For the § 21.358(a) quorum on a fundamental action, do shares that vote only as a class or series (§ 21.364(c), (e)) count among 'the shares entitled to vote at a meeting', including shares whose certificate class vote a § 21.364(d)(1) majority displaces?
  - Assumed: Those with a vote on the action count: they are entitled to vote at that meeting, so they are in the base and count when present. A share whose only vote is a class vote that is not applied in a (d)(1) case is left out of the base (`meetingShares`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **b1NeedsQuorum** (BO 21.358, BO 21.359): Does an election under a § 21.359(b)(1) provision (a portion of all shares entitled to vote), which names no quorum, still need the quorum of § 21.358(a)?
  - Assumed: Yes: § 21.358(a) governs 'the consideration of a matter', so `elected` requires its quorum under (b)(1) as under (a), (b)(2) and (b)(3).
  - Search: No opinion on disk decides it. Brinkman (opinion 4164760) applied the default majority quorum to an election under the default rules and never discusses a § 21.359(b)(1) provision. Keyes v. Weller (10453731) cites § 21.359 only in passing in a concurrence footnote. The stub is unchanged.
  - Wider search: no further candidate
- **halfQuorum** (BO 21.358): Is a certificate quorum of 'at least one half' of the shares a portion 'less than the majority but not less than one-third' under § 21.358(b)(2)?
  - Assumed: Yes: exactly half is not a majority, so at-least-one-half is permitted by (b)(2) (`s358b2`).
  - Search: No opinion on disk decides it. The only candidate is L.D. Brinkman Inv. Corp. v. Brinkman (opinion 4164760, Tex. App.—San Antonio 2017, memorandum opinion, no reporter citation). There the parties agreed the quorum was the default majority under § 21.358, and the court only held that § 21.366(b) …
  - Wider search: no further candidate
- **portionAboveWhole** (BO 21.359, BO 21.365): Is a certificate or bylaw provision requiring a 'specified portion, but not less than the majority' (§ 21.359(b), § 21.365(a)-(b)(1)) that exceeds all of the shares (say 5/4) a valid provision, or is it outside what the text permits?
  - Assumed: Outside it: a fraction must be more than one half and no more than the whole (`Portion.notLessThanMajority`), so such a provision leaves the default rule in force.
  - Search: No opinion on disk decides it. The only candidate is Keyes v. Weller (opinion 10453731, Tex. 2024). It cites § 21.359 only in a footnote to a concurrence about § 21.223 shareholder liability, and it says nothing about what fractions a certificate may set under § 21.359(b) or § 21.365(a)-(b). A grep …
  - Wider search: no further candidate
- **pluralityTie** (BO 21.359): Under § 21.359(a), when two candidates for one seat tie for the most votes cast, does either have 'a plurality', and is a candidate with no votes elected unopposed?
  - Assumed: No to both: a plurality is more votes than every rival and at least one vote (`s359a`), so a tie or a zero-vote candidate elects no one.
  - Search: No opinion on disk decides it. Keyes v. Weller (10453731) cites § 21.359 only in passing. A grep for 'plurality of the votes cast' found only Texas Boll Weevil Eradication Found. v. Lewellen, 952 S.W.2d 454 (Tex. 1997) (opinion 2408490). That case is about Agriculture Code § 74.114 and a dissent's …
  - Wider search: no further candidate
- **d1ControlsCertificate** (BO 21.364, BO 21.365): When the certificate has a § 21.364(d)(1) provision letting authorized shares be changed by a majority of the stock, does that majority suffice even if the certificate also grants a class vote on the amendment under § 21.364(c) or raises the threshold under § 21.365(a)?
  - Assumed: Yes: the specific (d)(1) provision controls the general class-vote and threshold provisions, so `approved` requires only a majority of all shares entitled to vote.
  - Search: No opinion on disk decides it. Texas P.M.R., Inc. v. Ripley (opinion 4465637, Tex. App.—San Antonio 2019) cites § 21.364(d)(1) only to say that an increase in authorized shares needs shareholder approval without a board resolution under § 21.155. It does not address how a (d)(1) certificate …
  - Wider search: no further candidate

</details>

<details><summary><b>BO.TerminatedEntityClaims</b> (7) — <code>TxLaw/Rules/BO/TerminatedEntityClaims.lean</code></summary>

- **notifiedNeedsB** (BO 11.359, BO 11.358, GV 311.016): § 11.359(b) applies if the person 'is notified under Section 11.358(a)'. Does a notice that meets § 11.358(a) but not (b) (for example a presentation date fewer than 120 days after mailing, (b)(3)) count?
  - Assumed: No: § 11.358(b) says the notice 'must' do (1)-(4), a condition precedent under Gov't Code § 311.016(3) (`notified`).
  - Search: The candidates are Supreme Court of Texas opinions that cite Gov't Code § 311.016 on 'must' in other statutes: BankDirect, Helena Chemical, City of DeSoto, Blair, Loutzenhiser, Carreras, AC Interests, Downs, Edwards Aquifer, In re Bell and others. None addresses whether a § 11.358(a) notice that …
  - Wider search: no further candidate
- **beforeBothMeansEarlier** (BO 11.359): In § 11.359(b)(2), does 'before (A) the 180th day ... and (B) the third anniversary' require the action before the earlier of the two dates, or only before the later?
  - Assumed: Before the earlier (`s359b2Timely`), as § 11.358(f)(3)(A)-(B) also states both limits.
  - Search: Same as beforeOrNotLaterThan: no opinion on disk cites or construes § 11.359(b)(2). The candidates concern only § 11.359(a) and § 11.356, so none decides whether 'before (A) ... and (B)' means the earlier or the later date.
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **beforeOrNotLaterThan** (BO 11.359, BO 11.358): § 11.359(b)(2) extinguishes a rejected claim unless suit is brought 'before' the 180th day and the third anniversary; § 11.358(f)(3) makes the rejection notice say 'not later than' each. Is an action brought on the 180th day, or on the anniversary, timely?
  - Assumed: Not timely: `s359b2Timely` follows § 11.359(b)(2)'s 'before'.
  - Search: No opinion on disk construes the § 11.358 notice-and-rejection procedure or § 11.359(b)(2). A grep of all 3,103 opinions finds no citation of § 11.358 and none of § 11.359(b). The six candidates (Armour Pipe Line, 546 S.W.3d 455; Carter v. Harvey, 525 S.W.3d 420; Lord, Lewis & Coleman; Taylor v. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **mayBeExtinguished** (BO 11.359, BO 11.358, GV 311.016): § 11.359(b) says a claim 'may be extinguished' if (1) or (2) is met, and Gov't Code § 311.016(1) reads 'may' as discretionary. Is the claim then extinguished, the only discretion being the entity's choice under § 11.358(a) to use the procedure at all? The text points that way: § 11.358(b)(3) and (f)(3) make the notices say the claim 'will be extinguished'.
  - Assumed: Extinguished, with no further discretion (`s359b`), relying on § 11.358(a), (b)(3), (f)(3).
  - Search: The candidates are Supreme Court of Texas opinions that cite Gov't Code § 311.016 on 'may' and 'must' in unrelated statutes: Bolton, Pirelli Tire, Samlowski, Iliff, Ad Villarai, Blair, BankDirect, Helena Chemical, Wasson and others. None construes 'may be extinguished' in § 11.359(b). No opinion on …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **lateNoticeDate** (BO 11.359, BO 11.358): If the date a § 11.358(b)(3) notice specifies falls on or after the third anniversary of termination, does failing to present by it extinguish under § 11.359(b)(1) a claim on which suit was brought within the three years?
  - Assumed: No: § 11.359(b) extinguishes 'before the period prescribed by Subsection (a)', and § 11.358(a) lets the entity 'shorten the period' (`s359bBefore`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **periodsEndingOnAWeekend** (BO 11.359, BO 11.358, BO 1.051, GV 311.014): Does Gov't Code § 311.014(b) extend the periods of §§ 11.358 and 11.359 when their last day is a weekend or holiday: the three years, the 180 days after a rejection, and the time to present a claim by the date the notice specifies?
  - Assumed: Yes for the functions ending in `On`: § 1.051 applies chapter 311, and a period ending 'before' a day has the day before as its last day. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **threeYearWordsLineUp** (BO 11.356, BO 11.359): Do 'until the third anniversary of the effective date' (§ 11.356(a)), 'before the expiration of the three-year period after the date of the entity's termination' (§ 11.356(c)) and 'not later than the third anniversary of the date of termination' (§ 11.359(a)) all end on the same day, with the anniversary included?
  - Assumed: Yes: one termination date, and each period includes the anniversary day (`s356a`, `s356c`, `s359a`).
  - Search: No opinion decides whether the anniversary day itself is included, or whether § 11.356(a), § 11.356(c) and § 11.359(a) end on the same day. In every candidate the suit was filed months or years after the third anniversary, or the entity had been reinstated. Examples: Taylor (terminated Mar. 27, …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CN.BillOfRightsAndProperty</b> (7) — <code>TxLaw/Rules/CN/BillOfRightsAndProperty.lean</code></summary>

- **homeEquityWordingDates** (CN 16.50): From what dates did art. XVI § 50(a)(6) take its present words in (L), (M)(ii), (M)(iii)'s exceptions, (Q) and (Q)(xi)?
  - Assumed: (M)(iii)'s cure refinance and (Q)(xi) from 13 September 2003, the sworn emergency request from 6 November 2007; (L), (M)(ii) and the other (Q) conditions for every loan from 1998.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **disclaimerRuleSurvives** (CN 16.50): After art. XVI § 50(d) (1997), may an owner's statement that property not in actual use is not the homestead still bind him where he designated no other property?
  - Assumed: Yes: (d) adds a safe harbor and leaves the older rule (`disclaimerBinds`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **criminalJurisdictionByStatuteBefore1981** (CN 5.6): Before 1 September 1981, could a statute give a Court of Civil Appeals a criminal case as "other jurisdiction" under art. V § 6?
  - Assumed: No: criminal appeals belonged to the court of criminal appeals, so `conferredByStatute` gives only civil cases before that day (`coaHasJurisdiction`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Harris County v. Stewart concerns city recorder jurisdiction; the relevant remark is dictum.
- **substantiallyAdvanceSurvives** (CN 1.17): After Lingle v. Chevron (2005) dropped the 'substantially advances' test from the Fifth Amendment, is a regulation that fails it still a taking under art. I § 17?
  - Assumed: Yes, as Sheffield (2004) stated the Texas test (`regulatoryTaking`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **publicUseByPublicUnderPrivateTitle** (CN 1.17): Under art. I § 17(a)(1)(A), is a taking for transfer to a private entity without eminent domain power allowed where the public at large will use and enjoy the property?
  - Assumed: Yes (`publicAtLargeUses`); otherwise a transfer needs a transferee with eminent domain power.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **laterConsentValidatesLien** (CN 16.50): Where an owner or spouse who did not initially consent subsequently consents, is the lien valid under art. XVI § 50(a)(6)(A) and (c) without any other cure?
  - Assumed: Yes: later consent removes the consent defect, as well as preventing forfeiture under (Q)(xi).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: 4221344, 4050373, 4297345 and 3104047 touch consent or limitations; none decides later consent.
- **forfeitureOfEarlierLoans** (CN 16.50): Does art. XVI § 50(a)(6)(Q)(xi) forfeit principal and interest on a loan closed before 13 September 2003 when the borrower gives notice after that day?
  - Assumed: No: (xi) goes by the closing day. The same failure is one to correct under (Q)(x).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Fix v. Flagstar decides retroactivity of the (Q)(x) cure amendments, not (Q)(xi) forfeiture.

</details>

<details><summary><b>CN.LegislativeVoteThresholds</b> (10) — <code>TxLaw/Rules/CN/LegislativeVoteThresholds.lean</code></summary>

- **sundayAfterTenthDay** (CN 4.14): Under art. IV § 14, "within ten days (Sundays excepted)", is a return made on a Sunday that falls right after the tenth counted day in time?
  - Assumed: No: the deadline is the tenth non-Sunday after presentation, and anything later is late (`art4_14_tenDays`, `vetoDeadline`), not the count-only reading `tenDaysByCount`.
  - Search: Only three opinions on disk contain 'Sundays excepted': Green International (2384982), its earlier version 2858925, and a Perry brief (4049923). Green International turned on art. IV § 15 (resolutions) and did not apply the ten-day count. The Perry opinions mention the ten-day limit only in passing.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **wrongFormOfVeto** (CN 4.14): Under art. IV § 14, what is the effect of a veto in the wrong form: a return to the originating house when adjournment has prevented return, or a filing with the Secretary of State when a return was possible?
  - Assumed: Neither is a veto: where return is prevented a return made after the adjournment counts as no action, and where return is possible a filing is not a return, so the bill becomes law (`art4_14_law`).
  - Search: Green International v. State, 877 S.W.2d 428 (Tex. App.—Austin 1994) (2384982), is the only candidate on a disputed veto form. It held the resolution failed under art. IV § 15 because the Governor never approved it, 'regardless of whether the Proclamation was an effective veto', and held that …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **phasesAreExclusive** (CN 3.5): Does art. III § 5(b) forbid a house to act on (pass) a non-emergency bill during the first sixty days unless four-fifths of its membership vote otherwise under § 5(c), although (b) does not say "only"?
  - Assumed: Yes: before day 61 a bill may be acted on only with an `art3_5c` vote (`mayActOnBill`).
  - Search: Same candidates as sessionDaysCounted. None decides whether § 5(b) bars passing a non-emergency bill before day 61 without a § 5(c) vote. No opinion on disk addresses it.
  - Wider search: no further candidate
- **adjournmentOnTenthDay** (CN 4.14): Under art. IV § 14, can an adjournment on the tenth counted day after presentation "prevent its return", so that the Governor gets twenty days after adjournment to file his objections?
  - Assumed: No: an adjournment prevents a return only if it falls on or after presentation and before the tenth counted day (`adjournsWithinTenDays`), matching the items clause's "ten days (Sundays excepted) prior to adjournment".
  - Search: No opinion decides when an adjournment 'prevents' a return. Green International expressly did not decide whether the post-adjournment proclamation was an effective veto. It held section 14 inapplicable to resolutions. The Perry opinions do not address it, and the 'pocket veto' hits in the corpus …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **quorumForOverrideAndImpeachment** (CN 3.10, CN 4.14, CN 15.3): Must an art. III § 10 quorum (two-thirds of each House) be present for a veto override or item override by "two-thirds of the members present" (art. IV § 14) and for a conviction by "two-thirds of the Senators present" (art. XV § 3), which do not themselves say so?
  - Assumed: Yes: `art4_14_firstHouse`, `art4_14_secondHouse`, `art4_14_items` and `art15_3` all require `art3_10`.
  - Search: No opinion decides whether an art. III § 10 quorum is needed for an override or an impeachment conviction. In re Abbott (Tex. 2021, 4838352) and Davis v. Burnam (2868388/2868389) are about the power to compel absent members to attend. In re Abbott/State (Tex. 2026) is about quo warranto against …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **whoCountsAsAMember** (CN 3.2, CN 3.10, CN 3.5, CN 3.39, CN 4.14, CN 17.1): Do "each House" (art. III § 10), "its membership" (art. III § 5(c)), "all the members elected" (art. III § 39, art. XVII § 1(a)) and "the members of that House" (art. IV § 14) all mean the same number, and does it shrink when seats are vacant?
  - Assumed: One number (`Vote.members`) for all of them, which with no vacancies is the art. III § 2 size, 31 or 150 (`seats`, `full`).
  - Search: No opinion on disk says whether vacancies count in "each House", "its membership", "all the members elected" or "the members of that House". Robinson v. Crown Cork & Seal (895269/2829216/2829217) and Edwards Aquifer v. Chemical Lime (895141/2834550) only quote art. III § 39 or give vote tallies. In …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **returnOnAdjournmentDay** (CN 4.14): Under art. IV § 14, is a veto returned to the originating house on the day the Legislature adjourns within the ten days a completed return, or did the adjournment "prevent its return"?
  - Assumed: A completed return: a return dated on or before the day of adjournment counts, so the bill is not law without an override (`art4_14_law`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **twentyDaysWindow** (CN 4.14): Under art. IV § 14, "within twenty days after such adjournment", are the twenty days calendar days (Sundays included), and is a filing on the day of adjournment itself in time?
  - Assumed: Calendar days, and yes: filed on any day from adjournment to adjournment + 20 (`art4_14_twentyDays`).
  - Search: No opinion counts the twenty days after adjournment or decides whether a filing on the day of adjournment is in time. Green International (2384982) decided the case under art. IV § 15 'regardless of whether the Proclamation was an effective veto'. The Perry opinions and Broadmoor (11048499) do not …
  - Wider search: 5 more candidates, a lead not recorded: Minor v. McDonald (Tex. 1911) holds the twenty days include Sundays, but nothing decides the second half of the question (a filing on the day of adjournment). Splitting the question would let the first half be recorded.
- **sessionDaysCounted** (CN 3.5): In art. III § 5(b), are "the first thirty days" and "the succeeding thirty days" of a regular session calendar days or legislative days, and from which day are they counted?
  - Assumed: Calendar days counted from day 1 of the session: days 1-30 introduction, 31-60 hearings, 61 on action (`art3_5b`).
  - Search: The candidates (In re Abbott/State 2026, the In re Powered by People filings and opinions, Byrd v. Bellis 5312 Land Trust) cite art. III § 5 only for the Legislature meeting or special sessions. None counts the art. III § 5(b) days. No opinion on disk contains 'first thirty days' or 'first sixty …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **secondHouseOverrideBase** (CN 4.14): In art. IV § 14, is the other house's override, "approved by two-thirds of the members of that House", two-thirds of all its members or, like the originating house, two-thirds of the members present?
  - Assumed: Two-thirds of all members of that House (`art4_14_secondHouse` uses `Vote.members`).
  - Search: Only a passing remark. In Ex parte Perry, 483 S.W.3d 884 (Tex. Crim. App. 2016) (9821814), the plurality summarizes art. IV § 14 as allowing an override 'with the vote of two-thirds of the members present in each House'. That is background in a separation-of-powers holding about prosecuting a veto. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CN.MarriageAndSchoolFinance</b> (2) — <code>TxLaw/Rules/CN/MarriageAndSchoolFinance.lean</code></summary>

- **retroactivity** (CN 1.32): Does Obergefell make § 32 unenforceable as to conduct before 26 June 2015?
  - Assumed: Not answered here (`none`); Pidgeon expressed no view on it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, a lead not recorded: Pidgeon v. Turner after remand (Houston 14th 2021) rests on immunity and its retroactivity sentence is garbled.
- **similarStatus** (CN 1.32): What legal status is 'similar to marriage', and does § 32(b) reach marriage itself?
  - Assumed: It does not reach marriage; similarity is a finding taken as given.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Elmakiss v. Rogers: the § 32(b) argument was waived.

</details>

<details><summary><b>CN.OfficeQualifications</b> (4) — <code>TxLaw/Rules/CN/OfficeQualifications.lean</code></summary>

- **whichYearsMustBeClean** (CN 5.2): Under art. V § 2(b)(5), is 'the time required by Subdivision (4)' any ten qualifying years, so that ten unsanctioned qualifying years suffice, or every year counted toward § 2(b)(4)?
  - Assumed: Any ten qualifying years free of revocation, suspension or probated suspension, under (A) or (B) (`Supreme.b5`), not every counted year (`Supreme.b5_strict`) nor the ten years before the election (`Supreme.b5_recent`).
  - Search: Art. V § 2(b)(5), the license-sanction bar, was added by the Nov. 2, 2021 amendment. No opinion on disk construes it. The disciplinary opinions that mention a probated suspension (Izen, 322 S.W.3d 308; Favaloro, 994 S.W.2d 815) are about lawyer discipline, not judicial eligibility. Orix Capital …
  - Wider search: no further candidate
- **tenYearsNeedNotBeRecent** (CN 5.2): Under art. V § 2(b)(4)(A) and (B), must the ten years of practice (or practice and judging) be consecutive and continue up to the election, or may years at any time be added up?
  - Assumed: Years at any time are added up (`Supreme.b4A`, `Supreme.b4B`), not ten years continuing to the election (`Supreme.b4A_recent`, `Supreme.b4B_recent`).
  - Search: No candidate decides whether the ten years under art. V § 2(b)(4) must be consecutive and run up to the election, or may be added up from any time. Sears v. Bayoud, 786 S.W.2d 248 (Tex. 1990) (opinions 9762594 and 2381585), held only that the ten years are measured as of election day, not the day …
  - Wider search: 1 more candidates, a lead not recorded: Sears v. Bayoud: the passage appears to be from a separate opinion and does not decide continuity.
- **combinedTotalFromOneRole** (CN 5.2): Under art. V § 2(b)(4)(B), may the 'combined total of at least ten years' as practicing lawyer and judge of a state court or statutory county court come wholly from one role, or must the person have some time in each?
  - Assumed: It may come wholly from one role (`Supreme.b4B`), not some time in each (`Supreme.b4B_both`).
  - Search: No opinion construes the 'combined total of at least ten years' in art. V § 2(b)(4)(B). That wording was added by the Nov. 2, 2021 amendment, after every candidate opinion except Volkswagen (2022) and Dilworth (2019). Volkswagen only cites the section, and Dilworth predates the amendment. Sears and …
  - Wider search: no further candidate
- **appointeeMeasuringPoint** (CN 5.7, CN 5.2, CN 5.28): For a district judge or Supreme Court justice appointed under art. V § 28 rather than elected, from what day are the years of art. V § 7(b)(3)-(4) ('next preceding the judge's election') and § 2(b)(4) counted, given that § 7(b) speaks of 'appointment or election'?
  - Assumed: From the day of appointment, as from election day for an elected judge: every count ends on the day of election or appointment, and the inputs do not record which.
  - Search: No opinion decides from what day an appointed judge's years under art. V § 7(b)(3)-(4) or § 2(b)(4) are counted. Sears v. Bayoud dealt with an elected candidate and fixed election day, not the day of taking office, as the measuring point. Angelini v. Hardberger, 932 S.W.2d 489 (Tex. 1996) concerns …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CN.TaxSaleRedemption</b> (4) — <code>TxLaw/Rules/CN/TaxSaleRedemption.lean</code></summary>

- **howPeriodsAreCounted** (CN 8.13, TX 34.21): How are Const. art. VIII § 13(c)'s 'two years' and 'first year' and § 13(e)'s 'six months' counted (the Code Construction Act does not reach the Constitution), is the day the months end on included in 'within six months from', and when is the 'second anniversary' in § 34.21(a) of a deed filed on 29 February: 28 February or 1 March?
  - Assumed: Calendar months counted as Gov't Code § 311.014(c) counts them, ending on the same day number or the month's last day, that day included; the first year ends on the first anniversary; a 29 February deed's anniversaries fall on 28 February (`plusMonths`, `cTimely`, `inFirstYear`, `eTimely`, `aTimely`, which then rolls § 34.21(a)'s last day past a weekend).
  - Search: No candidate opinion decides how the constitutional periods are counted ("two years", "first year", "six months"), whether the last day of the months is included, or where the anniversary of a 29 February deed falls. Syntax v. Hall (1506522) mentions the two-year limit only in passing. Nichols …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **weekendRuleForConstitution** (CN 8.13, TX 1.06, GV 311.014): When the last day of Const. art. VIII § 13(c)'s two years or § 13(e)'s six months is a Saturday, Sunday or legal holiday, is the period extended to the next business day, as Gov't Code § 311.014(b) and Tax Code § 1.06 extend the periods of § 34.21? Neither § 13 nor Gov't Code § 311.002 says so.
  - Assumed: No: the constitutional periods end on their calendar day (`eTimely`, `cTimely`), while § 34.21(a) and (e)(1) are extended past a weekend (`aTimely`, `e1TimelyWkd`).
  - Search: No opinion on disk decides whether the art. VIII § 13 redemption periods extend past a Saturday, Sunday or holiday. The candidates (Nesbit, Garza v. TABC, Edwards Aquifer v. Chemical Lime, Ex parte Reynoso, Suretec, Carpinteyro, Vieira) deal with deadline counting or Gov't Code § 311.014 in …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **weekendRuleForFirstYear** (TX 34.21, TX 1.06, GV 311.014): When the first anniversary of the deed's filing is a Saturday, Sunday or legal holiday, does an owner who redeems on the next business day pay the 25 percent premium of § 34.21(a)'s 'first year of the redemption period' (Gov't Code § 311.014(b), Tax Code § 1.06), or the 50 percent of the second year?
  - Assumed: 50 percent: the weekend rules are applied to the last day to redeem, not to the end of the first year, which sets the premium (`inFirstYear`, `aPremiumPct`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whenIsStatusMeasured** (CN 8.13, TX 34.21): At what time does Const. art. VIII § 13(c) ask whether property is a residence homestead or land designated for agricultural use; does § 13(d)'s power to 'limit the application of Subsection (c)' to property so used 'when the suit was filed' only narrow (c) or substitute the filing date; and may § 34.21 measure status when the application for a tax warrant was filed, when § 13(d) speaks only of property 'sold pursuant to a suit'?
  - Assumed: § 13(c) looks to the property's status when sold; for suit sales § 13(d) only narrows that class, to property with the same status both at filing and at sale (`c`, `cAsLimitedByD`).
  - Search: No opinion decides when § 13(c) measures homestead or agricultural status, whether § 13(d) only narrows (c), or whether § 34.21 may measure status at the warrant application. Gonzalez v. Razi (338 S.W.3d 167, opinion 2292179) applied § 34.21 and the Tax Code § 11.13 temporary-absence rule to the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CP.AdversePossessionPeriods</b> (4) — <code>TxLaw/Rules/CP/AdversePossessionPeriods.lean</code></summary>

- **honestyQualifierReach** (CP 16.021): In § 16.021(2)(A), does "that does not want of intrinsic fairness or honesty" qualify only "a similar defect", or also a muniment "not properly recorded" or "only in writing"?
  - Assumed: Only "a similar defect": `colorOfTitle` treats an unrecorded or only-written muniment as color of title without asking about honesty.
  - Search: No opinion on disk decides whether the clause "that does not want of intrinsic fairness or honesty" in § 16.021(2)(A) reaches the unrecorded or only-written muniment clauses. I grepped every opinion containing "intrinsic fairness" or "similar defect": Hopkins v. State (3d Dist. 2009), Griffin v. …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **exclusionReach** (CP 16.024, CP 16.025, CP 16.031, CP 16.032): §§ 16.031(b) and 16.032 say that certain possession is not peaceable and adverse "as described by Section 16.026". Do they also defeat the 3- and 5-year statutes (§§ 16.024, 16.025)?
  - Assumed: No: only `s026a` applies them.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **registeredReach** (CP 16.026): In § 16.026(c), does "duly registered" qualify "other memorandum of title" as well as "deed", and does "that fixes the boundaries" qualify the deed as well as the memorandum?
  - Assumed: Both: `c26` requires the instrument to be registered and to fix boundaries.
  - Search: No opinion reads which nouns 'duly registered' and 'that fixes the boundaries' modify in § 16.026(c). James v. Townsend (3d Dist., 2862295) discusses constructive possession under (c) but turns on the record owner's actual possession, not on how (c) is worded. Wilson v. Whetstone (3d Dist. 2010) …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **titleInstrumentMeaning** (CP 16.026): Is an unregistered deed, or one that fixes no boundaries, a "title instrument" for § 16.026(b), so that the 160-acre cap does not apply to possession under it?
  - Assumed: Yes: `extent26` gives the land actually appropriated (§ 16.021(1)), uncapped, for any instrument outside § 16.026(c).
  - Search: No opinion decides whether a deed that is unregistered, or that fixes no boundaries, is a 'title instrument' that takes the possessor out of (b)'s 160-acre cap. Searching the corpus for 'title instrument' and 'memorandum of title' finds only quotations of the statute and one unrelated use (Bacon …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.AgeVerification</b> (13) — <code>TxLaw/Rules/CP/AgeVerification.lean</code></summary>

- **listsNotClosed** (CP 129B.001): § 129B.001(1-a), (4) and (6) each say 'includes', which Gov't Code § 311.005(13) makes a term of enlargement. What outside the listed items is a 'commercial entity' (a government body, a person not doing business), a 'news-gathering organization', or 'sexual material harmful to minors'?
  - Assumed: Nothing: `commercialEntity`, `newsGatheringOrganization` and `harmfulToMinors` answer yes only for what is listed.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **biometricMethods** (CP 129B.003): Does § 129B.003(b) allow biometric methods such as face scans? Texas told the Supreme Court it does; the plaintiffs said it does not.
  - Assumed: No: (b) names only digital identification and commercial systems using government identification or transactional data (`reasonableMethod`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **warningsForNonParties** (CP 129B.004): Does the preliminary injunction against the health warnings protect a business that is not (or is no longer) a plaintiff in that suit?
  - Assumed: Yes: `fscWarnings` is recorded as `facial`, barring enforcement against every site.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **vendorRetentionPenalty** (CP 129B.002, CP 129B.006): § 129B.006(b)(2) sets the amount for instances 'when the entity retains identifying information'. Do copies kept by a website's verification vendor count against the website, or only against the vendor?
  - Assumed: Not decided by any definition: `penaltyCeiling` adds whatever count the caller attributes to the entity (`PenaltyFacts.retentionInstances`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **warningsWhileStayed** (CP 129B.004, CP 129B.006): May the Attorney General seek relief for missing warnings during the months the order enjoining them was stayed (from 19 September 2023 until the Fifth Circuit's ruling took effect)? A petition filed in February 2024 pleaded the warnings.
  - Assumed: Not recorded as possible: `warningsEnforceableOn` applies the injunction to every day.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **beforeTheStay** (CP 129B.002, CP 129B.006): May penalties be recovered for missing age verification from 1 to 18 September 2023, while the district court's order, later vacated as to age verification, was in force?
  - Assumed: Not decided by any definition: the rules say what the words required, and `verificationOrderInForceOn` records the order.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **sourceViolationPenalty** (CP 129B.0045, CP 129B.006): Is the source age and consent rule of § 129B.0045 one of 'the age verification requirements' that § 129B.006(b)(1) and (3) price, so that violating it carries a penalty?
  - Assumed: No: the days and minors counted are those of §§ 129B.002–.003 (`penaltyCeiling`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **inHouseSystem** (CP 129B.003): Is a website's own check of government identification or transactional data a 'commercial age verification system'?
  - Assumed: Yes, as the Supreme Court's description that the entity may verify itself suggests (`systemGovernmentID` asks nothing about who runs it).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **oneThirdMeasure** (CP 129B.002): In what units is 'more than one-third' counted (files, pages, minutes, bytes), and does the share measure the website or the material the entity publishes?
  - Assumed: One count of the website's material, in units the caller chooses (`moreThanOneThird`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **toolForCreating** (CP 129B.002, CP 129B.0045): Is a general-purpose image or video generator a tool or application 'for creating' the material because it can be made to?
  - Assumed: Yes: capability counts (`Tool.canCreateHarmful`, `Tool.canCreateArtificial`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **texasVisitors** (CP 129B.002): The chapter states no territorial limit. Which visitors must be verified, and does a site that refuses every connection from Texas owe anything?
  - Assumed: The definitions do not ask where anyone is: `Gate.routes` are the ways through open to the visitors the chapter reaches.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whichMinors** (CP 129B.001): Must material be harmful to all minors, including 17-year-olds, or only to some minor, however young?
  - Assumed: Neither: the findings of § 129B.001(6) are inputs (`Material`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **wholeSite** (CP 129B.002): Must a covered website verify age for all its content, or may it verify only for the sexual material harmful to minors?
  - Assumed: One gate for the website as a whole (`Gate`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>CP.AppellateJurisdiction</b> (5) — <code>TxLaw/Rules/CP/AppellateJurisdiction.lean</code></summary>

- **whoMayAppealMedia** (CP 51.014): Does § 51.014(a)(6) reach a denied summary-judgment motion that someone other than the media member or quoted person filed, such as a plaintiff's motion on its claim against a newspaper? Dallas Symphony v. Reyes (2019) spoke in passing of the subsection as allowing an appeal by those persons; the point was not in issue.
  - Assumed: Yes: the words turn on what the motion is based on (`a6`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **firstImpression** (CP 51.014): Is a question of law with no appellate authority either way one on which there is a substantial ground for difference of opinion under § 51.014(d)(1)?
  - Assumed: Yes (`d1`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **familyCodeOtherProceedings** (CP 51.014): In a suit brought under the Family Code, does an appeal under § 51.014(a)(3), (5), (8) or (12) stay all other proceedings, although the first sentence of (b) gives no stay of trial?
  - Assumed: No: "also stays all other proceedings" adds to the first sentence's stay (`b_staysAll`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **venueAsPrerequisite** (GV 311.034): Is a mandatory venue provision in a statute a prerequisite to suit, so that filing in the wrong county defeats jurisdiction over a governmental entity? Two justices called this far from settled (Six Brothers v. TWC, 2025).
  - Assumed: Yes, if it is a statute's requirement to be met by the filing (`isStatutoryPrerequisite`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichPleading** (CP 51.014): When a defendant filed both an original answer and another responsive pleading, from which do the 180 days of § 51.014(c)(2) run?
  - Assumed: From whichever was filed first (`c2_day`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.CertificateOfMerit</b> (3) — <code>TxLaw/Rules/CP/CertificateOfMerit.lean</code></summary>

- **extendedDayOnAWeekend** (CP 150.002, GV 311.014): If the day through which a court extends the time under § 150.002(c) is a weekend or legal holiday, is an affidavit filed on the next business day in time?
  - Assumed: Yes: the time as extended is a period under Gov't Code § 311.014(b).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **landscapeArchitect** (CP 150.002): § 150.002(b) requires the affiant to be actively engaged in architecture, engineering, or surveying. Can a landscape architect who practises only landscape architecture give the certificate against a landscape architect?
  - Assumed: No: the sentence is read as written.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **tenthDayOnAWeekend** (CP 150.002, GV 311.014): § 150.002(c) reaches a case where limitations will expire within 10 days of filing. If the 10th day is a weekend or legal holiday and limitations expires on the next business day, does Gov't Code § 311.014(b) bring the case within the exception?
  - Assumed: No: the 10 days are counted as they fall.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.CivilLimitations</b> (3) — <code>TxLaw/Rules/CP/CivilLimitations.lean</code></summary>

- **aOverB0045** (CP 16.0045): When the conduct falls under both § 16.0045(a) (30 years) and § 16.0045(b) (5 years), which period governs?
  - Assumed: (a)'s 30 years, as the more specific provision (`period`).
  - Search: The 30-year period in § 16.0045(a) and the current split between (a) and (b) date from the 2019 amendment (H.B. 3809), with later changes in 2021 and 2023. Every candidate opinion is from before 2019 and read a single five-year (or earlier) version, so none could decide which of (a) and (b) governs …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **periodRunsFromDisabilityEnd** (CP 16.001): Under § 16.001(b), "the time of the disability is not included": does the whole period run from the day the disability ends, or from the last day of the disability (ending one day sooner)?
  - Assumed: From the day the disability ends (`runsFrom`), so the period ends that many years after the end day.
  - Search: No opinion decides the one-day question of whether the period runs from the day the disability ends or from its last day. Weiner v. Wasson (filed well within two years of the 18th birthday) and Draughon v. Johnson do not turn on it. Hogan v. Hallman's mention of a 'twentieth birthday' is a passing …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **deathActionUnder0045** (CP 16.0045, CP 16.003): Does an action for injury resulting in death arising from conduct listed in § 16.0045(a) or (b) get the 30- or 5-year period of § 16.0045, given that (a) and (b) say "suit for personal injury", § 16.0045(c) sets that action's accrual day, and § 16.003(b) (two years) has no exception clause?
  - Assumed: Yes: § 16.0045's periods apply to it (`s0045a`, `s0045b`), and § 16.003(b) does not (`s003b`).
  - Search: No opinion on disk decides whether a death action from § 16.0045 conduct takes § 16.0045's period or § 16.003(b)'s. The 16 opinions citing § 16.0045 deal with other questions: John Doe tolling (Riston), the borrowing statute (Malone), whether the statute reaches non-perpetrators (Stephanie M.), and …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.CommonClaims</b> (5) — <code>TxLaw/Rules/CP/CommonClaims.lean</code></summary>

- **schoolDistrictMotorVehicle** (CP 101.051, CP 101.021): Does 'Except as to motor vehicles' leave a school or junior college district exposed to anything but a claim for the operation or use of a motor vehicle under § 101.021(1), such as a claim under (2) for a vehicle's condition?
  - Assumed: No: only the § 101.021(1) route, with a motor vehicle.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **rossWeight** (CP 74.001, CP 74.351): How many of the non-exclusive Ross factors make a safety claim a health care liability claim?
  - Assumed: Two or more; one alone, such as the place of injury, is not enough.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **unitAddedAfterEmployee** (CP 101.106): An employee is sued first for conduct outside the scope of employment and the unit is added later: does (a) bar recovery from the employee without any motion?
  - Assumed: No: the employee leaves on the unit's motion under (e). Stinson v. Fontenot (Tex. 2014, No. 11-1015) rejected the (a) route for conduct in scope only.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **singleActEndangers** (FA 161.001): Can a single act or omission be 'conduct' that endangers under (b)(1)(E)?
  - Assumed: No: a course of conduct, at least two acts, is required. The words 'engaged in conduct' state no number; this is a gloss. In re C.E. (Tex. 2024) upheld (E) on an inflicted skull fracture with surrounding evidence, including later rough handling, and did not say that one act is enough.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **privateSuitExclusions** (FA 161.001): Do (c)(7)–(9) apply in a termination suit not filed by the department? The acts that added them say their changes 'apply only to a suit filed by the Department of Family and Protective Services' on or after the effective date.
  - Assumed: No: in a private suit those three matters may count.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.DeclaratoryAndAbortionSuitFees</b> (1) — <code>TxLaw/Rules/CP/DeclaratoryAndAbortionSuitFees.lean</code></summary>

- **leapDayAnniversary** (CP 30.022, CP 1.002, GV 311.005, GV 311.014): Under § 30.022(c), when the dismissal or judgment became final, or the time to appeal expired, on 29 February, is the third anniversary 28 February or 1 March of the third year after?
  - Assumed: 28 February, as § 311.014(c) ends a count of months, before § 311.014(b) is applied (`s022c_timely`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.ExemplaryDamagesCap</b> (3) — <code>TxLaw/Rules/CP/ExemplaryDamagesCap.lean</code></summary>

- **juryMeansTrierOfFact** (CP 41.008, CP 41.003): § 41.008(b)(1)(B) counts noneconomic damages "found by the jury", while (a) speaks of "the trier of fact". In a bench trial, do noneconomic damages found by the judge count toward the cap?
  - Assumed: Yes: "the jury" means the trier of fact of (a), so a judge's finding counts (`b1B`, `b`); the word-for-word reading is `b1BJuryOnly` / `bJuryOnly`.
  - Search: No opinion on disk applies § 41.008(b)(1)(B) to noneconomic damages found by a judge in a bench trial. Every candidate either quotes the words "found by the jury" without discussing them or involves a jury trial. The bench-trial opinions on disk (Smith v. Davis, KBG Investments, McCullough) do not …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **limit750Scope** (CP 41.008): In § 41.008(b)(1), does "not to exceed $750,000" limit only the noneconomic amount of (B), or the sum of (A) two times economic damages plus (B)?
  - Assumed: It limits (B) alone: the cap under (b)(1) is 2 × economic damages + min(noneconomic, $750,000) (`b1B`, `b1`).
  - Search: No court decides whether the $750,000 limit applies to (B) alone or to (A)+(B) combined. Bennett v. Reynolds and Zorrilla paraphrase the cap as "noneconomic damages (up to $750,000) plus two times economic damages". Hogue says the same in a dissent from the denial of a motion to clarify. In each of …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **capUnit** (CP 41.008): § 41.008(b) caps exemplary damages "awarded against a defendant", while (c) and (f) speak of a "cause of action". When one defendant faces several causes of action, is the cap computed for each cause of action on its own findings, or once for the defendant on the combined findings?
  - Assumed: Per cause of action (`Claim`, `limit`); the combined reading is `perDefendant`.
  - Search: No opinion on disk decides whether the cap is computed once per cause of action or once per defendant when one defendant faces several causes of action. The candidates either quote § 41.008(b) in passing or are about several defendants. In Guerra, the court of appeals reduced the award to $750,000 …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.ExpenseAffidavitDeadlines</b> (3) — <code>TxLaw/Rules/CP/ExpenseAffidavitDeadlines.lean</code></summary>

- **weekendDeadlines** (CP 18.001): Gov't Code § 311.014(b) extends 'the last day of any period' past a weekend or holiday. Does it move a designation date fixed by order or rule, or the day counted back from trial in Subsection (h)?
  - Assumed: Neither: only the periods counted forward in (d)(1), (e)(1) and (e-1)(1) roll.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **byMeansOnOrBefore** (CP 18.001): Subsections (d) and (e) say the affidavit must be served 'by the earlier of' several dates. Is service on the deadline day itself timely?
  - Assumed: Yes: 'by' a date includes that date (`served ≤ deadline`), as Subsection (h) says 'on or before' where it means that.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **d1WithoutDesignation** (CP 18.001): Subsection (d-1) names only the two designation dates as deadlines for a provider who first treats after the answer. If no order or rule sets a designation date, is there any deadline for that affidavit?
  - Assumed: No deadline from (d-1) itself: `s18001_d1` is `none`, and the 90-day rule of (d) does not apply because (d-1) begins 'Notwithstanding Subsection (d)'.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.HealthCareLiabilityCaps</b> (1) — <code>TxLaw/Rules/CP/HealthCareLiabilityCaps.lean</code></summary>

- **vicariousDollarsCountedOnce** (CP 74.301): When a dollar of noneconomic damages is owed by more than one defendant (vicariously or jointly), under which of the limits of § 74.301(a), (b) and (c) is it counted, and may it be counted under more than one?
  - Assumed: Each defendant's entry in `Noneconomic` is its own share and no dollar is counted under two defendants; `S301.a`, `S301.b` and `S301.c` test those shares.
  - Search: Only partly answered, and only by a court of appeals. Chesser v. LifeCare, 356 S.W.3d 613, 642–43 (Tex. App.—Fort Worth 2011), held that § 74.301(b) prevails over § 33.013(b)(1). So a hospital that is jointly and severally liable cannot be made to pay the $250,000 in capped noneconomic damages …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.InmateLitigation</b> (2) — <code>TxLaw/Rules/CP/InmateLitigation.lean</code></summary>

- **stayExpires** (CP 14.005): § 14.005(c) stays a premature claim 'not to exceed 180 days to permit completion of the grievance system procedure'. What happens if the procedure is still incomplete when the stay ends? The section provides no dismissal for that.
  - Assumed: Nothing follows from § 14.005 itself: the block gives only the end of the stay.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)
- **unappealedDismissal** (CP 14.004): § 14.004(b) requires 'the date of the final order affirming the dismissal' for a suit dismissed as frivolous. What must be stated when the dismissal was never appealed?
  - Assumed: The block asks for a date in every case of a frivolous dismissal.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>CP.MunicipalFunctions</b> (1) — <code>TxLaw/Rules/CP/MunicipalFunctions.lean</code></summary>

- **mixedActivity** (CP 101.0215): § 101.0215(c) keeps listed activities out of the proprietary functions. How is a city's act classified when part of the activity is listed and part is not?
  - Assumed: Falling within any listed head makes it governmental.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>CP.ProportionateResponsibility</b> (5) — <code>TxLaw/Rules/CP/ProportionateResponsibility.lean</code></summary>

- **inAdditionToMeaning** (CP 33.013): Does § 33.013(b)'s 'in addition to the defendant's liability under Subsection (a)' make a jointly and severally liable defendant owe its (a) share plus the § 33.012 amount, or only the § 33.012 amount as a whole?
  - Assumed: Only the § 33.012 amount as a whole; the words widen the liability rather than add a second sum (`exposure`).
  - Search: No opinion decides whether 'in addition to the defendant's liability under Subsection (a)' adds a second sum. Bay Rock Operating Co. v. St. Paul Surplus Lines, 298 S.W.3d 216 (Tex. App.—San Antonio 2009), relies on the phrase, but its holding is that § 33.013(b)(1) applies in a single-defendant …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **severalShareAfterSettlementCredit** (CP 33.012, CP 33.013): When no defendant is jointly and severally liable, how does the § 33.012(b) settlement credit bear on each defendant's § 33.013(a) share of 'the damages found by the trier of fact'? Is each share reduced, and if so how is the credit divided?
  - Assumed: Each share is the full § 33.013(a) percentage of the damages found, capped only at the whole § 33.012 amount; the credit is not divided among the defendants (`exposure`).
  - Search: The controlling case, Roberts v. Williamson, 111 S.W.3d 113 (Tex. 2003), is not on disk. Regent Care of San Antonio v. Detrick (Tex. 2020, op. 10485014) restates Roberts: the claimant's recovery is 'independent of section 33.013's limitation on a particular defendant's percentage of responsibility' …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **settlementsExceedRemainder** (CP 33.012): When the settlements credited under § 33.012(b) or (c)(1) exceed what is left after the § 33.012(a) reduction, is the claimant's recovery simply zero?
  - Assumed: Yes: the recovery stops at zero and nothing further follows (`s012b`).
  - Search: No opinion holds that the recovery simply stops at zero when settlement credits exceed the § 33.012(a) remainder. Drilex and Utts deal with crediting family members' settlements under the former statute. Regent Care v. Detrick (Tex. 2020) deals with the order of the TMLA cap and the credit. Joyce …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whatIsAConflictingElection** (CP 33.012): Under § 33.012(d), when one defendant files a (c)(2) election and another files a (c)(1) election, are the elections 'conflicting', so that all are considered to have elected (c)(1)?
  - Assumed: Yes: (c)(2) applies only if at least one election is filed and every filed election is (c)(2) (`s012d`).
  - Search: No opinion decides whether a (c)(1) election and a (c)(2) election are 'conflicting' under § 33.012(d). Fuller-Austin Insulation Co. v. Bilder, 960 S.W.2d 914 (Tex. App.—Beaumont 1998), read former § 33.014, where the default was the sliding scale. The point there was a party's concession, and the …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **c2PercentageOfWhat** (CP 33.012): Under § 33.012(c)(2), is the reduction of 'a percentage equal to each settling person's percentage of responsibility' taken of the damages found, or of the amount left after the § 33.012(a) reduction?
  - Assumed: Of the damages found, with several settling persons' percentages added (`s012c2`), not of the remainder (`s012c2OfRemainder`).
  - Search: No opinion on disk decides what the § 33.012(c)(2) percentage is taken of. Battaglia v. Alexander, 177 S.W.3d 893 (Tex. 2005), and Drilex/Utts read the pre-2003 sliding-scale credit in former § 33.012(b)(2)/§ 33.014, which had different text. Chesser v. LifeCare, 356 S.W.3d 613 (Tex. App.—Fort …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.SupersedeasSecurityCap</b> (2) — <code>TxLaw/Rules/CP/SupersedeasSecurityCap.lean</code></summary>

- **dCeiling** (CP 52.006): Under § 52.006(d), is 'the amount allowed under this section' the (a)/(b) amount or the amount after a lowering under (c)?
  - Assumed: The (a)/(b) amount (`d`).
  - Search: No opinion on disk decides whether the (d) ceiling ('the amount allowed under this section') is the (a)/(b) amount or the amount after a (c) lowering. G.M. Houser (Dallas 2006) says an appellate court may raise or lower security only up to the lesser of 50% of net worth or $25 million. That is …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **cTarget** (CP 52.006): Under § 52.006(c), to which harmless amount does the trial court lower the security?
  - Assumed: The largest amount the court finds will not cause substantial economic harm (`c`).
  - Search: No opinion on disk says which harmless amount the trial court must lower the security to under (c). Ramco, Shook, Nalle Plastics, Greystar and EnviroPower only restate (c) or describe the substantial-harm inquiry. EnviroPower vacated a $200,000 harmless-amount finding because it lacked …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.TcpaMotionTimeline</b> (4) — <code>TxLaw/Rules/CP/TcpaMotionTimeline.lean</code></summary>

- **capsPastWeekend** (CP 27.004, CP 1.002, GV 311.014): § 27.004 says 'in no event shall the hearing occur more than' 90 or 120 days after service of the motion. When that last day is a weekend or legal holiday, does Gov't Code § 311.014(b) still extend it to the next business day?
  - Assumed: Yes; 'in no event' is not an express provision otherwise under § 1.002 (`s004ab`, `s004c`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **meaningOfOccur** (CP 27.004, CP 27.005): Do the 90- and 120-day limits of § 27.004(a)-(c) on when the hearing may 'occur' bound the day the hearing concludes (from which § 27.005(a) counts), or only its first day?
  - Assumed: The day it concludes (`s004ab`, `s004c`).
  - Search: None of the opinions on disk decides whether the 90- and 120-day limits in § 27.004 on when the hearing may 'occur' bound the day the hearing concludes or only its first day. In re Lipsky (Tex. App.—Fort Worth 2013, 3103698) decided 'set' versus 'held' under the pre-2013 text, which is a different …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **backwardDaysPastWeekend** (CP 27.003, CP 1.002, GV 311.014): § 27.003(d) and (e) require notice 'not later than 21 days before' and a response 'not later than seven days before' the date of the hearing. When the last such day is a weekend or legal holiday, does Gov't Code § 311.014(b) move it, and which way?
  - Assumed: It is not moved (`s003d`, `s003e`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **stayAfterDeemedDenial** (CP 27.003, CP 27.008): When the motion is denied by operation of law under § 27.008(a), does the discovery stay of § 27.003(c), which lasts 'until the court has ruled', end?
  - Assumed: Yes, on the day after the § 27.005(a) deadline (`s003c`).
  - Search: No opinion decides whether the § 27.003(c) discovery stay ('until the court has ruled') ends when the motion is denied by operation of law. Ferchichi (Tex. 2025, 11070314) and First Sabrepoint (Tex. 2025, 11070332) only paraphrase § 27.003(c) in passing. Panchakarla deals with the § 51.014(b) stay …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.TheftLiabilityAct</b> (3) — <code>TxLaw/Rules/CP/TheftLiabilityAct.lean</code></summary>

- **sustainedDamages** (CP 134.005): Under the § 134.005(a) lead-in, has a person 'sustained damages resulting from theft' only when the trier of fact finds actual damages above zero, so that the additional damages of (a)(1) cannot be recovered without actual damages?
  - Assumed: Yes: the lead-in is met only by a positive finding of actual damages (`s5a`), and both (a)(1) and (a)(2) are gated on it (`s5a1`, `s5a2`).
  - Search: No published opinion decides whether the (a)(1) additional damages need a positive finding of actual damages. Beaumont v. Basham (205 S.W.3d 608, n.4) expressly declined to reach that point. The only opinion that applies the lead-in this way, Garvin v. Meissner Publishing (Fort Worth 2014, opinion …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **oneRecoveryForBoth** (CP 134.003, CP 134.005): When one defendant answers for one theft both as the thief under § 134.005(a)(1) and as a person with the duty of control under (a)(2), does the plaintiff recover under one paragraph or the sum of both?
  - Assumed: One paragraph, the larger (`recoveryEither` is the max of `s5a1` and `s5a2`).
  - Search: No opinion on disk construes § 134.003(b) or § 134.005(a)(2) at all (grep for '134.003(b)', '134.005(a)(2)' and 'duty of control and reasonable discipline' finds nothing), so no court addresses one defendant who is liable both as the thief and as the person with the duty of control.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **feesChargedAgainst** (CP 134.005): § 134.005(b) says to whom costs and fees 'shall be awarded' but not against whom. Is the award charged against the losing party (a prevailing defendant's fees against the plaintiff; a prevailing plaintiff's fees against the defendant sued, including a parent sued under § 134.003(b))?
  - Assumed: Yes: the award runs against the losing side (`netToPlaintiff`, `parentPays`).
  - Search: The candidates (Arrow Marble, West Fork, BBP Sub I v. DiTucci, Kellmann, Johns and others) decide who prevails. They assume the award runs against the opposing party but never decide against whom a § 134.005(b) award is charged. No opinion addresses fees charged against a parent sued under § …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.TortClaimsNoticeAndCaps</b> (1) — <code>TxLaw/Rules/CP/TortClaimsNoticeAndCaps.lean</code></summary>

- **actualNoticeTiming** (CP 101.101): § 101.101(c) names no time. Must the unit's actual notice come within the period for formal notice?
  - Assumed: Yes (`actualNotice`): (c) excuses a notice that was due by then. Opinions say so in passing; no holding deciding it is recorded.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CP.Venue</b> (1) — <code>TxLaw/Rules/CP/Venue.lean</code></summary>

- **noTexasContact** (CP 15.002): § 15.002(a)(4) sends a suit to the county where the plaintiff resided when (1)-(3) do not apply. Where is venue when the plaintiff did not reside in Texas either?
  - Assumed: § 15.002 names no county (`no_county`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>CR.AppealsArrestAndStrikes</b> (4) — <code>TxLaw/Rules/CR/AppealsArrestAndStrikes.lean</code></summary>

- **TxLaw.Rules.CR.AppealsArrestAndStrikes.deferenceReach** (CR 35.16): Which grounds for challenge does the deference owed for a vacillating juror's answers reach?
  - Assumed: Those that turn on the answers: a9, a10 (but not once the juror answers that the conclusion will influence the verdict), b1, b3 and c2. Not one the answers have no bearing on, such as qualification, conviction or charge, insanity, defect, witness or earlier jury service, literacy or kinship.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.AppealsArrestAndStrikes.unlistedUnfitness** (CR 35.16): After Butler, may a challenge for cause rest on unfitness art. 35.16 does not list?
  - Assumed: No: the list is complete (Butler), so otherUnfitnessIsCause stops at 6 May 1992.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.AppealsArrestAndStrikes.mistrialAsNewTrial** (CR 44.01): May the State appeal an order declaring a mistrial as one granting a new trial?
  - Assumed: No: a bare mistrial is not on the list.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.AppealsArrestAndStrikes.quietIntoxication** (CR 14.01): Is public intoxication or driving while intoxicated that threatens no one an offense against the public peace?
  - Assumed: No: there must be violence, a threat or danger.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.CapitalSentencing</b> (1) — <code>TxLaw/Rules/CR/CapitalSentencing.lean</code></summary>

- **crossExaminationIsOffering** (CR 37.071): Under art. 37.071 § 2(a)(2), is race or ethnicity evidence "offered by the state" when the State draws it out on cross-examination of a witness the defense called?
  - Assumed: Yes (`a2`); the narrower reading is `a2OwnEvidenceOnly`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.CommunitySupervisionPeriods</b> (5) — <code>TxLaw/Rules/CR/CommunitySupervisionPeriods.lean</code></summary>

- **lifeExceedsTenYears** (CR 42A.053): Does a sentence of life imprisonment count as "a term of imprisonment that exceeds 10 years" under art. 42A.053(c)(1), which does not name life?
  - Assumed: Yes: `c1` treats life as exceeding 10 years, so a life sentence bars judge-ordered community supervision.
  - Search: No opinion decides it. None of the 15 candidates holds whether a life sentence is "a term of imprisonment that exceeds 10 years" under art. 42A.053(c)(1). For example, Nevares (11274283) involved a 10-year sentence, and Martin (10564964) only describes the first-degree range. A search of the whole …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **minimumTermIsOrdinaryRange** (CR 42A.053, PE 12.32, PE 12.33, PE 12.34): Is "the minimum term of imprisonment applicable to the offense" in art. 42A.053(d)(1) the minimum of the offense grade's ordinary range (Penal Code §§ 12.32–12.34), or the minimum of the range that applies after enhancement?
  - Assumed: The grade's ordinary range: `d1` uses `minConfinement` of the grade, ignoring enhancement under Penal Code § 12.42.
  - Search: The candidates (Martinez, Parrott, McWilliams, Woods, Mancuso and others) cite Penal Code §§ 12.32–12.34 for punishment ranges but do not construe art. 42A.053(d)(1). The only opinion in the corpus that ties the (d)(1) minimum to an enhanced range is Valles v. State (4320529, Amarillo 2018). It …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **periodIncludesLastDay** (CR 42A.753): Under art. 42A.753(c)(1), is an extension made on the day the supervision period ends (or the day it begins) made "during the supervision period"?
  - Assumed: Yes: `c1_753` includes both the first and the last day of the period.
  - Search: No opinion decides whether an extension made on the first or last day of the period falls "during the supervision period". Schaefer (9225802) is unpublished and concerns the (c)(2) first-anniversary deadline under the COVID orders. Porras (4468362/4501639) concerns the 10-year cap and jurisdiction …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **juryCaseFiveYearFloor** (CR 42A.055, CR 42A.053): When a jury recommends community supervision, art. 42A.055(c) permits "any period permitted under Articles 42A.053(d) and (f)". Does the five-year minimum of art. 42A.053(e) for a felony described by art. 42A.453(b), which applies "under this article", also bind the jury-recommended case?
  - Assumed: No: `minJury` is the (d)(1) minimum alone, so a third degree felony described by 42A.453(b) has a two-year floor on a jury recommendation. Against it: Mayes v. State (Tex. Crim. App. 2011), applying former art. 42.12, stated a five-year minimum for a jury recommendation without discussing this point.
  - Search: No opinion in the corpus considers art. 42A.055(c) together with art. 42A.053(e) or 42A.453(b). No file cites both 42A.055 and 42A.053(e)/42A.453, and none discusses a child-safety-zone floor in a jury-recommended case. The candidates (Lozoya, Grinstead, Blackwell, Jean-Baptiste and others) deal …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **stateJailExtensionCeiling** (CR 42A.753, CR 42A.103, CR 42A.553): Art. 42A.753(a) caps extended supervision only in "a first, second, or third degree felony case" and "a misdemeanor case". When a state jail felony deferred adjudication period is extended under art. 42A.103(c) "in the manner provided by" art. 42A.753, what ceiling applies: none, the 10-year maximum of art. 42A.103(a), or the 10-year cap of art. 42A.553(a) by analogy?
  - Assumed: The model states no number: `a753` returns `none` for a state jail (and capital) felony rather than inventing a ceiling the text of 42A.753(a) does not name.
  - Search: The nearest authority is only dicta, and it construes the predecessor statute. Garrett v. State / Turner v. State (opinion 5110873, also 2946446/2946447; Tex. Crim. App. 2012, PD-0934-11, star pages *700–*708) holds that a trial judge may extend state-jail-felony deferred adjudication under former …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.CrimeVictimCompensationLimits</b> (4) — <code>TxLaw/Rules/CR/CrimeVictimCompensationLimits.lean</code></summary>

- **extraordinaryExcessUnderA** (CR 56B.106, CR 56B.003): When extraordinary pecuniary loss sought under art. 56B.106(b) exceeds $75,000, or (b)'s catastrophic-injury condition fails, may the unpaid part still be awarded under (a) to the extent it is also pecuniary loss under art. 56B.003(10)(A) or (B) and (a)'s $50,000 has room?
  - Assumed: No carry-over: `b` pays the `extraordinary` amount only through (b), capped at $75,000 and zero when `bMet` fails, and `award` adds nothing of it to (a); callers place amounts (a) can pay in `ordinary`.
  - Search: No relevant opinion. The only candidates, 11130608 and 11130609 (Ford v. University of Texas at Austin, 15th COA 2025, no reporter citation), are both the AG's 2024 Public Information Handbook filed with that case. It mentions art. 56B.003 only to define 'crime victim' for Gov't Code 552.1325 and …
  - Wider search: no further candidate
- **claimantsPerHousehold** (CR 56B.106): Art. 56B.106(c-2) lets relocation and rent be awarded 'to the households of no more than' one victim and one claimant, and (c-3) caps each 'victim or claimant' at $5,000. Where a chosen household holds more than one claimant (or a claimant lives in the victim's household), may each be paid up to $5,000, or is a household paid for only one person?
  - Assumed: Each is paid up to $5,000: (c-2) counts households and (c-3) caps people (`householdPaid`, `victimHouseholdClaimants`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **nonClaimantC1Payee** (CR 56B.106, CR 56B.154, CR 56B.003): Art. 56B.106(c-1) says a dependent, a two-year co-resident family member or a household member of any victim 'may receive compensation' for relocation and rent; art. 56B.154 allows payment only to a claimant or a victim. May a person (c-1) names who is not a claimant under art. 56B.003(2) be paid relocation or rent in their own right?
  - Assumed: No: only persons with `isClaimant && c1Other` are paid (`paidClaimant`); the specific payee rule of art. 56B.154 is read as controlling (c-1)'s general grant.
  - Search: No relevant opinion. The same two Ford handbook candidates (11130608, 11130609) mention art. 56B.003 only as a definition cross-reference for public-information confidentiality and do not address art. 56B.106(c-1) or art. 56B.154. Searching the whole directory found no opinion on who may be paid …
  - Wider search: no further candidate
- **deceasedVictimC2Options** (CR 56B.106): When the victim is deceased, does art. 56B.106(c-2)(1) ('one victim and one claimant') remain available alongside (c-2)(2) ('two claimants, if the victim is deceased'), or is (c-2)(2) the only limit for a deceased victim?
  - Assumed: Both remain available, and `relocationPaid` uses whichever of (c-2)(1) and (c-2)(2) pays more.
  - Search: No Texas opinion in the corpus cites art. 56B.106 (the packet lists no candidates). Searching the opinions directory for 56B.106, former art. 56.42 and related phrases found nothing on (c-2). Stub left unchanged.
  - Wider search: no further candidate

</details>

<details><summary><b>CR.CriminalLimitations</b> (8) — <code>TxLaw/Rules/CR/CriminalLimitations.lean</code></summary>

- **realPropertyTheftApart** (CR 12.01, PE 31.23): Is real property theft under Penal Code § 31.23, named in art. 12.01(2)(I), also "theft" in (4)(A)?
  - Assumed: No: it is kept apart from (4)(A) and takes ten years under (2)(I) only (`s2I`, `s4A`).
  - Search: Penal Code § 31.23 and art. 12.01(2)(I) took effect Dec. 4, 2025 (S.B. 16, 89th Leg., 2nd C.S.). No opinion on disk construes them.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **attemptOverMisdemeanor** (CR 12.02, CR 12.03, PE 15.01): An attempt that is itself a Class A misdemeanor (Penal Code § 15.01(d)): two years under art. 12.02(a), or the period of the offense attempted under 12.03(a)?
  - Assumed: The period of the offense attempted under 12.03(a), the specific provision (`d_a`).
  - Search: The attempt candidates (Doty, Dovalina, Godsey, Aguilar, McCravy, Moore, Thornton) do not discuss limitations. Ex parte Salas (5068531) mentions attempted murder under art. 12.03(a), which is not a misdemeanor attempt, and its limitations remarks were later called dicta. Judge Cochran's statement …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **fiduciaryTheftTenYears** (CR 12.01): Theft of an estate by its fiduciary, or of government property by a public servant, is named by art. 12.01(2)(A)-(B) (ten years) and is also "theft" in (4)(A) (five years), which has no "except as provided by Subdivision (2)". Which applies?
  - Assumed: Ten years under (2): the specific provision controls the general (`named`).
  - Search: No opinion decides whether theft by an estate fiduciary or a public servant takes (2)(A)-(B) or (4)(A). Lindsey (opinions 2402831 and 9766847) only quotes the old text of art. 12.01.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **capitalMurderIsMurder** (CR 12.01, PE 19.03): Is capital murder (Penal Code § 19.03) "murder" for art. 12.01(1)(A), so that it has no limitation, or does it fall elsewhere?
  - Assumed: It is murder for (1)(A), since § 19.03(a) defines it as committing murder plus more (`s1A`).
  - Search: None of the candidate capital-murder opinions (Muniz, Santellan, McDuff, Medina, Moore, Alvarado, Dinkins, Beets, Gardner, Lawton) discusses limitations. Janecka v. State, 739 S.W.2d 813 (Tex. Crim. App. 1987) (opinions 2467162 and 9779087) says in a capital murder appeal that "A prosecution for …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **firstDayExcluded** (CR 12.01, CR 12.04): Art. 12.04 excludes "the day on which the offense was committed". For a period running from the victim's 18th birthday (12.01(5)-(7)) or from discovery (12.01(8)-(10), 12.02(c)), is that first day also excluded?
  - Assumed: Yes: every period excludes its first day as 12.04 excludes the day of commission (`counted`).
  - Search: No opinion decides whether art. 12.04's exclusion of the first day applies to periods that start from the 18th birthday or from discovery. Ex parte Vieira deals only with the day of commission.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **mostSeriousObject** (CR 12.03): For art. 12.03(b), what makes one object offense "the most serious", and which governs when two objects are equally serious (e.g. murder and aggravated kidnapping, both first degree felonies)?
  - Assumed: The highest grade; on a tie, the object listed first (`mostSerious`).
  - Search: No opinion construes "most serious offense" in art. 12.03(b) or a tie between objects. State v. Plambeck (1858602) and its dissent only quote art. 12.03(b) in a footnote, and Schunior mentions it only to contrast it with "primary crime".
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **weekendExtendsLimitation** (CR 12.01, CR 12.02, CR 12.04, GV 311.002, GV 311.014): When the last day to present an indictment, information or complaint is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) let it be presented on the next day that is none of these?
  - Assumed: Yes: `lastDayOn` and `timelyOn` carry the last day forward; `lastDay` and `timely` give the day arts. 12.01-12.05 reach without it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichSubdivisionGoverns** (CR 12.01): When two subdivisions of art. 12.01 name one offense and neither says "except as provided by" the other (sexual assault under (1)(C) and (10); trafficking of a disabled child under (6)(A) and (8); injury to, or abandoning or endangering, a disabled child under (7) and (2)(D) or (4)(D)-(E)), which period applies?
  - Assumed: The subdivision printed first: (1) over (10), (6) over (8), (2) or (4) over (7) (`named`).
  - Search: No opinion addresses the overlaps of (1)(C) with (10), (6)(A) with (8), or (7) with (2)(D)/(4)(D)-(E). Most of these subdivisions were added in 2019 or later, and the candidates (Lindsey, Bennett, Phillips, Gonzales, Proctor, Fleming, Schunior, Goodbread, Vasquez, Turner) deal with other questions.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.DnaTesting</b> (5) — <code>TxLaw/Rules/CR/DnaTesting.lean</code></summary>

- **noticeDoesNotShortenRetention** (CR 38.43): May evidence be destroyed on notice under art. 38.43(d) before the retention period of (c) has ended, if nobody objects?
  - Assumed: No: (d) adds a condition and lifts none (`mayDestroy`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **pendingMotions2017** (CR 64.01, CR 64.03): HB 3872 (2017) has no clause saying which motions it applies to. Do its faulty-laboratory rules reach a motion filed before 15 June 2017 and still pending?
  - Assumed: No: like the earlier acts, by the day of filing (`versionOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **faultyLabControls** (CR 64.03): Does art. 64.03(b-1) require testing of faulty-laboratory evidence although (a) allows testing "only if" the (a)(2) showing is made?
  - Assumed: Yes: (b-1) is the later and more specific rule (`mustOrderIn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **objectionPeriodOnAWeekend** (CR 38.43, GV 311.014): When the 90th day after the later date of art. 38.43(d) is a weekend or legal holiday, does Gov't Code § 311.014(b) let an objection received on the next business day stop the destruction?
  - Assumed: Yes: the time to object is a period of days (`lastDayToObject`). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 7 more candidates, the top 3 read in excerpts, none found to decide it
- **fortyYearsOrLimitations** (CR 38.43): Under art. 38.43(c)(1), is evidence kept for the longer of 40 years and the limitations period, or may it go when either has ended?
  - Assumed: The longer, as (c-1) says for sexual assault kits (`mustRetain`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CR.ExpunctionWaitingPeriods</b> (3) — <code>TxLaw/Rules/CR/ExpunctionWaitingPeriods.lean</code></summary>

- **priorUnderFormerLaw** (CR 55A.053): Does an expunction received under the former law (before Chapter 55A took effect) for completing a veterans or mental health court program count as one received 'under that paragraph'?
  - Assumed: Left to the caller (`priorVeteransExpunction`, `priorMentalHealthExpunction`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **supervisionGrade** (CR 55A.051): Art. 55A.051(3) excepts community supervision 'for the offense' when it is 'for a Class C misdemeanor'. Is that tested on the grade of the offense for which supervision was actually ordered (e.g. a Class B arrest that ends in supervision on a Class C), or on the grade of the offense of arrest?
  - Assumed: The grade of the offense for which supervision was ordered (`Arrest.supervision`, `art051_3`), not `Arrest.grade`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **pendingSameTransactionCharge** (CR 55A.051, CR 55A.052): Does a still-pending felony charge arising out of the same transaction keep art. 55A.051(2) from being met, or only the charge on the arrest itself?
  - Assumed: Only the charge on the arrest (`art051_2`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.FineDischargeCredits</b> (6) — <code>TxLaw/Rules/CR/FineDischargeCredits.lean</code></summary>

- **concurrentWithProgram** (CR 43.09): When a court orders per-offense credit under art. 43.09(c), 'for each day served', and the defendant also receives the additional credit of (d), is the (d) credit applied toward each separate offense as well, or given once?
  - Assumed: Toward each offense: the whole day's credit, (d) included, is multiplied (`cTotal`, not `cTotalAlt`).
  - Search: No opinion addresses how the per-offense credit of (c) for concurrent misdemeanors combines with the additional credit of (d). None of the candidates cites (c), and a search of the full corpus for 43.09(c) and 'additional two days' turned up only the Attorney General opinion.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **dayServed** (CR 43.09): Under art. 43.09(d), is a day of electronic monitoring under (e), or a day of labor under (a) performed out of custody, a 'day served' by an 'inmate' that can earn the additional two days credit?
  - Assumed: A monitored day counts and an out-of-custody labor day does not (`d`); labor still earns its (a) credit with or without confinement (`aLabor`).
  - Search: No opinion decides whether a day of electronic monitoring under (e), or a day of labor out of custody, is a 'day served' by an 'inmate' under (d). Macias declined to reach the merits of the (d) claim because it was not preserved and nothing in the record supported it. No other candidate addresses …
  - Wider search: no further candidate
- **separateCredit** (CR 43.09, GV 311.021): Does an order under art. 43.09(b), first sentence, give each day's confinement a $150 credit toward the fine and another toward the costs, or only allow the one credit of (a) to be applied to costs as well (which would give the order no effect beyond (a))?
  - Assumed: Two credits: $150 toward the fine and $150 toward the costs (`bOwed`), as the words name two credits and Gov't Code 311.021(2) presumes every provision effective.
  - Search: No court decides whether a (b) first-sentence order gives two $150 credits, one toward the fine and one toward the costs, or only one. Hernandez-Faced v. State (14th Dist. 2023, 9372216) quotes (b), but it decided only that nothing in the record showed the trial court meant to waive the fine or …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **extraDayValue** (CR 43.09): Under art. 43.09(d), is each of the 'additional two days credit' worth the $150 rating of (a), or what the day served earned (e.g. $300 with labor and confinement)?
  - Assumed: Each extra day is worth $150 (`d`, not `dExtraAlt`).
  - Search: No court construes what each of the 'additional two days credit' in (d) is worth. Macias v. State (El Paso 2003, 2900653) mentions (a) and (d) but holds the jail-credit claim was not preserved and there was no record of labor. The only passage that discusses (d) at any length is Attorney General …
  - Wider search: no further candidate
- **punishmentDaysSeparate** (CR 43.09): When a court makes both orders of art. 43.09(b), does the 'credit under this article' for days served as punishment (second sentence) include the separate credit toward fine and toward costs of the first sentence?
  - Assumed: Yes: punishment days counted by `bDays` get the same credit in `bOwed` as discharge days (not `bOwedAlt`).
  - Search: No opinion decides whether the second sentence of (b), which allows credit for punishment days, carries the separate fine and costs credit of the first sentence. Hernandez-Faced and Randell quote both sentences of (b) without construing them. The Fort Worth Anders opinions (Jefferson, Ochoa, …
  - Wider search: 7 more candidates, the top 3 read in excerpts, none found to decide it
- **partialHours** (CR 43.09): Under art. 43.09(k), do hours of community service short of a full eight discharge a proportional part of $150, or nothing until eight are complete?
  - Assumed: Only whole blocks of eight hours count (`k`), not pro rata (`kProRata`).
  - Search: No opinion on disk interprets art. 43.09(k) or the credit for hours of community service short of eight. The candidates either cite 43.09 in passing, such as Ex parte Byers, State ex rel. Thomas v. Banner, London v. State and City of Lubbock v. Land (about (l) immunity), or are unpublished Fort …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>CR.HabeasCorpus</b> (5) — <code>TxLaw/Rules/CR/HabeasCorpus.lean</code></summary>

- **TxLaw.Rules.CR.HabeasCorpus.dismissedPrior** (CR 11.071): Is a capital application subsequent when the only earlier one was dismissed without any claim being decided?
  - Assumed: No.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.HabeasCorpus.availableUnder4e** (CR 11.071): When is a ground "available to the applicant" within art. 11.071 § 4(e), so that a late application waives it?
  - Assumed: Unless its factual or legal basis was still unavailable, as § 5(d)–(e) measure that, on the day before the last filing day.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.HabeasCorpus.innocenceOfDegree** (CR 11.07, CR 11.071): Does pleading innocence of the degree of offense punished, but not of a lesser one, meet § 4(a)(2)?
  - Assumed: Yes.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.HabeasCorpus.lateUnavailableGround** (CR 11.071): May a ground that art. 11.071 § 4(e) does not waive, because it was not yet available, be decided on a late first application, which §§ 4(c), 4A and 6(a) treat as untimely?
  - Assumed: Yes: only the grounds § 4(e) waives are lost, and no § 4A dismissal is applied (`screen11071`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.HabeasCorpus.representedOnNewBasis** (CR 11.071, CR 11.07): May a claim that was presented before, raised again on a factual or legal basis then unavailable, pass § 5(a)(1) of art. 11.071 or § 4(a)(1) of art. 11.07?
  - Assumed: No: a claim that has been presented is not one that "ha[s] not been" presented.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.JuryChargeAndPunishment</b> (5) — <code>TxLaw/Rules/CR/JuryChargeAndPunishment.lean</code></summary>

- **TxLaw.Rules.CR.JuryChargeAndPunishment.enhancedStateJailInstruction** (CR 37.07, PE 12.35, PE 12.425): Is a state jail felony punished as a third or second degree felony under § 12.35(c) or § 12.425 "punishable as" one under art. 37.07, § 4(c), which names neither section?
  - Assumed: Yes: the jury is setting a prison term on which parole operates, and § 4(c) applies.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.JuryChargeAndPunishment.stateJailGetsNoParoleCharge** (CR 37.07): Is a state jail felony, punished as one, within art. 37.07, § 4(c)'s undesignated felonies, so that the jury is told about parole?
  - Assumed: No: state jail confinement is not imprisonment with parole or good conduct time, and no § 4 instruction is owed.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.JuryChargeAndPunishment.organizedCrimeInstruction** (CR 37.07, PE 71.02): A first degree offense under § 71.02 meets both § 4(a) and § 4(b): which instruction is given?
  - Assumed: § 4(a), the one that names § 71.02.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.JuryChargeAndPunishment.attemptOfRecklessResult** (CR 37.09, PE 15.01): Can there be an attempt, and so a lesser included offense under art. 37.09(4), of an offense that causes injury or risk only recklessly, by criminal negligence or without a mental state?
  - Assumed: No: § 15.01(a) requires specific intent to commit the offense. One that may also be committed intentionally or knowingly can be attempted.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.CR.JuryChargeAndPunishment.justiceCourtPunishment** (CR 37.07): Does art. 37.07, § 2(b), which gives punishment to the judge absent an election, reach the justice and municipal court misdemeanors that § 2(a) leaves out?
  - Assumed: No: there the jury assesses punishment under § 1(b).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.JurySizeAndPeremptoryChallenges</b> (2) — <code>TxLaw/Rules/CR/JurySizeAndPeremptoryChallenges.lean</code></summary>

- **clerkCountDistrictMisdemeanor** (CR 35.26, CR 33.01): For a misdemeanor tried in district court, art. 35.26(a) has the clerk call the first twelve names as the jury, while art. 33.01(b) says the jury is six. Which governs?
  - Assumed: Art. 33.01(b), six (`jurySize`), as the later enactment under Gov't Code § 311.025(a).
  - Search: No opinion found on disk decides whether art. 35.26(a) (clerk calls twelve names in district court) or art. 33.01(b) (six jurors for a misdemeanor in district court) governs. Art. 33.01(b) took effect Jan. 1, 2004. Most candidates came before that: Hatch 1997, Miller 1985, Barney 1985, Janecka …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **alternatesInInferiorCourts** (CR 33.011): Art. 33.011(a) lets district and county courts impanel alternates. May a justice or municipal court impanel any?
  - Assumed: No (`alt_a` is 0 for justice and municipal courts).
  - Search: No opinion found on disk decides whether a justice or municipal court may impanel alternates under art. 33.011. The candidates are Scales, Trinidad, Romero, Castillo, Halprin, Sneed, Bernal, White, Colvin and Lamon. They are about alternates in district-court felony trials: replacing jurors under …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.NewScienceAndCompetency</b> (4) — <code>TxLaw/Rules/CR/NewScienceAndCompetency.lean</code></summary>

- **lateDenialReview** (CR 46.05): Does art. 46.05(l-1) bar review only of a finding under (k) that the defendant is competent, or also of a denial under (g) for want of a substantial showing, and of a finding that he is incompetent?
  - Assumed: All three (`l`); `lIncompetencyReviewable` leaves a finding of incompetency reviewable.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **pendingIn2015** (CR 11.073): Do the 2015 words of art. 11.073(d) govern an application filed before 1 September 2015 and still pending on that day?
  - Assumed: No: the version is that of the filing date (`versionOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **measuredFrom** (CR 11.073): In a subsequent application, is the change that shows the evidence was not ascertainable at trial measured from the trial, as (b)(1)(A) speaks, or from the day the earlier application was filed, as (d)(2) speaks?
  - Assumed: For (b)(1)(A), from the trial; (d)(2)'s date is used for (c).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **eitherLimb** (CR 46.05): Under art. 46.05(h), is a defendant incompetent who fails to understand either of (1) and (2), or only one who understands neither?
  - Assumed: Either (`incompetentUnder`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.PleasAndWaivers</b> (4) — <code>TxLaw/Rules/CR/PleasAndWaivers.lean</code></summary>

- **swornConfessionFormalities** (CR 1.15): Must a sworn written confession put in as an exhibit meet the written waiver, court approval and filing that art. 1.15 requires for documentary evidence?
  - Assumed: No: it counts on its own (`counts` of `.swornConfession`), as in Menefee's 'alternatively'.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **videoInPerson** (CR 27.18, CR 1.13): Does a videoconference that meets art. 27.18(a) excuse art. 1.13(a)'s 'in person' as well as 'in open court', the only words art. 27.18(a) names?
  - Assumed: Yes (`defects`): otherwise a defendant outside the courtroom could never waive a jury under it. Lira v. State (2023), where no consent was filed, spoke of art. 27.18 as a way to waive other than 'in person'.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **minutesAndFiling** (CR 1.13): When the defendant's waiver is express but the court's consent is not on the minutes, or the State's signed consent was filed late, or (on the defendant's appeal decided from June 18, 1997) the State never consented, is the judgment reversed?
  - Assumed: No (`waiverReversed`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **pretrialNotice** (CR 28.01): Do the 'not less than 10 days' of art. 28.01 Sec. 2 run to the cut-off seven days before the hearing or to the hearing, and does mail deposited six days before it (Sec. 3(3)) suffice?
  - Assumed: To the cut-off: notice 17 days or more before the hearing. Sec. 3(3)'s 'at least six days' for mail is read as not shortening the ten days of Sec. 2 (`barredByPretrial`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.ReleaseBecauseOfDelay</b> (6) — <code>TxLaw/Rules/CR/ReleaseBecauseOfDelay.lean</code></summary>

- **noJailIsFineOnly** (CR 17.151, PE 1.07): Is a misdemeanor that carries no sentence of imprisonment "punishable by a fine only" under Sec. 1(4), so that its period is five days?
  - Assumed: Yes: any misdemeanor with no jail term falls in Sec. 1(4) (`s1_4`), Penal Code § 1.07(a)(31) describing misdemeanors as punishable by fine, jail, or both.
  - Search: No opinion on disk construes Sec. 1(4) 'punishable by a fine only' or says where a misdemeanor with no jail term falls. The candidates (Brooks, Tapps, Tyra, Hill and others) cite Penal Code § 1.07 on unrelated questions.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **underThisArticle** (CR 17.151): In Sec. 2(4), do the closing words "under this article" modify "previous release", so that only violations of conditions of a release granted under art. 17.151 exclude the defendant?
  - Assumed: Yes: "under this article" attaches to "previous release" (`s2_4` requires `releaseWasUnderThisArticle`).
  - Search: Ex parte Lanclos (Tex. Crim. App. 2021, opinion 4701180) applied Sec. 2(4) but did not decide what 'under this article' modifies. It held only that the record did not show detention for violating a previous release, and that community supervision is not a 'release'. Its remark that a felony …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **personalBondBar** (CR 17.151, CR 17.03, CR 2A.151): Does art. 17.03(b-1) (no personal bond for a defendant civilly committed as a sexually violent predator when the offense was committed) limit release under art. 17.151 Sec. 1, which says the defendant "must be released either on personal bond or by reducing the amount of bail"?
  - Assumed: Yes: the two are read together, (b-1) binding the judge as a magistrate, so such a defendant is owed only reduced bail (`remedies`).
  - Search: No opinion on disk addresses art. 17.03(b-1) together with art. 17.151. Gill (2013), Rowe (1993) and Lanclos (2021) hold that the court must choose either personal bond or bail the defendant can make. Lanclos read an executive order suspending only the personal-bond option. None of them considers …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **noTolling** (CR 17.151): Do days on which Sec. 2(1) (serving another sentence) or Sec. 2(3) (incompetence) applied still count toward the Sec. 1 period "from the commencement of his detention", or is the period tolled during them?
  - Assumed: They count; nothing is tolled (`s1`), the tolled gloss `s1Tolled` being kept only for comparison.
  - Search: Not settled. Rowe (1993), Jones (1991) and Kernahan (1983) say art. 17.151 has no provisions excluding periods for 'exceptional circumstances' or negotiations, but they are not about days on which Sec. 2(1) or 2(3) applied. Two courts of appeals point the other way without deciding it, and neither …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **applicablePeriod** (CR 17.151): In Sec. 2(2), is "the applicable period" for another accusation that accusation's own Sec. 1 period counted from detention on it, or the period of the accusation on which release is sought?
  - Assumed: The other accusation's own Sec. 1 period, counted from detention on that accusation (`periodElapsed`).
  - Search: No highest-court opinion addresses it. Ex parte Jagneaux, 315 S.W.3d 155 (Tex. App.—Beaumont 2010), applied Sec. 2(2) by counting from detention on the other charge. But every charge in that case was a felony, so the choice between the other accusation's period and the period of the accusation on …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **howDaysCount** (CR 17.151, GV 311.014): Art. 17.151 Sec. 1 does not say how its days are counted. Is the period counted as Gov't Code § 311.014(a) counts (first day excluded, last day included), so that readiness on the last day (e.g. day 90 for a felony) is in time?
  - Assumed: Yes: readiness on day n is in time and the period has run only after day n (`notReadyWithin`).
  - Search: No opinion on disk decides how the art. 17.151 days are counted, or whether Gov't Code § 311.014 applies to it. The candidates (Nesbit, Reynoso, Edwards Aquifer, Garza) deal with community supervision or civil time computation under other statutes. None of the 17.151 opinions (Jones, Rowe, …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CR.StatementsAndSuppression</b> (8) — <code>TxLaw/Rules/CR/StatementsAndSuppression.lean</code></summary>

- **trunkAfterRoss** (CR 38.23): Since United States v. Ross (1 June 1982), does contraband seen or smelled in the passenger compartment alone justify searching the trunk?
  - Assumed: Yes; before that day, no (Gill v. State).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **inventoryContainers** (CR 38.23): May an inventory open a closed container where department policy provides for it? Florida v. Wells allows it under the Fourth Amendment; the plurality in Autran v. State does not under art. I, § 9.
  - Assumed: No: an inventory never justifies opening a closed container.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **deafImpeachmentBefore1981** (CR 38.22): From 15 May 1979 to 31 August 1981, did § 3(d) keep out a deaf accused's recorded oral statement, warned without a qualified interpreter, when offered only to impeach him, although § 5 says nothing in the article precludes a voluntary statement bearing on his credibility?
  - Assumed: Yes: impeachment was then a use under § 3(a), and § 3(d) reaches a statement "under ... Section 3(a)" (`statutoryBars`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **usedAgainstEquivalent** (CR 38.22): When only one of the warnings of § 2(a)(1) ("used against him at his trial") and (a)(2) ("used as evidence against him in court") is given, is the other satisfied, for a written statement as for an oral one (§ 3(e)(2))?
  - Assumed: Yes: either one serves for both (`s3822_2a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **equivocalBeforeDavis** (CR 38.22): Before Davis v. United States (1994), did an equivocal mention of counsel stop all questioning in Texas, or allow questions to clarify it?
  - Assumed: It stopped questioning, as in Ochoa v. State (1978).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **stolenPropertySearch** (CR 38.23, CR 18.16): Art. 18.16 speaks of seizing stolen property. Does it also let an officer open a vehicle he has reasonable ground to believe stolen?
  - Assumed: Yes, as in Taylor v. State (1967).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **unwarnedBeforeBaker** (CR 38.23): From what day does a failure of Miranda warnings alone stop excluding, under art. 38.23, what was got by the questioning?
  - Assumed: From 1997, the year of Baker v. State (its day is not used; 1 January stands for it); before, such evidence is excluded, as in Ancira v. State (1974).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **section9Impeachment** (CR 38.22): Does § 9 keep an unrecorded but voluntary statement out even when offered only on the accused's credibility, which § 5 otherwise permits?
  - Assumed: Yes: § 9 applies "notwithstanding any other provision of this article".
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>CV.ExcursionTrainLiability</b> (5) — <code>TxLaw/Rules/CV/ExcursionTrainLiability.lean</code></summary>

- **maintainsWhen** (CV 9030): Art. 9030 Sec. 2(a) gives the cap to an operator that 'maintains' the Sec. 1(b) insurance, without saying when; Sec. 2(c)(2)(A) looks to 'the time of the injury or damages'. Is 2(a) tested at that same time?
  - Assumed: Yes: `s2a` uses insurance at the time of the injury, so 2(c)(2)(A) repeats it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whoseConduct** (CV 9030): Art. 9030 Sec. 2(c)(1) lifts the cap when the injury results from 'intentional, malicious, or grossly negligent conduct' without naming whose. Does the conduct of a third person, or of another defendant, lift the cap for every defendant?
  - Assumed: Yes, read as written: `s2c1` counts the defendant's or anyone else's conduct.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **certifyIfExhaustive** (CV 9030): Art. 9030 Sec. 1(a) says the comptroller 'shall certify' if the train is primarily for tourism or public service and promotes Texas tourism. May the comptroller certify an applicant without those findings, or is the 'if' exhaustive?
  - Assumed: Exhaustive: no certification without both findings (`certifies`, `s1aShall`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **capPerDefendant** (CV 9030): Art. 9030 Sec. 2(b) applies the $5,000,000 limit to the operator, the equipment owner, the track owner and the host carrier. Is it $5,000,000 for each, or one $5,000,000 for the occurrence shared among them?
  - Assumed: For each: `recovery` and `totalSeparate`, not `totalShared`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **incompleteApplication** (CV 9030): Art. 9030 Sec. 3 says what an application 'must include' but Sec. 1 does not make that a condition of certification. Must the comptroller refuse an applicant that meets Sec. 1 but whose application lacks a Sec. 3 item?
  - Assumed: Yes: `certifies` requires `s3`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>Court.CivilTime</b> (2) — <code>TxLaw/Rules/Court/CivilTime.lean</code></summary>

- **noticeByMail** (): Tex. R. Civ. P. 21(b) and 21a(c): is mailed notice of a court proceeding due three days earlier? Rule 21a(c) speaks of acting within a period after service, and Rule 21(b) of notice before a proceeding.
  - Assumed: Yes (`noticeDays`): the stricter of the two readings, so that a notice this file accepts is good under both.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)
- **shortPeriodPlusMail** (): Tex. R. Civ. P. 4 and 21a(c): when a period of five days or less is extended by three days because of mail, are Saturdays, Sundays and holidays still left out of the original period, although the period as extended is longer than five days?
  - Assumed: Yes: the original period is still short (`dueAfterService`), and the three added days are counted on the calendar.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.Discovery</b> (1) — <code>TxLaw/Rules/Court/Discovery.lean</code></summary>

- **expertsHoursCounted** (): Tex. R. Civ. P. 190.3(b)(2): 'If one side designates more than two experts, the opposing side may have an additional six hours' — are the six hours a right that arises on designation, or an allowance the court gives?
  - Assumed: A right on designation (`rule190_3b` adds them), the last sentence of the paragraph separately letting the court modify the hours.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.Eviction</b> (1) — <code>TxLaw/Rules/Court/Eviction.lean</code></summary>

- **fourthDayTrial** (): Tex. R. Civ. P. 510.15(b) and 510.8(d)(4): service must be at least 4 days before the trial day, and no trial may be held until 4 days has passed after service. May a defendant served four days before be tried that day?
  - Assumed: No (`trialMayBeHeld`): on the fourth day after service four days have not yet passed, so the first trial day is the fifth, though such service is in time under 510.8(d)(4).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.EvidenceNotice</b> (1) — <code>TxLaw/Rules/Court/EvidenceNotice.lean</code></summary>

- **countingBackFromTrial** (): Tex. R. Evid. 902(10)(A) and 1009(a)-(b): when the last day for service counted back from trial is a Saturday, Sunday or legal holiday, may service be made the next business day, or must it be made before?
  - Assumed: Before: calendar days are counted and nothing is carried forward (`rule902_10A`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.JudicialConduct</b> (2) — <code>TxLaw/Rules/Court/JudicialConduct.lean</code></summary>

- **sevenYearsFromWhich** (): R. Removal or Retirement of Judges 3(d): a complaint must be filed within 7 years after the misconduct occurred 'or' the complainant knew or should have known of it. Is the later of the two the measure, or does the period end when either seven years has run?
  - Assumed: The later (`rule3d`): filing within seven years of either event is within the rule's words.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)
- **judicialDaysOnWeekends** (): R. Removal or Retirement of Judges: when a period of days ends on a Saturday, Sunday or legal holiday, does it run to the next business day? These rules state no method of counting.
  - Assumed: Calendar days as written.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.JusticeCourt</b> (1) — <code>TxLaw/Rules/Court/JusticeCourt.lean</code></summary>

- **denialOnAWeekend** (): Tex. R. Civ. P. 505.3(e) and 500.4(a): when the 21st day after judgment is a Saturday, Sunday or holiday, is the motion denied at 5:00 p.m. that day or on the next business day?
  - Assumed: The next business day (`rule505_3e`), 500.4(a) applying to every period in these rules.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.LawyerDiscipline</b> (1) — <code>TxLaw/Rules/Court/LawyerDiscipline.lean</code></summary>

- **fourYearsOnAWeekend** (): Tex. R. Disciplinary P. 17.06(A) and 1.03(C): when the fourth anniversary of the misconduct is a Saturday, Sunday or legal holiday, is a grievance received the next business day in time? Rule 17.06(A) speaks of misconduct that occurred more than four years before the date of receipt, not of a period to act in.
  - Assumed: No (`rule17_06` carries nothing forward): the test is the age of the misconduct on the day of receipt.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.PostJudgment</b> (1) — <code>TxLaw/Rules/Court/PostJudgment.lean</code></summary>

- **seventyFiveDaysRoll** (): Tex. R. Civ. P. 329b(c): when the 75th day after judgment is a Saturday, Sunday or legal holiday, does Rule 4 carry the time for a written order to the next business day, or is the motion already overruled?
  - Assumed: Rule 4 carries it forward (`byOperationOfLaw`), Rule 4 speaking of any period allowed by the rules.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>Court.SummaryJudgment</b> (1) — <code>TxLaw/Rules/Court/SummaryJudgment.lean</code></summary>

- **thirtyFifthDay** (): Tex. R. Civ. P. 166a(g)(1): a hearing or submission 'must not be set within 35 days after the motion's filing' — may it be set on the 35th day itself?
  - Assumed: No (`settingAllowed`): the 35th day is within 35 days, so the first day is the 36th.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>ED.ClassSizeAndOperatingMinutes</b> (9) — <code>TxLaw/Rules/ED/ClassSizeAndOperatingMinutes.lean</code></summary>

- **approvalExcusesYear** (ED 25.081): Does an approval of fewer minutes under § 25.081(b) or (g) excuse the year whatever the shortfall, or only up to the minutes approved (for (g), one Memorial Day's worth)?
  - Assumed: It excuses the year whatever the minutes (`complies`), not only the Memorial Day minutes (`op_g2Narrow`).
  - Search: The candidates are only AG opinion GA-0713, which does not count and is off-topic. No court opinion on disk construes the effect of an approval of fewer minutes under § 25.081(b) or (g).
  - Wider search: no further candidate
- **dExceptionStart** (ED 25.112): Does a § 25.112(d) hardship exception cover the whole school year it is granted for, including days before the grant, or only from the grant on?
  - Assumed: The whole school year (`cs_d`), not only from the grant (`cs_dFromGrant`).
  - Search: No Texas opinion in the slice cites § 25.112. No court opinion on disk construes the time a § 25.112(d) hardship exception covers.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **gWouldBeRequired** (ED 25.081): When 'would' a district 'be required to provide student instruction on Memorial Day' under § 25.081(g), second sentence?
  - Assumed: When the district is not exempt under (e), there is no (b) approval, the calendar itself met the minimum the district is held to (75,600 minutes less any § 25.0815 waiver), there were calamity closures, and all make-up possible on other days still leaves it short of that minimum (`op_g2`).
  - Search: The candidates are only AG opinion GA-0713, which does not count and is off-topic (§ 25.094). No court opinion on disk construes the Memorial Day provision in § 25.081(g).
  - Wider search: no further candidate
- **fProportionalFormula** (ED 25.081): § 25.081(f) lets the commissioner 'proportionally reduce' funding for a short calendar. Proportional to what?
  - Assumed: Funding times the calendar's minutes over 75,600 (`fundingAfterF`).
  - Search: Same as above. The candidates are only AG opinion GA-0713, which is not a court opinion and has nothing to do with § 25.081(f) funding reductions. No court opinion on disk construes 'proportionally reduce'.
  - Wider search: no further candidate
- **eWindowDaysNotExceeding** (ED 25.112): For § 25.112(e)(2), is a school day in the (a)(1) or (a)(2) window, when the limit 'does not apply', a day the district 'exceeds the limit in Subsection (a)'?
  - Assumed: No: only days on which the limit applies count toward 'first school day the district exceeds the limit' (`cs_e`).
  - Search: No Texas opinion in the slice cites § 25.112. No court opinion on disk construes the § 25.112(e)(2) deadline.
  - Wider search: no further candidate
- **weekendExtension** (ED 25.112, GV 311.002, GV 311.014): Does Government Code § 311.014(b) extend the § 25.112(b) and (e) deadlines past a Saturday, Sunday or legal holiday, including an (e) deadline that is October 1, a date the text names rather than the end of a counted number of days?
  - Assumed: Yes, both, October 1 included (`cs_bOn`, `cs_eOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **fRequirementWithWaiver** (ED 25.081, ED 25.0815): Under § 25.081(f), for a district with a § 25.0815 safety-training waiver, are the minutes 'required under Subsection (a)' the full 75,600, or 75,600 less the waiver that (a) itself excepts?
  - Assumed: The full 75,600 (`op_f`), not 75,600 less the waiver (`op_fNet`).
  - Search: The only candidates are Attorney General opinions: GA-0713 (3896904 and 4128277). They do not count, and they cite §§ 25.081-.0952 only in passing on a different question (a justice of the peace's authority under § 25.094). I grepped the whole opinions directory for 25.081, 25.0815, 25.112, 75,600 …
  - Wider search: no further candidate
- **a2YearEnd** (ED 25.112): For 'the last 12 weeks of any school year' in § 25.112(a)(2), does the school year end on the last day of school or at some later date?
  - Assumed: On the last day of school (`cs_a2` = `cs_a2School`), not a later year end (`cs_a2YearEnd`).
  - Search: No Texas opinion in the slice cites § 25.112. No court opinion on disk construes 'the last 12 weeks of any school year' in § 25.112(a)(2).
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **a1OnePeriod** (ED 25.112): Under § 25.112(a)(1), may a district select only one 12-week period a school year, and must it lie within the school days of the year?
  - Assumed: One period, lying within the first to last day of school (`cs_a1`).
  - Search: No Texas opinion in the slice cites § 25.112. The grep hits for "class size" (West Orange-Cove opinions 894475, 2833131, 9512810 and 894693, and O'Quin v. Heathcock 3095933) mention class size only as a fact and do not construe § 25.112(a)(1).
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ED.PrekindergartenEligibility</b> (5) — <code>TxLaw/Rules/ED/PrekindergartenEligibility.lean</code></summary>

- **fullDayUnderFour** (ED 29.153, ED 29.1531): May a free § 29.153 prekindergarten class for children under four run on a full-day basis, given (c)'s 'may be operated on a half-day basis' and § 29.1531(a)(1)'s 'additional half-day' for those children on tuition or district funds?
  - Assumed: Yes: (c)'s 'may' is permissive, so half day or full day is allowed (`c`).
  - Search: The only candidates are AG opinions (9386094, 3900427, 4129474), which never count. No Texas court opinion on disk construes § 29.153(c) or § 29.1531(a)(1) on half-day versus full-day classes for children under four.
  - Wider search: no further candidate
- **renewalTermCapped** (ED 29.153): Under § 29.153(d-2), is the one renewal also limited to three school years, does the three-year limit govern only the original grant, or does it cap the whole exemption, renewal included, at three school years?
  - Assumed: Each of the grant and the renewal is limited to three school years (`d_2`), so six in all (`six_year_cap`); not `d_2FirstOnly` or `d_2Total`.
  - Search: The only candidates are AG opinions (9386094 discusses (d-1) and exemption renewals; 3900427 and 4129474), and AG opinions never count. No Texas court opinion on disk construes § 29.153(d-2).
  - Wider search: no further candidate
- **injuredParentMustStillServe** (ED 29.153): Under § 29.153(b)(5), must a parent injured while serving on active duty still be a member of the armed forces for the child to be eligible?
  - Assumed: No: membership is read as of the injury (`b5`). This makes (f)'s reference to (b)(5) surplusage (`f_adds_nothing_for_b5`), the main textual argument for requiring present membership (`b5Current`).
  - Search: The only candidates are AG opinions (3900427, 4129474, 9386094), which never count. No Texas court opinion on disk construes § 29.153(b)(5).
  - Wider search: no further candidate
- **killedResponderCounts** (ED 29.153, GV 3106.002, GV 3106.003, GV 3106.004): Is the child of a peace officer, firefighter or emergency medical first responder killed in the line of duty 'the child of a person eligible for the Star of Texas Award as' such a responder under § 29.153(b)(7), when Gov't Code ch. 3106 makes the next of kin, not the responder, eligible in that case?
  - Assumed: No: only a seriously injured responder parent counts (`b7`).
  - Search: Besides AG opinions, the only candidate is Aaron Rents, Inc. v. Travis Central Appraisal District, 212 S.W.3d 665 (Tex. App.—Austin 2006), opinions 2193511, 2871063, 2871064 and dissent 9734730. It cites Gov't Code § 3106.002 only to argue that 'may be awarded' is discretionary language, which is a …
  - Wider search: no further candidate
- **continuedChildrenCount** (ED 29.153): Do children eligible only because of § 29.153(e-1) or (f) count toward the 15 children 'eligible under Subsection (b)' that require a district to offer prekindergarten under (a-1)?
  - Assumed: No: only children meeting (b) count toward the duty (`a_1Shall`); every eligible child, (e-1) and (f) children included, counts toward the permission (`a_1May`).
  - Search: The only candidates are Texas Attorney General opinions: KP-0440 (9386094), and the 2000 opinion in two copies (3900427 and 4129474). AG opinions never count. A grep of all 3,103 opinions for 29.153 and prekindergarten found no court opinion on whether children eligible only by (e-1) or (f) count …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ED.PublicSchoolAdmission</b> (1) — <code>TxLaw/Rules/ED/PublicSchoolAdmission.lean</code></summary>

- **overFive** (ED 25.001): Is a child who reached the fifth birthday on or just before 1 September 'over five' for § 25.001(b), as (a)'s 'at least five' would suggest, or must the child be older? And under former § 21.031(b), (c), was a person past the twenty-first birthday 'not over' 21?
  - Assumed: Five whole years completed is enough; 21 whole years completed is not over 21.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ED.SchoolAttendance</b> (7) — <code>TxLaw/Rules/ED/SchoolAttendance.lean</code></summary>

- **earnedUnderA1** (ED 25.092): In § 25.092(b), has a student who qualifies under (a-1) (in the 75-90 percent band with a completed plan) but was not given credit "earned class credit or a final grade under Subsection (a-1)", so as to be barred from petitioning the committee?
  - Assumed: No: `s92_b` reads "earned" as credit actually given (`a1CreditGiven`), so such a student may petition.
  - Search: No opinion construes 'earned class credit or a final grade under Subsection (a-1)' in § 25.092(b). The same three court of appeals candidates (Gibson, B.Y., George) touch § 25.092 only in passing or by mistake, and the rest are Attorney General opinions. A search of all opinions for '25.092' and …
  - Wider search: no further candidate
- **nineteenthBirthday** (ED 25.085): Is a person on the day of the 19th birthday under § 25.085(b) ("has not yet reached the child's 19th birthday"), under (e) ("after the person's 19th birthday"), or under neither?
  - Assumed: Under (e): `s85_e` reads (e) as age 19 or more, so the birthday itself is in (e) and not in (b).
  - Search: No candidate decides whether a person on the 19th birthday falls under § 25.085(b) or (e). McIntyre (Tex. 2016, majority and dissent) cites §§ 25.085(a) and 25.086(a)(1) about homeschool exemptions and exhausting administrative remedies. Toungate (Tex. 1998) cites § 25.085 only in a dissent, as …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **exemptionsReachE** (ED 25.085, ED 25.086): Do the § 25.086(a) exemptions, which apply to "a child", relieve a person who voluntarily enrolls or attends after the 19th birthday of the duty in § 25.085(e)?
  - Assumed: No: `s85_e` does not apply § 25.086.
  - Search: No opinion decides whether the § 25.086(a) exemptions reach a voluntary attendee over 19 under § 25.085(e). McIntyre applies § 25.086(a)(1) to homeschooled school-age children only. Roberts v. Swain (Houston 1st 2014) quotes an older version of (e) ('18th birthday') in a child-support appeal and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **exemptionsReachC** (ED 25.085, ED 25.086): Does § 25.086(a) exempt a child enrolled in prekindergarten or kindergarten from § 25.085(c), which, unlike (b) and (d), lacks "Unless specifically exempted by Section 25.086"?
  - Assumed: Yes: `s85_required` applies § 25.086(a) to (c).
  - Search: No opinion addresses § 25.085(c) (prekindergarten or kindergarten enrollment) or whether § 25.086(a) applies to it. A search of all opinions for '25.085(c)' found nothing. The candidates cite §§ 25.085(a)/(b) and 25.086(a)(1) only in general terms.
  - Wider search: 7 more candidates, read in excerpts, none found to decide it
- **zeroDaysOffered** (ED 25.092): When no days remain to count under § 25.092(a) (no days offered, or under the (a-3) reading that drops them, every day a § 25.087(b)(3) absence), is the 90 percent attendance requirement met?
  - Assumed: Yes: `pctAtLeast` treats zero days offered as meeting every percentage.
  - Search: No opinion considers the § 25.092 90 percent rule when there are zero countable days. Gibson v. Waco ISD (Waco 1998) mentions § 25.092(a) only in a footnote describing district policy. In re B.Y. (Beaumont 2020) applies (a) to a student with many unexcused absences, in a child-support case. George …
  - Wider search: no further candidate
- **madeUpExcusedDay** (ED 25.087, ED 25.092): Do § 25.087(d)'s "may not be penalized for that absence" and "counted as a day of compulsory attendance" make an excused day whose school work is made up count toward the attendance § 25.092(a) and (a-1) require, and for a (b)(3) day does that decide how (a-3) leaves it out?
  - Assumed: No: neither reaches § 25.092's count. A day excused other than under (b)(3) is not a day in attendance, and a (b)(3) day is left to (a-3) whether or not it is made up (`s92_a3`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
  - Attorney General (agrees): Tex. Att'y Gen. Op. No. JC-0398 (2001): Excused absences are not attendance for § 25.092, although the opinion quoted § 25.087's sentences on penalty and compulsory attendance. It says nothing on (a-3).
- **revocationSemester** (ED 25.085): Under § 25.085(e), may enrollment be revoked for "more than five absences in a semester" that occurred in an earlier semester of the same school year, or only in the current semester (or in any semester, including earlier years)?
  - Assumed: Any semester of the current school year (`s85_e_mayRevoke`).
  - Search: No court decides which semester counts toward 'more than five absences in a semester' under § 25.085(e). Roberts v. Swain (Houston 1st 2014; no reporter citation) describes a party's argument about (e). It resolved that argument on the evidence (the report cards did not show which absences were …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ED.TeacherContractDeadlines</b> (5) — <code>TxLaw/Rules/ED/TeacherContractDeadlines.lean</code></summary>

- **wrongMannerRenews** (ED 21.206): Under § 21.206(b), does a written notice given in time but not delivered as § 21.206(a) requires (for example mailed without first attempting hand delivery) elect to employ the teacher for the following school year?
  - Assumed: Yes: `s206_b` counts (a)'s manner of delivery as part of "the notice required by Subsection (a)", not `s206_b_timeOnly`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **expressDeliveryTiming** (ED 21.206): Under § 21.206(a), is a notice sent by an express delivery service that carries no postmark timely by the day it is sent or by the day it is delivered?
  - Assumed: The day it is delivered (`s206_a_timely`), by the first sentence and the negative implication of the postmark rule; postmarked express notice uses its postmark.
  - Search: No opinion on disk decides when a § 21.206(a) notice sent by express delivery without a postmark counts as timely. The only files that use the phrase 'express delivery' in this context (4070100, 4073359, 4073722, all in 03-15-00313-CV) are party briefs that quote the statute. The published § 21.206 …
  - Wider search: no further candidate
- **failsToComplyAOrB** (ED 21.105, ED 21.210): Under §§ 21.105(c)(2) and 21.210(c)(2), does "fails without good cause to comply with Subsection (a) or (b)" mean failing to comply with both (neither met), or failing to comply with either one?
  - Assumed: Neither met: the teacher complied with neither (a) nor (b) (`s105_c2`, `s210_c2`), not `s105_c2_either`.
  - Search: No opinion construes the '(a) or (b)' wording in §§ 21.105(c)(2) / 21.210(c)(2). The opinions that cite these sections only paraphrase the 45-day resignation rule: Weslaco Fed'n of Teachers (2862804, 2862678), the Ector County cases (2864712, 2864713), Crowley ISD v. Stoneham (11198476, common-law …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **gUpcomingSchoolYear** (ED 21.105, ED 21.210): Under §§ 21.105(g) and 21.210(g), is "after the 45th day before the first day of instruction for [of] the upcoming school year" measured from the school year upcoming when the teacher leaves, or from the school year the contract covers, so that a mid-year departure for a (g)(1)-(4) reason is excused?
  - Assumed: The school year upcoming when the teacher leaves (`s105_g`, `s210_g`, using `firstDay`), not the contract year (`s105_g_contractYear`).
  - Search: No opinion on disk construes the 'upcoming school year' wording in §§ 21.105(g) / 21.210(g), and no opinion applies the (g) excuses to a mid-year departure. Weslaco and the Ector County cases say only in passing that after the deadline a teacher is bound for the upcoming year. That statement is …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **proportionateRounding** (ED 21.401): Under § 21.401(c-1), when 187 days are reduced proportionately to a calendar of fewer than 180 instruction days, is the fractional result rounded up, rounded down, or left to the district?
  - Assumed: Rounded up (`propUp`), so the reduction never exceeds the proportion.
  - Search: No opinion addresses rounding under § 21.401(c-1). Nuttall v. Dallas ISD (10034614, 9968724) and Kelley (2951310) cite § 21.401 about salary, proration and the 187-day minimum, but neither the words 'proportionately' nor 'c-1' appear in any § 21.401 opinion on disk. The stub is unchanged.
  - Wider search: no further candidate

</details>

<details><summary><b>EL.AttorneyGeneralProsecution</b> (3) — <code>TxLaw/Rules/EL/AttorneyGeneralProsecution.lean</code></summary>

- **does2025ReachOutsideTheCode** (EL 273.021, GV 402.151): Since S.B. 12, does § 273.021(a) reach an election offense defined outside the Election Code, given that it says 'election laws of this state as provided by Subchapter E, Chapter 402' and that subchapter applies to offenses under the Election Code?
  - Assumed: No: the cross-reference limits it to the Election Code (`s273_021a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **electionLawsOutsideTheCode** (EL 273.021): Does 'a criminal offense prescribed by the election laws of this state' include an offense defined outside the Election Code, such as tampering with a governmental record (Penal Code § 37.10) by a false campaign report?
  - Assumed: Yes, for offenses committed before S.B. 12 (`s273_021a_former`), as the First Court of Appeals held in Stephens.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, a lead not recorded: State v. Stephens (CCA) expressly did not reach it and reversed the First Court judgment whose holding the assumed text cites.
- **doesStephensReach2025** (EL 273.021, GV 402.153, CN 2.1, CN 5.21): Does the holding of State v. Stephens bar the Attorney General from prosecuting on his own authority under the words S.B. 12 (2025) put in § 273.021 and Gov't Code § 402.153 ('has jurisdiction to prosecute and shall represent the state')?
  - Assumed: Yes: the holding rests on the Constitution, which S.B. 12 did not amend (`aloneEnforceable`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>EL.CampaignReportSchedule</b> (8) — <code>TxLaw/Rules/EL/CampaignReportSchedule.lean</code></summary>

- **nothingLeftAfterMaximum** (EL 254.183, EL 254.064): When the report filed under § 254.183(b) already covers every day of a later pre-election or runoff report (the maximum was exceeded on or after that report's last day), is the later report still owed by its deadline?
  - Assumed: No: a report with no day left in its period is not listed (`s183d`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **maximumAndRunoff** (EL 254.181, EL 254.183, EL 254.064): Is a runoff part of "the election" for the $500 maximum of §§ 254.181-254.183 and the declaration of § 254.182, or a separate election with its own maximum?
  - Assumed: Part of the same election: one declaration and one $500 maximum cover the main election and the runoff (`exceededOn`, `runoffReports`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **dReportEndDay** (EL 254.064): § 254.064(d) says when the first report's period begins and when the report is due, but not when its period ends: where does it end?
  - Assumed: Where the (c) report it replaces ends, the 10th day before election day (`s064d`).
  - Search: No opinion addresses where the period of a § 254.064(d) report ends. Rose cites the section only in passing. Montano deals with the (b) 30-day and (c) 8-day reports, and only to decide whether late-filing penalties need TEC notice and whether a corrected report was late.
  - Wider search: no further candidate
- **firstReportForModified** (EL 254.183, EL 254.064, EL 254.063, EL 1.006): In § 254.183(b), is "the filing deadline ... for the first report required to be filed under the appropriate subchapter" the deadline of the first pre-election report that modified reporting excused, or of any earlier report under the subchapter, such as a semiannual one? And is it the day as extended by § 1.006(a)?
  - Assumed: The deadline of the § 254.064(b) 30-day report, as extended by § 1.006(a) (`s183b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **afterAReportingPeriod** (EL 254.064): In § 254.064(d), does a person "become an opposed candidate after a reporting period prescribed by Subsection (b) or (c)" once the (b) period has ended (after the 40th day before election day), or only after some other point, such as the end of the (c) period?
  - Assumed: Once the (b) period has ended: (d) applies to a person who becomes opposed after the 40th day before election day (`s064d`).
  - Search: No opinion addresses § 254.064(d) or when someone becomes opposed 'after a reporting period'. In Montano the candidate was opposed in the primary from the start, and the court applies only the (b) and (c) deadlines, in a holding about penalty notice. Rose is a passing citation.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **januaryFifteenYear** (EL 254.063): § 254.063(c) says the second report is due "not later than January 15" without naming a year: which January 15?
  - Assumed: January 15 of the year after the period covered (`s063c`).
  - Search: No opinion decides it. Montano mentions only a July semiannual report (due July 17, 2006 under § 254.063(b)) and says nothing about which January 15 applies under (c). Rose's mention is a passing citation. Osterberg v. Peca, 12 S.W.3d 31 (Tex. 2000), mentions January 15 reports under § 254.123, a …
  - Wider search: no further candidate
- **whichFirstDayApplies** (EL 254.063, EL 254.064): When more than one of the first days listed in § 254.063(b)-(c) or § 254.064(b) exists (the named date, the day the treasurer appointment is filed, the day after the last report's period), which one does "as applicable" select?
  - Assumed: The latest of them (`asApplicable`), so a report does not re-cover days an earlier report covered.
  - Search: No opinion decides it. In re Rose, 144 S.W.3d 661 (Tex. 2004) (opinion 2120247), only lists §§ 254.063 and 254.064 in a 'see, e.g.' footnote about judges disciplined for reporting failures. State v. Montano, 313 S.W.3d 854 (Tex. App.—Austin 2010) (opinions 1890322, 2952377, 2952378), is about …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **whichReportCoversThePeriod** (EL 254.064, EL 254.063): In § 254.064(d), is "the report covering the period during which the person becomes an opposed candidate" only a (b) or (c) report, or any report covering that day, such as a § 254.063 semiannual report or a § 254.064(e) runoff report?
  - Assumed: Only a (b) or (c) report; for a day after the 10th day before election day no report qualifies and `s064d` gives `noBOrCPeriod`.
  - Search: No opinion construes the phrase in § 254.064(d), 'the report covering the period during which the person becomes an opposed candidate'. The only candidates are Rose (a passing citation) and Montano (penalty-notice holding), and neither touches subsection (d).
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>EL.EarlyVotingPeriod</b> (6) — <code>TxLaw/Rules/EL/EarlyVotingPeriod.lean</code></summary>

- **bLastDay** (EL 85.001): § 85.001(b) states only when the runoff period begins; does it end on the day (a) gives (the fourth day before election day, or under the amended text the day before)?
  - Assumed: Yes: (b) sets only the first day and the last day is (a)'s (`period`, `aLast`).
  - Search: No opinion decides when a period under (b) ends. The only reference is a 2020 gubernatorial proclamation quoted in the Coppell filing (11157698), which says the (b) runoff period 'begins 10 days before election day'. It is not a court holding and does not decide the end date. The Sanchez, Hotze, …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **bOrEGoverns** (EL 85.001): When an election is both a special legislative runoff or runoff primary under § 85.001(b) and a runoff resulting from a May uniform-date election under (e), which subsection fixes the early voting period?
  - Assumed: (e) governs, both ends of the period (`period`).
  - Search: No candidate opinion decides whether § 85.001(b) or (e) governs a runoff that both reach. Sanchez (Tex. 2002) only describes the Secretary of State's argument that early voting begins on the 17th day. The Hotze opinions (Tex. 2020) deal with the Governor's COVID proclamation, and the 10/07/2020 …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **cReachesE** (EL 85.001): Does § 85.001(c)'s weekend and holiday roll apply to a first day prescribed by (e), though (c) names only Subsections (a) and (b)?
  - Assumed: No: (c) is applied only to first days under (a) or (b) (`period`).
  - Search: No opinion addresses whether (c) applies to a first day prescribed by (e). No candidate opinion or corpus hit discusses § 85.001(e) at all.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **legalStateHoliday** (EL 85.001, EL 1.006, GV 662.003): Is a "legal state holiday" under § 85.001(c) the same as a "state holiday" under § 1.006(f)(2) (Gov't Code § 662.003(b)(1)-(6)), so that a national holiday such as Thanksgiving does not move the first day?
  - Assumed: Yes: only § 662.003(b)(1)-(6) days are listed as holidays in the worked cases.
  - Search: No opinion construes 'legal state holiday' in § 85.001(c). Mendez v. State (Tex. Crim. App. 1996) and Garza v. TABC (Tex. 2002) read 'legal holiday' under Gov't Code § 662.021, § 311.014 and TRAP 5. That is a different phrase in different statutes, and Mendez says a 'legal holiday' includes the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **dPrescribedDate** (EL 85.001): Under § 85.001(d), is "the prescribed date" the first day after any move under (c), and does an authority's date that is not after it have any effect?
  - Assumed: The prescribed date is the one left after (c), and the authority's date counts only if later than it (`d`, `period`).
  - Search: No court construes 'the prescribed date' in § 85.001(d) or the effect of an earlier date set by the authority. (d) appears only in a 2020 gubernatorial proclamation quoted in the Coppell filing (11157698): early voting 'shall begin on Monday, July 6, 2020, in accordance with Section 85.001(d)'. …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **regularBusinessDay** (EL 85.001): What is a "regular business day" under § 85.001(c)?
  - Assumed: Any day that is not a Saturday, Sunday or legal state holiday (`closed`, `nextRegularBusinessDay`).
  - Search: No opinion defines 'regular business day' in § 85.001(c). A dissent in Hotze (4575703, Tex. 2020) and a footnote in Risner (3097636, 1st COA 2014) apply (c) to move a Saturday start to a weekday, but neither interprets the phrase. A dissent is not a holding. Other corpus hits for the phrase concern …
  - Wider search: no further candidate

</details>

<details><summary><b>EL.IllegalVoting</b> (2) — <code>TxLaw/Rules/EL/IllegalVoting.lean</code></summary>

- **retroactiveCorroboration** (EL 64.012, CN 1.16): May § 64.012(c) be applied to an offense committed before 2 December 2021, as S.B. 1 § 9.04 directs, consistently with the retroactive-law clause of Texas Constitution art. I, § 16? (A concurring and dissenting opinion in Mason raised the question; the Court applied (c) without deciding it.)
  - Assumed: Yes: (c) applies to every conviction not final on 2 December 2021 (`cApplies`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Mason: the Court of Criminal Appeals applied § 64.012(c) without deciding art. I, § 16 (raised only in a separate opinion); the remand opinions do not decide it either.
- **whatIsAConvictionOfAnAttempt** (EL 64.012, PE 15.01, EL 1.018): Section 64.012(a) itself reaches 'attempts to vote', and (b) lowers the grade when 'the person is convicted of an attempt'. Is a conviction on the 'attempts to vote' words of (a) a conviction of an attempt, or only a conviction of criminal attempt under Penal Code § 15.01?
  - Assumed: Whether the judgment is one of an attempt is an input (`ofAttempt`); conduct charged as 'attempts to vote' is not lowered by that alone.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>EL.JudicialContributionLimits</b> (5) — <code>TxLaw/Rules/EL/JudicialContributionLimits.lean</code></summary>

- **lastAppeared** (EL 253.153, GV 311.021): Is 'the election in which the candidate last appeared on the ballot' in § 253.153(a)(2) fixed at the time of acceptance, or the last election of the cycle?
  - Assumed: The last election of the cycle (`Calendar.lastBallotElection`), on GV 311.021(3).
  - Search: Every candidate is a general statutory-construction case that cites GV 311.021, such as City of DeSoto v. White, In re Francis and Clinton. None construes 'the election in which the candidate last appeared on the ballot' in § 253.153(a)(2). The only opinions on disk that cite §§ 253.15x are …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **lawFirmGroupGpc** (EL 253.155, EL 253.152, GV 311.021): Under § 253.155(d-1)(2), do contributions from a general-purpose committee in the law firm group (§ 253.152(5)(B)) count toward the group's six-times total, although § 253.155(c) says the section does not apply to that committee's contributions?
  - Assumed: They count toward the total (`priorFromLawFirmGroup`), on GV 311.021(2); the committee's own contribution is never barred by § 253.155 (`S155.applies`).
  - Search: The candidates are general GV 311.021 cases, plus Cary v. State, which construes 'political contribution' under PE 36.02(d) and cites the § 253.155(b) limit only in passing. No opinion on disk addresses the law-firm-group cap in § 253.155(d-1), or whether a general-purpose committee's contributions …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **fifteenthCoaCap** (EL 253.157, EL 253.152): Is the § 253.157(a-2) aggregate cap for the Fifteenth Court of Appeals $300,000 under (a-2)(1) or the court-of-appeals figure under (a-2)(2)?
  - Assumed: (a-2)(1), $300,000 (`a2Cap`), on GV 311.025(a) and 311.026(b).
  - Search: The packet has no candidate opinions for this question. The Fifteenth Court of Appeals was added to § 253.152(7) in 2025, and no opinion on disk construes § 253.157(a-2) for that court.
  - Wider search: no further candidate
- **includingDebts** (EL 253.153, GV 311.005): In § 253.153(b), does every contribution made to defray election expenses escape (a)(2), with the debts of (b)(1)-(2) only an example ('including'), or must a contribution that repays a debt meet (b)(1) and (b)(2)?
  - Assumed: Every such contribution escapes (a)(2) (`S153.b`), on GV 311.005(13); the narrow reading is `S153.bNarrow`.
  - Search: The candidates, including Entergy Gulf States v. Summers, State v. Vasilas and Persimmon Ridge, discuss 'including' under GV 311.005(13) only for other statutes. No opinion on disk construes the § 253.153(b) exception for contributions that defray election expenses. A general rule of construction …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **penaltyMeasure** (EL 253.153, EL 253.155, EL 253.157, EL 253.162): Is 'the amount of the political contributions accepted in violation' in §§ 253.153(d), 253.155(f) and 253.157(c) the whole contribution that crosses a limit, or only the part of it over the limit?
  - Assumed: The whole contribution (`S155.f`, `S157.c`), as (e) and § 253.157(b) return 'the contribution' and § 253.162(d) names an excess when it means one; `fExcess` is for comparison only.
  - Search: The Cary opinions (Tex. Crim. App. 2016 and the Dallas court of appeals opinions) cite § 253.155(b) only to give the $2,500 contribution limit in a bribery prosecution. Von Schmidt v. Wells (Tex. App.—Beaumont 2022) quotes § 253.155(a)-(b) in a § 253.131 damages suit and turns on whether candidate …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>EL.MailBallotEligibility</b> (5) — <code>TxLaw/Rules/EL/MailBallotEligibility.lean</code></summary>

- **mailedCopyDeadline** (EL 84.007): When an application is faxed or e-mailed under § 84.007(b)(3)–(4) and received by the § 84.007(c) deadline, must the mailed copy required by (b-1) also be received by that deadline, or only within four business days after the transmission?
  - Assumed: Only within four business days; the deadline is tested on the first receipt (`timely`), not on both (`timelyBothCopies`).
  - Search: No opinion on disk addresses whether the (b-1) mailed copy must arrive by the (c) deadline. The only court candidate is De La Paz v. Gutierrez (4393047, 13th COA 2019), which merely quotes a trial-court scheduling order citing § 84.007. The other candidates, and every other corpus file citing …
  - Wider search: no further candidate
- **transportationAssistance** (EL 82.002): Under § 82.002(a)(1) and (b)(1), does a voter whose only likelihood of needing 'personal assistance' to appear at the polling place comes from lacking transportation (needing a ride) have a qualifying physical condition, or is that a 'lack of transportation' that is not sufficient cause? More generally, can (b)(1) or (b)(3) defeat a voter who otherwise has an (a)(1) condition?
  - Assumed: The (a)(1) fact (`preventingCondition`) is found without counting lack of transportation or a work requirement as the reason; given such a condition, (b)(1) and (b)(3) never defeat it (`s82_002a1` does not read them).
  - Search: No opinion on disk decides it. The only highest-court candidate is In re State, opinion 10485019 (Tex. 2020). It held that a lack of immunity to COVID-19, by itself, is not a 'physical condition' under § 82.002(a). It never addresses lack of transportation, a ride, or a work requirement as a cause, …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **jailedPersonalAppearance** (EL 82.004, EL 82.005): Does § 82.004(b) bar every qualified voter confined in jail from voting by personal appearance without the jail authority's permission, or only a voter who is eligible to vote by mail under § 82.004(a)?
  - Assumed: Every qualified voter confined in jail: all are eligible for early voting (§ 82.005), and (b) is not limited to Subsection (a) (`s82_004b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **unsolicitedToThoseOver65** (EL 84.012, EL 82.003): Before S.B. 1, could an early voting clerk send an unrequested application to voters 65 or older, all of whom are eligible to vote by mail? Hollins stated its holding for any voter who had not requested one, and also said the clerk's mailing to voters 65 and older was not before the Court.
  - Assumed: No: the holding's words reach every voter who has not requested one (`maySend`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **businessDayMeaning** (EL 84.007, EL 31.122): Is a 'business day' in § 84.007(b-1), and a 'regular business day' in § 84.007(c), every day that is not a Saturday, Sunday, or legal state or national holiday, or only a day on which the early voting clerk's office actually conducts regular business (the meaning § 31.122(b) gives 'regular business day' for that section only)?
  - Assumed: Every day that is not a Saturday, Sunday, or legal state or national holiday (`closed`: Core's `isBusinessDay`, used by `s84_007b1` and `s84_007c_lastDay`).
  - Search: No opinion on disk construes 'business day' or 'regular business day' in § 84.007(b-1)/(c), or § 31.122. De La Paz v. Gutierrez (4393047, 13th COA 2019) only repeats a trial-court order that sets an application deadline 'pursuant to' § 84.007. The other two candidates are AG opinions. Grepping the …
  - Wider search: no further candidate

</details>

<details><summary><b>EL.PrimaryFilingFeeAndPetition</b> (4) — <code>TxLaw/Rules/EL/PrimaryFilingFeeAndPetition.lean</code></summary>

- **fifteenthCourtFee** (EL 172.024, GV 22.201, GV 311.026): Is the filing fee for a justice of the Fifteenth Court of Appeals, who is elected statewide, the $3,750 of § 172.024(a)(2) for an office elected statewide or the court of appeals fee of § 172.024(a)(7)-(8)?
  - Assumed: The court of appeals fee (`a8`, `fee`): the specific words govern the general ones (GV 311.026(b)); (a)(2) read literally is `a2Literal`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **fractionalMinimum** (EL 172.025): When two percent or 20 percent of the vote under § 172.025(2)(B) is not a whole number, is the minimum number of signatures rounded (up, down or to nearest) before comparison?
  - Assumed: No rounding: the petition must have at least the exact fractional minimum, so the required whole number is that minimum rounded up (`meets`, `required`).
  - Search: No opinion on disk decides whether a fractional 2 percent or 20 percent minimum under § 172.025(2)(B) is rounded. A search of every opinion citing §§ 172.024/172.025 for percent and rounding language found nothing. Sachtleben (2992746) records only the parties' agreed figure of 53 signatures, with …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **a9ProvisoScope** (EL 172.024): In § 172.024(a)(9), does "for which this schedule does not otherwise prescribe a fee" qualify "district judge" as well as "judge specified by Section 52.092(d)", so that a district judge covered by (a)(10) pays only the (a)(10) fee?
  - Assumed: Yes: the proviso qualifies both, so (a)(9) yields to (a)(10) (`a9`, `fee`); specific-over-general would give the same fee under the last-antecedent reading (`a9LastAntecedent`).
  - Search: No opinion on disk construes the § 172.024(a)(9) proviso ("for which this schedule does not otherwise prescribe a fee"). Fitch v. Fourteenth Court of Appeals, 834 S.W.2d 335 (Tex. 1992) (1495000/9640313) only says, in a footnote, that the 152nd District Court falls within (a)(10). It does so to …
  - Wider search: no further candidate
- **thatNumberAntecedent** (EL 172.025): In § 172.025(2)(B), what does "unless that number is under 50" refer to: two percent of the total gubernatorial vote, or the total vote itself?
  - Assumed: Two percent of the total vote (`under50`, `s2`); reading it as the total vote (`s2TotalVote`) would leave (i) "50" without effect.
  - Search: No opinion on disk interprets "unless that number is under 50" in § 172.025(2)(B). The only candidate that applies (2)(B) is Sachtleben v. Bennett (14th Dist. 2010, 2992746), and it only records that "The parties agree that a minimum of 53 signatures is required." That is a stipulation, not a …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>EL.VoterEligibility</b> (7) — <code>TxLaw/Rules/EL/VoterEligibility.lean</code></summary>

- **effectiveOnCancellationDay** (EL 13.143): Under § 13.143(c), 'effective until canceled', is a registration still effective on the day it is canceled?
  - Assumed: No: it is effective only on days before the day of cancellation (`s13_143.c`).
  - Search: No opinion construes § 13.143(c). The candidates (In re Perez, 508 S.W.3d 500; In re Walker; Jones v. King) apply the 30-day effective date of § 13.143(a) to address changes. Raul (Roy) Morales v. Rudy Segura (ops. 4064791 and 4065411) is party briefs, not an opinion. The corpus contains no opinion …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **whichProbationCounts** (EL 11.002, EL 13.001): Under § 11.002(a)(4)(A) and § 13.001(a)(4)(A), does 'completed a period of probation ordered by any court' restore eligibility only when the probation is the one ordered for the felony conviction in question, or does any completed probation suffice?
  - Assumed: It is an alternative to discharging the sentence, and means the probation ordered for that conviction (`s11_002.a4A`).
  - Search: No opinion decides it. Mason v. State (Tex. App.—Fort Worth 2020, op. 4518512) construes § 11.002(a)(4)(A), but on a different question: whether 'supervision' includes federal supervised release. It does not decide whether the completed probation must be the one ordered for the conviction, and it …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **countingTenMonths** (EL 13.001, GV 311.014): How is '17 years and 10 months of age' in § 13.001(b) counted: by calendar months as Gov't Code § 311.014(c) counts them, and does a person become 18 on the birthday?
  - Assumed: Calendar months counted back from the 18th birthday to the same numbered day, or the shorter month's last day, as § 311.014(c) counts; a person is 18 on the birthday (`daysFrom17y10mTo18`).
  - Search: No opinion construes '17 years and 10 months of age' in § 13.001(b); the corpus does not contain the phrase. Nesbit v. State (CCA 2007, 227 S.W.3d 64) and Ex parte Reynoso apply Gov't Code § 311.014 to community supervision periods under the Code of Criminal Procedure. Edwards Aquifer Auth. v. …
  - Wider search: no further candidate
- **timelyUnderE** (EL 13.143): When § 13.143(e) makes an application submitted after the 30th day before an election 'timely', is the registration effective for that election (and for early voting under (b)), though the 30th day after submission, the date (a) gives, falls after it?
  - Assumed: Yes: a timely application under (e) meets the 30-day limb of (a) for that election; the age limb of (a) and cancellation under (c) still apply (`s13_143.effectiveOnElectionDay`).
  - Search: No opinion addresses the § 13.143(e) weekend and holiday extension, or the effective date of an application it makes timely. In re Perez and In re Walker hold only that under § 13.143(a) a registration takes effect on the 30th day after submission, which does not reach (e). Jones v. King mentions …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **regularBusinessDay** (EL 13.143, EL 1.006): In § 13.143(e), is 'the next regular business day' simply the next day that is not a Saturday, Sunday, or legal state or national holiday, or does it depend on whether the registrar's office is in fact open?
  - Assumed: The next day that is not a Saturday, Sunday, or legal state or national holiday (`s13_143.eClosed`, `s13_143.nextRegularBusinessDay`).
  - Search: No opinion construes 'next regular business day' in § 13.143(e). Frasier v. Shafeeq (Tex. App.—Fort Worth 2022, op. 6316115) discusses courthouse closures and holidays under Tex. R. Civ. P. 4 and Gov't Code §§ 662.003 and 662.021, a different provision. The other candidates cite § 13.143(a) only. …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **severalConvictions** (EL 11.002, EL 13.001): Where a person has more than one final felony conviction, does § 11.002(a)(4) (and § 13.001(a)(4)) require (A) or (B) to be met for each conviction?
  - Assumed: Yes: each final conviction must satisfy (A) or (B) (`s11_002.a4`).
  - Search: No candidate deals with a person who has more than one final felony conviction. Simmons v. Jones (op. 5081912), Pena v. Sell, Jones v. Morales, Gonzalez v. Villarreal and Cuellar only recite § 11.002 or apply the felony disqualification in general. The Mason opinions deal with a single federal …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **registrarAsksEligibilityWhen** (EL 13.072, EL 13.001, EL 13.143): For an applicant under 18 who may apply under § 13.001(b), does § 13.072(a)(1), (c) ('indicates that the applicant is eligible for registration') ask whether the applicant will be eligible on the date the registration takes effect under § 13.143(a)?
  - Assumed: Yes: the registrar asks about eligibility on the § 13.143(a) effective date (the reading recorded at `b_admits_whom_a_excludes`).
  - Search: No opinion in the corpus cites § 13.072 at all, and none addresses when a registrar judges the eligibility of an applicant under 18. The candidates (Wolfe, Perez, Walker, Jones v. King, the Morales briefs) deal with other matters. The rest are Attorney General opinions, which do not count.
  - Wider search: 4 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ES.EstateClaimsPriority</b> (3) — <code>TxLaw/Rules/ES/EstateClaimsPriority.lean</code></summary>

- **overlappingClasses** (ES 355.102): When a claim is described by more than one of § 355.102(b)-(h), such as the state's claim for Medicaid paid for the last illness (a claim 'for reimbursement of' last-illness expenses under (b) and for repayment of medical assistance under (h)), is the part within the $15,000 cap Class 1 or Class 7?
  - Assumed: The lowest-numbered class governs (`classOf`): Class 1. (The part above the cap is Class 7, since (i) excludes claims (h) describes; `excessClass`.)
  - Search: No candidate opinion decides which class governs a claim that more than one of § 355.102(b)-(h) describes, such as a Medicaid claim for last-illness care. The eight candidates cite § 355.102 only in passing: Nielsen 5288185 (in a footnote describing Class 1), McDonald 5115214 (funeral expenses have …
  - Wider search: no further candidate
- **class2StepOrder** (ES 355.103, ES 355.108): Does § 355.103(3), 'expenses of administration and expenses incurred in preserving, safekeeping, and managing the estate', reach only § 355.102(c)(1)-(2), leaving (c)(3) guardianship administration expenses and (c)(4) public probate administrator costs and commissions to step (4); or does it reach all of Class 2 ((c)(3) repeats 'expenses of administration'), so that when funds run out all of Class 2 is paid together at step (3), pro rata under § 355.108(a)?
  - Assumed: Step (3) is (c)(1)-(2) only, and (c)(3)-(4) are paid at step (4) ahead of Class 3 (`tiers`); § 355.108 applies only within a step (not modelled). The other reading is `class2ProRataTail`.
  - Search: The only candidate is Raynes 4401726 (4th Dist. 2019). It cites § 355.103 just to say the estate would presumably have to pay the co-heirs' claims before distributing sale proceeds. It says nothing about whether § 355.103(3) reaches § 355.102(c)(3)-(4), or about pro rata payment under § 355.108. …
  - Wider search: no further candidate
- **whatIsTheExcess** (ES 355.102, ES 355.051): Under § 355.102(b), when the court approves as reasonable less than the funeral or last-illness expenses claimed, is the court's not approving the rest a disallowance of that part, or does the rest remain a claim, Class 8 either as "excess" under (b) or under (i)?
  - Assumed: It remains a claim and is Class 8 (`iUnapproved`, `class8`); disallowance comes only from §§ 355.051 and following, not modelled.
  - Search: No opinion addresses what happens to the part of a funeral or last-illness claim the court does not approve as reasonable under § 355.102(b). The candidates citing § 355.051 deal with other issues. Hernandez 11172870, Larson 6108079 and Wilkinson 4636990 deal with rejection by operation of law and …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ES.FiduciaryCompensation</b> (5) — <code>TxLaw/Rules/ES/FiduciaryCompensation.lean</code></summary>

- **aggregateCapReachesEstateAlone** (ES 1155.003, ES 1155.005): Does the § 1155.005 cap on 'the aggregate fee of the guardian of the person and guardian of the estate' limit a guardian of the estate when the ward has no guardian of the person?
  - Assumed: Yes: `permittedBroad` and `permittedNarrow` both apply `within1155_005` whenever there is a guardian of the estate.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **lowFeeExceptionScope** (ES 1155.005, ES 1155.006): Under the § 1155.005 exception 'for a fee the court determines is unreasonably low', does a § 1155.006(a)(1) finding about one guardian's fee lift the aggregate cap altogether, or only take that fee out of the aggregate?
  - Assumed: Only that fee leaves the aggregate; the other guardian's fee still answers to the cap (`within1155_005`, via `counted`), not `within1155_005Lifted`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **aggregateCapReachesPersonAlone** (ES 1155.002, ES 1155.005): Does the § 1155.005 aggregate cap on 'the guardian of the person and guardian of the estate' also limit a guardian of the person alone when the ward has no guardian of the estate, so that the fee must fit under both § 1155.002(a) and § 1155.005?
  - Assumed: Yes: `permittedBroad` applies § 1155.005 to a guardian of the person alone; the narrow reading is `permittedNarrow`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **modificationPassesCeiling** (ES 1155.002, ES 1155.006): When the court modifies the compensation of a guardian of the person alone under § 1155.006(a)(1), may the modified amount exceed the § 1155.002(a) ceiling of the greater of $3,000 or five percent of the ward's gross income?
  - Assumed: Yes: after a valid finding the court's amount replaces the ceiling (`within1155_002a`), not the ceiling-preserving `within1155_002aKept`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **grossIncomeOneFigure** (ES 1155.002, ES 1155.003, ES 1155.005): Is 'the ward's gross income' in § 1155.002(a) the same figure as 'the gross income of the ward's estate' in §§ 1155.003(b) and 1155.005?
  - Assumed: Yes: one figure, `Ward.totalIncome` less the § 1155.001(1) exclusions (`g1155_001_1`), used by `g1155_002a`, `g1155_003b` and `g1155_005`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>ES.IntestateShares</b> (9) — <code>TxLaw/Rules/ES/IntestateShares.lean</code></summary>

- **cNeedsBothParents** (ES 201.001): Does § 201.001(c) ("If no child or child's descendant survives", the estate passes "in equal portions to the person's father and mother") apply only when both parents survive, leaving the case of one surviving parent to (d)?
  - Assumed: Yes: `Sec001.c` requires both father and mother to survive; one surviving parent is (d).
  - Search: No candidate decides whether § 201.001(c) needs both parents to survive. Moore v. 1789 Minerals Fund I (Tex. App.-Texarkana 2026, op. 11267698) says that when Darryl died, half his estate went to his surviving mother and half to his brother under § 201.001(d). That fits the assumed reading, but it …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **whichDegree** (ES 201.101): Under § 201.101(a)–(b), is the "first or same degree" the nearest degree in which someone is living (so if every child is dead the grandchildren take per capita), and is a member of that degree who died leaving no descendants left out of the count of portions?
  - Assumed: Yes to both: `Sec101.Degree` is the nearest degree with a living member, and `Sec101.portions` counts only living members and dead members who left descendants.
  - Search: The only candidate, In re Estate of Green (Tex. App.-Corpus Christi 2021, op. 5122265), cites § 201.101 'generally' in a footnote about the estate passing by intestacy. It decides nothing about the nearest degree or which members are counted. A grep of the whole corpus for § 201.101 and 'per …
  - Wider search: 2 more candidates, a lead not recorded: Hockman v. Estate of Lowe decides per capita at the nearest living degree but not the second half of the compound question.
- **representedSplit** (ES 201.101): Under § 201.101(b), when a dead member of the degree leaves several children, how do they divide the portion "to which the parent through whom the descendant inherits would be entitled"?
  - Assumed: Equally: `Sec101.takes` gives each of the `n` children `unit / n`.
  - Search: The only candidate is the same passing footnote in In re Estate of Green (op. 5122265). No opinion on disk decides how several children of a deceased member of the degree split their parent's portion under § 201.101(b).
  - Wider search: no further candidate
- **communityInterest** (ES 201.003): Is "the community estate of the deceased spouse" in § 201.003(a)–(b) the same thing as "the deceased spouse's undivided one-half interest in the community estate" in (c), and under (c) does that interest go to all of the deceased spouse's children and descendants, including those who are also the surviving spouse's?
  - Assumed: Yes to both: `Sec003.shares` divides one object, the deceased spouse's one-half interest, and under (c) gives all of it to `descendants` as one class.
  - Search: No holding. Baker v. Bizzle (Tex. 2024, op. 9947200) mentions § 201.003(c)'s 'undivided one-half interest' only in a footnote about vesting at death (dicta). Wassmer v. Hopper (op. 3071232, El Paso 2014) applied former Probate Code § 45(b). It remarked that the community 'estate' differs from the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **moietyWithoutKindred** (ES 201.001): Under § 201.001(f)–(h), when no kindred at all survive on one grandparental line, who takes that line's moiety? The text names no taker (for example, whether it passes to the other line's kindred).
  - Assumed: The definitions give that moiety to no one (`Sec001.g` returns nothing for the line); they do not pass it to the other line.
  - Search: No candidate, and nothing found by grepping all 3,103 opinions (for example 'maternal kindred' and 'paternal kindred'), deals with a grandparental line that has no kindred at all. Balmorhea involves kindred on both lines.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **g2DividesTheMoiety** (ES 201.001): In § 201.001(g)(2), where only one paternal (or, by (h), maternal) grandparent survives, is "the person's estate" that is divided or passes entirely to the surviving grandparent the whole estate, or only the moiety passing to that line under (f)?
  - Assumed: Only the moiety: `Sec001.g` with `p2 := quarter`; passing `half` gives the literal reading.
  - Search: No opinion reads § 201.001(g)(2). Balmorhea Ranches v. Heymann (op. 8405963) describes a moiety split under (f)-(h) to maternal first cousins as background, with no grandparent surviving and nothing about (g)(2). The other candidates cite § 201.001 only generally.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **b3Remainder** (ES 201.002): In § 201.002(b)(3), the spouse takes "a life estate in one-third of the person's land, with the remainder descending to the person's child or children": is "the remainder" the rest of the land (the other two-thirds in fee, plus the remainder after the life estate), or only the remainder interest following the life estate in that third?
  - Assumed: Both: `Sec002.land` uses `b3RestOfLand`, giving the descendants two-thirds in fee and the remainder after the spouse's life estate in one-third.
  - Search: The candidates only quote § 201.002(b)(3) or apply it without dispute. Durant v. Lumberjack Energy (op. 4705165) quotes it in a footnote. Portillo (op. 9961166) has a footnote on a hypothetical one-third life estate. In re Estate of Pursley (op. 4061439) is a party brief, not an opinion. None …
  - Wider search: 8 more candidates, a lead not recorded: Conkey is a memorandum opinion; Buckner is background only; Woodward does not decide it.
- **g3Classes** (ES 201.001, ES 201.101): Under § 201.001(g)(3), when neither grandparent on a line survives, do the descendants of both grandparents take the moiety as one class (to the exclusion of remoter kindred), and do remoter kindred take it only when no such descendant survives?
  - Assumed: Yes: `Sec001.g` gives the moiety to `grandparentsDescendants` if any survive, otherwise to `remoterKindred`, each as one class divided under § 201.101.
  - Search: No opinion decides how the descendants of the grandparents versus remoter kindred take under § 201.001(g)(3). Balmorhea's recital that the maternal moiety went to three first cousins is background, not reasoning about the classes. The other candidates (Yost v. Fails, Taylor v. Norton, Trial v. …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **c3RulesOfDescent** (ES 201.002, ES 201.001): Which "rules of descent and distribution" govern the half of the land that § 201.002(c)(3) does not give the spouse? In particular, is § 201.001(b)–(h) applied to that half as if the person left no spouse, although § 201.001(a) covers only a person who "does not leave a spouse"?
  - Assumed: Yes: `Sec002.c3` applies `Sec001.shares` (§ 201.001(b)–(h), without (a)) to that half.
  - Search: Riley (op. 2441363, under former Probate Code § 38(b)(2)) says the land passed half to the widow and half to the decedent's siblings. That fits the assumed reading, but the point was not disputed: the court only applied it in a footnote citation. The opinion also predates the Estates Code …
  - Wider search: 8 more candidates, a lead not recorded: In re Glasco: point not contested. French v. French: recital only.

</details>

<details><summary><b>ES.SmallEstateAffidavit</b> (10) — <code>TxLaw/Rules/ES/SmallEstateAffidavit.lean</code></summary>

- **partialIntestacy** (ES 205.001, ES 205.008, ES 22.034, ES 101.001, ES 255.152, ES 202.002): Is a decedent who leaves a will that does not dispose of the whole estate (or an instrument under § 22.034(2) that disposes of nothing) 'a decedent who dies intestate' under § 205.001, as to the undisposed property?
  - Assumed: No: only a decedent who left no will qualifies (`intestate`), following the Code's contrast between dying 'leaving a lawful will' and dying 'intestate' in § 101.001(a)-(b), § 255.152(c) and § 202.002(1)-(2).
  - Search: None of the 15 candidates construes 'a decedent who dies intestate' in § 205.001. The opinions only cite § 101.001 (vesting), § 22.034 (the will definition, Silverman), § 255.152 (anti-lapse, Rhoades) or § 202.002 (heirship jurisdiction, Arnold and Goswami), for unrelated questions. Baker v. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **childWithoutPresumedFather** (ES 22.001, ES 22.004, ES 353.051, ES 205.009): Are the 'minor children' of § 353.051(a), as § 205.009 applies it, limited by § 22.004(b), so that a minor child without a presumed father (a mother's child as well as a father's) is not one; or is a different meaning of 'child' apparent from the context (§ 22.001(a))? And is an adopted child without a presumed father a child (§ 22.004(a))?
  - Assumed: § 22.004(b) applies as written: a child without a presumed father does not count, unless adopted (`Child.isChild`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **relianceOnFalseStatement** (ES 205.006, ES 205.007): May a bona fide purchaser for value rely under § 205.006(b) on an approved and recorded affidavit whose statement that the conditions of § 205.001(1)-(3) exist is false, and may an undisclosed heir then recover under § 205.006(c) from the heir who was paid? May the purchaser rely although an heir the affidavit leaves out did not swear to it, as § 205.002(a)(1)(B) asks of each distributee with capacity?
  - Assumed: Yes to all: the affidavit need only state the conditions, and be sworn to as to the distributees it discloses, to be one the purchaser may rely on (`s006bRely`, `s006c`, `asRecorded`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, a lead not recorded: Redus v. JPMorgan Chase applies § 205.007(a) (release of a payor despite misstatements), not § 205.006(b) (purchaser).
- **truthOfConditionsForTitle** (ES 205.002, ES 205.006, ES 205.007): Does an affidavit 'show the existence of the conditions' of § 205.001(1)-(3) under § 205.002(a)(2) by stating them, or only if they are true; and may homestead title be transferred under § 205.006(a) by an affidavit that states them falsely (for example, non-exempt assets over $75,000 stated as under it), given that § 205.007(a)(2), (c) and (d) contemplate untrue statements?
  - Assumed: Stating them meets § 205.002(a)(2) (`s002a2`), but § 205.006(a) requires the conditions to be true in fact (`s006a`, not `s006aStatedOnly`).
  - Search: The only candidate is Redus v. JP Morgan Chase (10484487, 14th COA 2024). It holds that § 205.007(a) releases a payor of insurance checks even though the affidavit was later declared void. It does not decide whether § 205.002(a)(2) is met merely by stating the conditions, or whether § 205.006(a) …
  - Wider search: no further candidate
- **chapterRequirementsForTitle** (ES 205.006, ES 205.001): Does 'an affidavit that meets the requirements of this chapter' in § 205.006(a) require every condition of § 205.001, including the distributees' delivery of copies under § 205.001(6) and § 205.004?
  - Assumed: No: a conforming affidavit (§ 205.002), filed (§ 205.001(4)) and approved (§ 205.003), recorded as § 205.006(a) says (`s006a`).
  - Search: Redus cites § 205.001 only in a descriptive footnote and decides payor liability under § 205.007. Alimi (11349012, 1st COA 2026) dismisses for lack of a justiciable controversy after a disclaimer. Neither decides what 'meets the requirements of this chapter' in § 205.006(a) requires, or whether the …
  - Wider search: no further candidate
- **otherConstructiveNotice** (ES 205.006): Is the last sentence of § 205.006(b) ('has constructive notice ... if' the chain of title identifies the heir as the decedent's heir) the only way a purchaser has constructive notice of an undisclosed heir, or may constructive notice arise from other sources too?
  - Assumed: Other sources count too: 'if' is not 'only if' (`constructiveNotice`, `Purchase.otherConstructiveNotice`).
  - Search: The packet reports no Texas opinion in the slice that cites § 205.006. A grep of the opinions directory found no opinion construing the constructive-notice sentence of § 205.006(b) or its predecessor.
  - Wider search: no further candidate
- **whoMakesPropertyEligible** (ES 205.009, ES 353.051): Under § 205.009, is a homestead (or other exempt property) 'eligible to be set aside under Section 353.051' when the decedent leaves none of the persons § 353.051(a) names: for the homestead, no surviving spouse or minor child?
  - Assumed: No: with none of those persons, the property counts toward the $75,000 cap of § 205.001(3) and is not a homestead § 205.006 can pass (`homesteadFamily`, `exemptFamily`).
  - Search: Daniels (575 S.W.3d 841) mentions a homestead set aside for a surviving spouse while deciding standing as an interested person. Ulbrich and Navarro decide whether a § 353.051 set-aside order can be appealed, and Shouldice concerns attorney's fees. None decides whether property is 'eligible to be …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **whenConditionsAreTested** (ES 205.001, ES 205.002): Are § 205.001(1) and (2) tested on the date of the affidavit, as (3) is, or also when the distributees later claim the property (for example, after a petition for a representative is filed following approval)?
  - Assumed: On the date of the affidavit only (`s001_1`, `s001_2`).
  - Search: Redus and Alimi cite §§ 205.001-.002 only descriptively or for standing. No opinion decides the date on which § 205.001(1) and (2) are tested.
  - Wider search: no further candidate
- **measureAndHomestead** (ES 205.001, ES 205.006): Does the § 205.001 entitlement 'to the extent the estate assets, excluding homestead and exempt property, exceed the known liabilities' limit what passes under the affidavit as a whole, or only the non-exempt assets, leaving the homestead to § 205.006 and exempt property outside the measure?
  - Assumed: Only the non-exempt assets (`extent`); homestead title passes under § 205.006 whatever the measure (`s006a`).
  - Search: Redus and Alimi do not address the 'to the extent' measure of § 205.001 or how it relates to homestead title under § 205.006. No other opinion on disk does either.
  - Wider search: no further candidate
- **whenRepresentativeMustSwear** (ES 205.002): When is it 'warranted by the facts' under § 205.002(a)(1)(C) that the natural guardian or next of kin of a minor distributee, or the guardian of an incapacitated one, swear to the affidavit? In particular, does 'if warranted by the facts' excuse the oath for an incapacitated adult distributee who has no guardian?
  - Assumed: Whenever a distributee lacks legal capacity (`s002a1C`); so an incapacitated adult distributee with no guardian makes (a)(1)(C), and the procedure, fail (`no_guardian_blocks_affidavit`).
  - Search: The only candidate, Redus, does not address § 205.002(a)(1)(C) or 'if warranted by the facts'. No other opinion on disk construes it.
  - Wider search: no further candidate

</details>

<details><summary><b>ES.WillFormalitiesAndProbateDeadline</b> (6) — <code>TxLaw/Rules/ES/WillFormalitiesAndProbateDeadline.lean</code></summary>

- **unqualifiedExtraWitness** (ES 251.051): Under § 251.051(3), is a will attested by two qualifying witnesses still validly attested when another person who does not qualify (under 14, not credible, or not signing in the testator's presence) also subscribed as a witness?
  - Assumed: Yes: only qualifying witnesses are counted and two suffice (`s051_3`).
  - Search: No opinion decides whether an extra subscribing witness who does not qualify spoils an attestation that two qualifying witnesses already satisfy. Several candidates (Estate of Curry, Austin v. Austin) mention wills with three witnesses but never consider whether one of them qualified. The other …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **lostWillPresented** (ES 256.003, ES 256.054): Does an applicant who files on time but cannot produce the will (§ 256.054) 'present the will for probate' within § 256.003(a)?
  - Assumed: Yes: filing the application is presenting (`presentedInTime`).
  - Search: No published opinion holds that filing on time without the will (256.054) counts as presenting the will under 256.003(a). Ferreira v. Butler, 575 S.W.3d 331 (Tex. 2019), decides only whose default counts. Orr v. Walker and Estate of Campbell decide default and diligence. Kuhr v. Smith (3rd Dist. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **leapDayAnniversary** (ES 256.003, GV 311.014): When the testator died on February 29 and the fourth year after is not a leap year, is the fourth anniversary February 28 or March 1?
  - Assumed: February 28, by Gov't Code § 311.014(c) (`fourthAnniversary`).
  - Search: No opinion on disk decides when the fourth anniversary falls if the death was on February 29. Nesbit v. State (Tex. Crim. App. 2007) and Ex parte Vieira (Tex. Crim. App. 2023) discuss leap years only while counting probation and limitations periods under Gov't Code 311.005 and 311.014. Neither …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **holographicSignedByOther** (ES 251.051, ES 251.052): Is a will whose text is in the testator's handwriting, but signed by another person under § 251.051(2)(B), 'written wholly in the testator's handwriting'?
  - Assumed: No: the signature must also be the testator's (`s052`).
  - Search: No candidate decides whether a will in the testator's handwriting but signed by someone else for the testator under 251.051(2)(B) counts as 'written wholly in the testator's handwriting'. Estate of Vera (13th Dist. 2020, memorandum) says in a footnote that signing by another person 'is not before …
  - Wider search: 8 more candidates, a lead not recorded: Mynard v. Degenhardt is a memorandum opinion.
- **subsequentlyOffered** (ES 256.003): In § 256.003(c), is a will 'subsequently offered for probate' one offered after the purchase from the heirs, or one offered after the fourth anniversary?
  - Assumed: After the purchase, and the purchase strictly after the unextended fourth anniversary (`s003c`).
  - Search: No opinion construes 'subsequently offered for probate' in 256.003(c). Patch Energy v. Indio Minerals (11th Dist. 2024) quotes 256.003(c) only to say the statute 'suggests' bona fide purchaser status is relevant to a foreign-will dispute. That is not a holding on whether 'subsequently' means after …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **weekendOutsideFilingPeriods** (ES 256.003, ES 501.006, GV 311.014): Does Gov't Code § 311.014(b) move 'the fourth anniversary' in § 256.003(c) and § 501.006(a)(3), where the anniversary sets no time for anyone to act?
  - Assumed: No: those use the unextended anniversary; (a) and (b) use `Probate.deadline`.
  - Search: No opinion addresses whether Gov't Code 311.014(b) moves the fourth anniversary in 256.003(c) or 501.006(a)(3). The candidates (Nesbit, Reynoso, Vieira, Edwards Aquifer, Garza, Arias) discuss 311.014 in unrelated contexts and never take up anniversaries that set no deadline for anyone to act.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.ChildSupportGuidelines</b> (7) — <code>TxLaw/Rules/FA/ChildSupportGuidelines.lean</code></summary>

- **halfwayRounding** (FA 154.125): Under § 154.125(a-1), "rounded to the nearest $50 increment", which way does an adjusted amount exactly $25 from two increments go?
  - Assumed: Up (`s125a1Round`).
  - Search: No opinion decides it. The only opinions that mention 'nearest $50 increment' are In re J.M.W. (14th COA 2014, 2819633), which quotes § 154.125(a-1) in a footnote, and a session-law text (4076136). No court considers the halfway case.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **fractionOfACent** (FA 154.125): When a percentage in § 154.125(b) or (c) of net resources gives a fraction of a cent, is it dropped or rounded?
  - Assumed: Dropped (`percentOf`).
  - Search: No opinion decides it. A search of the corpus for 'fraction of a cent', 'nearest cent' and 'rounded to the nearest' finds no child-support opinion that addresses rounding of the § 154.125 percentages. Candidates such as J.G.L. report computed cents figures but do not decide whether to truncate or …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **lowCapScope** (FA 154.125, FA 154.126): If the published maximum under § 154.125(a) were below $1,000, does § 154.125(c) still govern an obligor whose net resources are below $1,000 but above that maximum, or does § 154.126(a) govern because (a) limits the section to net resources not greater than the maximum?
  - Assumed: The scope sentence of § 154.125(a) limits (c) too, so § 154.126(a) governs above the maximum (`s125cApplies`).
  - Search: No opinion answers it. The question only arises if the published maximum were below $1,000, which has never happened. Coburn v. Moreland (2958369), Nordstrom (1722499) and Iliff (Tex. 2011) describe the scope sentence of § 154.125(a) only for caps of $6,000 or $7,500. None of them considers how …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **cpiAdjustmentFormula** (FA 154.125, FI 341.201): Under § 154.125(a-1), what is an adjustment "based on the percentage change in the consumer price index" over the 72-month period: the published amount scaled by the ratio of the index at the end to the index at the start, or something else?
  - Assumed: The published amount times the ending index divided by the starting index, then rounded to $50 (`s125a1`).
  - Search: No opinion decides it. The only hits for the 72-month CPI language quote the statute (In re J.M.W., 2819633, footnote) or session laws. No court has construed how the Title IV-D agency computes the adjustment.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **sixOrMoreChildren** (FA 154.125, FA 154.129, FA 154.130): For six or more children, where § 154.125(b) and (c) say only "Not less than the amount for 5 children", is any amount at or above that floor an application of the guidelines, or is the five-child amount itself the computed guideline amount, so that more is a variance under §§ 154.123 and 154.130?
  - Assumed: Any amount at or above the five-child amount conforms (`conforms`).
  - Search: No opinion decides it. A search of every opinion on disk for 'six or more children', '6+ children' and 'Not less than the amount for 5 children' finds only Mehta v. Mehta (Tex. 2025, 11080880). That is a concurrence, and it only describes the schedule in a footnote. The next hit (11137980) …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **scheduleAboveCap** (FA 154.126): When § 154.126(a) applies "the percentage guidelines" to the portion of net resources not exceeding the maximum, is the schedule (§ 154.125(b) or (c)) chosen by that capped portion or by the obligor's whole net resources?
  - Assumed: By the capped portion (`presumptive`, not `presumptiveByWhole`); the two agree whenever the maximum is at least $1,000.
  - Search: No opinion answers it. The file's own theorem shows the two readings differ only under a cap below $1,000, which has never been published. Every candidate (Nordstrom, Coburn, Gonzalez, Swaab, Johnson, Kendall, Farish, L.R., McCain and others) applies schedule (b) to the first $6,000, $7,500 or …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **needsOfAllChildren** (FA 154.126, GV 311.012): In § 154.126(b), are "the proven total needs of the child" and "100 percent of the proven needs of the child" the combined needs of all children the order covers, when there is more than one?
  - Assumed: Yes, the combined needs of every child the order covers (`s126bAdditionalNeeds`, `s126bCeiling`), by Gov't Code § 311.012(b).
  - Search: No court decides the singular/plural question. Courts of appeals routinely apply § 154.126(b) to the combined needs of several children, in line with the assumed reading. Kendall v. Kendall, 340 S.W.3d 483 (Tex. App.—Houston [1st Dist.] 2011) (2541346) paraphrases the text as 'the proven needs of …
  - Wider search: 8 more candidates, a lead not recorded: Yarbrough (Waco 2004) looks to combined needs without the point being raised; 1795375 only paraphrases; 2925800/2925801 probably a memorandum opinion.

</details>

<details><summary><b>FA.ConservatorshipAndStanding</b> (1) — <code>TxLaw/Rules/FA/ConservatorshipAndStanding.lean</code></summary>

- **sixMonthsStillRunning** (FA 102.003): § 102.003(a)(9) asks for care 'for at least six months ending not more than 90 days preceding' the filing. Does care still continuing on the day of filing qualify?
  - Assumed: Yes: a period ending on the day of filing is not more than 90 days before it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>FA.DfpsDismissalDeadline</b> (3) — <code>TxLaw/Rules/FA/DfpsDismissalDeadline.lean</code></summary>

- **trialOnDismissalDay** (FA 263.401): Subsection (a) dismisses the suit 'on the first Monday after the first anniversary' 'unless the court has commenced the trial on the merits'. If trial begins on that Monday itself, is the suit saved?
  - Assumed: Yes: a trial that starts on or before the dismissal Monday has commenced in time (`trialCommencedOnOrBefore` uses `≤`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **weekendAndHolidayDates** (FA 263.401): A Monday under (a) can be a legal holiday, and the 180th day after a Monday is always a Saturday. Does Gov't Code § 311.014(b) move either date?
  - Assumed: No: (a) names a day and (b)(1) caps the date the court may set; neither is moved. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: In re DFPS treats a Saturday 180th day as the deadline without considering § 311.014(b). In re A.M. and In re J.W.W., both memorandum opinions, roll a holiday Monday forward, contrary to the assumed reading for (a).
- **extensionCountsFromMonday** (FA 263.401): Subsection (b) allows 180 days 'after the time described by Subsection (a)'. Is the count from the dismissal Monday, or from the anniversary?
  - Assumed: From the dismissal Monday, the 'time described by Subsection (a)': that is the moment the suit would otherwise be dismissed (`s263401_b_latest`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: In re DFPS, 210 S.W.3d 609 (Tex. 2006), accepts July 24, 2004 (dismissal Monday + 180 days; anniversary + 180 would be July 21) as the deadline, but the base of the count was not put in issue: the dispute was which order started the year.

</details>

<details><summary><b>FA.DivorceResidency</b> (1) — <code>TxLaw/Rules/FA/DivorceResidency.lean</code></summary>

- **nonresidentNinetyDays** (FA 6.301, FA 6.302): § 6.301 says a divorce suit 'may not be maintained' unless a spouse has six months in the state and 90 days in the county. § 6.302 lets a nonresident spouse file where the domiciliary spouse 'resides at the time the petition is filed'. Must that spouse also have resided there for 90 days?
  - Assumed: No: § 6.302 stands on its own (`qualifies302`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Rullman v. Rullman (Fort Worth 2026) is a memorandum opinion and assumes, without deciding, that § 6.302 controls.

</details>

<details><summary><b>FA.InformalMarriage</b> (2) — <code>TxLaw/Rules/FA/InformalMarriage.lean</code></summary>

- **presumptionAndDeclaration** (FA 2.401): Subsection (b)'s presumption applies to a proceeding 'to be proved as provided by Subsection (a)(2)'. If the couple also signed a declaration, does a late proceeding have any presumption against it?
  - Assumed: No: (b) speaks only of proof under (a)(2); `presumedNoAgreement` is not consulted for a signed declaration.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **anniversaryOnAHoliday** (FA 2.401): If the last day before the second anniversary is a weekend or holiday, does Gov't Code § 311.014(b) let the proceeding be commenced on the next business day without the presumption?
  - Assumed: No: (b) names the second anniversary, not a period of days.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.JuvenileTransfer</b> (1) — <code>TxLaw/Rules/FA/JuvenileTransfer.lean</code></summary>

- **sinceThe18thBirthday** (FA 54.02): In § 54.02(j)(4)(B)(i), 'new evidence has been found since the 18th birthday of the person': does evidence found on the birthday itself count?
  - Assumed: Yes (`newEvidenceSince18`): 'since the 18th birthday' is every day that is not 'before the 18th birthday', so the birthday and each day after it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.MarriageAndDivorceWaitingPeriods</b> (5) — <code>TxLaw/Rules/FA/MarriageAndDivorceWaitingPeriods.lean</code></summary>

- **eightHoursRequired** (FA 2.204, FA 2.013): Is the 'at least eight hours' of § 2.013(a), a sentence that only 'encourage[s]' attendance, part of 'a premarital education course described by Section 2.013' for the exemption in § 2.204(b)(4)?
  - Assumed: Yes: the course must be at least eight hours and meet the 'must' requirements of § 2.013(b) and (d) (`describedBy2013`), not only (b) and (d) (`describedBy2013NoHours`).
  - Search: The only candidate is the same 2014 Attorney General opinion, which does not count. No court opinion on disk construes whether the 8 hours in § 2.013(a) are part of a course "described by Section 2.013" for § 2.204(b)(4). The hits from grepping for 2.013 were other codes' sections (CCP art. 42.013, …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **completionAfterFiling** (FA 2.204): Under § 2.204(b)(4), does a course completed after the marriage license application is filed (but certified to the clerk before the ceremony) count, or must completion fall within the year 'before the date the marriage license application is filed'?
  - Assumed: It does not count: completion must be on or before the filing date and not more than one year before it (`s2204_b4With`).
  - Search: The only candidate is the 2014 Attorney General opinion, which does not count. No court opinion on disk addresses when the premarital course must be completed relative to the filing date of the license application. The stub is unchanged.
  - Wider search: no further candidate
- **providerNotATest** (FA 2.204, FA 2.013): Does § 2.013(c) (a course 'should be offered by' trained instructors; listed individuals and organizations 'may provide courses') limit which courses are 'described by Section 2.013' for § 2.204(b)(4)?
  - Assumed: No: § 2.013(c) imposes no requirement, so `describedBy2013` has no provider or instructor test.
  - Search: The only candidate is the 2014 Attorney General opinion, which does not count. No Texas court opinion on disk decides whether § 2.013(c) limits which courses qualify under § 2.204(b)(4). The stub is unchanged.
  - Wider search: no further candidate
- **oneExemptApplicant** (FA 2.204, FA 6.110): § 2.204(b) lifts the 72-hour wait for 'an applicant' who is exempt, but § 2.204(a) bars 'a marriage ceremony'. When only one of the two applicants is exempt under (b)(1)–(4), may the ceremony take place during the 72 hours?
  - Assumed: Yes: one exempt applicant lifts the wait for the ceremony (`liftedAny`), because (c) lets 'an applicant' obtain a waiver 'permitting the marriage ceremony'; not `liftedBoth`.
  - Search: The only candidate in the packet is a Texas Attorney General opinion from 2014-07-02. AG opinions never count. I also grepped the opinions directory for § 2.204, premarital education, and the 72-hour wait, and found no court opinion that addresses whether one exempt applicant lifts the 72-hour …
  - Wider search: no further candidate
- **foreignNationOrderFiled** (FA 2.003, FA 31.007): Can a nonresident minor's order removing disabilities granted by a foreign nation that is not a 'state' under § 101.030 be 'filed with this state under Section 31.007' for § 2.003(b)(2)? § 31.007(b) and its heading speak of 'another state or nation', but § 31.007(a) covers removal 'in the state of the minor's residence'.
  - Assumed: Yes: such an order counts once filed (`s2003_b2 = s2003_b2With true`), not `s2003_b2With false`. § 2.101 still bars the license either way (`foreign_nation_order_barred_either_way`).
  - Search: The candidates are Ex parte Morales (Tex. App.—Austin 2006; ids 2871338 and 2871336), two Attorney General opinions, and Roberts v. Ratliff (Tex. App.—Fort Worth 2018). Morales cites § 2.003 only in a footnote listing statutes on minors' marriages, inside an equal-protection challenge to Penal Code …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.ParentagePresumptionAndLimits</b> (6) — <code>TxLaw/Rules/FA/ParentagePresumptionAndLimits.lean</code></summary>

- **a2NeedsMarriageBeforeBirth** (FA 160.204): Does § 160.204(a)(2) presume a man who married the mother only after the child's birth, and whose marriage then ended within 300 days of the birth, although (a)(4) presumes such a man only if he asserted paternity?
  - Assumed: No: (a)(2) requires the marriage to have begun on or before the birth (`a2`), leaving later marriages to (a)(4).
  - Search: No candidate decides whether § 160.204(a)(2) reaches a marriage that began after the birth. Quiroz, J.H. and Estate of Wallace only paraphrase (a)(2) on facts where the marriage came before the birth. J.P.M. (2917112) and Hart v. Webster treat post-birth marriages under (a)(4) without discussing …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **anniversaryOnAWeekend** (FA 160.607, FA 160.609, GV 311.014): §§ 160.607(a) and 160.609(b) require a proceeding "not later than the fourth anniversary". When that day is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) allow it to be commenced on the next day that is none of these?
  - Assumed: Yes (`verdictOn`); `verdict` judges by the anniversary itself.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **collateralAttackByNonSignatory** (FA 160.308, FA 160.609): Is a proceeding to adjudicate parentage by an individual who signed neither the acknowledgment nor the denial, brought within § 160.609(b)'s four years, a "collateral attack" on the acknowledgment that § 160.308(c) forbids after the issuance of an order affecting the child? And is a proceeding by the child or an agency, whom § 160.609(b) does not reach, such an attack?
  - Assumed: No to both: § 160.609(b) governs the individual's suit, and `verdict` applies § 160.308(c) to none of the three; the other reading is `verdictIfCollateral`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **overlappingLimitsAllApply** (FA 160.607, FA 160.609, FA 160.302): When more than one of § 160.607 and § 160.609(a)-(b) reaches the same proceeding (for example a presumed father who has also signed an acknowledgment under § 160.302(c), or a signatory of a denial), must the proceeding meet each limit, and does such a man remain a presumed father for § 160.607?
  - Assumed: He remains a presumed father, and the proceeding must meet every limit that reaches it (`verdict`).
  - Search: No opinion decides whether a proceeding reached by both § 160.607 and § 160.609 must meet each limit. Closest is In re J.P.M. (2917112, Tyler 2006), an unreported memorandum opinion. It held that a man who was presumed father first and later adjudicated father in the divorce kept presumed-father …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **isMarriedMeansValid** (FA 160.204): Does "he is married to the mother" in § 160.204(a)(1) and (a)(2) reach a marriage that is void or voidable (for example one not yet annulled), so that such a man is presumed even if the marriage was not entered in apparent compliance with law, as (a)(3) requires?
  - Assumed: No: (a)(1) and (a)(2) require a valid marriage (`a1`, `a2`); marriages that are or could be declared invalid are presumed only under (a)(3) or (a)(4).
  - Search: No candidate opinion considers whether "married to the mother" in § 160.204(a)(1)-(2) reaches a void or voidable marriage. The candidates only restate the presumption or decide whether a marriage existed at all. O.R.M. (4317079) and A.D.M. (3102255) ask whether an informal marriage was proved, and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **exceptionForEachPresumedFather** (FA 160.607): When a child has two presumed fathers, must the court make a § 160.607(b)(1) or (b)(2) determination as to each of them for the proceeding to be maintained after the fourth anniversary of the birth, or does one suffice?
  - Assumed: Each of them (`b607`), not any one (`b607Any`).
  - Search: No opinion on disk deals with a child who has two presumed fathers under the § 160.607(b) exception. A grep of the whole opinions directory for "presumed fathers" turned up only C.B.B. (3077516) and J.K.B. (3102514), and neither concerns two presumed fathers. The packet candidates (K.M.T., …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.ProtectiveOrderDuration</b> (7) — <code>TxLaw/Rules/FA/ProtectiveOrderDuration.lean</code></summary>

- **doesAYield** (FA 85.025): Given 'Except as otherwise provided by this section' in § 85.025(a), does a date under (a-1)–(a-4) displace (a)'s date even when (a)'s is later (for example an (a-3) date fixed by a SAPCR final order rendered years before the protective order), or does (a)'s date remain a floor?
  - Assumed: It displaces (a) entirely (`expiryA`), not a floor (`expiryAFloor`).
  - Search: No opinion addresses whether an (a-1) to (a-4) date displaces (a)'s date when (a)'s is later. Opinions that quote 'Except as otherwise provided by this section' (Lewis, Lei Yang, L.J.H., Henry v. Vaello) do so only to introduce (a-1) as the exception that allows more than two years. They decide …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichCaseLinkedDateGoverns** (FA 85.025): When more than one of § 85.025(a-1), (a-2), (a-3) and (a-4) applies to one order and they name different dates, which date governs?
  - Assumed: The latest of the dates that apply (`expiryA`, `expiryOf`).
  - Search: No opinion on disk discusses § 85.025(a-2), (a-3) or (a-4), or what happens when several of (a-1) to (a-4) apply to one order. The packet candidates (Wagner, Stary, Noyes, Tate v. Landa, Coffman, Garcia, Cooke and others) cite § 85.025 only for the general two-year rule, the (a-1) findings or …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **a2WithoutDecree** (FA 85.025): If the dissolution suit in § 85.025(a-2) ends without a final decree of dissolution, does (a-2) still govern (so no expiry date is ever fixed), or does it provide nothing, leaving (a) or the other subsections to govern?
  - Assumed: (a-2) provides nothing (`a2Applies`, `expiryA`), not no end (`expiryANoEnd`).
  - Search: No opinion on disk construes § 85.025(a-2) or a dissolution suit that ends without a final decree. A search of all opinions citing § 85.025 found no citation to (a-2).
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **statedOverTwoYearsWithoutFinding** (FA 85.025, FA 85.001): If an order states a period longer than two years but contains no finding under § 85.025(a-1), is it effective for two years under (a)(1), or is the period void or otherwise treated?
  - Assumed: It is effective for two years from issuance (`a`).
  - Search: No highest-court holding. Stary v. Ethridge (Tex. 2025) and the Noyes concurrences (Tex. 2026) only describe the two-year default and the (a-1) findings. The only published court of appeals opinion on point, Lei Yang v. Yuzhuo Cao, 629 S.W.3d 666 (Tex. App.-Houston [1st Dist.] 2021, no pet.) (op. …
  - Wider search: 8 more candidates, a lead not recorded: Yang v. Cao reduced the order to two years on direct appeal; it does not decide the effect of an unappealed order. Vidal v. Anderson remanded instead.
- **cSecondTriggerReach** (FA 85.025): § 85.025(c) reaches 'a person who is the subject of a protective order' whose order 'would expire not later than the first anniversary of the date the person is released'. Must the order still be in effect at release, or does it reach an order that ended before (or during) confinement?
  - Assumed: It must still be in effect at release (`cLate`); expiries during confinement fall to the first trigger (`confinedOn`), and an order that ended before confinement is not extended (not `cLateLiteral`).
  - Search: Every opinion citing § 85.025(c) mentions it only in passing, and none construes its second trigger ('would expire not later than the first anniversary of the date the person is released'). Cooke v. Cooke, 65 S.W.3d 785 (Tex. App.-Dallas 2002) and Pena v. Garza (San Antonio 2001) paraphrase …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **b1IssuedUnder** (FA 85.025): In § 85.025(b-1), is a protective order 'issued under Subsection (a-1), (a-2), (a-3), or (a-4)' when it contains an (a-1) finding but states no period over two years, or when the (a-2) dissolution suit ended without a decree, if (c) then extends it past two years?
  - Assumed: No: one of (a-1)–(a-4) must have supplied the order's period (`b1`, `exceptions`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **b1PeriodMeasure** (FA 85.025): In § 85.025(b-1), is an order 'effective for a period that exceeds two years' measured from rendition or from issuance, and does an extension under (c) count?
  - Assumed: From rendition to the expiry date supplied (`b1`); whether (c) counts is left to the caller.
  - Search: Only J.A.T. v. C.S.T. (14th Dist. 2022, op. 6317918), Pratt v. State (13th Dist. 2023, memo, op. 9391083) and Henry v. Whitlock-Henry (14th Dist. 2023, memo, op. 9384254) mention (b-1). They quote it or note that a second motion may be filed. None decides whether 'effective for a period that …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.SpousalMaintenance</b> (5) — <code>TxLaw/Rules/FA/SpousalMaintenance.lean</code></summary>

- **countingYears** (FA 8.051, FA 8.054): How are the years of §§ 8.051(2)(B) and 8.054(a)(1) counted, and does 'not more than n years' include a span ending on the nth anniversary?
  - Assumed: By anniversaries (whole years plus days past the last one), and 'not more than n years' includes the nth anniversary itself but no day after it (`Span.notMoreThan`).
  - Search: No opinion on file decides how the years in §§ 8.051(2)(B) and 8.054(a)(1) are counted, or whether 'not more than n years' includes the nth anniversary. Keating (Fort Worth 2022, memorandum opinion) counted the seven-year order limit under Gov't Code § 311.014. That concerns the order's term, and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **subsectionBOuterBound** (FA 8.054, FA 8.051): For a spouse to whom § 8.051(2)(A) or (C) applies, does § 8.054(b) ('for as long as the spouse continues to satisfy the eligibility criteria') displace the ceilings of (a)(1) entirely, so that it is the only outer bound, including for a marriage under ten years where (a)(1) states no ceiling? And does it displace the shortest-reasonable-period duty of (a)(2), even where the court sets a fixed term?
  - Assumed: Yes to both: `limit` gives `.whileEligible` for every such spouse and ignores (a)(1), and `shortestPeriodDuty` is false for every such spouse.
  - Search: Several cases ask whether an order was made under § 8.054(a) or (b), and so whether it can be continued: Hackenjos, 204 S.W.3d 906; O'Carolan v. Hopper, 414 S.W.3d 288; Novick v. Shervin, 412 S.W.3d 825. Most construe the former three-year (a). None decides whether current (b) is the only outer …
  - Wider search: 8 more candidates, a lead not recorded: 3105487, 4528981 and 11312129 are memorandum opinions.
- **overlappingBands** (FA 8.054): A marriage of exactly 20 years is 'not more than 20 years' under § 8.054(a)(1)(A)(ii) and 'at least 20 years' under (a)(1)(B); exactly 30 years falls in both (B) and (C). Which ceiling governs: five or seven years, seven or ten?
  - Assumed: The shorter (`a1Ceiling`), since each band is a prohibition and an order must offend none; the longer reading is `a1CeilingLonger`.
  - Search: No opinion on file deals with a marriage of exactly 20 or 30 years under the current § 8.054(a)(1) bands, which were added in 2011. Keating v. Keating (Fort Worth 2022) is a memorandum opinion. It applied the seven-year band to a marriage within the 20-to-30-year range and did not face the overlap.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **exclusionControlsCatchAll** (FA 8.055): Where an item is named in an exclusion of § 8.055(a-1)(2) (e.g. (G) 'social security benefits') and also fits a word of the (a-1)(1)(E) inclusion (e.g. 'retirement benefits'), is it gross income?
  - Assumed: No: the specific exclusion controls (`Income.excluded`, `s55_a1`).
  - Search: No opinion on file decides an item that is both excluded by § 8.055(a-1)(2) and named in the (a-1)(1)(E) list, such as social security retirement as a 'retirement benefit'. Prevallet (Fort Worth 2021, memorandum opinion) only notes that social security disability benefits are excluded under (G), …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **rentalLoss** (FA 8.055): When operating expenses and mortgage payments exceed rent, does the negative 'net rental income' of § 8.055(a-1)(1)(D) reduce the obligor's other gross income?
  - Assumed: No: net rental income is floored at zero (`s55_a1_1D`).
  - Search: No opinion on file says whether a negative net rental income under § 8.055(a-1)(1)(D) reduces other gross income. The candidates (Wallace, Prevallet, Keating, Harwood and others) only quote the definition.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.StandardPossessionSchedule</b> (9) — <code>TxLaw/Rules/FA/StandardPossessionSchedule.lean</code></summary>

- **s313_1_noticeCountedTo** (FA 153.313): Under § 153.313(1), to what day are the "14 days' written or telephonic notice preceding a designated weekend" counted?
  - Assumed: To the day school recesses for that weekend, when the alternative weekend begins (`s313_1_notice`).
  - Search: No opinion says what day the 14-day notice under § 153.313(1) is counted to. The candidates, mostly unpublished memorandum opinions plus Seidel, only quote § 153.313 or apply it as a whole. No published opinion contains the phrase '14 days' written notice'.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **s312_b4_noticeCountedTo** (FA 153.312): Under § 153.312(b)(4), to what day is the "14 days' written notice on or after April 16" counted?
  - Assumed: To the Friday that begins the designated weekend, as § 153.312(c) counts its notice (`s312_b4_notice`).
  - Search: No opinion says what day the § 153.312(b)(4) notice is counted to. The published candidates (M.K.S.-V., Garza, Davis, S.A.H., I.I.G.T.) cite § 153.312 for the standard possession order in general or for deviations from it.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **exactTotal** (FA 153.312, FA 153.313): Does a noticed election "for 30 days" (§ 153.312(b)(2)(A)), "for 42 days" (§ 153.313(3)(A)) or "designate 21 days" (§ 153.313(5)) have to total exactly that many days, or may it total fewer?
  - Assumed: Exactly that many days (`extendedOk`).
  - Search: No opinion decides whether a noticed election must total exactly 30, 42 or 21 days or may total fewer. Garza, Davis and the unpublished candidates review deviations from the standard order for abuse of discretion. None construes the statutory day count.
  - Wider search: no further candidate
- **interfereMeansOverlap** (FA 153.312, FA 153.313, FA 153.314): In §§ 153.312(b)(4) and 153.313(5), when does the managing conservator's time "interfere with" the possessory conservator's extended summer possession or Father's Day?
  - Assumed: Only when the two overlap in time (`noInterference`); adjacency is not interference.
  - Search: No opinion construes 'interfere with' in § 153.312(b)(4) or § 153.313(5). A corpus search for 'interfere with' near summer, Father's Day or extended possession found only decree text inside a filed brief (11137980). The published candidates (Dennis v. Smith, Jacobs v. Dobrei, M.K.S.-V., I.I.G.T., …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **aprilDeadlineOnAWeekend** (FA 153.312, FA 153.313, GV 311.014): When April 1 or April 15 is a Saturday, Sunday or legal holiday, is a written notice due "by" that day under §§ 153.312(b) or 153.313 timely on the next business day under Gov't Code § 311.014(b)?
  - Assumed: No: the named date is not a "period", so it is not extended (`byApril1`, `byApril15`). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **within90DaysAfter** (FA 153.313): Under § 153.313(1), does an election "within 90 days after the parties begin to reside more than 100 miles apart" include one given before that day, and is day 90 itself in time?
  - Assumed: Only one received on or after the day the parties begin to reside apart, and received or postmarked no later than the 90th day after it (`s313_1_election`).
  - Search: No opinion decides whether an election made before the move, or on day 90, is timely under § 153.313(1). The only hit for 'within ninety days after the parties begin to reside more than 100 miles apart' is 11137980, which is a filed brief with decree text, not an opinion. The candidates (Romero, …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **separatePeriods** (FA 153.312, FA 153.313): In §§ 153.312(b)(2)(A), 153.313(3)(A) and (5), are two periods that meet at the same 6 p.m. (one ending as the other begins) "separate periods"?
  - Assumed: No: the second must begin after the first ends (`separate`).
  - Search: No opinion decides whether periods that meet at the same 6 p.m. are 'separate periods'. Garza v. Garza (217 S.W.3d 538) upheld a deviation requiring two separate periods of at least 14 days and paraphrased § 153.312(b). Casper and A.S.Z. are unpublished and only quote the statute or decree. None …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **notwithstanding316** (FA 153.312, FA 153.316, GV 311.026): Does "Notwithstanding Section 153.316" in § 153.312(c) displace the timeliness rule of § 153.316(8) (notice timely if received or postmarked by the due day), or only the exchange-place terms of § 153.316 that conflict with (c)?
  - Assumed: Only the conflicting exchange-place terms; § 153.316(8) still measures timeliness of the (c) notice (`s312_c`), not `s312_c_received`.
  - Search: The candidates (In re Lee, Jackson v. SOAH, Mancuso, Burke and others) are general rulings on 'notwithstanding' clauses under Gov't Code § 311.026 and never discuss § 153.312(c) or § 153.316. A grep of the corpus found no opinion that discusses the timeliness of a § 153.316 notice (postmark or …
  - Wider search: no further candidate
- **sameResidence** (FA 153.312, FA 153.313, FA 153.3101): Is "the residence of the child" in § 153.313 the same place as "the primary residence of the child" in § 153.312(a), so that one distance decides which section applies?
  - Assumed: Yes: one distance (`Residence.feetToChild`) serves both `s312_applies` and `s313_applies`.
  - Search: No candidate construes 'residence of the child' in § 153.313 against 'primary residence of the child' in § 153.312(a). Seidel v. Seidel (10 S.W.3d 365) and Bos v. Smith (556 S.W.3d 293) only cite the sections in passing. Other opinions that mention both phrases (e.g. 4569612, 4471655, 3124921) only …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FA.TerminationOrderAndBestInterest</b> (1) — <code>TxLaw/Rules/FA/TerminationOrderAndBestInterest.lean</code></summary>

- **factorsAndHolley** (FA 263.307): § 263.307(b) lists factors that 'should be considered' without saying they are the only ones or how they weigh. May a court rest best interest on a consideration not listed?
  - Assumed: Yes: the list is not exclusive.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>FI.ConsumerLoanRateBrackets</b> (8) — <code>TxLaw/Rules/FI/ConsumerLoanRateBrackets.lean</code></summary>

- **dailyBracketsOnBalance** (FI 342.201, FI 342.002): § 342.201(e) sets rates on parts 'of the cash advance', while (e-1)(1) applies the daily rate 'to each part of the unpaid principal balance corresponding to the brackets'. Are the brackets applied to the current unpaid balance, filled from the lowest bracket up, and is a fractional cent of interest rounded down?
  - Assumed: The current unpaid balance is split into the brackets from the bottom, each part earns 1/365 of its annual rate per day, and the result is rounded down to the cent (`Sec342_201.e`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **addOnTermAndRounding** (FI 342.201): § 342.201(a) computes add-on interest 'for the full term of the contract' at so much 'per year'. Is the term measured in whole months (twelfths of a year), and is a fractional cent in the maximum rounded down?
  - Assumed: The term is a whole number of months and the maximum is rounded down to the cent (`Sec342_201.a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **feePeriodCount** (FI 342.201): § 342.201(f) bars an administrative fee on refinancing 'more than once in any 180-day period' (365 days with (e) interest). Do two fees fall in one period exactly when they are fewer than 180 (or 365) days apart, so a fee is allowed on the 180th day after the last?
  - Assumed: An N-day period runs from day p to p + N - 1, so a new fee is allowed once N days have passed (`Sec342_201.fAgain`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **aboveTopBracket** (FI 342.201): § 342.201(a) and (e) name no rate for the part of a cash advance above the indexed $2,500 bracket. Does that part earn no interest under (a) or (e), or do (a) and (e) not reach such a loan at all, leaving the lender to (d)?
  - Assumed: The part above the top bracket earns nothing under (a) or (e), and the loan is still within them (`Sec342_201.a`, `Sec342_201.e`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **shortOddPeriod** (FI 342.201, FI 342.001): § 342.201(b)(2) lets a part of a month longer than 15 days before the first installment be counted as a full month. Is a part of 15 days or less ignored, or counted as a fraction of a month, in the (a) add-on computation?
  - Assumed: It is not counted at all (`Sec342_201.b2`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **revisionInForceUntilNext** (FI 341.202): § 341.202(b) says a revised amount 'takes effect on July 1 of the year of its computation' but not when it ends. Does each revised amount govern from that July 1 until the next year's revision takes effect on the following July 1?
  - Assumed: Yes: from January through June the amount computed the year before governs (`Sec341_202.b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **nearestPercentTie** (FI 341.203): § 341.203(a)(2) rounds 'to the nearest whole percent' without a tie rule. Does an exact half percent (e.g. 109.5) round up or down, given that (a)(3) can turn the difference into 10 percent of the bracket?
  - Assumed: Ties round up (`bracketsFor` uses `revised .up`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **percentageReading** (FI 341.203): § 341.203(a)(2) says to compute 'the percentage of change' of the quotient in (a)(1), and (a)(4) multiplies the reference amount by the result. Is that the quotient expressed in percent (an index at 7.234 times the base gives 720 percent), or the literal percentage of change (620 percent, which would put a bracket below its reference amount)?
  - Assumed: The quotient expressed in percent (`Sec341_203.a2`, `revised`); the literal reading is kept as `revisedLiteral`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>FI.DigitalAssetServiceProviders</b> (4) — <code>TxLaw/Rules/FI/DigitalAssetServiceProviders.lean</code></summary>

- **TxLaw.Rules.FI.DigitalAssetServiceProviders.qApplicant** (FI 160.003, FI 160.005): Must an applicant file the § 160.004(d) report when § 160.003 applies the chapter only to license holders of a certain size? Do the size thresholds limit § 160.005(a), whose first sentence makes compliance a condition of obtaining any money transmission license?
  - Assumed: Every provider applying for a new license files it, whatever its size, unless § 160.003(b) excludes it (`applicantMustReport`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.DigitalAssetServiceProviders.qCarry** (FI 160.003, FI 160.005, GV 311.027): Do §§ 160.003 and 160.005, which speak of a license under chapter 151, apply to a license under chapter 152, which replaced it?
  - Assumed: Yes (`applies`), by Gov't Code § 311.027 and the Department's practice.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.DigitalAssetServiceProviders.qOtherFunds** (FI 160.004): § 160.004(b) governs customer funds "not subject to the requirements of Chapter 151". Which funds does that leave out now?
  - Assumed: The model asks (b) of all customer funds (`custodyBreaches`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.FI.DigitalAssetServiceProviders.qHouse** (FI 160.004): In § 160.004(g), is "that amount", which must exceed customer deposits before the provider may withdraw, its own contribution or the combined pot?
  - Assumed: Not decided by the file: `houseWithdrawableByWords` takes the words literally and `houseWithdrawableAsSurplus` the combined pot.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>FI.JudgmentInterest</b> (5) — <code>TxLaw/Rules/FI/JudgmentInterest.lean</code></summary>

- **dayOfRendition** (FI 304.005, FI 304.104, GV 311.014): Section 304.005(a) has postjudgment interest accrue during the period 'beginning on the date the judgment is rendered'. Does interest accrue for the day of rendition itself, or does Government Code § 311.014(a) exclude it as the first day of a period of days?
  - Assumed: It accrues: both the day of rendition and the day of satisfaction count (`s005_a`, `accrualDays`), so the period starts where § 304.104 prejudgment interest ends.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **periodOfExtension** (FI 304.005): Section 304.005(b) says interest does not accrue 'for the period of extension' but does not mark its ends, nor say how overlapping extensions combine. Which days does it remove?
  - Assumed: The days after the brief's old due date through the new due date; a day covered by more than one claimant extension is removed once (`s005_b`, `accrualDays`).
  - Search: No opinion marks the ends of 'the period of extension' or says how overlapping extensions combine. Waste Management v. Texas Disposal (Tex. 2014, op. 2831368) and Phillips v. Bramlett (Tex. 2013, op. 5113852) only mention that § 304.005(b) excludes claimant extensions. The Austin court's 2014 …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **dailyRateAndRounding** (FI 304.002, FI 304.003): Sections 304.002 and 304.003 state yearly rates but not how to compute interest for part of a year or how to round. What day-count year and rounding apply?
  - Assumed: Simple interest on a 365-day year, with fractions of a cent dropped (`interest`).
  - Search: No candidate opinion and no other opinion on disk decides the day-count year (365, 360, leap years) or the rounding for postjudgment interest under §§ 304.002 and 304.003. The candidate opinions are about which rate applies, whether the 2003 amendments apply, and caps; a search of the corpus for …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **c1OnlyInsideBand** (FI 304.003): Section 304.003(c)(1) states no condition of its own, so read alone it also covers a prime rate below 5 or above 15 percent, where (c)(2) or (c)(3) gives another rate. Does (c)(1) apply only to a prime rate that neither (c)(2) nor (c)(3) describes?
  - Assumed: Yes, the specific limbs control: (c)(1) covers a prime rate from 5 to 15 percent (`s003_c1`), so the rate is the prime rate held between 5 and 15 percent (`s003_c`).
  - Search: The quote checks out, and Hooks is a published Supreme Court of Texas opinion. Section 304.003 has not been amended since 2005, before the 2015 opinion. But the court never decided this question. In Part VIII the only dispute was whether the leases' 'maximum rate allowed by law' clause brought in …
  - Wider search: 8 more candidates, a lead not recorded: Law Office of Gonzalez v. Sloan and Hot-Hed v. Safehouse apply 5% under § 304.003(c); neither confronts (c)(1) read alone, and nothing reaches (c)(3).
- **dateOfComputation** (FI 304.003): Section 304.003(c)(1) uses the prime rate 'on the date of computation' without defining that date. Is it the commissioner's determination on the 15th day of the month before the month of rendition under § 304.003(b), or some other date?
  - Assumed: The 15th-day determination under § 304.003(b); the caller supplies that prime figure (`Basis.other`, `rate`).
  - Search: No opinion decides what 'date of computation' means, and none treated it as a disputed point. In Hooks v. Samson (Tex. 2015, op. 2831451) the court quoted § 304.003(b) and used the consumer credit commissioner's rate for the month of rendition (5 percent for December 2008). But the prime rate was …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FI.LicenseFeeLapseTemplate</b> (4) — <code>TxLaw/Rules/FI/LicenseFeeLapseTemplate.lean</code></summary>

- **sixteenthDayWeekend** (FI 342.155, FI 348.507, GV 311.014): When the 16th day after the notice of delinquency is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) move 'the 16th day' of § 342.155 to the next open day, so that a payment on the closed days is 'before the 16th day' and the license expires, if at all, on the next open day?
  - Assumed: Yes: the period (b) extends is the 16 days ending on the 16th day, and `lapseDayWith (·.rollPast c 30)` moves both the payment cutoff and the lapse day; `lapseDay` omits (b) only because `Facts` carries no calendar.
  - Search: The candidates are the same general § 311.014 cases. At most they say § 311.014(b) applies to statutes enacted by the 60th or a later legislature. None reads the § 342.155 / § 348.507 wording 'not paid before the 16th day after' notice. None decides whether the period (b) extends ends on the 16th …
  - Wider search: no further candidate
- **lapseAfterTermEnd** (FI 342.155, FI 342.106, FI 348.5055): When the 16th day after the notice falls after the end of the license term, does the license still end with its term (§ 342.106 / § 348.5055), § 342.155 being able only to shorten it, or does § 342.155 keep it alive until that 16th day?
  - Assumed: It ends on the earlier of the term end and the § 342.155 day (`endsOn`).
  - Search: The packet says no Texas opinion in the CourtListener slice cites § 342.155, § 342.106 or § 348.5055 together. A grep of the opinions directory found none that addresses how the § 342.155 lapse relates to the end of the license term. Stub left.
  - Wider search: no further candidate
- **meaningOfDelinquency** (FI 342.155, FI 348.507, FI 342.154, FI 348.506): What is the 'delinquency of payment' of § 342.155: does a written notice start the 16 days only if given after the § 342.154 / § 348.506 deadline has passed with the fee unpaid, and is a notice given before that deadline of no effect?
  - Assumed: Delinquency means unpaid after the 30th day before expiry, beginning the next day; a notice given earlier, or after payment, does not start the 16 days (`noticeEffective`).
  - Search: The only candidate is Crockett v. DG Auto Sales (Tex. App.—Austin 2026, opinion 11436558). It is a memorandum opinion with no reporter citation. It mentions Finance Code § 348.507 only while listing the pro se plaintiff's claims in a vehicle repossession suit. It does not construe 'delinquency of …
  - Wider search: no further candidate
- **weekendDeadline** (FI 342.154, FI 348.506, GV 311.014): When the 30th day before expiry is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) move the fee deadline, in which direction, and alike under the 342 and 348 wordings?
  - Assumed: No extension under either chapter: `onTime` and `delinquentOn` take the 30th day before expiry as it falls; `onTimeWith` shows the alternatives.
  - Search: None of the candidate opinions mentions Finance Code §§ 342.154 or 348.506. They are Ex parte Reynoso, Edwards Aquifer Auth. v. Chemical Lime, Nesbit v. State, Garza v. TABC, Dorchester Master v. Hunt, Ex parte Vieira, Suretec v. Myrex and Carpinteyro v. Gomez. Each applies Gov't Code § 311.014 to …
  - Wider search: no further candidate

</details>

<details><summary><b>FI.MoneyServices</b> (10) — <code>TxLaw/Rules/FI/MoneyServices.lean</code></summary>

- **TxLaw.Rules.FI.MoneyServices.qCount** (FI 152.407): Are a day's transactions and the day itself separate violations, so that the counts add?
  - Assumed: Yes: transactions plus continuing days (`maxAdminPenalty`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qLocation** (FI 152.003): For an online request, what if the address given and the provider's records point to different states?
  - Assumed: Either one pointing to Texas puts the person in this state.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qUnderReserved** (FI 152.003): Is a pegged, redeemable stablecoin that is not in fact fully backed money?
  - Assumed: No: § 152.003(19)(B) says "is fully backed" (`isMoney`). The Department says it stays within the Act (`isMoneyAsDepartment`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qServices** (FI 152.003): Chapter 152 does not define "money transmission services". What makes receiving money one of them?
  - Assumed: A reciprocal promise to make money or monetary value available at a later time or a different location (the Department, from former § 151.301(b)(4)).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qOtherTokens** (FI 152.003, GV 311.005): "Includes" is a term of enlargement. Can a token that is not the described stablecoin, such as bitcoin, be a "claim that can be converted into currency" through an informal payment system, and so money?
  - Assumed: No (`isMoney`); the Department says it is not a claim (memorandum 1037).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.FI.MoneyServices.qCapBase** (FI 152.356): Are the percentage limits of § 152.356(b) taken of everything listed as permissible, or only of what counts after the limits?
  - Assumed: Of everything permissible before the percentage limits (`Portfolio.base`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qForwardingWeekend** (FI 152.302, GV 311.014, FI 1.002): If the 10th day after money is received is a Saturday, Sunday or legal holiday, does forwarding or committing it on the next business day still excuse a refund under § 152.302(b)(1)-(2)?
  - Assumed: Yes: the ten days are a period under Gov't Code § 311.014(b) (`refundOwed`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.FI.MoneyServices.qPostal** (FI 152.004): § 152.004(5) exempts only money transmission services by the Postal Service or its agent. Is the Postal Service also an instrumentality of the United States under (4), so that it is exempt for a currency exchange too?
  - Assumed: No: (5) governs the Postal Service (`excusedExchange`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.FI.MoneyServices.qStoredValue** (FI 152.003): Is a redeemable stablecoin "stored value" (§ 152.003(34): a claim against the issuer evidenced by an electronic record), so that selling it, even for bitcoin, is money transmission under § 152.003(22)(A)(ii)?
  - Assumed: Left to the facts: `sellsStoredValue` is the caller's to set, and the cases here treat a stablecoin as money (§ 152.003(19)), not as stored value.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **TxLaw.Rules.FI.MoneyServices.qRefund** (FI 152.302): § 152.302(b)(3) excuses a refund when an agreement sets forwarding after the 10th day, and (c) says money "not yet been forwarded in accordance with the terms of an agreement" under (b)(3) is refunded under the other provisions. Is the refund owed before the agreed day?
  - Assumed: Yes, if the money had not been forwarded when the request arrived; forwarding it afterwards does not take the refund away (`refundOwed`). `refundOwedIfCMeansDefault` computes the other reading, that (c) reaches only a licensee that has missed the agreed day.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>FI.PawnServiceCharges</b> (4) — <code>TxLaw/Rules/FI/PawnServiceCharges.lean</code></summary>

- **bracketsGraduated** (FI 371.159): Does § 371.159(c) apply one rate to the whole amount financed (so the ceiling falls as the amount crosses each bracket), or 20%, 15%, 2-1/2% and 1% to the successive parts of it?
  - Assumed: One rate to the whole amount, as 'of the total amount financed' says (`ceiling1000`), not the graduated `graduated1000`.
  - Search: The packet lists no Texas opinion in the corpus that cites FI § 371.159. A grep of all 3,103 opinions found no case that construes the § 371.159(c) rate brackets. The only Pawnshop Act cases on disk (9857637, and the Igal opinions 2337589/2834302/894927/9755828) deal with § 371.167 replacement of …
  - Wider search: no further candidate
- **weekendExtendsWindow** (FI 371.169, FI 371.157, FI 1.002, GV 311.014): Does GV § 311.014(b), applied by FI § 1.002, carry the § 371.169(b)-(c) '30th day after the original maturity date', and the holding period of (a) ('at least 30 days'), to the next business day, or does the § 371.157(10)(B) ticket statement 'on the 31st day' expressly provide otherwise?
  - Assumed: § 311.014(b) applies to all three (`windowEnd`); the ticket's day is then early when the 30th day is a Saturday, Sunday or legal holiday.
  - Search: The candidates (Ex parte Reynoso 1587799, Nesbit v. State, Garza v. TABC, Edwards Aquifer Auth. v. Chemical Lime, Dorchester v. Hunt, Ex parte Vieira, Carpinteyro v. Gomez) apply GV § 311.014 to other statutes: habeas filing deadlines, probation terms, and EAA filing dates. None addresses FI § …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **financePeriod** (FI 371.159, FI 371.161, GV 311.026): Is the 'finance period' of § 371.159(d) the contracted term, or also the shorter time actually elapsed when the pledgor redeems early under § 371.161?
  - Assumed: The contracted term (`chargeOK`), so an early redemption is governed by § 371.161 alone (`due30`), as GV § 311.026(a) harmonization and § 311.021(2) suggest.
  - Search: The candidates (Lomax 2100862/9717062, Butler 9679729/1766632, Bays, Reata, Harper, Memorial Hermann, In re Lee, West Oaks, Argonaut, Williams) cite only GV § 311.026 on general-versus-specific conflicts or in pari materia, in unrelated criminal and civil settings. None construes the 'finance …
  - Wider search: no further candidate
- **originalAfterExtension** (FI 371.169, FI 371.160): After the maturity date is changed by written agreement under § 371.160(b), do the 30 days of § 371.169(b)-(c) run from the date first set or from the new date?
  - Assumed: From the maturity date passed to `c169`, `a169` and `due30`; read literally, the date first set (`Extension.original`).
  - Search: The packet lists no Texas opinion in the corpus that cites FI §§ 371.160 or 371.169, and a full grep of the opinions directory found none that addresses maturity extensions or the 30-day forfeiture window. The stub is left as it was.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>FI.UsuryCeilings</b> (7) — <code>TxLaw/Rules/FI/UsuryCeilings.lean</code></summary>

- **businessFloor** (FI 303.009): Does § 303.009(c)'s 28-percent 'limitation on the ceilings' for business credit replace only (b)'s 24-percent maximum, so that (a)'s 18-percent minimum still applies to business credit?
  - Assumed: Yes: (c) replaces only (b); (a)'s 18-percent floor applies to business credit (`s303_009c`, `s303_009`).
  - Search: No opinion decides whether the 18% floor of § 303.009(a) applies to business credit under (c). American Pearl Group (Tex. 2025) says only that the maximum rate for that dispute was 28% under (c). All Seasons describes the 18/24/28 scheme in a footnote, which is dicta. The other candidates involve …
  - Wider search: 4 more candidates, a lead not recorded: Bair Chase applies the 18% floor of § 303.009(a) to an apparently commercial loan; Red Dot relies on it; Leteff states it as background. None confronts whether (c) displaces the floor.
- **legalInterestComputation** (FI 302.002): Under § 302.002, does legal interest 'beginning on the 30th day after the date on which the amount is due' accrue for the 30th day itself, and is 'six percent a year' simple interest on a 365-day year?
  - Assumed: Yes to both: day 30 is the first day of interest, simple interest on a 365-day year, fractions of a cent dropped (`accrualDays`, `legalInterest`).
  - Search: Opinions applying § 302.002 (Aquila Southwest, Protective Life v. Russell, Strasburger, and others) restate that interest begins 'on the 30th day'. None decides whether day 30 itself earns interest, and none decides simple versus compound interest or a 365-day year. Aquila's statement that interest …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichWeeklyCeilingsAveraged** (FI 303.005, FI 303.008, FI 303.009): Are the 'weekly ceilings' averaged under §§ 303.005(b) and 303.008(b) the ones after § 303.009's limits (per § 303.009(f)), and the ones for the same kind of credit as the contract, rather than the raw § 303.003(a) rates averaged and then limited?
  - Assumed: Limited first, then averaged, using the weekly ceilings for the contract's kind of credit (`averaged`), not `averagedThenLimited`.
  - Search: No opinion addresses whether the weekly ceilings are limited before or after averaging, or which kind of credit's ceilings are averaged. The candidates only cite § 303.009 for the 18% minimum or the 28% business maximum.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **averageRounding** (FI 303.005, FI 303.008): When §§ 303.005(b) and 303.008(b) compute a monthly, quarterly or annualized ceiling by 'averaging all of the weekly ceilings', how is a result that is not a whole number of basis points rounded?
  - Assumed: A fraction of a basis point is dropped (`mean`).
  - Search: No opinion addresses rounding of the averaged monthly, quarterly or annualized ceilings under §§ 303.005(b) and 303.008(b). The only candidate, Game Systems, does not reach it.
  - Wider search: no further candidate
- **businessCardOverlap** (FI 303.009): When credit is both for a business purpose under § 303.009(c) and on a card account or retail charge agreement without a merchant discount under § 303.009(d), which subsection fixes the ceiling?
  - Assumed: (d) governs: 21 percent (`s303_009`).
  - Search: No opinion addresses credit that is both business credit under (c) and a card or retail charge account under (d).
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **dFixedOrCap** (FI 303.009, GV 311.026): For the card accounts and retail charge agreements in § 303.009(d), is 'the ceiling is 21 percent' a fixed ceiling, or a 21-percent maximum laid over (a), so that a computed rate below 18 percent gives 18 rather than 21?
  - Assumed: A fixed 21 percent whenever (d) applies (`s303_009`), not a cap over (a)-(c) (`s303_009dAsCap`).
  - Search: The candidates are Government Code § 311.026 cases unrelated to usury. Patten v. Maryland Bank discusses § 303.009(d) but decides federal preemption, and it read the pre-2005/2011 text of (d), which was worded as a condition. No opinion decides whether the 21% in (d) is fixed or a cap.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **halfwayRounding** (FI 303.003): Under § 303.003(a)(2), when twice the auction rate is exactly half-way between two quarter points, is it rounded up or down to the 'nearest one-quarter of one percent'?
  - Assumed: Rounded up (`s303_003a2`), not down (`s303_003a2Down`).
  - Search: No opinion decides how a result exactly half-way between quarter points is rounded under § 303.003(a)(2). The two candidates, McCray v. Hoag and Peevy v. Butler, mention rate-ceiling exhibits or cite the section only in passing.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.ComputationOfTime</b> (1) — <code>TxLaw/Rules/GV/ComputationOfTime.lean</code></summary>

- **weeksCountedAsDays** (GV 311.014, GV 311.005): § 311.014 has no rule for periods of weeks. Is a period of weeks counted under § 311.014(a) as a period of days, through § 311.005(10) ("seven consecutive days")?
  - Assumed: Yes: n weeks are counted under (a) as 7 * n days (`weeksEnd`).
  - Search: No relevant opinion. None of the candidates, and no opinion found by searching the whole opinions directory for § 311.005(10) or "seven consecutive days", decides whether a period of weeks is counted under § 311.014(a) as 7n days. The hits either quote the definition without applying it (Persimmon …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.FortyYearMaturityTemplate</b> (3) — <code>TxLaw/Rules/GV/FortyYearMaturityTemplate.lean</code></summary>

- **waterContractStart** (SD 6915.105): From what day is the 40-year limit on a district water contract in § 6915.105 counted: the day it is signed or the day its term begins?
  - Assumed: The day its term begins (`WaterContract.effective`, used by `s6915_105`).
  - Search: No opinion in the corpus cites Spec. Dist. Code § 6915.105 (the packet says so, and a grep confirmed it). No court has said from what day a district water contract's 40-year limit is counted.
  - Wider search: no further candidate
- **whatIsItsDate** (GV 1473.006, GV 1432.008): In 'must mature not later than 40 years after its date', is a bond's 'date' the date it bears (its dated date) or its date of issue or delivery?
  - Assumed: The date the bond bears (`Bond.dated`, used by `afterItsDate`).
  - Search: No opinion in the corpus cites Gov't Code § 1473.006 or § 1432.008 (the packet says so, and a grep of all 3,103 opinions for those section numbers and for 'years after its date' and 'mature not later than' found nothing). No court has said whether a bond's 'date' is the date it bears or its date of …
  - Wider search: no further candidate
- **weekendExtension** (GV 1473.006, SD 3851.155, GV 311.014): Does § 311.014(b), which extends a period whose last day is a Saturday, Sunday or legal holiday, extend a 40-year bond maturity limit?
  - Assumed: No: the limit ends on the anniversary whatever day it falls on (`s1473_006`, not `s1473_006Extended`).
  - Search: Every candidate cites § 311.014 only for unrelated periods. Nesbit (227 S.W.3d 64) is about the end of community supervision. Ex parte Reynoso (257 S.W.3d 715) is about a habeas filing deadline, and Vieira (2023) about criminal limitations. Garza, Dorchester and Danesh concern appellate or …
  - Wider search: no further candidate

</details>

<details><summary><b>GV.HandgunLicenseEligibility</b> (4) — <code>TxLaw/Rules/GV/HandgunLicenseEligibility.lean</code></summary>

- **informationOrIndictment** (GV 411.172): In § 411.172(a)(4), does 'under an information or indictment' qualify only 'a felony', or also the Class A and B misdemeanor and § 42.01 charges listed before it?
  - Assumed: Only 'a felony' (`a4`), not the whole list (`a4AllByInformation`).
  - Search: No candidate decides whether 'under an information or indictment' in § 411.172(a)(4) qualifies only 'a felony'. The phrase shows up only where Loeb (149 S.W.3d 741; opinions 1792015/9683960) quotes subsection (a) in full. Tune, McLendon, Randle, LaFleur, Swierski, Satterfield, Cuellar and Roman all …
  - Wider search: 8 more candidates, a lead not recorded: DPS v. Manwell quotes like wording from a different section (411.187(a)(1)); point not at issue.
- **equivalentOffense** (GV 411.172): What is a 'Class A or Class B misdemeanor or equivalent offense' in § 411.172(a)(4), (5) and (8), beyond what (b)(2) makes a Class A misdemeanor?
  - Assumed: Exactly the non-felonies for which jail is a possible punishment, (b)(2) (`classAB`).
  - Search: No opinion construes 'or equivalent offense' beyond (b)(2). Hukill, 141 S.W.3d 747 (Tex. App.—El Paso 2004; opinion 2901303), holds only that reckless driving, a misdemeanor punishable by jail, is a Class A misdemeanor under (b)(2) for (a)(8), whatever the convicting court called it. That fits …
  - Wider search: 6 more candidates, a lead not recorded: DPS v. Rodriguez applies (b)(2) and says nothing beyond it.
- **certificateScope** (GV 411.172): Is a person 'diagnosed by a licensed physician ... to be incompetent to manage the person's own affairs' under § 411.172(d)(3) a person diagnosed with a 'psychiatric disorder or condition described by Subsection (d)', so that a psychiatrist's certificate under (f) overcomes that ground?
  - Assumed: No: (f) overcomes only the disorder grounds of (d)(1)-(2), never (d)(3) (`f`, `d`).
  - Search: No opinion decides whether an (f) certificate overcomes the (d)(3) incompetence ground. Randolph (Tex. App.—Fort Worth 2014; opinions 3090956/3095596) is a memorandum opinion under Tex. R. App. P. 47.4. Its discussion of (d) and (f) only describes the parties' arguments, and it decides the case on …
  - Wider search: no further candidate
- **windowEndpoints** (GV 411.172, GV 411.1711, GV 311.014): Do § 311.014(a) (first day excluded, in 'a period of days') and (c) (same numerical day, or the last day of a shorter month, when 'a number of months' is counted forward) govern the periods of years counted backward from the application date in § 411.172(a)(8), (a)(13), (c) and (e)(3)-(4) and in § 411.1711?
  - Assumed: Yes, by analogy: the application day is excluded, the same calendar day n years earlier is included, and February 29 counts back to February 28 in a year without one (`minusYears`, `inWindow`).
  - Search: No opinion applies § 311.014 to the backward-counted year windows of § 411.172(a)(8), (a)(13), (c), (e)(3)-(4) or § 411.1711. Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007; opinions 1753542/9677841/9677842), construes § 311.014 only to find when a term of community supervision ends. That is …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.JuryServiceQualificationsAndPay</b> (3) — <code>TxLaw/Rules/GV/JuryServiceQualificationsAndPay.lean</code></summary>

- **a6ServiceClauseAttachment** (GV 62.106): In § 62.106(a)(6), does the final clause 'and the person has served as a petit juror in the county during the 24-month period preceding' the appearance date join the population test (so service is required for the exemption), or the 'unless' clause (so it narrows only the long-plan carve-out)?
  - Assumed: It joins the population test: (a)(6) requires a county of at least 200,000, no long plan, and service within 24 months (`s106a6`).
  - Search: No Texas court opinion on disk decides which part of § 62.106(a)(6) the final clause on 24-month prior service attaches to. The candidates address other exemptions: over 65 (Weaver), the student exemption (Wamsley), child care (Lopez, Kendrick Johnson, Daniels), or the defendant's presence during …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **exhaustionPlanPeriod** (GV 62.106, GV 62.011): Under § 62.106(a)(6), does a § 62.011 jury plan that uses one record of names until it is exhausted (§ 62.011(b)(5), first option) have a 'period authorized under Section 62.011(b)(5)' that 'exceeds two years'?
  - Assumed: No: only a plan stating a period longer than 24 months is excepted (`longPlan`).
  - Search: No Texas court opinion on disk construes the § 62.106(a)(6) phrase 'period authorized under Section 62.011(b)(5) exceeds two years' or a plan that uses one record until it is exhausted. A search of the corpus for '62.011(b)(5)', '62.106(a)(6)', 'exhausted' and '24-month period' found only Attorney …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **sixDayLimitCombined** (GV 62.102, GV 62.103): Under § 62.102(a)(10), are days served in the county court (preceding three months) and days served in the district court (preceding six months) counted separately, or added toward the six-day limit?
  - Assumed: Counted separately (`s102a10`), not added (`s102a10Combined`).
  - Search: No opinion on disk decides whether county-court and district-court days are added toward the six-day limit of § 62.102(a)(10). Mayo (CCA 1999, 2278323) and Mayo (Tex. App. 1998, 1572908) only quote the old § 62.102(6) while deciding county citizenship. Kirkland (Tex. App. 1990, 2381422) declined to …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.OpenMeetingsNotice</b> (6) — <code>TxLaw/Rules/GV/OpenMeetingsNotice.lean</code></summary>

- **whatIsABusinessDay** (GV 551.043, GV 552.0031, GV 662.003): Chapter 551 does not define "business day" for § 551.043(a). Is it every day but Saturday, Sunday and a legal holiday, or are other state holidays (as § 552.0031 provides for chapter 552) also excluded?
  - Assumed: The ordinary sense: not a Saturday, Sunday or holiday, with the holiday calendar left as an input (`businessDay`).
  - Search: No opinion decides this. § 551.043(a) has said "three business days" only since H.B. 1522 took effect on 2025-09-01; before that it said 72 hours. § 552.0031 was amended in 2023. Every candidate (Garza v. TABC, Mendez, United National v. AMJ and others) is about computing time in general or about …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **priorAgendaOnlyForSupplemental** (GV 551.045): Does § 551.045(a-1)(2), "an agenda item listed on a notice of the meeting before the supplemental notice was posted", apply only where the notice under (a) is a supplemental notice, or also to items on an earlier notice of a meeting noticed by a stand-alone emergency notice?
  - Assumed: Only to a supplemental notice (`a_1_2`).
  - Search: No opinion decides this. § 551.045(a-1)(2) dates from S.B. 494, effective 2019-09-01. No candidate construes it. Glawson (2022), the only candidate after 2019, does not reach (a-1). The rest predate the subsection or are Attorney General opinions.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **listedKindsNeedNoShowing** (GV 551.045, GV 311.005): Under § 551.045(b)(2), is an event of a kind listed in (A)-(D) (for example a flood) a reasonably unforeseeable situation without a separate showing that it was reasonably unforeseeable?
  - Assumed: Yes, by § 311.005(13) (`b2`), not the narrow reading in which the list only illustrates (`b2Narrow`).
  - Search: No opinion decides this. The list in § 551.045(b)(2)(A)-(D) entered through the 2007 amendments. The candidates are general § 311.005 cases (Grunsfeld, Entergy v. Summers, City of LaPorte v. Barfield and others) that never construe § 551.045(b)(2). Piazza (1995) and Markowski (1997) applied the …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **onlyIfIsTheWholeTest** (GV 551.045): § 551.045(b) says an emergency or urgent public necessity exists "only if" immediate action is required because of (b)(1) or (b)(2). Is meeting that condition enough for an emergency under (a), or may something further be required?
  - Assumed: It is enough: `b` is used as the whole test of an emergency in `a`.
  - Search: No opinion decides it. Piazza v. City of Granger, 909 S.W.2d 529, 533 n.3 (Tex. App.—Austin 1995, no writ), says in a footnote, under former art. 6252-17 § 3A(h), that action is void if no emergency in fact existed. That is dicta about the old text and does not say whether anything beyond (b) is …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **relatedMatterNeedsIdentifiedEmergency** (GV 551.045): Under § 551.045(a-1)(1), may a body take up a matter directly related to the emergency when the notice does not identify the emergency as (c) requires?
  - Assumed: No: a matter qualifies only if the notice meets (c) (`a_1_1`).
  - Search: No opinion decides this. § 551.045(a-1) was added by S.B. 494, effective 2019-09-01, and every candidate except Glawson predates it: Piazza 1995, Markowski 1997, and Terrell, decided 2019-01-09. Glawson v. Polk County Bail Bond Board (Beaumont 2022) notes only the one-hour rule and does not …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **isPostingDayCounted** (GV 551.043, GV 311.014): Under § 551.043(a), "for at least three business days before the scheduled date of the meeting", is the day the notice is posted one of the three?
  - Assumed: No: the business days strictly between posting and the meeting are counted (`aTime`), not the reading that counts a business-day posting day (`aTimeCountingPostingDay`).
  - Search: No opinion decides this. The 'three business days before the scheduled date' wording dates from the 2025-09-01 amendment (H.B. 1522), and every candidate is older. Some candidates are about § 311.014 or general day-counting (Nesbit, Ex parte Reynoso, Edwards Aquifer Auth. v. Chemical Lime, Two …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.PersonalInformationExceptions</b> (6) — <code>TxLaw/Rules/GV/PersonalInformationExceptions.lean</code></summary>

- **survivingSpouseOfMarshal** (TX 25.025): Tax Code § 25.025(a)(9) covers a family member, which includes a surviving spouse ((a-1)(1)), of 'a marshal of the United States Marshals Service', without the words 'current or former'. Is the surviving spouse of a marshal who has died covered, and must the marshal have held office at death?
  - Assumed: Covered, however the marshal left office.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **whoIsTheJudiciary** (GV 552.003, GV 552.117, GV 552.024): Which court, clerk's-office and judicial-agency employees are in 'the judiciary' that § 552.003(1)(B)(i) leaves out of 'governmental body', so that § 552.117(a)(1) and § 552.024 do not reach them?
  - Assumed: Judges and judges' staff only.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **electionDate** (GV 552.024, GV 552.117): Which day's election governs a pending request: the day the request is received, the day of the response, or some other?
  - Assumed: The caller passes the day; the cases use the day of the request.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **formerMarshal** (GV 552.117): In § 552.117(a)(15), do the words 'current or former' reach a marshal or a United States attorney, or only the judges they stand next to?
  - Assumed: They reach them: the position is read at any time.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **paragraphOneWithout024** (GV 552.117, GV 552.024, GV 552.1175): For a public employee to whom § 552.1175 applies and whom § 552.117(a)(2)-(27) does not list, does (a)(1) except the information with no election, since § 552.024 does not apply to that person, or is § 552.1175(b)'s choice the only route?
  - Assumed: The words: (a)(1) excepts, nothing being otherwise provided.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **ordersOrDecisions** (GV 552.137): In § 552.137(c)(5), does 'or receiving orders or decisions from a governmental body' stand alone, or only in connection with a license application?
  - Assumed: It stands alone.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.PrevailingWage</b> (1) — <code>TxLaw/Rules/GV/PrevailingWage.lean</code></summary>

- **directEmployeesCovered** (GV 2258.021): Does § 2258.021(a) reach a worker whom the state or a political subdivision employs directly, or only the contractors' and subcontractors' employees that (c) names?
  - Assumed: Direct employees are covered: (a) says "by or on behalf of", and (c) says "if", not "only if". Clark v. Rodriguez, No. 25-0182 (Tex. Dec. 4, 2026), describes the protection by (c), but no direct employee was before it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.PromptPaymentAct</b> (8) — <code>TxLaw/Rules/GV/PromptPaymentAct.lean</code></summary>

- **accrualDayCount** (GV 2251.025, GV 311.014): Under § 2251.025(a) interest 'begins to accrue ... on the date the payment becomes overdue'. Does a payment mailed on the overdue day itself owe a day's interest, i.e. is the overdue day counted?
  - Assumed: No: days are counted as under § 311.014(a), first day excluded (`S025.days` = stop day minus overdue day), so a payment sent on the overdue day accrues nothing.
  - Search: Pelco v. Chambers County (495 S.W.3d 514) and County of Galveston v. Triple B (498 S.W.3d 176) only quote § 2251.025(a). Neither decides whether the overdue day itself accrues interest. The other candidates are § 311.014 cases outside the Act.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **subcontractorStop** (GV 2251.025, GV 2251.028): § 2251.025(c)-(e) name when interest stops for a governmental entity, a vendor, and a state agency, but not a subcontractor. When does interest a subcontractor owes under § 2251.028 stop accruing: when it mails or electronically transmits the payment, or when the payee receives it?
  - Assumed: When the subcontractor mails or electronically transmits the payment, as for a vendor under § 2251.025(c) (`S025.stopChosen`).
  - Search: No opinion decides when interest owed by a subcontractor under § 2251.028 stops accruing. The candidates concern immunity, bona fide disputes, or the existence of a payment obligation.
  - Wider search: 7 more candidates, read in excerpts, none found to decide it
- **b1OrC** (GV 2251.021, GV 311.025, GV 311.026): When a state agency owes on a contract for legal services described by § 402.0212 executed between July 1, 1986 and September 1, 1987, and receives the invoice on or after September 1, 2019, is the payment overdue on the 46th day after the invoice is received (§ 2251.021(b-1)) or on the 46th day after the later of the events in (a)(1)-(3) (§ 2251.021(c))?
  - Assumed: (b-1) governs (`S021.overdue`), as the later enactment (§ 311.025(a)) and the special provision (§ 311.026).
  - Search: No opinion addresses how § 2251.021(b-1), added in 2019, overlaps with (c). The candidates are general statutory-construction cases on §§ 311.025/311.026 and do not involve the Prompt Payment Act.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **renewalReach** (GV 2251.021): Under § 2251.021(d), does the renewal, amendment, or extension of a contract executed on or before September 1, 1993 change the overdue rule only for payments under the renewed contract, or also for payments whose obligation arose under the original contract before the renewal?
  - Assumed: The renewal given as `renewed` is the one in effect when the payment's obligation arose; `S021.d` treats it as the execution date for that payment, so only payments under the renewed contract use the renewal date.
  - Search: No opinion construes § 2251.021(d) on renewals, amendments or extensions. Triple B, CDM Smith, Pepper Lawson, Westwood, Pelco and Clear Creek only cite § 2251.021(a) or deal with immunity.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **discountInterestStart** (GV 2251.030, GV 2251.025, GV 311.026): When a governmental entity takes an early payment discount after the discount period, does interest on the unpaid balance run from the date the discount offer expires (§ 2251.030(c)) even when that is before the payment becomes overdue under § 2251.021 (§ 2251.025(a))?
  - Assumed: Yes: § 2251.030(c) controls as the special provision (`S030.balanceInterest`), at the § 2251.025(b) rate.
  - Search: No opinion construes § 2251.030(c) or how it relates to § 2251.025(a). The candidates are general special-versus-general statute cases (§ 311.026) unrelated to the Act.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **eleventhDayExtended** (GV 2251.022, GV 2251.023, GV 311.014, GV 311.026): When the 10th day to pay under § 2251.022(a) or § 2251.023(a) falls on a Saturday, Sunday, or legal holiday and § 311.014(b) extends it, is a share paid on the extended day overdue under § 2251.022(b) or § 2251.023(b) because it is on or after the 11th day?
  - Assumed: Yes: the 11th day is not extended (`S022.b`, `S023.b`); the harmonized reading `bHarmonized` is not used.
  - Search: No opinion applies § 311.014(b) to the 10th and 11th day of §§ 2251.022–.023. Billy Smith v. Hutchison cites § 2251.022 only for the 'appropriate share' obligation. The other candidates are general computation-of-time cases.
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **b1EffectiveDate** (GV 2251.021, GV 311.022, GV 311.031): § 2251.021(b-1) took effect September 1, 2019. Does it govern every payment for which the state agency receives the invoice on or after that day, including one under a legal services contract executed earlier, or only payments under contracts executed on or after that day?
  - Assumed: Every invoice received on or after September 1, 2019, whenever the contract was executed; no invoice received before it (`S021.b1InForce`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **interestMethod** (GV 2251.025): § 2251.025(b) states a rate but not its period or method. Is it a simple annual rate, on a 365-day year, and how are fractions of a cent rounded?
  - Assumed: A simple annual rate on a 365-day year, rounded down to the cent (`S025.interest`), not a 360-day year (`S025.interest360`).
  - Search: No opinion decides whether the § 2251.025(b) rate is simple or annual, which day count it uses, or how to round. Mid-South Pavers only notes rates the parties did not dispute. Pepper Lawson (Tex. 2023) mentions the rate formula only on immunity waiver.
  - Wider search: no further candidate

</details>

<details><summary><b>GV.PublicInformationDeadlines</b> (5) — <code>TxLaw/Rules/GV/PublicInformationDeadlines.lean</code></summary>

- **withinTenBusinessDays** (GV 552.221): In § 552.221(d), does "within 10 business days after the date the information is requested" mean the same as "not later than the 10th business day after", the words of § 552.221(f) and (g)?
  - Assumed: Yes: `S221.d` uses `notLaterThan` with 10, so production on the 10th business day after is within the period.
  - Search: Olibas v. Gomez (El Paso 2007) says ten business days from Jan. 21 'was February 4', which treats the 10th business day as inside the period. But that point was not necessary to the decision. The holding was only that a suit filed Feb. 3 (the 9th business day) was premature, and that is true under …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **deemedReceiptConditions** (GV 552.301): Under § 552.301(a-1), when the request came by mail but was not properly addressed or bears no postmark, is there any deemed date of receipt?
  - Assumed: No: (a-1) applies only when the date is not provable, the request came by US mail, was properly addressed and has a postmark (`S301.a1`); otherwise the actual date governs (`S301.received`).
  - Search: No opinion in the corpus construes § 552.301(a-1). It is cited only in the AG handbook attached to 15th COA briefs (11130608/9), which is not an opinion. The packet candidates (City of Dallas v. Abbott, Paxton v. City of Dallas, A&T Consultants, City of Garland, etc.) cite § 552.301 for other …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **efileExcludesMailRule** (GV 552.308, GV 552.3031): What does "Except as provided by Section 552.3031" in § 552.308(a) and (b) take out of the mail and interagency-mail rules?
  - Assumed: The whole of (a) and (b) for any document § 552.3031 requires to be filed electronically (`mustEfile` in `S308.a`, `S308.b`).
  - Search: § 552.3031 was added in 2023. The only files citing it are 15th Court of Appeals briefs and appendices (11126154, 11130608, 11130609), not opinions. No court has construed the 'Except as provided by Section 552.3031' clause of § 552.308. City of Dallas v. Abbott (dissent) mentions mailing under § …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **sixtyDayExtension** (GV 552.221, GV 311.014, GV 311.002, GV 662.021): Is the 60-day period of § 552.221(e) extended under § 311.014(b) when its last day is a Saturday, Sunday or legal holiday, and which days count as legal holidays?
  - Assumed: Yes, by § 311.002 (`S221.last60` rolls the 60th day past closed days); the legal holidays are an input (`Holidays`), guided by § 662.021.
  - Search: No opinion in the corpus applies § 311.014 to the 60-day withdrawal period of § 552.221(e). The candidates (Nesbit, Ex parte Reynoso, Garza v. TABC, Edwards Aquifer Auth. v. Chemical Lime) apply § 311.014 to other statutes. Only the AG handbook appendix (11130608/9), not an opinion, cites § …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **fVersusG** (GV 552.301, GV 311.026): When both § 552.301(f) (must release, may not ask) and (g) (may ask for another decision) apply to the same information, may the body ask for a decision?
  - Assumed: Yes: (g) governs, as the more specific provision (§ 311.026(b)) or as a carve-out from (f) (§ 311.026(a)) (`S301.mayAsk`).
  - Search: No opinion addresses how § 552.301(f) and (g) interact. San Jacinto River Auth. v. Paxton (Austin 2019, 4432591) quotes (f) only as background to a § 552.324 jurisdiction holding. It is listed in the packet as unpublished-status unknown with no reporter citation, and it does not touch (g). The …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>GV.StateLongevityPay</b> (8) — <code>TxLaw/Rules/GV/StateLongevityPay.lean</code></summary>

- **schoolRouteIsAdditional** (GV 659.043): Is § 659.043(b) an added route past (a)(2) for Texas School for the Blind and Visually Impaired and Texas School for the Deaf employees, so that one who meets (a)(2) itself is entitled even without full-time paid status on the first scheduled workday, or does (b)'s test replace (a)(2) for them?
  - Assumed: An added route: (a)(2) or (b) suffices, and (a)(1) and (a)(3) still apply (`s043`).
  - Search: The only candidate is Attorney General opinion 3898333 (1996). It mentions the full-time requirement of § 659.043 only in passing and does not discuss subsection (b). No court opinion in the corpus construes § 659.043(b).
  - Wider search: no further candidate
- **amountStopsAt42Years** (GV 659.044): Does monthly longevity pay keep rising by $20 every two years after 42 years of lifetime service credit under § 659.044(a), or does it stop at the last increase year listed in (b) and (c), the 42nd?
  - Assumed: It stops at the 42nd year, $420 a month: (b)-(c) are read as the exhaustive list of increases (`s044b`, `amount`).
  - Search: The only candidate, opinion 3898333, is a 1996 Texas Attorney General opinion, and those never count. It only paraphrases the old 10th/15th/20th/25th-year steps in a footnote. No court opinion in the corpus construes § 659.044.
  - Wider search: no further candidate
- **fRetireeMustMeet043** (GV 659.043, GV 659.044): Must a § 659.044(f) employee (retired before June 1, 2005, returned before September 1, 2005) still meet § 659.043(a) each month to receive the frozen amount?
  - Assumed: Yes: (f) fixes the amount but § 659.043 still governs entitlement (`entitled`).
  - Search: The only candidate is Attorney General opinion 3898333 (1996), which predates § 659.044(f) (added for pre-2005 retirees) and does not address it. No court opinion in the corpus construes the interplay of §§ 659.043 and 659.044(f).
  - Wider search: no further candidate
- **f2NeedsPositiveMaximum** (GV 659.046, GV 659.303): Under § 659.046(f)(2), is a Texas Juvenile Justice Department employee whom the department may pay no hazardous duty pay under § 659.303 'receiving the maximum amount', so that the hazardous duty period is excluded from credit?
  - Assumed: No: (f)(2) requires a positive maximum that is being received (`s046f`).
  - Search: The packet lists no candidate opinions. A grep of all 3,103 opinions for 659.04x, 659.303 and "longevity pay" finds only Attorney General opinion 3898333 and court opinions on county or school-district pay (1795089, 2845691, 2845692, 2862678), none of which construe § 659.046(f).
  - Wider search: no further candidate
- **eCountsWholeYears** (GV 659.044): Under § 659.044(e)(1) and (e)(2), are the '$4 for each year' and '$7 for each year' counted in completed whole years only, or is a partial year prorated?
  - Assumed: Completed whole years only (`hazardYears`, `s044e1`).
  - Search: The only candidate is Attorney General opinion 3898333 (1996), which does not address § 659.044(e). No court opinion in the corpus decides whether partial years are prorated.
  - Wider search: no further candidate
- **e2BNegativeDifference** (GV 659.044): Under § 659.044(e)(2)(B), when the amount paid by the department under (ii) exceeds $7 for each hazardous year under (i), is the 'difference' zero, or the absolute difference?
  - Assumed: Zero: the negative difference is truncated (`s044e2B`, Nat subtraction).
  - Search: The only candidate is Attorney General opinion 3898333 (1996), which predates § 659.044(e) and does not address it. No court opinion in the corpus cites § 659.044(e)(2)(B).
  - Wider search: no further candidate
- **e2BiiIsMonthlyPay** (GV 659.044, GV 659.303): In § 659.044(e)(2)(B)(ii), is 'the amount paid by the department for each year served in a hazardous duty position' the per-year rate times the years, i.e. the monthly hazardous duty pay the employee receives, or the per-year rate alone?
  - Assumed: The per-year amount times the years, aggregated like (i) and (e)(2)(A), which equals the monthly hazardous duty pay `hdpReceived` (`s044e2B`).
  - Search: The only candidate is Attorney General opinion 3898333 (1996), which does not address § 659.044(e)(2)(B)(ii) or § 659.303. No court opinion in the corpus construes either section.
  - Wider search: no further candidate
- **lateStartMonth** (GV 659.046, GV 659.047): Under § 659.046(a) and (d), does an employee who begins work after the first workday of a month accrue any lifetime service credit for that month (whole or partial)?
  - Assumed: No: credit is counted in whole calendar months and a month begun after the first workday earns none (`s046d`, `s046c`).
  - Search: The packet lists no candidate opinions. A grep of the corpus finds no court opinion construing § 659.046(a), § 659.046(d) or § 659.047. The Tarrant County v. Van Sickle opinions mention longevity pay only for a county deputy, not state lifetime service credit.
  - Wider search: no further candidate

</details>

<details><summary><b>HR.ApsConfidentiality</b> (1) — <code>TxLaw/Rules/HR/ApsConfidentiality.lean</code></summary>

- **courtSearchIsNoDisclosure** (HR 48.101): Does a court, or a master in chancery it appoints, 'disclose' confidential information under § 48.101(c) by searching the agency's records itself to find what it is to review in camera?
  - Assumed: No (`violates`). The Supreme Court of Texas assumed so for the sake of argument and did not decide it (No. 25-0663, Dec. 4, 2026).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>HR.MedicaidFraudCivilRemedies</b> (3) — <code>TxLaw/Rules/HR/MedicaidFraudCivilRemedies.lean</code></summary>

- **isCMandatory** (HR 36.052, GV 311.016): On the findings in § 36.052(c), must the total be held to two times the payment, or may the trier of fact still assess the full liability under (a)?
  - Assumed: Permissive, per Gov't Code § 311.016(1) (`permitted`).
  - Search: Every packet candidate is a general Gov't Code § 311.016 'may'/'must' case (Helena Chemical, BankDirect, Pirelli, Loutzenhiser and others), and none of them concerns HR § 36.052(c). In re Xerox, 555 S.W.3d 518 (Tex. 2018) (opinion 4287542), quotes (c) and says liability can be reduced only through …
  - Wider search: 7 more candidates, read in excerpts, none found to decide it
- **sameDayInvestigation** (HR 36.052): Under § 36.052(c)(2), when the attorney general begins an investigation on the same day the person furnishes the information, had the attorney general "not yet begun an investigation" at the time the information was furnished?
  - Assumed: No: an investigation begun on the day of furnishing counts as already begun, so (c)(2) requires furnishedDay < investigationDay (`c2`).
  - Search: No opinion on disk construes 'had not yet begun an investigation' in § 36.052(c)(2). In re Xerox (Tex. 2018) only quotes the text, and the other candidates are mostly 15th Court of Appeals filings and mandamus papers, plus Malouf and Nazari, which do not address timing under (c)(2). No relevant …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **doesInterestCompound** (HR 36.052): Is interest under § 36.052(a)(2) simple or compounded, and on what day count?
  - Assumed: Simple interest on a 365-day year, rounded down, days counted as recoveredDay − receivedDay (one endpoint excluded) (`a2`).
  - Search: Only In re Xerox, 555 S.W.3d 518 (Tex. 2018) (opinion 4287542), discusses § 36.052(a)(2). It holds that this interest is 'interest as interest' rather than damages, and it describes when interest starts and stops running. It says nothing about simple versus compound interest or about the day count. …
  - Wider search: no further candidate

</details>

<details><summary><b>HR.SnapBenefitFraud</b> (3) — <code>TxLaw/Rules/HR/SnapBenefitFraud.lean</code></summary>

- **whichMeasureGoverns** (HR 33.011): If benefits redeemed are measured by face amount, and the possession prong and a redemption prong of § 33.011(b) are charged as one offense with values on opposite sides of $200, which grade does that offense take?
  - Assumed: The higher grade (`bGrade`).
  - Search: This only comes up if the face-amount reading holds. No opinion addresses a single 33.011(b) charge combining the possession and redemption prongs with values on opposite sides of $200. In Coleman the court called the 'possession' label in the charge an immaterial variance and did not reach …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **unlawfulCardBalance** (HR 33.011): When the EBT card itself was obtained in violation of § 33.011, is its balance 'cash or exchange value obtained in violation of this section' under (f), given (d)'s reference to 'cards of various values ... obtained in violation'?
  - Assumed: No: only what was obtained with or for the card counts (`f`).
  - Search: No opinion decides whether an unlawfully obtained card's balance counts as 'cash or exchange value obtained' under 33.011(f). In Coleman the State never claimed the cards were stolen (the court said so expressly), so the question did not arise. Gomez only holds that unlawfully obtaining food stamps …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **redeemedBenefitsValue** (HR 33.011): Under § 33.011(b), is 'the value of ... the program benefits redeemed' their face amount, or the cash or exchange value obtained, which (f) prescribes for the value of a card, which (d) aggregates, and which (g) arguably extends to benefits?
  - Assumed: The face amount of benefits redeemed (`bRedeemedValue`).
  - Search: No opinion on disk decides how 'program benefits redeemed' are valued under HR 33.011(b). Coleman v. State (9th COA, 2023, opinion 9408928, published) is the only modern SNAP-card case. It was about indictment notice, charge variance and an accomplice instruction. The jury charge used a 'total …
  - Wider search: 4 more candidates, a lead not recorded: McClendon v. State (Tex. Crim. App. 2000) and Abu-Ein v. State (Houston [14th] 1996) use 'exchange value obtained', both under pre-1997 text that lacked 'program benefits redeemed' (§ 33.011 amended 1997 and 2015).

</details>

<details><summary><b>HR.TanfTimeLimits</b> (6) — <code>TxLaw/Rules/HR/TanfTimeLimits.lean</code></summary>

- **whichStart** (HR 31.0065): For a tier-3 recipient who cooperates with the (c) assessment, does the count begin on notification under (d), or on the first anniversary of the assessment under (c); and before the assessment is completed, has it begun?
  - Assumed: (c) governs as the specific provision; before completion the period has not begun (`start` is `none`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **threeYears** (HR 31.0065): Does 'completed three years of high school' in § 31.0065(b)(2)(A) mean three years or more, or exactly three?
  - Assumed: Three or more (`b2A`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **cLevel** (HR 31.0065): Does 'has completed less than three years of high school' in § 31.0065(c) look to the years completed, or to the functional educational level that (f)(1) makes the basis of the time limits, so that the functional level also decides who is assessed and whose (b)(3) period starts later?
  - Assumed: The years completed, as the recipient reports them (`c`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **f1Scope** (HR 31.0065): When § 31.0065(f)(1) bases the limits on the 'functional educational level', does that level replace a diploma or certificate the client holds, or only the years of schooling?
  - Assumed: It replaces the whole level, credential included (`f1`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **capScope** (HR 31.0041): Is the $1,000 total of § 31.0041(b) counted per person, per child, or per period of eligibility?
  - Assumed: Per person, over all payments (`Supplemental.b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **whichTierGoverns** (HR 31.0065): When a recipient meets more than one tier of § 31.0065(b) (for example an equivalency certificate with less than three years of high school and no work), which limit applies?
  - Assumed: The shortest (`limit`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>HS.Abortion</b> (4) — <code>TxLaw/Rules/HS/Abortion.lean</code></summary>

- **TxLaw.Rules.HS.Abortion.q171_2011Prohibited** (HS 171.2011, HS 170A.002, CV 4512.1): In s. 171.2011(a), is an abortion 'otherwise prohibited by law' one prohibited by chapter 170A only, or also one reached by another law such as art. 4512.1?
  - Assumed: Chapter 170A is the test (`violatesSubchapterHOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **TxLaw.Rules.HS.Abortion.q4512WomanBefore2025** (CV 4512.1, CV 4512.2, CV 4512.3): For conduct before 20 June 2025, when S.B. 31 (2025) s. 20 took effect, is the pregnant female also not guilty under arts. 4512.1-4512.3 for her own abortion? (s. 20 construes an amended chapter as consistent with decisions from Watson v. State (1880) to Robinson v. State (1991).)
  - Assumed: Yes, on every day (`OldAct.byThePregnantWoman`, `Furnisher.byThePregnantWoman`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.HS.Abortion.q4512InForce** (CV 4512.1, CV 4512.6, HS 170A.002, HS 171.206): Are arts. 4512.1-4512.6 in force after Dobbs, or were they repealed by implication by the later laws regulating abortion? (McCorvey v. Hill, 385 F.3d 846 (5th Cir. 2004), a federal court, said the articles at issue in Roe 'have, at least, been repealed by implication'; S.B. 8 (2021) s. 2 and H.B. 1280 (2021) s. 4 find they were never repealed; S.B. 31 (2025) s. 16 says its amendment of art. 4512.6 takes no side.)
  - Assumed: In force: nothing but a court holding bars them (`punishable4512_1On`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **TxLaw.Rules.HS.Abortion.qOtherUnbornChild** (HS 245.002, HS 170A.001): Does s. 245.002(1)(A), an act done with intent to save the life or preserve the health of 'an unborn child', cover an act meant to end the life of one unborn child in order to save another, as with twins?
  - Assumed: Yes: the words are not limited to the child whose death is intended (`Purpose.helpUnbornChild`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>HS.AdministrativePenaltyAmountTemplate</b> (3) — <code>TxLaw/Rules/HS/AdministrativePenaltyAmountTemplate.lean</code></summary>

- **appropriateAmountMeaning** (HS 248.111, HS 481.311, HS 485.111, HS 486.031, HS 501.111, HS 141.019): What is "the appropriate amount" to be remitted under § 248.111(a) and its copies and § 141.019(1), when the penalty is reduced or not upheld? No section defines it.
  - Assumed: What the person paid less what the final judgment leaves owing, never below zero (`appropriateAmount`).
  - Search: The packet lists no Texas opinion in the CourtListener slice that cites HS 248.111, 481.311, 485.111, 486.031, 501.111 or 141.019. I also grepped the opinions directory for the phrases "appropriate amount of the penalty" and "appropriate amount of any penalty payment" and found nothing. The stub is …
  - Wider search: no further candidate
- **before31stExtension** (HS 481.311, HS 486.031, GV 311.014): Under Gov't Code § 311.014(b), is "before the 31st day after" in §§ 481.311(a) and 486.031(a) a 30-day period whose 30th day is extended if closed, or a period ending on the 31st day, extended if that day is closed?
  - Assumed: A 30-day period, extended from the 30th day like "within 30 days" (`deadline`), not the 31st-day reading (`before31stExtended`).
  - Search: The 15 candidates are Nesbit v. State, Edwards Aquifer Auth. v. Chemical Lime, Ex parte Reynoso, Garza v. TABC, Arias v. Brookstone and Ex parte Vieira. Every one cites Gov't Code 311.014 for some other computation: a probation term, a permit-application deadline, a writ-filing deadline extended to …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **remittanceOnFinalDay** (HS 248.111, HS 481.311, HS 141.019): Is a remittance made on or before the day the judgment becomes final timely under § 248.111(a) and its copies and § 141.019(1), which speak only of days "after" that date?
  - Assumed: Yes: it counts no days and is timely (`within30`, `before31st`, `notLaterThan30th`).
  - Search: The packet lists no Texas opinion in the CourtListener slice that cites HS 248.111, 481.311 or 141.019, and a grep of the opinions directory for these sections found none either. The stub is unchanged.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>HS.AdministrativePenaltyResponseTemplate</b> (7) — <code>TxLaw/Rules/HS/AdministrativePenaltyResponseTemplate.lean</code></summary>

- **collectionDuringPeriod** (HS 243.016, HS 244.016, HS 254.206): May an unpaid, unstayed penalty imposed by an order after a hearing be collected under § 243.016(d) before the 30 days of (a) have run, and is an order on default under § 243.015(h) collectible under (d) at once?
  - Assumed: After a hearing, not until the 30 days have run (`X016.dAfterPeriod`); on default, as soon as it is unpaid and unstayed (`X016.dLiteral`); combined in `X016.collectible`.
  - Search: No relevant opinion: no Texas opinion on disk cites HS 243.016, 244.016 or 254.206.
  - Wider search: no further candidate
- **notUpheldVersusReduced** (HS 243.016, HS 244.016, HS 254.206): In § 243.016(h), does "the penalty is not upheld" mean only that the court does not sustain the violation (f), with "reduced" covering a sustained violation at a lower amount (e), or does a reduced penalty also count as "not upheld"?
  - Assumed: "Not upheld" is a finding of no violation (bond released when the judgment is final) and "reduced" a sustained violation for less (bond released after the reduced amount is paid) (`X016.h`).
  - Search: No relevant opinion: no Texas opinion on disk cites HS 243.016, 244.016 or 254.206.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **lateOrOralResponse** (HS 248.104, HS 485.104, HS 501.104, HS 243.015, HS 244.015, HS 254.205): Under § 248.104(b) (and its copies), does a person who answers the notice late, orally, or without accepting or requesting a hearing "fail to respond to the notice", so that the department shall impose the recommended penalty by order?
  - Assumed: Yes: only a written acceptance or hearing request within the 20 days of (a) is a response (`X104.failsToRespond`), not any response at all (`X104.failsToRespondLiteral`).
  - Search: No relevant opinion: the packet lists no Texas opinion citing HS 248.104, 485.104, 501.104, 243.015, 244.015 or 254.205. A grep of all 3,103 opinions on disk for these section numbers also found nothing.
  - Wider search: no further candidate
- **actOnStartDay** (HS 248.104, HS 243.016, GV 311.014): Is an act done on the very day a period "within N days after" starts (the day the notice is received, § 248.104(a); the day the order or judgment becomes final, § 243.016(a), (g); the day the affidavit copy is received, § 243.016(c)) done within the period, and is an act before that day not?
  - Assumed: An act on the starting day counts and an act before it does not (`X104.timely`, `X016.within30`, `X016.cContestTimely`, `X016.gTimely`).
  - Search: Only general time-computation cases under Gov't Code 311.014. Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007), and Ex parte Vieira (Tex. Crim. App. 2023) deal with month computation and excluding the first day in probation and limitations periods. Ex parte Reynoso is about a habeas filing …
  - Wider search: no further candidate
- **bondAboveThePenalty** (HS 243.016, HS 244.016, HS 254.206): Does a supersedeas bond for more than the penalty satisfy § 243.016(b)(1)(B)(i), "is for the amount of the penalty"?
  - Assumed: Yes: any bond at least the penalty qualifies (`X016.b1Bi`).
  - Search: No relevant opinion: no Texas opinion on disk cites HS 243.016, 244.016 or 254.206.
  - Wider search: 5 more candidates, the top 3 read in excerpts, none found to decide it
- **escrowIsPayment** (HS 243.016, HS 244.016, HS 254.206): Is paying the penalty to the court for escrow (§ 243.016(b)(1)(A)) "pay[ing] the penalty" under (d), so that it bars collection even where (b) gives no stay (an order on default, or a deposit made late or without a petition), and under (g), so that it entitles the person to remittance with interest?
  - Assumed: Yes, under both (d) and (g) (`X016.paidBy`, `X016.paidPenalty`).
  - Search: No relevant opinion: no Texas opinion on disk cites HS 243.016, 244.016 or 254.206.
  - Wider search: no further candidate
- **appropriateAmount** (HS 243.016, HS 244.016, HS 254.206): What is "the appropriate amount" to be remitted under § 243.016(g) when the penalty is reduced or not upheld?
  - Assumed: The penalty paid less what the judgment under (e)-(f) leaves owed (`X016.gAmount`).
  - Search: No relevant opinion: no Texas opinion on disk cites HS 243.016, 244.016 or 254.206.
  - Wider search: no further candidate

</details>

<details><summary><b>HS.ControlledSubstanceDelivery</b> (3) — <code>TxLaw/Rules/HS/ControlledSubstanceDelivery.lean</code></summary>

- **ounceAndPound** (HS 481.1161): § 481.1161(b) grades possession by "ounces" and "pounds", which neither it nor § 481.002 defines. Are these avoirdupois units?
  - Assumed: Avoirdupois: an ounce is 28.349523125 g and a pound 453.59237 g, rounded to the nearest milligram (`avoirdupois`); `delivery_never_below_possession` holds for any ounce and any pound of at least 200 mg.
  - Search: No opinion on disk says what 'ounce' or 'pound' in § 481.1161(b) means. A grep of all 3,103 opinions finds no use of 'avoirdupois'. The packet's candidates are Garrett (377 S.W.3d 697), both Turner opinions, Lerma (543 S.W.3d 184) and Bridges (an opinion of the 4th Court of Appeals, San Antonio). …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **oneDegreeIncrease** (HS 481.1122, HS 481.112, PE 12.04): § 481.1122(1) says the punishments of § 481.112(b) (a state jail felony) and (c) (a second degree felony) are "increased by one degree". What does a state jail felony become, and does an increased (c) take the ordinary first degree range?
  - Assumed: A state jail felony becomes a third degree felony and (c) becomes a first degree felony with the ordinary Penal Code § 12.32 range (`S1122.p1`, `S1122.punishment`).
  - Search: None of the opinions on disk construes § 481.1122(1). Only one opinion mentions the section at all: Oliva, PD-0398-17, opinion 4278815. It does so in a footnote, quoting the phrase 'If it is shown at the punishment phase of a trial' to show how statutes word punishment issues, and does not say what …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **degreeBeforeHB6** (HS 481.112, HS 481.113, HS 481.114, PE 12.04): Before H.B. 6 (2023), § 481.112(e) and (f), § 481.113(e) and § 481.114(e) said an offense "is punishable by imprisonment ... for life or for a term of not more than 99 years or less than [10 or 15] years" and named no degree. Was such an offense a felony of the first degree (as courts often called it), or a felony of no named category with its own range?
  - Assumed: The dated rules read the words: no degree is named (`gradeOn` gives `some none` before 1 September 2023); the range is the same in every version (`punishmentOn`).
  - Search: No opinion decides whether a pre-2023 offense under § 481.112(e)/(f), § 481.113(e) or § 481.114(e) was a first degree felony or a felony with no named degree. The closest is Jordan v. State, 256 S.W.3d 286, 293 (Tex. Crim. App. 2008), opinion 2344470. It applies the § 481.112(f) range of 15 to 99 …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>HS.ControlledSubstancePossession</b> (4) — <code>TxLaw/Rules/HS/ControlledSubstancePossession.lean</code></summary>

- **lookbackEndpoints** (HS 481.115, HS 481.116, HS 481.117, GV 311.014): Under § 481.115(h)(4) (and §§ 481.116(g)(4), 481.117(g)(4)), does "the 18-month period preceding the date of the commission of the instant offense" include the day 18 months back (as fixed by Gov't Code § 311.014(c)) and exclude the offense date itself?
  - Assumed: Yes: `inLookback` counts a request from the § 311.014(c) day (`minusMonths`) inclusive up to but not including the offense date.
  - Search: No opinion construes the 18-month lookback in § 481.115(h)(4) or §§ 481.116(g)(4) and 481.117(g)(4). H.B. 1694 added the emergency-assistance defense and its bars, effective 2021-09-01. All the candidates (Nesbit, 227 S.W.3d 64; Ex parte Reynoso; Edwards Aquifer v. Chemical Lime; In re Lock; and …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **instantRequestExcluded** (HS 481.115, HS 481.116, HS 481.117): Does the request for emergency medical assistance on which the instant § 481.115(g) (or § 481.116(f), § 481.117(f)) defense rests count as a request "during the 18-month period preceding" the offense under (h)(4)/(g)(4) when it was made on a day before the offense date?
  - Assumed: No: the instant request is left out of `Emergency.priorRequests` and never bars the defense; every other request is counted by `S115.h4`.
  - Search: No opinion on disk addresses the emergency-medical-assistance defense (added 2021 by H.B. 1694) or whether the instant request counts under (h)(4)/(g)(4). The candidates (Wright, Davis, Atkins, Palmberg, Moore, etc.) cite §§ 481.115-481.117 only for possession or weight issues under older text.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **thatSubsection** (HS 481.115, HS 481.116, HS 481.117): In § 481.115(h)(3) and §§ 481.116(g)(3), 481.117(g)(3), which subsection is "the defense under that subsection"?
  - Assumed: The defense subsection named in the opening words of the bar subsection: § 481.115(g), § 481.116(f), § 481.117(f) respectively (`S115.h3Refs`, `S116.g3Refs`, `S117.g3Refs`).
  - Search: No opinion construes 'the defense under that subsection' in § 481.115(h)(3) or §§ 481.116(g)(3), 481.117(g)(3), which have existed only since the 2021 amendment. The candidates (Wright, Miles, Kopecky, Atkins, Dowling, Guzman, Carmouche, etc.) cite these sections on unrelated possession questions.
  - Wider search: no further candidate
- **ownBandIsAnotherOffense** (HS 481.115, HS 481.116, HS 481.117): Under § 481.115(h)(1)(B) (and §§ 481.116(g)(1)(B), 481.117(g)(1)(B)), does a separate offense punishable under the section's own Subsection (b), which its list of exceptions omits, count as "another offense" that bars the defense?
  - Assumed: Yes, read literally: `S115.h1B` (and the lists `S116.g1BExcepted`, `S117.g1BExcepted`) treat any reference not on the printed list, including the section's own (b), as barring.
  - Search: No opinion addresses the (h)(1)(B)/(g)(1)(B) 'another offense' exception list, added in 2021. The candidates (Wright, Kopecky, Cardenas, Palmberg, Rogers, Tate, Engelking, Miles, Guzman, etc.) predate the defense or address other issues, such as possession elements, weight and lesser-included …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>HS.GenomicAct</b> (12) — <code>TxLaw/Rules/HS/GenomicAct.lean</code></summary>

- **ownedOrControlledModifiesAffiliate** (HS 174.005, HS 174.006): In "an owned or controlled subsidiary or affiliate of", must an affiliate be owned or controlled by the listed-country organization, or is any affiliate enough?
  - Assumed: It must be owned or controlled (`listed4`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **certificationOnAWeekend** (HS 174.008, HS 1.002, GV 311.014): § 174.008(a) asks for a certification 'Not later than December 31 of each year'. If that day is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) let one made on the next business day count for that year, and does the same certification, made in the new year, also count for the new one?
  - Assumed: Yes to both (`certificationDeadline`, `a008a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **reasonableSecurity** (HS 174.007): What are "reasonable encryption methods" and "other cybersecurity best practices", and is "ensure ... inaccessible" met by reasonable blocking or only by actual inaccessibility?
  - Assumed: Encryption, an access restriction and some other practice, if present, are not counted as broken; access is judged by what a person abroad can in fact do (`a007b`, `a007c`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **purposeIsNotADuty** (HS 174.004, HS 174.010): Is it a violation of the chapter to give a foreign adversary access to Texans' genetic information in a way no operative section names (such as a sale outside bankruptcy to a listed company that leaves the data closed to everyone in an adversary country), given the purpose stated in § 174.004(a)?
  - Assumed: No: only §§ 174.005–174.008 can be violated (`violations`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **maduroRegimeNotACountry** (HS 174.002, HS 174.005, HS 174.006, HS 174.007): 15 C.F.R. § 791.4(a)(6) lists a person, the Maduro Regime, not a country. Is Venezuela "a country that is a foreign adversary" for domicile, storage and access?
  - Assumed: No (`adversaryCountry`); the regime itself is "a foreign adversary" (`listed1`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **workMustBeInTexas** (HS 174.003): Does "in this state" ask that the research or testing be done in Texas, or does an out-of-state laboratory that sells tests to Texans and sequences their samples elsewhere conduct testing "in this state"?
  - Assumed: The work must be done in Texas (`Entity.genomeWorkInTexas`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **countingViolations** (HS 174.010, HS 174.011): What is "each violation": each product, dataset, resident, record, access or day?
  - Assumed: One for each forbidden product, each duty broken for each holding, each forbidden transfer and each uncertified year (`violations`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **studyExceptionLiftsAccessDuty** (HS 174.007): § 174.007(d) says "this section does not apply to the storage of" study data under 28 C.F.R. Part 202. Does that lift the access duty of (c), or only the storage rules of (a) and (b)?
  - Assumed: All of the section, (c) included (`breaches007`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **accessDutyAfterSale** (HS 174.007, HS 174.006): Does the duty of § 174.007(c) to ensure that Texans' data 'is inaccessible to any person located within' an adversary country reach data the entity has sold or transferred outside bankruptcy, so that a sale giving a person there access breaks it?
  - Assumed: Yes: the words name the data, not only what the entity still holds (`Conduct.holdings`, `breaches007`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **useThroughContractor** (HS 174.005): Does an entity "use" a genome sequencer or software when a contract laboratory or cloud service runs it on the entity's samples or data? (§ 174.007(b) names storage through a contractor; § 174.005 says nothing about one.)
  - Assumed: No: only the entity's own use (`Conduct.products`); a contractor that does the work in Texas is covered in its own right.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **transferIsUse** (HS 174.011, HS 174.006): Is a person harmed by a sale of her data in bankruptcy harmed by its "storage or use", so that she may sue under § 174.011?
  - Assumed: Yes (`storageOrUse`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **domicileClauseA** (HS 174.002): "formed, incorporated, or registered and headquartered": must an organization be headquartered in the country where it is formed or incorporated, or does formation or incorporation alone give a domicile?
  - Assumed: Headquarters must be there too (`d002_2A`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>HS.HeartbeatActLimitations</b> (1) — <code>TxLaw/Rules/HS/HeartbeatActLimitations.lean</code></summary>

- **anniversaryOnAWeekend** (HS 171.208, HS 1.002, GV 311.014): § 171.208(d) allows suit 'not later than the fourth anniversary' of accrual, 'Notwithstanding Chapter 16, Civil Practice and Remedies Code, or any other law'. If that day is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) carry it to the next day that is not, or do the opening words shut the extension out?
  - Assumed: It is carried forward (`s208d`): HSC § 1.002 applies chapter 311 to each provision of the code except as the code expressly provides otherwise, and (d) does not name it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>HS.InpatientAndPredatorCommitment</b> (1) — <code>TxLaw/Rules/HS/InpatientAndPredatorCommitment.lean</code></summary>

- **confirmingConductMatches** (HS 574.034): § 574.034(d) asks for conduct confirming 'the likelihood of serious harm ... or the proposed patient's distress and ... deterioration'. Must it confirm the criterion on which the order rests?
  - Assumed: No: either will do, as (d) is written.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>HS.LocalProviderParticipationTemplate</b> (3) — <code>TxLaw/Rules/HS/LocalProviderParticipationTemplate.lean</code></summary>

- **adminCapBase** (HS 291.151, HS 291.103, HS 291.153): In § 291.151(d), does 'the total revenue generated from the mandatory payment' (the base for the 4% administrative limit) include penalties and interest on delinquent payments, which § 291.103(b)(1) counts as revenue attributable to mandatory payments?
  - Assumed: No: the base is the payments collected (`d151Admin`), not `d151AdminWithPenalties`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **proportionRounding** (HS 291.151): § 291.151(b) requires payments 'uniformly proportionate' with each hospital's net patient revenue. If payments are set and billed in whole cents, exact proportion is sometimes possible only at zero. Does 'uniformly proportionate' allow payments rounded to the cent from a uniform rate, and if so how much deviation?
  - Assumed: Exact equality of payment-to-revenue ratios (`b151`), with amounts in whole cents.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **adminCapCollected** (HS 291.151): In § 291.151(d), is 'the total revenue generated from the mandatory payment' (the base for the 4% administrative limit) the amount actually collected in the year, or the amount assessed, which (d) itself says the payments are set to 'generate'?
  - Assumed: Collected: `d151Admin` uses `Year.collected`, not `d151AdminAssessed`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>HS.MarihuanaGrading</b> (1) — <code>TxLaw/Rules/HS/MarihuanaGrading.lean</code></summary>

- **poundIsSixteenOunces** (HS 481.120, HS 481.121): Chapter 481 uses "pound" in §§ 481.120(b)(3)–(6) and 481.121(b)(3)–(6) alongside "ounce" without defining either. Is a pound 16 ounces (avoirdupois), so that, e.g., 481.121(b)(3)'s "five pounds" is 80 ounces?
  - Assumed: Yes: the avoirdupois pound of 16 ounces (`lb n = 16 * n` ounces).
  - Search: No opinion on disk decides it. The 15 packet candidates are Reyes, State v. Gonzalez, McClintock, Stewart, Stennett, Enriquez, Ramirez-Tamayo, Steelman and Davis, all Court of Criminal Appeals. They cite §§ 481.120 and 481.121 only to name the weight bracket of the charge (for example 'more than …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>HS.TobaccoAge21</b> (2) — <code>TxLaw/Rules/HS/TobaccoAge21.lean</code></summary>

- **whatSatisfiesD** (HS 161.082, HS 161.083): Is the defense of § 161.082(d), 'apparently valid proof of identification', made out by any apparently valid identification, or only by one that, like those described in (e), purports to show the person is 21 or older?
  - Assumed: By identification meeting (e), or by other apparently valid identification with a consistent photograph and description that purports to show 21 or older, such as a convincing forgery (`d`); not by any apparently valid identification (`dLiteral`).
  - Search: No Texas court opinion on disk answers this question, so the stub stays. The two packet candidates don't qualify. Brownwood Regional Hospital v. Eleventh Court of Appeals, 927 S.W.2d 24 (Tex. 1996), names 'section 161.082' by mistake (the citation that follows it is § 161.032) and is about medical …
  - Wider search: no further candidate
- **cessationQualifier** (HS 161.081): In § 161.081(1-a)(B), does 'unrelated to the cessation of smoking' qualify 'prescription medical device' and 'prescription medication', or only 'other prescribed substance'?
  - Assumed: Only 'other prescribed substance' (`ecigB`): every prescription medical device and medication is excluded from 'e-cigarette'.
  - Search: No Texas court opinion on disk answers this question, so the stub stays. Roe v. Walls Regional Hospital, 21 S.W.3d 647 (Tex. App.—Waco 2000), is about medical-committee immunity (its '161.081' is a miscited range). Hancock v. RJR Vapor (Tex. 2026) and RJR Vapor v. Hegar (Tex. App.—Austin 2023) …
  - Wider search: no further candidate

</details>

<details><summary><b>IN.InsurancePromptPayment</b> (9) — <code>TxLaw/Rules/IN/InsurancePromptPayment.lean</code></summary>

- **interestComputation** (IN 542.060): How is § 542.060 interest computed: is the 18 percent "a year" of (a) simple interest like (c)'s, is a year 365 days, and how is a fraction of a cent treated?
  - Assumed: Simple interest for both (a) and (c), a 365-day year, fractions of a cent dropped (`interest`, `s060_a`).
  - Search: The only on-point text is U.S. Fire Ins. Co. v. Lynd Co., 399 S.W.3d 206 (Tex. App.—San Antonio 2012), which affirmed a trial award of '18% per annum simple interest'. The insurer did not challenge simple versus compound interest; it challenged pleading and liability. That is a court of appeals, …
  - Wider search: 8 more candidates, a lead not recorded: Cater v. USAA: 18% simple interest, not compounded; says nothing about the 365-day basis.
- **lifeInterpleaderAndInvalidity** (IN 542.058): Does § 542.058(c)'s 90-day rule for a life insurer facing adverse claims replace the 60 days of § 542.058(a) as an "otherwise provided" rule, and does § 542.058(b)'s finding of invalidity, which lifts only "Subsection (a)", leave (c) in force?
  - Assumed: (c) replaces (a) for such claims and (b) is not applied to (c) (`s058`).
  - Search: § 542.058(c) appears only in a footnote of the Barbara Technologies dissent describing the 90-day life-insurer rule. Minnesota Life v. Vasquez cites only the predecessor art. 21.55 § 3(f) in a footnote and decides extra-contractual liability. No opinion decides how (c) relates to (a) or (b).
  - Wider search: 8 more candidates, a lead not recorded: Prudential v. Durante does not decide whether an invalidity finding lifts subsection (c).
- **otherApplicableStatutes** (IN 542.058, IN 542.057, IN 542.056, GV 311.026): Is § 542.057 one of the "other applicable statutes" whose period displaces the 60 days of § 542.058(a), so an accepted claim is late under (a) once the § 542.057 period passes, or are the 60 days an outer limit measured only against statutes outside the subchapter?
  - Assumed: § 542.057 counts and § 542.056(d) "otherwise provide[s]" (`otherStatutesReading = thisSubchapterCounts`), not `outsideOnly`.
  - Search: Barbara Technologies (majority 4412793 and dissent 4412794) and Hinojos (4669956) only paraphrase the 'other applicable statutes' clause of § 542.058(a). Progressive County Mutual v. Koetter (Tex. App.—Austin 2024, opinion 10772742) notes that the parties dispute whether the PIP statute is an …
  - Wider search: 8 more candidates, a lead not recorded: Hinojos touches it only in passing; Crayton is a memorandum opinion.
- **anyInvestigation** (IN 542.055): Does § 542.055(a)(2), "commence any investigation of the claim", require some investigation to begin within the period in every case, or may an insurer that needs none begin none?
  - Assumed: Some investigation is always owed within the § 542.055(a) period (`s055_a2`).
  - Search: Every candidate that quotes § 542.055(a)(2) or old art. 21.55 § 2(a) only restates it: Barbara Technologies, Hinojos (court of appeals), GuideOne, Protective Life, Allen v. USAA, Certain Underwriters v. Prime Natural Resources and others. None decides whether an insurer that needs no investigation …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **reasonsInExtendedRejection** (IN 542.056, IN 542.054): When an insurer extends its time under § 542.056(d) and then rejects the claim, must the rejection state the reasons under § 542.056(c), which speaks only of "the notice required by Subsection (a) or (b)"?
  - Assumed: Yes: (d) moves the day of the notice and nothing else, so reasons are owed (`s056_c`), not only in a notice given within the (a) or (b) period (`s056_c_literal`).
  - Search: No opinion decides whether a rejection made after a § 542.056(d) extension must state reasons under (c). Barbara Technologies (majority and dissent), Slavonic, Continental Casualty, Lynd, Perry and Koetter only describe (c) and (d). Powell v. USAA (Tex. App.—Houston [1st Dist.] 2021) assumed …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **actBeforeNotice** (IN 542.057): Under § 542.057(b), if the claimant performed the act payment is conditioned on before the insurer gave notice that it will pay, does the payment period still run from "the date the act is performed"?
  - Assumed: Yes: the act's date is taken as written, even if earlier than the notice (`s057_start`).
  - Search: § 542.057(b) appears only in a descriptive footnote of the Barbara Technologies dissent (4412794). No opinion on disk decides whether the payment period runs from an act the claimant performed before the insurer's notice.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **holidayRecognizedByState** (IN 542.051, GV 311.014, GV 662.021): Which days are a "holiday recognized by this state" in § 542.051(1)? In particular, is every legal holiday under Government Code § 662.021 one, so that a business day is always a day a § 311.014(b) period may end on?
  - Assumed: Yes: every § 662.021 legal holiday is a holiday recognized by this state (`Calendar.business_canEnd`); which other days count is left to the caller's calendar.
  - Search: No highest-court opinion addresses which days are a 'holiday recognized by this state' under § 542.051(1). Warren v. State Farm Lloyds (Tex. App.—Dallas 2023, opinion 9375860) left out Presidents' Day and Texas Independence Day when it counted business days. That count did not decide the case: …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **accrualDayCount** (IN 542.060): Under § 542.060(c), interest "accrues beginning on the date the claim was required to be paid": does that day count, and does the day of payment?
  - Assumed: The required day counts and the day of payment does not: `daysBetween requiredToBePaid upTo` days (`s060_c`).
  - Search: No candidate addresses whether the day the claim was required to be paid, or the day of payment, counts in § 542.060(c) interest. The 'accrues beginning' hits (Phillips v. Bramlett, 2831269 and 5113852) are about postjudgment interest under Finance Code § 304.005, not § 542.060.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **addingFivePercent** (IN 542.060, FI 304.003): Does § 542.060(c)'s "adding five percent to the interest rate determined under Section 304.003" add five percentage points, or five percent of that rate?
  - Assumed: Five percentage points a year (`s060_c_rate`).
  - Search: No candidate construes § 542.060(c)'s 'adding five percent'. The addingFivePercent packet candidates (Hooks, Hogue, Zachry and others) are about unrelated statutes. Rosales v. Allstate (Tex. App.—Dallas 2023, 9396988) and Kester v. State Farm (Tex. App.—Fort Worth 2023, 9407774) cite § 542.060(c) …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>IN.LifePolicyRequiredProvisions</b> (3) — <code>TxLaw/Rules/IN/LifePolicyRequiredProvisions.lean</code></summary>

- **monthInDays** (IN 1101.005, IN 1101.009, IN 1101.011, IN 1101.053, IN 1101.002, GV 311.014): When a policy states in days a period the Code states in months or years (§§ 1101.005(a)(1), 1101.009(d), 1101.011(a), 1101.053), is it measured against the calendar months from the actual date under § 311.014(c) (if that subsection, which speaks of 'counting the months from a particular day', governs a required minimum or maximum length at all), so that a 30-day grace period complies for a premium due April 15 but not one due January 15; or does § 1101.002(a) ('substantially the same') accept a provision a day or two short on some dates?
  - Assumed: Calendar months from the actual date, with no allowance under § 1101.002(a) (`monthsDays`, `atLeast`, `atMost`); a form passes only if it complies on every date (`complies`).
  - Search: No opinion on disk answers it. Not one of the 3,103 opinions cites Insurance Code §§ 1101.002, .005, .009, .011 or .053, and none deals with a life-policy grace period or other required provision stated in days. The packet's candidates all reach the question only through Gov't Code § 311.014. …
  - Wider search: no further candidate
- **limitationFromEarlierEvent** (IN 1101.053): Does § 1101.053 forbid a policy's limitations period counted from an event that can precede accrual, such as the insured's death, whatever its length, or only as applied where it leaves less than two years after accrual?
  - Assumed: A form with one fails whatever its length (`complies`). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **settlementDueOnAWeekend** (IN 1101.011, IN 30.002, GV 311.014): When the last day of the two months of § 1101.011(a) is a weekend or legal holiday, does Gov't Code § 311.014(b) allow settlement on the next business day?
  - Assumed: Yes for `a_lastDayOn`; `a_lastDay` gives the unextended day. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>IN.PreferredProviderPromptPay</b> (8) — <code>TxLaw/Rules/IN/PreferredProviderPromptPay.lean</code></summary>

- **interestStartDate** (IN 1301.137, IN 1301.1054): Under § 1301.137(c) and (f), is 'the date the insurer was required to pay the claim' the determination date, including one extended by § 1301.1054(b)?
  - Assumed: Yes: interest runs from `deadline` (`cInterest`, `fInterest`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **negativeDifference** (IN 1301.137): Under § 1301.137(a)(1) and (b)(1), when the billed charges are less than the contracted rate, is 'the difference' between them zero or its absolute size?
  - Assumed: Zero: billed charges minus contracted rate, floored at zero (`diff`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **lateAttachmentRequest** (IN 1301.1054, IN 1301.103): Does an attachment request made after the 30th day of § 1301.1054(a), one that does not meet (a)'s terms of relevance, necessity and specificity, or a request under (d) to someone other than the treating provider, extend the determination date under § 1301.1054(b)?
  - Assumed: No: only a timely request to the treating provider that meets (a)'s terms moves the deadline (`s1054a`, `deadline`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **fInterestRecipient** (IN 1301.137): Under § 1301.137(l), is interest computed under Subsection (f) on a non-institutional provider's claim paid to the provider or to the risk pool?
  - Assumed: To the provider: (l) excepts only interest computed under Subsection (c).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **penaltiesReplace** (IN 1301.137): For a claim paid in the windows of § 1301.137(b)/(c) or (e)/(f), is that penalty owed in place of the (a) or (d) penalty, or in addition to it?
  - Assumed: In place of it (`tiered`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **determinationDateOnAWeekend** (IN 1301.103, IN 1301.1054, IN 1301.137, IN 30.002, GV 311.014): When the last day under § 1301.103 or § 1301.1054 is a weekend or legal holiday, is the day to which Gov't Code § 311.014(b) extends it 'the date the insurer is required to make a determination', from which § 1301.137's windows and interest are counted? And does § 311.014(b) likewise extend the '30th calendar day' for an attachment request under § 1301.1054(a)?
  - Assumed: Yes to both (`deadline`, when `Claim.received` is given). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **interestMethod** (IN 1301.137): Is the '18 percent annual interest' of § 1301.137(c) and (f) simple or compounded, and on what day count?
  - Assumed: Simple interest on a 365-day year, fractions of a cent dropped (`interest18`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **twoPercentBase** (IN 1301.137): Under § 1301.137(k), is 'more than two percent of clean claims' measured over all claims or within each of the two compliance percentages?
  - Assumed: Both are given (`kOverall`, `kPerCategory`); neither is chosen.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>IN.PremiumTaxRatesAndPrepayment</b> (7) — <code>TxLaw/Rules/IN/PremiumTaxRatesAndPrepayment.lean</code></summary>

- **tierOnQuarters** (IN 222.003, IN 222.004): When § 222.004(b), third sentence, asks for "the tax that would be owed" on two quarters' taxable gross premiums or revenues, how does the 0.875 percent tier on "the first $450,000 ... received during a calendar year" of § 222.003(b)(1) and (c)(1) apply: afresh to each two-quarter aggregate, tracked by calendar year, or prorated?
  - Assumed: The tier is applied afresh to each two-quarter aggregate, as if it were a year's receipts (`Prepay.amount222` via `Sec222_003.tax`).
  - Search: The only candidate is Hegar v. Health Care Service Corp. (Tex. 2022, 6351034), about whether stop-loss premiums are taxable. It does not discuss the 0.875% tier on the first $450,000 or the § 222.004(b) prepayment computation. A corpus grep for '450,000' found only unrelated cases.
  - Wider search: no further candidate
- **taxRounding** (IN 221.002, IN 222.003): §§ 221.002(a) and 222.003 set percentage rates but say nothing about rounding. Is a fraction of a cent in the computed tax dropped, rounded to the nearest cent, or rounded up?
  - Assumed: A fraction of a cent is dropped (`toCents` divides and truncates).
  - Search: No opinion answers this. The candidates are Hegar v. Health Care Service Corp. (Tex. 2022, 6351034) and the 3rd COA opinions 2811582 and 4642866. They cite §§ 221.002/222.003 only on whether stop-loss policies are health insurance, or on who counts as an 'insurer' for the reinsurance exclusion. …
  - Wider search: no further candidate
- **lifeInsurerOtherPremiums** (IN 222.003): § 222.003(a) applies "except as provided by Subsection (b)", and (b) sets the rate on an insurer that receives life premiums but names a rate only for its life premiums. Are such an insurer's other taxable premiums (accident and health, for example) still taxed at 1.75 percent under (a), or does (b) displace (a) for that insurer?
  - Assumed: (b) governs only life premiums, and (a) still taxes the insurer's other premiums at 1.75 percent (`Sec222_003.exact`).
  - Search: The only candidate is Hegar v. Health Care Service Corp. (Tex. 2022, 6351034). It cites § 222.003(a) only to say in passing that the rate is fixed at 1.75%. It does not touch § 222.003(b) or how (b) relates to (a) for a life insurer's other premiums. Lexington Ins. (1385083) cites § 222.003 only …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **halfRounding** (IN 221.003, IN 222.004): §§ 221.003(b) and 222.004(b), second sentence, require each prepayment to equal "50 percent" of the tax paid for the previous year. When that tax is an odd number of cents, is the half cent dropped or rounded up?
  - Assumed: The half cent is dropped (`Prepay.half` is `paidFor / 2`).
  - Search: The packet has no Texas opinion citing §§ 221.003 or 222.004. A grep of the corpus found no opinion on rounding the prepayment.
  - Wider search: no further candidate
- **prepaymentYear** (IN 221.003, IN 222.004): §§ 221.003(b) and 222.004(b) call the March 1 and August 1 payments "prepayments of tax" without naming the year. Are they credited against the tax for the calendar year in which they are made (due the next March 1)?
  - Assumed: Prepayments made in a year are credited against that year's tax (`Prepay.balance`, `Prepay.overpayment`).
  - Search: The packet has no Texas opinion citing §§ 221.003 or 222.004. A corpus grep found nothing on which year's tax the prepayments are credited against.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **previousQuarters** (IN 221.003, IN 222.004): In §§ 221.003(b) and 222.004(b), third sentence, are "the two previous calendar quarters" the two quarters before each prepayment date (so March 1 and August 1 use different quarters), or one fixed pair of quarters for both payments?
  - Assumed: The two quarters before each prepayment date (`Quarters221`, `Quarters222`).
  - Search: The packet has no Texas opinion citing §§ 221.003 or 222.004. A corpus grep found nothing on the quarters used for the prepayment.
  - Wider search: no further candidate
- **forVersusDuring** (IN 221.003, IN 222.004): §§ 221.003(b) and 222.004(b) set prepayments at 50 percent of the tax paid "for" the previous year, but, "if the insurer did not pay a tax ... during the previous calendar year", at the tax on the two previous quarters. When a payer paid tax for the previous year but not during it, which sentence governs?
  - Assumed: The third sentence is a proviso that displaces the second whenever no tax was paid during the previous year (`Prepay.newPayer`).
  - Search: The packet has no Texas opinion citing §§ 221.003 or 222.004. A corpus grep for prepayment language turned up only property tax and other tax-protest prepayment cases, which are unrelated.
  - Wider search: no further candidate

</details>

<details><summary><b>IN.ResidentialPropertyClaimAttorneyFees</b> (7) — <code>TxLaw/Rules/IN/ResidentialPropertyClaimAttorneyFees.lean</code></summary>

- **bConditionsOnFees** (IN 542A.007): In § 542A.007(b), the subject of (2) 'not limited by this section or another law' and (3) 'otherwise recoverable under law' is grammatically 'the amount calculated under Subsection (a)(3)(A)', the ratio. Are (2) and (3) conditions on the attorney's fees instead?
  - Assumed: Yes: (b)(2) and (b)(3) are read as conditions on the fees (`S007.b2`, `S007.b`, and the `otherwiseRecoverable` field).
  - Search: No opinion on disk construes § 542A.007(b) or its subparts (2) and (3). Rodriguez, Kester (op. 9407774), Rosales and Menchaca (op. 11113598) apply only (a)(3) and (c) to a zero judgment amount. Kiss (op. 11419385) does not reach the 542A fee formula, because State Farm did not appeal. Stub left.
  - Wider search: no further candidate
- **rollOnSixtyOneDays** (IN 542A.003, IN 542A.007, IN 30.002, GV 311.014): Does Government Code § 311.014(b) move the 61-day periods when they end on a Saturday, Sunday or legal holiday: the notice deadline of § 542A.003(a) and the 'at least 61 days before' of § 542A.007(d), both counted back from filing, and the dismissal window of § 542A.003(e)?
  - Assumed: No: all three are counted in calendar days with no weekend or holiday extension (`S003.a`, `S003.e`, `S007.dNotGiven`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **latePleading** (IN 542A.007, IN 30.002, GV 311.014): What follows when a § 542A.007(d) pleading is filed after its last day (the 30th day after the defendant's original answer, extended by Government Code § 311.014(b) over a Saturday, Sunday or legal holiday): is there no fee cut-off at all, or some other consequence?
  - Assumed: A late pleading is not a pleading under (d), so no fees are cut off (`S007.d`).
  - Search: No opinion addresses a § 542A.007(d) pleading filed after the 30-day deadline. In re Southern Vanguard (op. 11203729, 13th Dist. 2025) quotes (d) but decides only that the defendant must prove the lack of notice, and that relators offered no proof. That is a different issue, not timeliness. Stub …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **bLimitedByThisSection** (IN 542A.007): In § 542A.007(b)(2), is the 'lesser of' in (a) itself a limit 'by this section', and is 'another law' the (a)(2) amount?
  - Assumed: (a)'s 'lesser of' is not such a limit, and another law limits the fees when the (a)(2) amount is below the fees found (`S007.b2` with `aCounts = false`).
  - Search: No opinion on disk interprets 'not limited by this section or another law' in § 542A.007(b)(2), or how (b) relates to (a)'s 'lesser of'. All the 542A fee cases on disk (Rodriguez, Kester, Rosales, Menchaca, Kiss) involve zero or disputed judgment amounts and never reach (b). Stub left.
  - Wider search: no further candidate
- **noAmountDemanded** (IN 542A.007, IN 542A.003): When no amount owed was stated in any notice at all (for example because notice was excused under § 542A.003(d)), how is the § 542A.007(a)(3)(A) ratio computed: does (a)(3) drop out of the 'lesser of', or does it count as zero, and do (b) and (c) apply?
  - Assumed: (a)(3), (b) and (c) drop out and the maximum award is the lesser of (a)(1) and (a)(2) (`feeAward`), not zero (`feeAwardNoDivisorZero`).
  - Search: No opinion decides what happens when no amount was stated in any notice, so the (a)(3)(A) divisor is missing. The closest is Rodriguez v. Safeco Ins. Co. of Ind., 684 S.W.3d 789 (Tex. 2024) (op. 9939635). It deals with a missing numerator: the appraisal was paid, so no judgment amount is left. Its …
  - Wider search: no further candidate
- **dBeforeOrAfter** (IN 542A.007): When § 542A.007(d) bars fees incurred after the pleading, are those fees removed before the (a)(3) multiplication, or is the (a)–(c) award capped at the earlier fees?
  - Assumed: Removed before: they leave both (a)(1) and (a)(3)(B) (`S007.fees`).
  - Search: No opinion applies § 542A.007(d)'s cut-off to the (a)(3) calculation. In re Southern Vanguard (op. 11203729) quotes (d) only on the burden to plead and prove, and no other candidate discusses how (d) interacts with (a)–(c). Stub left.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **lateNoticeDivisor** (IN 542A.007, IN 542A.003, IN 542A.005): Does the § 542A.007(a)(3)(A) divisor, the amount alleged 'in a notice given under this chapter', include an amount stated in a notice given late (fewer than 61 days before suit under § 542A.003(a), or after suit is filed)?
  - Assumed: Yes: any notice stating an amount supplies the divisor, timely or not (`demand`).
  - Search: No candidate decides whether an amount stated in a late notice supplies the § 542A.007(a)(3)(A) divisor. In re Westchester (op. 9410028), In re James River (op. 9410029) and In re Allstate (op. 4298280) address whether a notice's contents comply with § 542A.003(b) for abatement, not what the fee …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LA.ChildLaborHours</b> (6) — <code>TxLaw/Rules/LA/ChildLaborHours.lean</code></summary>

- **minAgeExceptions** (LA 51.011, LA 51.003, LA 51.012): Which provisions of Chapter 51 are the exceptions meant by § 51.011's "except as provided by this chapter"?
  - Assumed: Only § 51.003 (the chapter does not apply) and § 51.012 (performers authorized by rule) (`s011`).
  - Search: None of the candidates decides which Chapter 51 provisions are the exceptions meant by § 51.011's "except as provided by this chapter". Ex parte Rieck (2119879) cites Local Gov't Code § 51.003 in a string cite, not the Labor Code. State v. Loe (Tex. 2024, 10453726) mentions § 51.011 only in passing …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
  - Attorney General (agrees): Tex. Att'y Gen. Op. No. JC-0309 (2000): § 51.011 bars employing a child under 14 in any occupation not exempt under § 51.003; a chapter provision that regulates an occupation without excluding it from the chapter, here § 51.0145's conditions for employing a child to solicit, is not an exception, and § 51.023 confirms that only what the …
- **meaningOfOnADay** (LA 51.013): In § 51.013(b)(1)-(2), does "between the hours of ... and 5 a.m. on a day" mean hours falling on that calendar day, or the night that begins on that day?
  - Assumed: The calendar day the hour falls on, in both (b)(1) and (b)(2) (`s013b1`, `s013b2`, not `s013b1Night`, `s013b2Night`).
  - Search: The packet lists no Texas opinion that cites § 51.013, and the grep of the opinions directory found no court opinion on the child-labor night-hours limits.
  - Wider search: no further candidate
- **dangerousCasualRule** (LA 51.003): When the commission by rule under § 51.003(c) defines nonhazardous casual employment that it determines is dangerous, does that employment fall outside § 51.003(a)(6)?
  - Assumed: Yes: such employment fails (a)(6)'s "will not endanger" test (`s003a6`, field `ruleDeemsDangerous`).
  - Search: No court opinion addresses a § 51.003(c) rule or the (a)(6) "will not endanger" test. The candidates are the same passing citations (Rieck, Barrett) and Attorney General opinions, which do not count.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **meaningOfWeek** (LA 51.013, GV 311.005): Is "one week" in § 51.013(a)(2) any seven consecutive days, or a fixed calendar or workweek?
  - Assumed: Any seven consecutive days, every window tested (`s013a2`, not `s013a2Calendar`).
  - Search: The candidates (Persimmon Ridge, Rosenbaum, Nesbit, Vasilas, Vieira, Transcontinental, Entergy, Barfield, Grunsfeld, West Oaks) cite or quote the Code Construction Act, including § 311.005(10)'s "seven consecutive days", in unrelated settings. None decides whether "one week" in § 51.013(a)(2) is a …
  - Wider search: no further candidate
- **meaningOfDay** (LA 51.013): Is "one day" in § 51.013(a)(1) a calendar day or any 24 consecutive hours?
  - Assumed: A calendar day (`s013a1`, per-day totals).
  - Search: The packet lists no Texas opinion that cites § 51.013. A grep of the opinions directory for Labor Code §§ 51.002-.014 and .031 and for "child labor" turned up only Attorney General opinions plus the passing citations already reviewed.
  - Wider search: no further candidate
- **s014dGrade** (LA 51.031, LA 51.014, LA 51.011, GV 311.021): § 51.031(b) makes "an offense under Section 51.014(d)" Class A, but § 51.014(d) has no offense words of its own. Is employing a child under 14 in a (d) occupation Class A, or only the § 51.011 offense graded Class B by § 51.031(a)?
  - Assumed: Class A: § 51.031(b)'s reference is given effect (Gov't Code § 311.021(2), specific over general) (`minAgeGrade`).
  - Search: The candidates (In re Lee, Mancuso, Dowthitt, Meritor, City of Rockwall, Gonzales, Marx, Allcat, Strayhorn) cite Gov't Code § 311.021/.023 for general rules of statutory construction in unrelated settings. None construes § 51.031(b)'s reference to § 51.014(d) or the grade for employing a child …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LA.EmploymentDiscriminationRemedies</b> (5) — <code>TxLaw/Rules/LA/EmploymentDiscriminationRemedies.lean</code></summary>

- **feb29Anniversary** (LA 21.256, GV 311.014): When a complaint is filed on 29 February, what is 'the second anniversary of the date the complaint ... is filed' under § 21.256: 28 February or 1 March two years later?
  - Assumed: 28 February, by analogy with Gov't Code § 311.014(c) (`secondAnniversary`).
  - Search: No opinion decides what the second anniversary of a 29 February filing is under § 21.256. In re USAA (2010) holds only that § 21.256's deadline is not jurisdictional. The leap-year passages in the corpus are about a different question: Nesbit (Tex. Crim. App. 2007) computes a ten-year probation …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **mixedComplaintDeadline** (LA 21.202): When a complaint alleges sexual harassment and also another unlawful employment practice, does § 21.202(a-1)'s 300-day period govern the whole complaint, or does each other practice still have to be filed within 180 days under § 21.202(a)?
  - Assumed: Each allegation on its own clock: the other practice is dismissed under § 21.202(b) if late under (a) (`s202b`), not the whole-complaint reading (`s202bWhole`).
  - Search: H.B. 21 added the 300-day period in § 21.202(a-1), effective 2021-09-01. Every candidate opinion is older than that (Chatha 2012, Specialty Retailers v. DeMoranville 1996, Lueck 2010, Moore 1998, San Antonio Water System 2013, and others), so none could rule on how (a-1) applies to a complaint that …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **poolingYears** (LA 21.2585): Under § 21.2585(e), must the 20 or more calendar weeks all fall in the current calendar year or all in the preceding one, or may weeks of the two years be added together?
  - Assumed: All in one year (`employeesForCap`), not pooled (`employeesPooled`).
  - Search: No opinion decides whether weeks from the current and preceding calendar years can be added together under § 21.2585(e). The candidates quote (e) or apply the cap without reaching this question. The only nearby reading is about which year is 'current' (Morrison, in the Austin court of appeals and …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **headcountForCap** (LA 21.2585): Under § 21.2585(e), how is 'the requisite number of employees ... for each of 20 or more calendar weeks' applied to the bands of (d), which have upper limits, when the headcount varies, so that a respondent meets two bands' ranges for 20 weeks, or none?
  - Assumed: The headcount is the largest number employed in each of 20 or more weeks of one year (a floor), and the band is the band of that number (`employeesForCap`).
  - Search: No opinion decides how § 21.2585(e)'s 20-week requirement fits the (d) bands when the headcount varies. The cases that cite § 21.2585 (Zeltwanger, Safeshred, Wackenhut, Morrison, Nicholas, and others) apply the cap to undisputed employee counts. The Austin court's Morrison opinion (unpublished in …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **accommodationBackPay** (LA 21.128, LA 21.258, LA 21.125): When the respondent demonstrates the good faith accommodation efforts of § 21.128(c), so that 'damages may not be awarded under Subchapter F', may the court still award back pay?
  - Assumed: Yes: back pay is equitable relief under § 21.258(b), not damages, and only damages are barred (`totalMoney`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LA.MinimumWageAct</b> (5) — <code>TxLaw/Rules/LA/MinimumWageAct.lean</code></summary>

- **meaningOfUnpaidWages** (LA 62.201): Are 'the unpaid wages' of § 62.201 the shortfall below the minimum wage, or all wages left unpaid for the hours in question?
  - Assumed: The shortfall below the minimum wage due (`unpaidWages`).
  - Search: No holding. Flores v. Millennium Interests, 185 S.W.3d 427 (Tex. 2005) (894686/2833456/9512889) quotes § 62.201 only as an example of a statute that uses 'liquidated damages' to mean a penalty; it does not decide what 'the unpaid wages' are. Abatement Inc. v. Williams (14th COA 2010, 2992602) cites …
  - Wider search: no further candidate
- **violationsListed** (LA 62.201): Does § 62.201's list ('Section 62.051, 62.052, 62.053, or 62.054') create separate violations, or name the rules (§§ 62.052–62.054) used to decide whether the § 62.051 minimum wage was paid?
  - Assumed: The latter: liability arises only through a shortfall under § 62.051 computed with §§ 62.052–62.054 (`s201`, `unpaidWages`, `wagePaid`, `hoursDue`).
  - Search: No holding. The same candidates (Flores, 185 S.W.3d 427; Abatement Inc. v. Williams) only mention § 62.201 in passing, about liquidated damages as a penalty and about the existence of a private cause of action. Neither decides whether §§ 62.052–62.054 are separate violations or rules for applying § …
  - Wider search: no further candidate
- **leapDayAnniversary** (LA 62.202, GV 311.005, GV 311.014): When unpaid wages are due on February 29, is the 'second anniversary' under § 62.202 February 28 two years later, as Gov't Code §§ 311.005(12) and 311.014(c) point, or March 1?
  - Assumed: February 28, counting 24 months under §§ 311.005(12) and 311.014(c) (`secondAnniversary`).
  - Search: No opinion decides a February 29 'second anniversary' under § 62.202. Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007) and the other candidates deal with counting limitations or probation periods generally. Nesbit's leap-year discussion of § 311.014(c), including a February 28 month-end …
  - Wider search: no further candidate
- **tippedMealCredit** (LA 62.052, LA 62.053): For a tipped employee, is the § 62.053 meal and lodging credit added to the amount § 62.052(a) takes from 29 U.S.C. § 203(m), or is it already part of that amount?
  - Assumed: Added on top; the § 203(m) amount is taken to exclude board and lodging (`wagePaid`, `amount3m`).
  - Search: The packet lists no candidate opinions for §§ 62.052/62.053, and nothing on disk addresses the tipped-employee meal or lodging credit.
  - Wider search: no further candidate
- **measuringPeriod** (LA 62.051): Over what period is compliance with § 62.051 measured: each hour separately, the workweek, or the pay period?
  - Assumed: The pay period: the minimum wage times the hours due, against the total wage paid (`s051`, `compliant`), not hour by hour (`perHourCompliant`).
  - Search: No opinion on disk answers it. The only court candidate is Clark v. Binder (Tex. App.—Austin 2024, opinion 9994761). It is a child-support case that cites § 62.051 in a footnote only to work out what a person would earn at $7.25 an hour, so it is a passing citation and not a holding on the …
  - Wider search: no further candidate

</details>

<details><summary><b>LA.PaydayLawDeadlines</b> (9) — <code>TxLaw/Rules/LA/PaydayLawDeadlines.lean</code></summary>

- **weekendExtensionApplies** (LA 61.051, LA 61.054, LA 61.014, LA 1.002, GV 311.014): Does Gov't Code § 311.014(b), applied by Labor Code § 1.002 'except as otherwise expressly provided', extend the 180-day claim deadline of § 61.051(c) (called 'a matter of jurisdiction'), the 21-day hearing-request deadline of § 61.054(b) and the six-day final-pay deadline of § 61.014(a) when the last day is a Saturday, Sunday or legal holiday?
  - Assumed: Yes, for all three (`s051c`, `s054b`, `s014a`); the literal counts are kept as `s051cLiteral` and `s054bLiteral`.
  - Search: No candidate applies Gov't Code § 311.014(b) to a Labor Code ch. 61 deadline. Nesbit, Reynoso, Vieira, Garza, Edwards Aquifer, Dorchester, Carpinteyro and Suretec all apply § 311.014 to other statutes. Igal v. Brightstar, 250 S.W.3d 78 (Tex. 2008), held only that the 180-day period of § 61.051 is …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **unlawfulDesignation** (LA 61.012, LA 61.011): Has an employer whose designated paydays do not meet § 61.011 (for example one payday a month for a non-exempt employee) failed 'to designate paydays', so that § 61.012(b) makes its paydays the 1st and 15th?
  - Assumed: No: the default applies only when no paydays were designated (`s012b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **nearlyEqualPeriods** (LA 61.011): Under § 61.011(c), when are two semimonthly pay periods 'as nearly as possible' of an equal number of days?
  - Assumed: When they together cover the month and differ by at most one day (`s011c`).
  - Search: The candidates (Igal, Tryco, Abatement v. Williams) only describe § 61.011 in general terms. No opinion on disk construes 'as nearly as possible' an equal number of days under § 61.011(c).
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **partialNonpaymentCounts** (LA 61.019): Under § 61.019(c), does a pay period count as one 'during which the employee earns wages that the employer fails to pay' when the employer paid part but not all of the wages earned, and must the (b)(3) demand be made for that period's wages?
  - Assumed: Yes to both: a period counts when its wages were demanded and less was paid than earned (`Period.unpaidAfterDemand`, `s019c`).
  - Search: Igal cites § 61.019 only to note that nonpayment of wages is a crime. Celanese v. Johnston (13th Dist. 2005) cites it for the proposition that an at-will employee must be paid for work already done. Neither construes the per-pay-period offense in § 61.019(c), partial payment, or the demand …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **wagesInQuestionOrClaimed** (LA 61.053): Under § 61.053(c)(1), when the wages claimed and the wages found to be in question differ, which amount caps the administrative penalty?
  - Assumed: The text is treated as naming one figure, supplied as the single input to `s053c`; which of the two amounts it is, is left to the caller.
  - Search: Six Brothers Concrete Pumping v. TWC (Tex. 2025, concurrence), Hays County v. Carnes (15th Dist. 2025) and Abatement v. Williams (14th Dist. 2010) mention § 61.053 only in general terms, about bad-faith penalties or as a comparison. None of them decides which amount caps the penalty under § …
  - Wider search: no further candidate
- **intentsFoundOnce** (LA 61.019): For the separate offenses of § 61.019(c), must the intents of (b)(1) and (b)(2) be proved for each pay period, or once for the employment?
  - Assumed: Once for the whole employment (`CrimFacts.intendsToAvoid`, `CrimFacts.intendsToContinueEmploying`, `s019c`).
  - Search: No candidate construes the mental-state elements of § 61.019(b)(1)-(2). Igal and Celanese cite § 61.019 only in passing.
  - Wider search: no further candidate
- **nextPaydayStrictlyAfter** (LA 61.014): Under § 61.014(b), if an employee leaves other than by discharge on a regularly scheduled payday, is that day or the following payday 'the next regularly scheduled payday'?
  - Assumed: The first scheduled payday strictly after the day the employee leaves (`s014b`); the same-day reading is `s014bSameDay`.
  - Search: Tryco v. Robinson (1st Dist. 2012) cites § 61.014 only in a dissent, in passing, without deciding which payday counts. Coleman v. Sitel, 21 S.W.3d 411 (Tex. App.—San Antonio 2000), mentions § 61.014 only in its background and decides plenary-power questions. Neither addresses an employee who leaves …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **monthIsCalendarMonth** (LA 61.011): In § 61.011(a)-(b), is 'at least once a month' / 'at least twice a month' measured per calendar month, per rolling month, or as an average over the year?
  - Assumed: Per calendar month: every calendar month must receive the required number of paydays (`s011a`, `s011b`, via `fewestPaydaysInAMonth`).
  - Search: Igal, Tryco and Abatement v. Williams mention § 61.011 only in general descriptions of the Payday Law (that wages are paid on regularly scheduled paydays, at least twice a month). None of them decides how a 'month' is measured.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **paydayDeadlineNotExtended** (LA 61.014, GV 311.014): When the 'next regularly scheduled payday' of § 61.014(b) falls on a Saturday, Sunday or legal holiday, does § 311.014(b) move the deadline to the next business day?
  - Assumed: No: (b) names a payday, not a period of days, so the payday itself is the deadline (`s014b`).
  - Search: The candidates are the same general § 311.014 cases (Nesbit, Reynoso, Garza, Edwards Aquifer, Dorchester, Carpinteyro, Suretec). None of them deals with a § 61.014(b) payday that falls on a Saturday, Sunday or legal holiday.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LA.UnemploymentBenefitAmount</b> (11) — <code>TxLaw/Rules/LA/UnemploymentBenefitAmount.lean</code></summary>

- **trainingWaitingWeek** (LA 207.021, LA 207.022, LA 207.023): Do §§ 207.022(b) and 207.023(b)(3) let a week spent in approved training count as a waiting period week although the individual was not available for work (§ 207.021(b)(5))?
  - Assumed: Yes: (b)(5) is a provision relating to availability, so approved training lifts that part of it (`s021_b5`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **wagesAreWageCredits** (LA 207.002, LA 207.021, LA 207.004): Are the base-period 'wages' of § 207.002(a) and the 'benefit wage credits' of § 207.021(a)(6) the same quarterly figures, or can § 207.004(b) (no reuse of wages) make the credits smaller than the wages?
  - Assumed: The same figures (`BasePeriod`); § 207.004(b) is not modelled.
  - Search: No candidate opinion decides whether § 207.004(b) can make the § 207.021(a)(6) benefit wage credits smaller than the § 207.002(a) base-period wages. Harris County Appraisal District (519 S.W.3d 113) and TWC v. HCAD (488 S.W.3d 843) cite § 207.004 only for whether appraisal-board service is …
  - Wider search: no further candidate
- **fractionOfACent** (LA 207.002): § 207.002(c)(1)-(2) speak of 1-49 and 50-99 cents. How is a computed maximum or minimum adjusted when its fraction of a dollar falls outside both limbs, e.g. $545.496 (between 49 and 50 cents)?
  - Assumed: To the nearest multiple of $1, the words both limbs use (`s002_c`): $545, not $546 as rounding to the cent first would give (`s002_cCentsFirst`).
  - Search: No opinion on disk addresses the § 207.002(c) rounding of the statewide maximum or minimum. The candidates cite § 207.002 only in passing.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **b5EitherFails** (LA 207.021): Under § 207.021(b)(5), is a week barred as a waiting period week when the individual fails either (a)(3) (able) or (a)(4) (available), or only when both fail?
  - Assumed: Either failure bars the week (`s021_b5`).
  - Search: No opinion on disk cites § 207.021(b). Wichita County (548 S.W.3d 489) lists the (a)(3)-(5) able, available and seeking-work requirements but says nothing about how they bear on a waiting period week.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **cNotS006ForLimits** (LA 207.002, LA 207.006): Are the statewide maximum and minimum weekly benefit amounts adjusted by § 207.002(c) (round to nearest $1) or by § 207.006 (always up to the next $1)?
  - Assumed: § 207.002(c), as the specific rule (`s002_limits`); § 207.006 applies to the individual's rate (`s002_a`).
  - Search: No opinion on disk cites § 207.006 or discusses how the statewide maximum and minimum are adjusted to a whole dollar.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **a7WhichBenefitAmount** (LA 207.021): In § 207.021(a)(7), is 'the individual's benefit amount' the amount for the new benefit year, or the amount from the most recent prior benefit year?
  - Assumed: The present benefit amount, as in (a)(6)(B) (`s021_a7`).
  - Search: The only relevant opinion is Ogbodiegwu v. Daniel (opinion 9399692, 3d Dist. Austin, 2023), a memorandum opinion with no reporter citation. When applying § 207.021(a)(7), it multiplied the claimant's prior-year rate ($535) by six to get $3,210. That is the opposite of the file's assumed answer, …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **aDash2CapAfterCDash1** (LA 207.002): Is the cap in § 207.002(a-2), 'the maximum weekly benefit amount computed under Subsection (b)', the maximum as (c) and the $14 limit of (c-1) leave it, or (b)'s 47.6 percent alone?
  - Assumed: The maximum as (c) and (c-1) leave it (`s002_limits` fed to `s002_aDash2`); otherwise (c-1) would have no effect on a payment.
  - Search: No opinion on disk discusses the § 207.002(a-2) cap or how it relates to (c-1).
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **waitingPeriodIsOneWeek** (LA 207.021): Is the 'waiting period of at least seven consecutive days' of § 207.021(a)(8) met by one 'waiting period week' that (b) lets count, or can it require more than one week, each tested under (b)?
  - Assumed: One week of at least seven consecutive days that (b) lets count (`s021_a8`).
  - Search: Wichita County (548 S.W.3d 489) quotes § 207.021(a)(8), but only to describe the eligibility criteria and the County's argument. It does not decide whether the waiting period is one week or more. A grep of all 3,103 opinions for 'waiting period' found nothing else about unemployment benefits.
  - Wider search: no further candidate
- **rateFromExactWages** (LA 207.002, LA 207.006): When 1/25 of the best quarter's wages under § 207.002(a) is not a whole cent, does § 207.006 raise the exact amount to the next $1, or is the fraction of a cent dropped first (so $2,500.01 gives $101 or $100)?
  - Assumed: The exact amount is raised to the next $1 (`s002_a`).
  - Search: No opinion on disk cites § 207.006, and none addresses rounding 1/25 of the best quarter's wages. The candidates cite § 207.002 only in passing, as the section that grants benefits.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **eHoldsTheCeiling** (LA 207.002): In § 207.002(e), is 'the maximum benefit amount payable to an individual' on the claim date the statewide maximum then in force, or the individual's own rate then; and does a rise in the minimum during the benefit year raise a rate at the old minimum?
  - Assumed: The statewide maximum on the claim date is held for the benefit year; the minimum is the one in force for each benefit period under (a-2), so the rate rises (`s002_e`).
  - Search: No opinion on disk discusses § 207.002(e) or whether the claim-date maximum is held for the benefit year.
  - Wider search: no further candidate
- **decreaseUnlimited** (LA 207.002): § 207.002(c-1) and (d) speak only of increases. When the computed maximum or minimum is lower than last year's, does it take effect as computed?
  - Assumed: Yes: a lower computed amount is taken as computed (`s002_cDash1`).
  - Search: No opinion on disk discusses § 207.002(c-1) or (d), or a decrease in the computed maximum or minimum.
  - Wider search: no further candidate

</details>

<details><summary><b>LA.WorkersCompIncomeBenefits</b> (13) — <code>TxLaw/Rules/LA/WorkersCompIncomeBenefits.lean</code></summary>

- **disabilityDayCount** (LA 408.082, GV 311.014): In § 408.082(a)-(c), is the length of a disability ('at least one week', 'longer than one week', 'two weeks or longer') counted excluding the day it begins and including the last day?
  - Assumed: Yes, as Gov't Code § 311.014(a) counts a period of days (`Disability.days`).
  - Search: The candidates (Nesbit, Ex parte Reynoso, Garza, Edwards Aquifer, Carpinteyro, Arias, Vieira) apply Gov't Code § 311.014 to probation terms, limitations and other statutes, not to § 408.082. No opinion counts the days of a disability under § 408.082(a)-(c).
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **minimumLiftsAnyAmount** (LA 408.062, LA 408.103, LA 408.126): Does the § 408.062(a) minimum raise every weekly benefit computed under § 408.103(a) or § 408.126, even one far below it or above the employee's wage loss?
  - Assumed: Yes: the minimum lifts any amount the formula gives (`subjectTo`).
  - Search: No opinion decides whether the § 408.062 minimum lifts a benefit that is far below it or above the wage loss. Van Sickle fn. 8, Porras, DeLeon, Diehl, Joiner, Fulton and Freeman only describe TIBs/IIBs as 70 or 75 percent 'subject to' the maximum and minimum. Two candidates (10, 11) are AG opinions.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **dayOfDeathCounted** (LA 408.121, LA 408.081): Is the date of death an impairment income benefit day, given § 408.121(a)(2) ('ends on ... the date of the employee's death') and § 408.081(d) ('terminates on the death')?
  - Assumed: Yes: the day of death is the last day of entitlement (`s121aEnds`).
  - Search: Liberty Mutual v. Adcock, 412 S.W.3d 492 (Tex. 2013) is about lifetime income benefits under § 408.161, not whether the day of death is an IIB day. The other candidates (TGI v. TWCC, Molder, Rey, Porras, Milner, Law, Weeks) do not address § 408.121(a)(2) or § 408.081(d) on this point. Several …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **capBeforeOrAfterMinimum** (LA 408.103, LA 408.062): Is the § 408.103(b) cap (actual earnings for the previous year) applied after the §§ 408.061-408.062 limits named in § 408.103(a), so it can take the benefit below the minimum?
  - Assumed: Yes: the (b) cap is applied last (`s103a2`), not the minimum (`s103a2FloorLast`).
  - Search: No opinion decides the order of the § 408.103(b) cap and the § 408.062 minimum. Candidates are Accident Fund, Van Sickle, Porras, Castellow, Soriano, Freeman, Diehl, AG opinions, and op. 4075359, which is an appellate filing. None of them reaches it.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **iibPeriodStart** (LA 408.121): From what date does the § 408.121(a)(1) period of three weeks per percentage point run?
  - Assumed: From the start of entitlement, the day after maximum medical improvement (`s121a1`).
  - Search: Molder, Fulton, Joiner, DeLeon, Fireman's Fund v. Weeks and Wilson mention in background that IIBs begin the day after MMI (some loosely say 'from the date MMI is certified') and run three weeks per point. None decides from what date the § 408.121(a)(1) period is computed. Smith v. Travelers and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **eighthDayOnset** (LA 408.082): Under § 408.082(b), is a disability that begins on the eighth day after the injury one that begins 'within eight days of the occurrence'?
  - Assumed: Yes (`s082b`).
  - Search: Texas General Indemnity v. TWCC, 36 S.W.3d 635; Texas General Indemnity v. Eisler, 981 S.W.2d 744; and Mid-Century v. TWCC (Tex. App.-Austin 2006) hold only that § 408.082 does not govern impairment or lifetime income benefits. None decides whether an onset on the eighth day is 'within eight days …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **a2ControlsA1** (LA 408.103): When both § 408.103(a)(1) and (a)(2) apply (a worker under $10 an hour in the first 26 weeks), and the (b) cap makes (a)(2) the smaller amount, which governs?
  - Assumed: (a)(2), the specific clause, controls (a)(1) (`weeklyTib`).
  - Search: No opinion decides which of § 408.103(a)(1) and (a)(2) governs when both apply. Castellow fn. 5 and Garcia (quoted only inside a brief) describe (a)(2) as an adjustment for low-wage workers. Neither decides the conflict when the (b) cap makes (a)(2) smaller.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **fractionOfCent** (LA 408.103, LA 408.126): When 70 or 75 percent under § 408.103(a) or § 408.126 is not a whole number of cents, how is the benefit rounded?
  - Assumed: The fraction of a cent is dropped (`pctOf`).
  - Search: No opinion addresses rounding a fraction of a cent in a § 408.103 or § 408.126 benefit. The candidates only state the 70/75 percent formula as background.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **offeredWageBelowActual** (LA 408.103): Under § 408.103(e), when the employee actually earns more than the wage for the bona fide position offered, is the lower offered wage still deemed the earnings after injury?
  - Assumed: Yes: the offered wage replaces actual earnings whether higher or lower (`s103e`).
  - Search: In re Accident Fund Gen. Ins. Co., 543 S.W.3d 750 (Tex. 2017) (op. 6108333) describes the § 408.103(e) bona-fide-offer process as background. Its holding is about the Division's exclusive jurisdiction. It never decides whether a lower offered wage displaces higher actual earnings. The other …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **whatIsRounded** (LA 408.061, LA 408.062): In § 408.061(a)-(b) and § 408.062(a), is the state average weekly wage rounded to the nearest dollar before the percentage is taken, or is the percentage of it rounded?
  - Assumed: The product (the percentage of the wage) is rounded (`nearestDollar`).
  - Search: No opinion decides whether the state average weekly wage or the percentage of it is rounded. The candidates (TDI v. Jones, Van Sickle, Diehl, AG opinions) only paraphrase §§ 408.061-.062 or cite them for other points.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **benefitPeriodsNotExtended** (LA 408.121, LA 408.083, GV 311.014): When the last day of the § 408.121(a)(1) period or of the § 408.083 period of 401 weeks is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) extend entitlement to the next day that is not?
  - Assumed: No: § 311.014(b) is applied to the carrier's time to begin payment (`s121bOn`), not to the periods that measure how long benefits run (`s121a1`, `s083`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **previousYearAsWeekly** (LA 408.103): Is the § 408.103(b) cap, 'the employee's actual earnings for the previous year', measured as a weekly figure against the weekly benefit?
  - Assumed: Yes: a weekly figure, as (b)(1) and (b)(2) divide by 52 and 13 (`Tib.prevYearWeekly`, `s103b`).
  - Search: The only relevant text is Tex. Workers' Comp. Comm'n v. Garcia, 893 S.W.2d 504, 531-32 (Tex. 1995). In its equal-protection analysis it says the (a)(2) benefit 'cannot exceed 1/52 of the actual earnings for the previous year' and the cap 'applies only if the weekly benefit exceeds the previous …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **fiftyCentTie** (LA 408.061, LA 408.062): When 'rounded to the nearest whole dollar' in § 408.061(a)-(b) and § 408.062(a) meets exactly 50 cents, does it round up or down?
  - Assumed: Up, as Labor Code § 207.002(c)(2) does for unemployment benefits (`nearestDollar`).
  - Search: No opinion on disk construes 'rounded to the nearest whole dollar' in § 408.061 or § 408.062 (grep for 'nearest whole dollar' finds nothing). The candidates are TDI v. Jones (Tex. 2016), which is about settling supplemental income benefits, Tarrant County v. Van Sickle, City of San Antonio v. Diehl …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LA.WorkersCompRetaliation</b> (1) — <code>TxLaw/Rules/LA/WorkersCompRetaliation.lean</code></summary>

- **reportingInjury** (LA 451.001): § 451.001 protects an employee who filed a claim, hired a lawyer, instituted or caused to be instituted a proceeding, or testified. Is an employee discharged after only telling the employer of an on-the-job injury protected?
  - Assumed: Yes, when the report is in good faith (`protected_`), following Duhon v. Bone & Joint Physical Therapy Clinics (Tex. App.-Beaumont, No. 09-96-152-CV, 1997), read on FindLaw. Its reporter citation, publication and later history were not checked, and no Supreme Court of Texas answer was found, so this stays open.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LG.CivilServiceEntryEligibility</b> (4) — <code>TxLaw/Rules/LG/CivilServiceEntryEligibility.lean</code></summary>

- **englishAtCertification** (LG 143.023, LG 143.105, LG 143.1051): § 143.023(f) says each police officer and fire fighter 'must be able to read and write English'. Is that a bar to certifying an applicant as eligible for a beginning position in either department, as §§ 143.023(g), 143.105 and 143.1051 ('eligibility requirements prescribed by Section 143.023') suggest, or only a duty of serving officers?
  - Assumed: It is a certification requirement for both departments in every municipality (`baseCertifiable`, hence `certifiable`).
  - Search: No court opinion addresses § 143.023(f) or the English requirement. Reames v. Police Officers' Pension Bd. (2413976, 928 S.W.2d 628) cites § 143.023 only in passing on whether a transferred officer was 'rehired' for pension purposes. In re Lankford (4049223) and City of New Braunfels v. Tovar …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **academyCapReading** (LG 143.105): In § 143.105(2), does 'of which not more than 12 hours' credit may be earned for training at the police officer training academy' only stop academy hours beyond 12 from counting toward the 60, or does an applicant whose college credit includes more than 12 academy hours fail the route?
  - Assumed: Academy hours beyond 12 simply do not count; they do not disqualify: the route is met when other hours plus at most 12 academy hours reach 60 (`s105_2`, `countedHours`).
  - Search: No candidate decides § 143.105(2)'s academy-hour cap. Both City of Harlingen v. Alvarez texts (1397393, 204 S.W.3d 452, and the rehearing concurrence/dissent 2922902) cite '§ 143.105' only as de novo judicial review of a civil service commission decision. That points to a different provision, not …
  - Wider search: no further candidate
- **overlongExtension** (LG 143.027, LG 143.105): Below 1.9 million, if a commission rule extends probation by more than the six months § 143.027(a) allows, is the extension void, leaving one year, or good for six months, for the age at 'the end of the probationary period' under § 143.105?
  - Assumed: Void: `lawful` counts an extension only if `extensionWithinLimits` holds, so one over six months adds nothing.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **fiveYearsAcrossLicensors** (LG 143.105): Under § 143.105(3), may the five years of full-time employment as a licensed peace officer be made up of months licensed under (A) (TCOLE) and months licensed under (B) (an equivalent entity in another state), or must all five years be under one of them?
  - Assumed: Months under (A) and (B) add up, each month counted once (`s105_3`, with the invariant on `otherStateMonths`).
  - Search: No opinion construes § 143.105(3)(A)/(B) at all. Harlingen v. Alvarez (1397393, 2922902) cites § 143.105 only for de novo review, and the rest are Attorney General opinions. A corpus-wide grep for 143.105 and 143.1051 turned up no other relevant opinion.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LG.ConsolidatedCourtCosts</b> (6) — <code>TxLaw/Rules/LG/ConsolidatedCourtCosts.lean</code></summary>

- **localFeeOldOffense** (LG 134.101, LG 134.102, LG 134.103, GV 51.608): Does Government Code § 51.608 make a defendant convicted in a district or county court on or after January 1, 2020, of an offense committed before that date, pay the local consolidated fee of Chapter 134, a cost that did not exist when the offense was committed?
  - Assumed: Yes: Chapter 134 is law in effect on the date of conviction (`localFeeOn`). Bradshaw v. State (Tex. Crim. App. 2024) decides the point for the state fee of § 133.102 only, and reports an earlier court of appeals decision (Hayes v. State, Tyler 2021) applying the local fee only to offenses committed on or after January 1, 2020.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Unpublished Tyler opinions (also Hayes v. State, 2021) hold the OPPOSITE of the assumed reading: the local fee applies only to offenses committed on or after January 1, 2020. None is published, and all the Tyler ones predate Bradshaw v. State (Tex. Crim. App. 2024), which decided the state fee only. Gates (do not publish) notes an uncontested local fee. Worth a second look at the assumed reading.
- **enhancedClassC** (LG 133.102, LG 134.103, PE 12.43, AL 106.041, AL 106.071): Is a conviction of an offense designated Class C that a repeat provision makes punishable by confinement in jail (Penal Code § 12.43(c), Alcoholic Beverage Code §§ 106.041(c), 106.071(c)) still a conviction of a "nonjailable misdemeanor offense" under § 133.102(a)(3) and § 134.103(a), and if not, which fee, if any, is owed?
  - Assumed: It is not nonjailable, and not "a Class A or Class B misdemeanor" either, so `stateFee` and `localFee` return 0 (`Case.isNonjailable`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **floorsAbsolute** (LG 133.102, LG 134.101, LG 134.102, LG 134.103): Are the minimum percentages of § 133.102(e) and §§ 134.101(b)–134.103(b) ("may not receive less than") absolute, or does "to the extent practicable" in the same sentence also qualify them, so that whole-cent rounding below a floor is allowed?
  - Assumed: Absolute, as read in `e_whole_cents_need_10000` and its relatives; the alternative reading is noted, and no definition assigns the rounding residue.
  - Search: No opinion decides whether the minimum percentages in § 133.102(e) or §§ 134.101(b)–134.103(b) are absolute, or whether "to the extent practicable" relaxes them to allow whole-cent rounding. Salinas (CCA 2017), Peraza, Cardenas, Johnson, Allen, Horton and Aviles-Barroso deal with the …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **gapOffenseFee** (LG 133.102, LG 134.102, PE 12.41, HS 751.011): Does a person convicted of a jailable misdemeanor that no statute designates Class A or B (e.g. Health and Safety Code § 751.011(b)) owe a consolidated fee under § 133.102(a) or §§ 134.101–134.103, for example by treating it as Class B under Penal Code § 12.41(2) despite that section's "for purposes of this subchapter" limit?
  - Assumed: No: no subdivision applies and `stateFee` and `localFee` return 0.
  - Search: No opinion decides whether a consolidated fee is owed on conviction of a jailable misdemeanor that no statute classifies as Class A or B. The candidates (Tapps, Rhine, Gutierrez, Childress, Blume, Phifer, Jones, Passmore) apply Penal Code § 12.41 only to classify prior convictions for enhancement. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whatIsNonjailable** (LG 133.102, LG 134.103, PE 12.23): Which offenses are a "nonjailable misdemeanor offense" under § 133.102(a)(3) and § 134.103(a): every Class C misdemeanor, every misdemeanor (classified or not) for which jail is not a possible punishment, and every criminal violation of a municipal ordinance?
  - Assumed: Yes: a Class C misdemeanor (fine only, Penal Code § 12.23) and an unclassified misdemeanor not punishable by jail are nonjailable, and ordinance violations are taken to be one of these (`Offense.isNonjailable`).
  - Search: No opinion on disk decides what counts as a "nonjailable misdemeanor offense" under § 133.102(a)(3) or § 134.103(a). I checked the candidates: Salinas (CCA 2017) majority and Hervey concurrence, Allen (1st COA 2018) and Shearer (14th COA 2006, a memorandum opinion) only quote the fee bands. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **njAsAppropriate** (LG 134.103, LG 134.051): Where § 134.103(b)(1) and (3) name alternative funds "as appropriate", which fund receives the share: in a justice court the county funds; in a city that keeps a consolidated municipal court building security and technology fund, that fund for both items; otherwise the separate municipal funds?
  - Assumed: Exactly that routing (`NJItem.dest`).
  - Search: The packet lists no Texas opinion citing § 134.103 or § 134.051. A search of the opinions directory for "134.10[1-3]" found only Bradshaw (CCA 2024, a passing reference to § 134.101) and Gates (2nd COA 2023, a list of fees assessed). Neither addresses the "as appropriate" routing of the funds. Stub …
  - Wider search: no further candidate

</details>

<details><summary><b>LG.MunicipalPlatShotClock</b> (8) — <code>TxLaw/Rules/LG/MunicipalPlatShotClock.lean</code></summary>

- **defectiveDisapprovalIsFailureToAct** (LG 212.009, LG 212.0091): Is a timely disapproval whose statement fails § 212.0091 a failure to 'approve, approve with conditions, or disapprove a plat within the prescribed period' under § 212.009(d), so that the certificate of failure to act must issue on request?
  - Assumed: No: `s009d` treats any action within the period, compliant or not, as acting, so no (d) certificate issues (approval by law under (a) still follows).
  - Search: No opinion construes the current § 212.009(d) together with § 212.0091. Hedwig Village 2002, Howeth 2008 and London 2021 dealt with certificates of no action under the pre-2019 text ('fails to act'), which had no written-statement requirement. None of them decides whether a timely but defective …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **conditionalStartsGoverningPeriod** (LG 212.009): Does a conditional approval by the planning commission make the plat 'approved by the planning commission' under § 212.009(b), starting the governing body's 30 days?
  - Assumed: No: `s009bStart` starts (b)'s period only on approval by action or by law (`approvalDate`), not on a conditional approval.
  - Search: Conditional approval under § 212.009(a)-(b) exists only since 2019. No opinion construes whether a conditional approval by the commission starts the governing body's period under (b). London v. Rick Van Park (Dallas 2021, memorandum opinion) applied the pre-2019 text and decided only who the …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **actionBeforeClock** (LG 212.009): Under § 212.009(a), (b) and (b-1), is an action taken before the period begins (before a required groundwater certification is submitted) an action 'within that period'?
  - Assumed: Yes: `timely` treats any action as in time while no clock runs.
  - Search: No candidate addresses action taken before a (b-1) groundwater clock starts. Howeth and Hedwig Village concern whether the old 30-day rule applies to preliminary or non-recordable plats. Norhill and London concern whether a plat was filed at all.
  - Wider search: no further candidate
- **rollOnlyFinalDay** (LG 212.009, GV 311.014): When § 212.009(b-2) extends the 30-day period, does GV § 311.014(b) carry only the final last day past a closed day, or first the end of the unextended period and then the extension's end as well?
  - Assumed: Only the final last day (`lastDay` rolls the day `30 + extTotal es` after `s` once).
  - Search: No opinion addresses how GV § 311.014(b) applies to a period extended under § 212.009(b-2). The GV § 311.014 candidates (Nesbit, Reynoso, Edwards Aquifer Auth. v. Chemical Lime, Garza v. TABC, Vieira) concern other statutes' deadlines, not this one.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **defectiveConditionalApproval** (LG 212.009, LG 212.0091): If a body approves with conditions in time but its written statement does not meet § 212.0091, is the plat conditionally approved, or approved by law under the second sentence of § 212.009(a) or (b), which speaks only of disapproval?
  - Assumed: Conditionally approved: `stageResult` gives `.conditional` for a timely conditional approval whether or not `complies` holds.
  - Search: The question depends on § 212.0091 and conditional approval, both added in 2019 (H.B. 3167) and amended in 2023 (H.B. 3699). No candidate construes § 212.0091. All substantive 212.009 opinions on disk read the pre-2019 text, which had no conditional approval.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **groundwaterPeriodLength** (LG 212.009, GV 311.014): Under § 212.009(b-1) the 30-day period 'begins on the date' the groundwater certification is submitted. Is that day the first of the 30 (ending 29 days later), or excluded under GV § 311.014(a) (ending 30 days later)?
  - Assumed: Excluded: the period ends 30 days after submission, as under (a) (`s009aStart` feeds `lastDay`, which adds 30).
  - Search: No opinion construes the 'begins on the date' language in § 212.009(b-1). Nesbit v. State (Tex. Crim. App. 2007) counts the first day of a probation term under the community-supervision statute. That is a different statute and a different question, so it is not a holding on (b-1).
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **failedExtension** (LG 212.009): What does an extension that does not meet § 212.009(b-2) do, in particular one agreed for more than 30 days: nothing, or 30 days, or the full agreed term?
  - Assumed: Nothing: `extensionDays` counts an extension only if `b2` holds, so one over 30 days, or one without (b-2)(1) or (2), adds 0 days.
  - Search: Subsection (b-2) extensions were added by H.B. 3167 (eff. 2019-09-01) and amended by H.B. 3699 (eff. 2023-09-01). No candidate opinion construes (b-2). The pre-2019 opinions (Howeth 2002/2007/2008, Annetta South 2014, Sheffield 2004) read the old 'act on a plat' text, which had no extensions. …
  - Wider search: no further candidate
- **approvalByLawDate** (LG 212.009): On what date is a plat 'approved by the inaction of the commission' under § 212.009(a) and (b): the last day of the period, or the day after it?
  - Assumed: The last day of the period (`byLaw`), so the governing body's period under (b) starts then.
  - Search: No opinion decides the date on which a plat approved by inaction counts as approved, or when (b)'s second period starts. Howeth 2008 (259 S.W.3d 877) and Hedwig Village 2002 (73 S.W.3d 389) concern whether certificates of no action had to issue under the pre-2019 text. Neither fixes the approval …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>LG.PublicPurchasingThresholds</b> (5) — <code>TxLaw/Rules/LG/PublicPurchasingThresholds.lean</code></summary>

- **splitBelowThreshold** (LG 252.062, LG 262.034, LG 252.021, LG 262.023): Is it an offense under § 252.062(a) or § 262.034(a) to make separate, sequential, or component purchases to avoid competitive bidding when the purchases together would not have exceeded $100,000, so that § 252.021(a) or § 262.023(a) would not have required bidding?
  - Assumed: Yes: the offense asks only for the purpose to avoid the requirements (`s252_062a`, `s262_034a`).
  - Search: No Texas court opinion on disk decides whether making split purchases to avoid bidding is an offense when the purchases together stay below the threshold. Courts mention § 252.062 or § 262.034 only in passing: Securtec v. County of Gregg (1635499) cites them on remedies, City of Fort Worth v. Lane …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **specificIntent** (LG 262.023, LG 1.002, GV 311.021): In § 262.023(c), is the "specific intent to avoid" of the office-supplies sentence the same mental state as the "intent of avoiding" of the first sentence, so that the second sentence adds nothing, or a stricter one? GV § 311.021(2), applied by LG § 1.002, presumes the entire statute is intended to be effective.
  - Assumed: A stricter one: `countyAmount` takes the two as separate inputs, and a specific intent counts only together with the intent.
  - Search: The candidates are general cases on statutory construction and mental state (State v. Mancuso, Dowthitt, Morris, Clinton, In re Lee, PPG, and others). None of them construes § 262.023(c), and no opinion on disk compares its 'specific intent to avoid' with its 'intent of avoiding'.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **b1Scope** (LG 262.023): Does the anticipation-note cap of § 262.023(b-1) bind a county that uses a Chapter 2269 method for a contract that § 262.023(a) does not cover (an expenditure of $100,000 or less), or only one that complies with Chapter 2269 "as provided by Subsection (a)(3)", that is, a contract over $100,000?
  - Assumed: Only a contract (a) covers: `s262_023b1_exceeded` requires `s262_023a`.
  - Search: No court opinion construes the anticipation-note cap in § 262.023(b-1). Every candidate in the packet except Hutto Citizens Group is an Attorney General opinion, and Hutto does not address subsection (b-1). A grep of the whole opinion corpus for '262.023(b-1)' or 'anticipation note' finds only …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **dHubFailure** (LG 252.021, LG 252.0215, LG 252.062): When a municipality buys under § 252.021(d), to which "This chapter does not apply" but which "shall also comply with the requirements of Section 252.0215", and an officer knowingly fails to contact the HUBs, is that a Class B offense under § 252.062(b) (a violation of § 252.021), a Class C offense under § 252.062(c) (a violation of § 252.0215), or no offense because the chapter does not apply?
  - Assumed: Class B under § 252.062(b): `s252_021d_breached` makes `complies252_021` false.
  - Search: No court opinion construes § 252.0215 or how § 252.021(d) interacts with the penalties in § 252.062. The only files on disk that mention § 252.0215 or historically underutilized businesses are filed briefs (11130608, 11130609, 4038401) and an Attorney General opinion (9386094). Griffith v. …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **bestValueScope** (LG 252.021): Does the best-value determination of § 252.021(c) bind a governing body that only considered a method other than competitive sealed bidding but then bid, and does it reach purchases of $100,000 or less, for which § 252.021(a) requires no method?
  - Assumed: No to both: `s252_021c` tests the method used, and `complies252_021` checks it only where `s252_021a` holds.
  - Search: No opinion decides how far the best-value determination in § 252.021(c) reaches. Griffith (4057812/4078337) holds only that § 252.021 did not apply because the contracts required no municipal expenditure. It rejects the argument from City of Fort Worth v. Lane that a city using chapter 252-like …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>NR.OilGasProceedsTiming</b> (12) — <code>TxLaw/Rules/NR/OilGasProceedsTiming.lean</code></summary>

- **titleDisputeScope** (NR 91.402): Does 'a dispute concerning the title' in § 91.402(b-1) cover only (b)(1)(A), or also a reasonable doubt as to clear title under (b)(1)(B)(ii) or a title-opinion requirement under (b)(1)(C)?
  - Assumed: Only (b)(1)(A) (`b_1` lifts the bar only when the ground relied on is `.A`).
  - Search: Subsection (b-1) was added by S.B. 1259, effective May 24, 2021. No opinion on disk cites (b-1). Freeport-McMoRan v. 1776 Energy Partners (Tex. 2023) applies (b)(1)(A) and (b)(1)(B)(ii) only as grounds for withholding without interest, not to the (b-1) bar on contract claims. Koopmann (547 S.W.3d …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **formDOrderUnderE** (NR 91.402): Does refusing to sign a division order in the form of § 91.402(d) count, under (e), as refusing one 'which includes only the provisions specified in Subsection (c)', although the (d) form contains terms (e.g. the $100 accrual clause) not listed in (c)(1)?
  - Assumed: Yes: (d) says it satisfies (c), so such a refusal is `.refusedOnlyC` and lets the payor withhold without interest (`e`).
  - Search: Coastal Oil & Gas v. Roberts (13th Dist. 2000, opinion 2919046, no reporter citation) holds that § 91.402(d) applies to oil payments only. Because its division order was for a gas well, the order had to meet (c)(1), and its extra indemnity term barred withholding under (e). It does not decide …
  - Wider search: 8 more candidates, a lead not recorded: Coastal v. Coates holds the § 91.402(d) form applies to oil but not gas payments, and a gas order with terms beyond (c)(1) cannot support withholding. Whether refusing the (d) form for oil counts under (e) was not decided. The DivisionOrder.refusedOnlyC docstring counts a (d)-form order without saying oil only.
- **noticeRateIncrease** (NR 91.407, NR 91.403): In § 91.407(d), is a rate 'two percent more than the rate provided by' § 91.403 that rate plus two percentage points, or that rate increased by two percent of itself?
  - Assumed: Plus two percentage points (`rateBp` adds 200 basis points).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **laterMonthDeadline** (NR 91.402): Under § 91.402(a), is production sold in a month after the month of first sale due on its own (a)(1)/(a)(2)/lease deadline, or not before the 120-day first-sale deadline (the later rules applying only 'After that time')?
  - Assumed: The later of the 120-day deadline and the month's own deadline (`deadline`), not the month's own deadline alone (`deadlineEachMonth`).
  - Search: No candidate opinion decides whether production sold in the months after the first sale is due on its own 60/90-day (or lease) deadline or not before the 120-day first-sale deadline. Leavitt v. Ballard (540 S.W.3d 164), Devon v. Apache (550 S.W.3d 259), Holland v. EOG and Harrison v. Bass only …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **interestAfterGroundEnds** (NR 91.403, NR 91.402): Once a § 91.402(b) or (e) ground for withholding ends, does § 91.403(a) interest begin to run, and from when, given § 91.403(b) says (a) 'does not apply where payments are withheld or suspended ... because of the conditions enumerated'?
  - Assumed: Interest runs from the day the ground ends, or from the (a) deadline if later (`interestStart`), not never (`interestStartLiteral`).
  - Search: No opinion decides whether, or from when, § 91.403(a) interest runs once a § 91.402(b)/(e) ground ends. Concord Oil (966 S.W.2d 451, 461-63, Tex. 1998), Leavitt, Prize Energy (345 S.W.3d 537) and Gore Oil v. Roosth (158 S.W.3d 596) hold only that no interest is owed while a title dispute exists, …
  - Wider search: 8 more candidates, a lead not recorded: Headington Oil v. White: a title dispute ended prejudgment-interest liability; accrual after the ground ends was not decided.
- **proceedsDueOnAWeekend** (NR 91.402): § 91.402(a) says proceeds are paid 'on or before' a day counted from the month of sale. If that day is a weekend or holiday, does Gov't Code § 311.014(b) allow payment on the next business day without interest?
  - Assumed: Yes: the time limit is extended (`deadlineOn`), and § 91.403(a) interest begins only when the extended limit expires (`interestStart`). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **b1WhichGround** (NR 91.402): When a payment could be withheld under § 91.402(b) on several grounds at once, does (b-1)'s exception 'for a dispute concerning the title' turn on the ground the payor relied on, or on whether a title dispute exists at all?
  - Assumed: On the ground the payor relied on (`b_1 g relied`).
  - Search: No opinion on disk addresses (b-1), which took effect in 2021. The pre-2021 cases (Koopmann; Samson v. T.S. Reed, 521 S.W.3d 26; Samson v. Bordages, 9th Dist. 2022, applying a pre-(b-1) lease that contracted around §§ 91.401-.406) deal with contract claims under the earlier text, and none asks …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **fMonthlyMeaning** (NR 91.402): Does 'remit payment of proceeds to the payee monthly' in § 91.402(f), fourth sentence, mean on the deadlines of (a), or some other monthly timetable?
  - Assumed: The deadlines of (a) (`schedule` returns `.regular`).
  - Search: No opinion on disk cites § 91.402(f) or construes 'remit payment of proceeds to the payee monthly'.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **fAllWellsTotal** (NR 91.402): In § 91.402(f), do the $10 and $25-$100 thresholds of the second to fourth sentences ('owes the payee') measure the same total 'for production from all oil or gas wells' as the first sentence, or something narrower (per well or per property)?
  - Assumed: The same all-wells total (`f1`-`f4` take one `owed`).
  - Search: No opinion on disk cites § 91.402(f) or construes its $10, $25 and $100 thresholds.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **leaseFrequencyAsDays** (NR 91.402): Under § 91.402(a), second sentence, how is 'the frequency of payment specified in a lease or other written agreement' turned into a due date for a month's production?
  - Assumed: As a number of days after the end of the month of sale (`aSubsequent`, `Sale.leaseDays`).
  - Search: No opinion construes how 'the frequency of payment specified in a lease' becomes a due date. BBX Operating v. American Fluorite (9th Dist. 2021, no reporter) applied a Rule 11 agreement to pay 'by the 25th day of each month' and Samson v. T.S. Reed applied lease interest terms. Neither interprets …
  - Wider search: 8 more candidates, a lead not recorded: BBX applies an agreement's own terms only.
- **noticeRateOnAgreedRate** (NR 91.407, NR 91.403): When a written agreement specifies the interest rate under § 91.403(a), does § 91.407(d) add its two percent to the agreed rate, or does 'the rate provided by that section' mean only the rate the statute itself sets?
  - Assumed: It adds to the agreed rate (`rateBp` adds 200 basis points to either).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noticeBeforeAddress** (NR 91.407): Is a new payor that has not received the payee's address from the operator or lessee already one 'that does not give the payee a notice required by this section' under § 91.407(d), given that (a) requires notice following a change in payor at the most recent known address and (b) starts 'Upon receipt of payee's address'?
  - Assumed: No: no notice is required until the address is received (`s407d`, `PayorNotice.addressReceived`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>NR.OilSpillPenalties</b> (6) — <code>TxLaw/Rules/NR/OilSpillPenalties.lean</code></summary>

- **fCapScope** (NR 40.251): Does § 40.251(f)'s 'not to exceed a maximum of $125,000' cap each violation's accumulated daily penalties, or all of a person's (f) penalties together?
  - Assumed: All together (`fMaxAggregate`), not per violation (`fMaxPerViolation`).
  - Search: The packet reports that no Texas opinion in the slice cites § 40.251. A grep of the opinions directory finds only string cites to §§ 40.252/40.254 (TAB v. TACB, 1515115/9645242, and briefs in 03-14-00510-CV). None addresses whether the $125,000 maximum in (f) applies to each violation or to all of …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **eClaimScope** (NR 40.251): In § 40.251(e), do 'concerning an actual or threatened unauthorized discharge of oil' and 'in response to the requirements of this chapter' qualify 'filing a claim' as well as 'reporting any information'?
  - Assumed: They qualify only the reporting branch; any material false statement in filing a claim, with fraudulent intent, is caught (`e`).
  - Search: No Texas opinion on disk construes § 40.251(e). The packet lists no candidates, and a grep finds only unrelated string cites to other sections of Chapter 40.
  - Wider search: no further candidate
- **orMeasures** (NR 40.251, GV 311.021): In § 40.251(c) ('$25,000 for each day ... or not more than $1,000 per barrel') and (d) ('$25,000 for each day ... or not more than three times the costs incurred by the fund'), does 'or' let the assessor use whichever measure gives the larger maximum, or do both ceilings bind (reading 'or' as 'and')? Which measure applies to a given discharge, and who picks it: the assessor, or the facts (for example, whether the barrels discharged can be measured)? Does (c)'s $250 daily floor apply when the per-barrel measure is used? If it does not, $0 always fits the per-barrel measure and the floor never …
  - Assumed: Either measure may be used at the assessor's option, so the greater ceiling governs (`cMax`, `dMax`), and (c)'s $250 floor applies only to the per-day measure (`cAllows`); consequently the floor never binds (`c_floor_never_binds`) and the allowed amounts can have a hole (`c_allowed_has_gap`).
  - Search: The packet's candidates (Dowthitt 1772826, Haygood dissents, Ross 9811029 and others) are listed only because they cite Gov't Code § 311.021 on unrelated statutes. None of them construes NR § 40.251(c) or (d). A grep of all 3,103 opinions for 40.251, 40.204 and 'Oil Spill Prevention' finds only …
  - Wider search: no further candidate
- **hScope** (NR 40.251, NR 40.204): Do the § 40.204 defenses, made by § 40.251(h) defenses 'to the assessment of penalties under this chapter for any unauthorized discharge of oil', bar the (b)(1) failure-to-notify penalty as well as the (c) and (d) penalties, and do they reach the criminal offenses?
  - Assumed: They bar the civil penalties of (b)(1), (c) and (d) (`b1Allows`, `cAllows`, `dMax`) and not the (f) penalties or the criminal offenses (`offenses`).
  - Search: The packet reports that no Texas opinion cites §§ 40.251 or 40.204. A grep confirms that no opinion on disk discusses the § 40.204 defenses or how far § 40.251(h) reaches.
  - Wider search: no further candidate
- **fFloorAboveCap** (NR 40.251): When § 40.251(f)'s floor of $100 per violation for each day of violation adds up to more than the $125,000 maximum (1,251 or more days), which yields?
  - Assumed: The maximum controls; the floor gives way to it (`fAllows`).
  - Search: No Texas opinion on disk construes § 40.251(f). The only Oil Spill Act mentions are string cites to §§ 40.252/40.254 in TAB v. TACB (1515115) and in briefs. None says whether the floor or the cap controls.
  - Wider search: no further candidate
- **gScope** (NR 40.251, NR 40.101): § 40.251(g) is a defense to 'a criminal offense under Subchapter C, D, or E', but the offenses are set out in § 40.251, in Subchapter F. Which offenses does (g) reach? (a)(1)-(6) are expressly acts 'in violation of Subchapter C, D, or E'; but the duty whose breach is the (b)(2) offense, to 'immediately notify the commissioner', is imposed by § 40.101(a)(1), in Subchapter C, so (b)(2) is as arguably an offense arising under Subchapter C.
  - Assumed: The offenses of (a)(1)-(6) only; not (b)(2) or (e) (`offenses`).
  - Search: The packet reports that no Texas opinion cites §§ 40.251 or 40.101. A grep confirms that no opinion on disk addresses which offenses the § 40.251(g) defense reaches.
  - Wider search: no further candidate

</details>

<details><summary><b>NR.OpenBeaches</b> (4) — <code>TxLaw/Rules/NR/OpenBeaches.lean</code></summary>

- **c013Qualifier** (NR 61.013, NR 61.0183): In § 61.013(c), does 'to which the public has acquired a right' qualify the whole definition of 'public beach', or only the 'larger contiguous area'?
  - Assumed: The whole definition: a right must have been acquired (`s61_013c_qualified`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **presumptionEffect** (NR 61.020): May the prima facie evidence of § 61.020(a) by itself support a public easement over privately owned dry beach where no prescription, dedication or custom is proven, and is the presumption constitutional? Severance says its constitutionality was not before it.
  - Assumed: No: a public beach needs a listed ground (`s61_001_8`); `s61_020a` is evidence only.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **definitionAccess** (NR 61.001, NR 61.013, NR 61.021): Do §§ 61.001(8) and 61.013(c), in leaving out 'a beach that is not accessible by a public road or public ferry as provided in Section 61.021', leave out every such beach, or only those on islands or peninsulas, which are all § 61.021(a) names?
  - Assumed: Every such beach, by the definitions' own words (`s61_001_8`, `s61_013c_qualified`); §§ 61.011(a) and 61.020(a) lose only the island and peninsula beaches of § 61.021(a).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **lineOrder** (NR 61.0171, NR 61.016): May an order under § 61.0171(a) put privately owned ground over which no right is proven in the public beach, given Severance?
  - Assumed: The text is read as written (`s61_0171a`); nothing here says it is enforceable.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>NR.RailroadCommissionPenalties</b> (5) — <code>TxLaw/Rules/NR/RailroadCommissionPenalties.lean</code></summary>

- **continuingIsOneSeries** (NR 81.0531): When each day of a continuing pipeline-safety violation is considered a separate violation under § 81.0531(b-1), do those daily violations always form one 'related series' subject to the $2 million cap?
  - Assumed: Yes: the days of one continuing violation are one related series (`S0531.oneContinuing`, and each inner list of `S0531.exposure`).
  - Search: No opinion on disk answers it. Serna and Jonnet do hold that each day of a continuing violation creates a new obligation under the old § 81.0531(b). But they never deal with the (b-1) 'related series' grouping or the $2 million pipeline-safety cap, which came later. Whether the daily violations …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **earlyActIsWithinPeriod** (NR 81.0533): Does paying, escrowing or bonding on or before the day the order is final satisfy § 81.0533(b), which speaks of acting 'within the 30-day period immediately following' that day?
  - Assumed: Yes: any day up to the end of the period counts (`S0533.timely`), not only the literal window (`S0533.bWindowLiteral`).
  - Search: No opinion addresses paying, escrowing or bonding on or before the day the order becomes final. Jonnet (877 S.W.2d 520) only recites that the order required action 'within thirty days of the order becoming final', and that BRO never complied. EnRe (unpublished, 1993) concerns a party that never …
  - Wider search: no further candidate
- **findingsConditionAssessment** (NR 81.0532): After a public hearing, are the findings of fact and written decision that § 81.0532(b) says the commission 'shall' make a condition of a valid assessment, or only a duty whose breach does not by itself bar the penalty?
  - Assumed: A condition: on the hearing route a penalty may be assessed only with findings and a written decision (`S0532.mayAssess`).
  - Search: The packet reports no Texas opinion in the corpus that cites § 81.0532. A corpus-wide grep found only passing 'see §§ 81.0531-.0532' citations (Jonnet, Cain). None discusses whether the findings of fact and written decision are a condition of a valid assessment.
  - Wider search: no further candidate
- **mixedSeriesCapScope** (NR 81.0531): In a related series that mixes violations related to pipeline safety with others, does the $2 million cap of § 81.0531(b-1) on 'any related series of violations related to pipeline safety' cover only the pipeline-safety violations, or the whole series?
  - Assumed: Only the pipeline-safety violations; the others are added uncapped under (b)(1) (`S0531.seriesMax`).
  - Search: No opinion on disk answers it. Every candidate (Jonnet 877 S.W.2d 520; Serna 877 S.W.2d 516; Triax 966 S.W.2d 123; Jolly, Rader, Cain, Anderson Petro-Equipment, DeLatorre) is an Austin court of appeals case about plugging oil wells. They only quote or cite the older § 81.0531(b): '$10,000 a day', …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **bondAvoidsWaiver** (NR 81.0533, GV 311.021): Does a person seeking review who posts a supersedeas bond in time under § 81.0533(b)(2)(B) avoid the waiver of (d), which is triggered by 'failure to forward the money to the commission'?
  - Assumed: Yes: a timely bond avoids the waiver (`S0533.dWaiver`), giving (b)(2)(B) effect under Gov't Code § 311.021(2); the literal reading is kept as `S0533.dLiteral`.
  - Search: None of the candidates applies § 81.0533. Ross, Clinton, Garcia, Mancuso, Crabtree, In re DFPS, In re M.N., Garza and Marks were all matched only through Gov't Code § 311.021, and none touches § 81.0533. The only opinions on disk that cite § 81.0533 (Jonnet, EnRe, Bedell) do not decide whether a …
  - Wider search: 6 more candidates, a lead not recorded: EnRe Corp. v. Railroad Comm'n, 852 S.W.2d 661, 664-65 (Tex. App.--Austin 1993, no writ) declares 81.0533(b) (as a condition of review) and (d) unconstitutional; it does not construe whether a bond avoids the waiver. See notes_for_the_maintainer.

</details>

<details><summary><b>NR.TimberTheftGrading</b> (3) — <code>TxLaw/Rules/NR/TimberTheftGrading.lean</code></summary>

- **concealUnder500** (NR 151.005): When a false bill of sale under § 151.005(e) was given to conceal an offense under § 151.052 or § 151.105, but the timber purchased is worth less than $500 so none of (e)(1)-(4) applies, what is the offense? ((e), unlike (d), lacks the opening words 'Except as otherwise provided by this section'.)
  - Assumed: The misdemeanor of (e)'s first sentence, a fine of not more than $500 (`S005.penaltyBy`, `S005.e`), the same answer (d) gives by its own words.
  - Search: The packet lists no Texas opinion in the CourtListener slice that cites Nat. Res. Code § 151.005. I grepped the full opinions directory for § 151.005, § 151.052, § 151.105, § 151.106 and 'standing timber'. The § 151.005 and § 151.052 hits are Tax Code or other codes (e.g. Tax Code § 151.005 …
  - Wider search: no further candidate
- **harvestA2MentalState** (NR 151.052, PE 6.02, PE 1.03): § 151.052(a)(2) ('causes another person to harvest standing timber without the permission of the owner') prescribes no culpable mental state, unlike (a)(1). Does it 'plainly dispense with any mental element' under Penal Code § 6.02(b), or is intent, knowledge or recklessness required under § 6.02(c)?
  - Assumed: No mental state is required: `S052.a2` tests only that the person caused another to harvest and that the owner did not permit it.
  - Search: The 15 candidates (Lugo-Lugo, Aguirre, Robinson, Honeycutt, Doyle, Febus, Lomax, Goss) were all ranked on Penal Code §§ 6.02 and 1.03. They state the general test for when a statute 'plainly dispenses' with a mental state, applied to other offenses such as ordinances and DWI. None applies that test …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **defensesReach105** (NR 151.106, NR 151.105): § 151.106 makes its defenses available 'to prosecution under this section', but § 151.106 creates no offense. Do the defenses apply to prosecution under § 151.105?
  - Assumed: Yes: 'this section' is read as § 151.105 (`S106.defense`).
  - Search: The packet lists no Texas opinion in the slice that cites Nat. Res. Code §§ 151.105 or 151.106. A grep of the opinions directory found only unrelated hits: Estates Code § 1151.105 and Tax Code § 151.052. No court has read 'this section' in § 151.106. Stub left as is.
  - Wider search: no further candidate

</details>

<details><summary><b>OC.BingoOccasionsAndPrizes</b> (7) — <code>TxLaw/Rules/OC/BingoOccasionsAndPrizes.lean</code></summary>

- **b3OutsideMunicipality** (OC 2001.502): In an entitled county that did not vote to impose the fee, for a game outside any municipality, does § 2001.502(b)(3) ("neither the county or municipality ... voted") apply, sending the remainder to the charitable fund, when no municipality exists to have not voted?
  - Assumed: Yes: a missing municipality counts as not having voted, so (b)(3) applies (`S502.b3`), not the narrower `S502.b3Narrow`.
  - Search: No Texas opinion on disk cites § 2001.502. No court has decided how (b)(3) applies to a game held outside any municipality. The stub is unchanged.
  - Wider search: no further candidate
- **dayOfOccasion** (OC 2001.419): For § 2001.419(c) and (d), "during one day" and "on the same day": does an occasion that runs past midnight belong to the day it begins, the day it ends, or both?
  - Assumed: The day it begins (`Occasion`, times counted from midnight of that day).
  - Search: The only candidate is opinion 3898668, a Texas Attorney General opinion from 2002, and those never count. I searched every opinion on disk for 2001.419, 2001.420, 2001.502, 2001.504 and "bingo occasion". No court opinion says which day an occasion that runs past midnight belongs to. The stub is …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichOccasionIsThird** (OC 2001.419): Under § 2001.419(c), must "a third bingo occasion" conducted under a temporary license be the third in time that day, or may any one of three occasions be the temporary one?
  - Assumed: Any one of the three may be under the temporary license (`S419.c`), not only the last in time (`S419.cChronological`).
  - Search: The only candidate is opinion 3898668, a Texas Attorney General opinion, which never counts. No court opinion on disk reads the "third bingo occasion" language in § 2001.419(c). The stub is unchanged.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **cashPrizeMeaning** (OC 2001.502): Does a "cash bingo prize" in § 2001.502(a)(1) include cash equivalents such as gift certificates, and if not, what work does the § 2001.502(d) exclusion of merchandise and card-minding-device prizes do?
  - Assumed: Cash means money only (`PrizeKind.cash`); cash equivalents are not modelled, so (d) (`S502.d1`, `S502.d2`) excludes nothing (a)(1) does not already exclude.
  - Search: No Texas opinion on disk cites § 2001.502. Six court opinions mention bingo, and only in passing (1449946, 1527529, 1591416, 4050204, 5287086, 9647880). None defines a "cash bingo prize". The stub is unchanged.
  - Wider search: no further candidate
- **individualPrizesExclusion** (OC 2001.420): Under § 2001.420(b)(2), which excludes "bingo games that award individual prizes of $50 or less" from the $5,000 cap, is a game that awards both a $50-or-less prize and a larger prize excluded whole, counted whole, or counted only for its prizes over $50?
  - Assumed: Counted whole: a game is excluded only if every prize it awards is $50 or less (`S420.b2`, `aggregate`), not per prize (`aggregatePrizeLevel`) or on any small prize (`S420.b2Any`, `aggregateAny`).
  - Search: The candidates are opinions 4129200, 3899771 and 3897762, all Texas Attorney General opinions (1999 and 2002), which never count. They deal with other bingo topics in any case: games of chance during an occasion, and money as a prize. No court opinion on disk reads the § 2001.420(b)(2) exclusion …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **backToBackOverlap** (OC 2001.419): Under § 2001.419(d)(2), "the licensed times may not overlap": do an occasion licensed to end at 12:00 and one licensed to start at 12:00 overlap?
  - Assumed: No: licensed times are half-open intervals, so back-to-back occasions do not overlap (`overlaps`, `S419.d2`).
  - Search: The only candidate is opinion 3898668, a Texas Attorney General opinion, which never counts. No court opinion on disk reads "the licensed times may not overlap" in § 2001.419(d)(2). The stub is unchanged.
  - Wider search: no further candidate
- **feeRounding** (OC 2001.502, OC 2001.504): § 2001.502(a)(1) sets a fee of five percent and (b) splits it into 25 and 50 percent shares, but neither says how amounts that fall between whole cents are rounded. How are they?
  - Assumed: Fractions of a cent are dropped, both in the fee (`S502.a1Fee`) and in each share (`shareCents`), pending any commission rule under § 2001.504(c).
  - Search: No Texas opinion on disk cites § 2001.502 or § 2001.504. No court has said how the fee and its shares are rounded. The stub is unchanged.
  - Wider search: no further candidate

</details>

<details><summary><b>OC.FireworksSalePeriods</b> (6) — <code>TxLaw/Rules/OC/FireworksSalePeriods.lean</code></summary>

- **permitExpiry** (OC 2154.202): Under § 2154.202(e), which January 31 does a permit expire on, in particular one issued on January 31?
  - Assumed: The first January 31 on or after issue, so a permit issued on January 31 expires that day (`e`).
  - Search: No opinion addresses when a permit expires under § 2154.202(e). The only candidate is Mr. W. Fireworks (2010), which cites only (g)(2), for the New Year's season, in a sovereign-immunity and mootness appeal. Stub left.
  - Wider search: no further candidate
- **july5ClockTimes** (OC 2154.202): Under § 2154.202(g-1), is a sale during the minute after 11:59 p.m. on July 5, 2026 within the period 'ending at 11:59 p.m.', i.e. are the clock times minute labels or instants?
  - Assumed: Minute labels: the period runs through the 11:59 p.m. minute (`g_1`), not `g_1Instant`.
  - Search: No opinion addresses (g-1). (g-1) is new 2025 text (the 2026 July 5 extension). The only candidate is Mr. W. Fireworks (2010), which predates (g-1) and only cites (g)(2) in passing during a mootness and jurisdiction analysis. Stub left.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **withinFeet** (OC 2154.251): Under § 2154.251(a)(1)-(3), is conduct exactly 600 (or 100) feet away 'within' that distance, and from what points is the distance measured?
  - Assumed: Exactly N feet is within (`within`); measurement is taken as a given fact.
  - Search: No Texas opinion in the CourtListener slice cites § 2154.251. A grep of all opinions found no citation of 2154.251. Stub left.
  - Wider search: no further candidate
- **whichSubsectionG** (OC 2154.202, GV 311.025): § 2154.202 prints two subsections (g), one listing June 14-19 and the other the five days before Lunar New Year, each saying a holder may sell 'only during' its own periods. Are both added periods allowed, or only one, and which?
  - Assumed: Both, harmonized under Gov't Code § 311.025(b) and (c): each (g) reenacts the shared clauses and adds one period, and reenacted text is not irreconcilable with another amendment's additions (`allowedHarmonized`).
  - Search: The candidates (Rhoades, Lindsey, Ex parte Forward, Jackson v. SOAH, In re Lee, In re Memorial Hermann, Mancuso, Lyles, Tex. State Bd. of Examiners v. TMA, Sultan v. Mathew) are cited for Gov't Code § 311.025 in general or for other statutes. None construes the two subsections (g) of Occupations …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **zeroDamage** (OC 2154.303, OC 2154.251): Is a § 2154.251(a)(1)-(5) or (8) violation that causes no property damage and no injury within § 2154.303(c) ('results in property damage in an amount of less than $200'), making it Class C rather than Class B?
  - Assumed: Yes: no damage counts as less than $200 (`c303`), not `c303Strict`.
  - Search: No Texas opinion in the CourtListener slice cites § 2154.303 or § 2154.251. A grep of all opinions found only the Mr. W. Fireworks opinion, and it cites only § 2154.202. Stub left.
  - Wider search: no further candidate
- **midnightOn** (OC 2154.202): In § 2154.202(g) and (h), does a period 'ending at midnight on' a day include that day (e.g. July 4, January 1)?
  - Assumed: Yes, as the text points: (g-1) begins at 12:01 a.m. on July 5, 2026, right after (g)(2) ends at midnight on July 4, and the other reading would drop every named day (`allowed` uses `Midnight.endOfDay`).
  - Search: The only opinions on disk that cite § 2154.202 are 2952646 and 2952651. Both are the same Third Court of Appeals memorandum opinion, Mr. W. Fireworks, Inc. v. Comal County (2010); 2952651 is mislabeled 'Wibbenmeyer v. TechTerra' in the packet. In its mootness analysis the court says the New Year's …
  - Wider search: 8 more candidates, a lead not recorded: Mr. W. Fireworks v. Comal County only paraphrases season dates in passing.

</details>

<details><summary><b>OC.GeneticInformation</b> (2) — <code>TxLaw/Rules/OC/GeneticInformation.lean</code></summary>

- **researchConditionsConjunctive** (OC 58.103, LA 21.4031): Must research information meet all three conditions of subsection (b) to be disclosed without authorization, so that de-identified information not being given to the health department is not excepted?
  - Assumed: Yes: the three are joined by "and" (`researchException`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **issuerRedisclosureUnderCourtOrder** (IN 546.102, IN 546.103): May a health benefit plan issuer redisclose genetic information under a court order without the individual's authorization, when § 546.102(c) excepts only § 546.103(b)?
  - Assumed: Not decided by the block: `mayDisclose` says yes, `issuerMayRedisclose` says no.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>OC.LemonLawPresumption</b> (6) — <code>TxLaw/Rules/OC/LemonLawPresumption.lean</code></summary>

- **thirtyDaysExtendedByB** (OC 2301.605): Does § 2301.605(b), extending "a number of days ... described by Subsection (a)", raise the 30-day bar of (a)(3) by the days repair services were unavailable, or instead leave those days out of the count of days out of service?
  - Assumed: It raises the 30-day bar by the unavailable days (`a3` uses `bDays f 30`).
  - Search: The only candidate is Dutchmen (383 S.W.3d 217, Tex. App.-Austin 2012). It does not mention § 2301.605(b) or how unavailable-repair days affect the 30-day bar. No other opinion on disk addresses it.
  - Wider search: no further candidate
- **warrantyDateExtended** (OC 2301.605): Does § 2301.605(b), which extends "a period or a number of days or miles", also move "the date the express warranty expires" in (a)(1)(A), (a)(2)(A) and (a)(3)(A)?
  - Assumed: No: the warranty date stays fixed (`aA`, `inWindow`); (b) moves only the 24 months, the 24,000 miles and the 30 days.
  - Search: The only candidate is Dutchmen Mfg. v. TxDOT, 383 S.W.3d 217 (Tex. App.-Austin 2012), opinions 2955150, 2955151 and 9812582. It cites § 2301.605 only as a general description of the presumption and in rejecting the manufacturer's warranty-notice argument under § 2301.606. It never takes up § …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **windowEndingOnAWeekend** (OC 2301.605, OC 1.002, GV 311.014): When the last day of the 24 months of § 2301.605(a)(1)(B)–(3)(B) is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) extend the time for repair attempts to the next day that is not one?
  - Assumed: Yes (`factsOn`): the 24 months are a "period" within § 311.014(b). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **thirtyDaysWhichVisits** (OC 2301.605): Which days out of service count toward the "cumulative total of 30 or more days" of § 2301.605(a)(3): must they be for the same nonconformity, by a listed repairer, and are days of a visit begun in time but ending after the window counted?
  - Assumed: Every day of each visit that is an attempt to conform the vehicle to an applicable express warranty (the lead-in of (a)) and was begun within (A) and (B), whatever the nonconformity or repairer, less the loaner days of (c) (`daysCounted`).
  - Search: The only candidate is Dutchmen (383 S.W.3d 217, Tex. App.-Austin 2012). It does not discuss the 30-day cumulative total of § 2301.605(a)(3): whether the days must be for the same nonconformity, by which repairer, or what happens to a visit that runs past the window. No other opinion on disk …
  - Wider search: no further candidate
- **windowBoundaries** (OC 2301.605, GV 311.014): Under § 2301.605(a)(1)(B)–(3)(B), is an attempt made on the last day of the 24 months, or at exactly 24,000 miles, made "before" 24 months or 24,000 miles?
  - Assumed: An attempt on the last day of the 24 months (day 730, or 731 across a February 29, or later under `factsOn`) is in time, because Gov't Code § 311.014(c) places that day inside the period; an attempt at exactly 24,000 miles is not (`aB`).
  - Search: No opinion construes "before" 24 months or 24,000 miles in § 2301.605(a). The candidates (Nesbit, Ex parte Vieira, Ex parte Reynoso, Edwards Aquifer v. Chemical Lime, Garza, Suretec, Reme) apply Gov't Code § 311.014 to probation terms, limitations periods, habeas deadlines and filing deadlines. …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **lateAttempts** (OC 2301.605): When § 2301.605(a) says "the attempts were made before" the earlier of (A) or (B), does an attempt made after that time defeat the presumption, or is it only left out of the count?
  - Assumed: It is only left out of the count (`attemptsCounted`, `daysCounted`); the other reading is `a1Every`.
  - Search: The only candidate is Dutchmen (383 S.W.3d 217, Tex. App.-Austin 2012). It does not say whether an attempt made after the (A)/(B) window defeats the presumption or is only left out of the count. The court decided notice and opportunity to cure under § 2301.606, plus substantial impairment. No other …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>OC.ManufacturerDealerControl</b> (4) — <code>TxLaw/Rules/OC/ManufacturerDealerControl.lean</code></summary>

- **thirdFranchisedLicense** (OC 2301.476): Does a motor home holder with more than two franchised dealer's licenses lose subsection (h) for every dealership, or only for those beyond two?
  - Assumed: For every dealership (`hException`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **extensionCapEach** (OC 2301.476): Does the 12-month cap of subsection (e) apply to each extension, or to all extensions together?
  - Assumed: To each: later extensions are possible and there is no overall ceiling (`timeLimit`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **holdingPeriodEndingOnAWeekend** (OC 2301.476, GV 311.014): When the time limit of subsection (d), as extended under (e), ends on a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) let the manufacturer keep the interest or control through the next business day?
  - Assumed: No: the time ends on the day counted (`lastDay`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **controlOfNonfranchisedDealership** (OC 2301.476, OC 2301.002): May a manufacturer control a nonfranchised dealer or dealership for the time subsection (d) allows?
  - Assumed: No: a "dealership" is where a franchised dealer operates (`dException`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Star Houston v. Volvo construes 'control' in 2301.476(c)(2), not (d).

</details>

<details><summary><b>OC.MetalRecyclingOffenses</b> (7) — <code>TxLaw/Rules/OC/MetalRecyclingOffenses.lean</code></summary>

- **whatIsAViolationOfThisSubchapter** (OC 1956.040): For the enhancement in § 1956.040(a), does a prior conviction under (a-1) for violating § 1956.021 or § 1956.023(d) (rules in Subchapter A-2) count as "a violation of this subchapter", or only priors for breaking a rule in Subchapter A-3?
  - Assumed: Only priors for breaking a rule in Subchapter A-3: every offense § 1956.040 defines, and (a-1) priors only for § 1956.036(a) or § 1956.039 (`inSubchapter`, `a`).
  - Search: The only candidate is State v. Empey, 502 S.W.3d 186 (Tex. App.—Fort Worth 2016), in opinion files 4022415, 9835312, 4022413 and the dissent 9835314. The majority cites § 1956.040 only for subsection (e), which lets the State prosecute under either § 1956.040 or Penal Code § 31.03. The dissent …
  - Wider search: no further candidate
- **c4StorageStart** (OC 1956.040): Under § 1956.040(c-4), storage begins "not earlier than 72 hours" after the device is presented: does it begin exactly at 72 hours, or at some later time?
  - Assumed: Exactly at 72 hours, ending when the report is made (`c_4Storing`).
  - Search: The only candidate is State v. Empey, which says nothing about (c-4) or the 72-hour storage window. No opinion on disk mentions an "explosive device" in this context.
  - Wider search: no further candidate
- **c5WhichDevice** (OC 1956.040, PE 1.07): Does § 1956.040(c-5) require that the death or serious bodily injury result from the detonation of the explosive device the (c-1), (c-2) or (c-4) offense concerned, or does any explosive device suffice?
  - Assumed: Any explosive device, as the words say (`c_5`).
  - Search: The candidates are Court of Criminal Appeals cases matched only on Penal Code § 1.07: Hill, Muniz, Tyra, Marshall, McCain, Adame, Prichard, Lane, Denham, Lucio and Drichas. They use the definitions of serious bodily injury and deadly weapon and never cite § 1956.040(c-5). No opinion on disk speaks …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **dFirstOffense** (OC 1956.040): In § 1956.040(d)(1), is "a first offense" one with no prior conviction under § 1956.040 (making (d)(1) and (d)(2) complementary), or no prior under Subsection (b); and is "an offense punishable under Subsection (b)" an offense under (b)?
  - Assumed: No prior conviction under § 1956.040, and an offense under (b); the cap is the per-violation period times the number of violations (`d`).
  - Search: The only candidate is State v. Empey, and neither its majority nor its dissent addresses (d), the cease-business order, or what "a first offense" means. No other opinion on disk cites § 1956.040(d).
  - Wider search: no further candidate
- **a4Rounding** (OC 1956.040): When 10 percent of a fine collected under § 1956.040(a-4) is not a whole number of cents, how is the retained share rounded?
  - Assumed: Rounded down, with the remainder remitted to the comptroller (`a_4Retained`).
  - Search: The only candidate is State v. Empey, which cites § 1956.040 only for (e) in the majority and (b)–(b-1) in the dissent. No opinion on disk addresses the 10 percent share retained under (a-4) or how it is rounded.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **a2FineCap** (OC 1956.040, PE 12.21, PE 12.51): Does § 1956.040(a-2)'s "except that any fine imposed may not exceed $10,000" raise the Class A fine cap above § 12.21's $4,000, or is it only a further cap?
  - Assumed: It replaces the $4,000 cap with $10,000 for the Class A grade (`a_2FineCap`), and it also limits a business entity's Penal Code § 12.51 fine to $10,000 (`a_2EntityFineCap`).
  - Search: No opinion construes § 1956.040(a-2). The candidates are Court of Criminal Appeals cases matched only on Penal Code § 12.21: Batten, Ex parte George, Lyles, Butler, Ex parte Walker, Samudio, Price, Empy, Mizell and Ely, plus the Supreme Court of Texas case HEB Ministries. They deal with misdemeanor …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **a2CapOnRepeatOffense** (OC 1956.040, PE 12.35, PE 12.51): Does the limit in the first sentence of § 1956.040(a-2), "any fine imposed may not exceed $10,000", also bind the state jail felony of the second sentence, holding a business entity below the fines Penal Code § 12.51 allows for a felony?
  - Assumed: No: the limit belongs to the Class A offense, so a business entity's repeat (a-1) offense has § 12.51's caps: $20,000, or $50,000 under (b)(4), or double the gain or loss under (c) (`a_2EntityFineCap`). An individual's cap is $10,000 either way (§ 12.35(b)).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PE.AnimalCrueltyGrading</b> (1) — <code>TxLaw/Rules/PE/AnimalCrueltyGrading.lean</code></summary>

- **twoTimesMeansAtLeast** (PE 42.092, PE 42.09): In § 42.092(c) and § 42.09(c), does "previously been convicted two times under this section, two times under Section 42.09[2], or one time under this section and one time under" the other mean at least two prior convictions in any mix, or exactly the listed combinations?
  - Assumed: At least two in all, in any mix (`S42092.cPriors`, `S4209.cPriors`, `two_prior_rule_is_a_total`).
  - Search: No opinion on disk decides it. In § 42.092(c) and § 42.09(c), the question is whether "two times under this section, two times under Section 42.09[2], or one time under each" means at least two priors in any mix. None of the 15 packet candidates addresses it. Young (2452499) is about Penal Code § …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.AssaultGrading</b> (7) — <code>TxLaw/Rules/PE/AssaultGrading.lean</code></summary>

- **driveByNeedsAssault** (PE 22.02): Does § 22.02(b)(3) reach a shooting from a vehicle that damages property but assaults no one?
  - Assumed: No: (b) grades 'an offense under this section', so (a) must be met first.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **threeYearsOlder** (PE 22.04): § 22.04(l)(3)(A) asks that the actor be 'not more than three years older than the victim'. Is that measured from birth day to birth day, or in completed years of age?
  - Assumed: Birth day to birth day: a day over three years is more (`plusYears`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **familyViolenceDefenseUnderA1** (PE 22.04): § 22.04(l)(2) is for an omission causing 'a condition described by Subsection (a)(1), (2), or (3)' and does not name (a-1), whose (1)-(3) list the same conditions. Does the defense answer a facility owner, operator or employee charged under (a-1) for an omission toward a resident?
  - Assumed: No: it answers an offense under (a) only, and one made out under (a-1) stands (`defendedUnderA`, `defended`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **highestGradeGoverns** (PE 22.01): When facts meet more than one clause of § 22.01 (for example (b)(1) and (b-2)), which grade applies?
  - Assumed: The highest the facts support, which the State obtains by charging it.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **threatNeedNotBePerceived** (PE 22.01): Must the person threatened be aware of the threat for assault under § 22.01(a)(2)?
  - Assumed: No: the threat need only be made (`s2201a2` with `mustBePerceived := false`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **exhibitingIsUsingInB1** (PE 22.02): § 22.02(a)(2) says 'uses or exhibits a deadly weapon'; (b)(1) raises the grade when 'the actor uses a deadly weapon'. Does a weapon that is exhibited and not otherwise used meet (b)(1)?
  - Assumed: Yes: exhibiting a deadly weapon during the assault is counted as using it (`weaponUsed` in `s2202b1A` and `s2202b1B`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **uniformPresumptionAndB2** (PE 22.01): Does the uniform-or-badge presumption of § 22.01(d), stated 'for purposes of Subsection (b)', also supply knowledge under (b-2)?
  - Assumed: No: (b-2) asks for actual knowledge (`actorKnewRole`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.CapitalMurder</b> (3) — <code>TxLaw/Rules/PE/CapitalMurder.lean</code></summary>

- **childAgeMeasuredWhen** (PE 19.03): For § 19.03(a)(8) and (a)(9), is the age of the person murdered the age at the time of the actor's conduct or at the time of death?
  - Assumed: At the time of the conduct (`Death.age`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **nineBarsDeath** (CR 37.071, PE 19.03): Under art. 37.071 § 1(b), may death be imposed for a killing that is capital under § 19.03(a)(9) and also under another subdivision?
  - Assumed: Yes: the bar is for a case based solely on (a)(9) (`deathAvailableOn`); the other reading is `deathAvailableIfNineAlwaysBars`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **multipleMurders** (PE 19.03, PE 19.02): For § 19.03(a)(7), must each of the killings be a murder under § 19.02(b)(1), or is it enough that one is and the others are murder under § 19.02(b) at all?
  - Assumed: Each must be (b)(1) (`a7`); the other reading is `a7AnyMurder`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.ChallengedOffenses</b> (5) — <code>TxLaw/Rules/PE/ChallengedOffenses.lean</code></summary>

- **resignationDemand** (PE 36.03): Is a threat meant to make a public servant resign an attempt to influence a specific performance of the public servant's official duty under § 36.03(a)(1)?
  - Assumed: Yes, as the indictment in Ex parte Perry alleged (`s3603a1` takes `resignation`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **threeYearsOlder** (PE 33.021): § 33.021(e)(2) asks that the actor be 'not more than three years older than the minor'. Is that measured from birth day to birth day, or in completed years of age? Where the person is a minor only because the actor believes so, whose age is compared?
  - Assumed: Birth day to birth day: a day over three years is more (`plusYears`). The other person's true age is compared.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **promotionOfProtectedImage** (PE 21.15): Under the 2007 text, can a person be punished under (b)(3) for promoting an image whose taking (b)(1) could not constitutionally punish?
  - Assumed: Nothing recorded here bars it (`punishable2115On`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **lawrenceScope** (PE 21.06): After Lawrence v. Texas, may § 21.06 still be applied to conduct involving a minor, injury, coercion or custody, public conduct or prostitution?
  - Assumed: Nothing recorded here bars it: the holding is treated as reaching private consensual conduct of adults only (`punishable2106`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **jonesMentalStates** (PE 21.16): Does the pre-2019 § 21.16(b) require that the actor knew or recklessly disregarded the lack of consent, and knowingly or recklessly revealed the person's identity?
  - Assumed: Not as a matter of the words or of binding precedent: `text2116bOn` reads the words, and `jonesConstruction` records the unpublished reading.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 5 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.CriminalMischief</b> (6) — <code>TxLaw/Rules/PE/CriminalMischief.lean</code></summary>

- **isWaterOtherPublicService** (PE 28.03): Is a public water supply an 'other public service' under § 28.03(b)(4)(D)(i), given that (d) defines 'public water supply' as a separate term and (b)(3)(B) deals with impairing water on its own?
  - Assumed: No: impairing a public water supply is graded by (b)(3)(B) and the value bands, not (b)(4)(D)(i) (`b4D`).
  - Search: Every candidate (Williams 1980, Green 1995, Howlett 1999, Santana 2001, Hollander 2013) construed earlier versions of § 28.03. In those versions 'public water, gas, or power supply, or other public service' sat together in one grading clause. The current text, with water separated into (b)(3)(B) …
  - Wider search: 4 more candidates, the top 3 read in excerpts, none found to decide it
- **whichSpecialSubsectionGoverns** (PE 28.03): When more than one of § 28.03(f), (h), (i), (j) and (l) applies to the same offense (for example (f) for a place of worship and (j) for transportation communications equipment), which grade governs? The text ranks each only against (b).
  - Assumed: The highest grade among them (`gradeLiteral`).
  - Search: No opinion addresses how (f), (h), (i), (j) and (l) rank against one another. (i), (j) and (l) were added in 2007 or later. A grep for 'transportation communications', 'critical infrastructure' and 'place of worship' found no § 28.03 case.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **doesLCapTheGrade** (PE 28.03): § 28.03(l), which has no limit on loss, applies 'Notwithstanding Subsection (b)', so on the words an offense under it with a loss of $150,000 or more is third degree. Would a court follow the words despite the anomaly?
  - Assumed: Yes, the words govern (`gradeLiteral`). `gradeHighest` departs from them and is computed only as the reading that avoids the anomaly.
  - Search: Subsection (l) (critical infrastructure, added in 2017 and amended in 2025) is not construed in any opinion on disk. A grep for 'critical infrastructure' found no § 28.03 case. The packet's candidates construe other parts of the section.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichGradeOfBGoverns** (PE 28.03): When subdivisions of § 28.03(b) give different grades for the same facts (for example (b)(3)(B) 'regardless of the amount' and (b)(5)(A) by amount), which governs?
  - Assumed: The highest grade (b) gives (`bGrade`).
  - Search: No candidate decides which grade governs when subdivisions of current § 28.03(b) overlap, for example (b)(3)(B) 'regardless of the amount' against (b)(5)(A). Santana (59 S.W.3d 187, 2001), Williams (596 S.W.2d 862, 1980) and Howlett (994 S.W.2d 663, 1999) construed earlier versions. Santana's …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **doMarkingsCountAsDamage** (PE 28.03, PE 28.06): Do markings under § 28.03(a)(3) that harm the property count as 'damage or destruction' in (b)(4)(B), (b)(6)(B), (f), (h), (i) and (l), or as property 'damaged, destroyed, or tampered with' in (b)(4)(E) and (j)?
  - Assumed: No: only an act under (a)(1) is damage, and markings are neither damage nor tampering (`damagedOrDestroyed`, `b4E`, `j`), so graffiti on a place of worship is graded by (b), not (f).
  - Search: No opinion holds whether (a)(3) markings count as 'damage or destruction' or 'tampering' for the special grades. Santana and State v. Johnson only recite the three ways of committing the offense in (a). Campbell (426 S.W.3d 780, 2014) and Holz (320 S.W.3d 344, 2010) concern how pecuniary loss is …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **doFAndHDisplaceB** (PE 28.03, PE 28.01): § 28.03(b) applies 'Except as provided by Subsections (f) and (h)', so on the words (f) or (h) displaces a higher grade under (b), such as (b)(6)(B) for a habitation that is also a place of worship. Would a court follow the words despite the anomaly?
  - Assumed: Yes, the words govern (`gradeLiteral`). `gradeHighest` departs from them and is computed only as the reading that avoids the anomaly.
  - Search: No opinion addresses whether (f) or (h) displaces a higher (b) grade, such as a habitation that is also a place of worship. The only mention of (f) is a citation in a footnote of State v. Johnson (475 S.W.3d 860, 2015), a flag-destruction case: dicta. A grep of all opinions for 'place of worship' …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.CriminalTrespass</b> (3) — <code>TxLaw/Rules/PE/CriminalTrespass.lean</code></summary>

- **firearmBanAndLicense** (PE 30.05): § 30.05(f) applies where the basis on which entry was forbidden 'is that entry with a handgun was forbidden'. Does it apply where all firearms were forbidden?
  - Assumed: Yes: a ban on firearms forbids entry with a handgun (`defenseF`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **bothIncreases** (PE 12.50, PE 12.501): When an offense falls under both § 12.50 and § 12.501, is the punishment raised once or twice?
  - Assumed: Twice (`penalty`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **classAIncrease** (PE 12.50, PE 12.501): §§ 12.50(a) and 12.501(b) raise punishment to the next higher category, and §§ 12.50(c) and 12.501(d) give a Class A misdemeanor a 180-day minimum. Is a Class A offense also raised to a state jail felony?
  - Assumed: No: it stays Class A with the minimum (`increase`), a state jail felony already having that minimum. The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.CulpabilityAndParties</b> (3) — <code>TxLaw/Rules/PE/CulpabilityAndParties.lean</code></summary>

- **conspiracyBefore2023** (PE 7.02): Did 'conspiracy' in § 7.02(b) before 1 September 2023 ask for anything the definition added then does not, such as the overt act of § 15.02?
  - Assumed: No (`s7_02bOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **otherFeaturesDispense** (PE 6.02): When do features of a statute other than express words plainly dispense with a culpable mental state?
  - Assumed: Only where a holding is listed in `Silent`; any other silent definition requires at least recklessness (`requiredMens`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **attemptOfClassC** (PE 15.01): What is the grade of an attempt to commit a Class C misdemeanor?
  - Assumed: None: there is no category one lower (`s15_01d`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.DwiGrading</b> (9) — <code>TxLaw/Rules/PE/DwiGrading.lean</code></summary>

- **twoB2s** (PE 49.09, GV 311.025): § 49.09 prints two different subsections labelled (b-2). Are both in force, each a sufficient condition for first-degree intoxication manslaughter?
  - Assumed: Both are given effect as alternatives, harmonized under GV § 311.025(b) (`s4909b_2`).
  - Search: No opinion addresses the two subsections labelled (b-2). The candidates (Benson, Mancuso, Gibson, Lindsey, etc.) concern other matters or general construction principles.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **describedByB1IncludesDuty** (PE 49.09): Does 'a person described by Subsection (b-1)' in § 49.09(b-2)(1) include the condition that the person was in the actual discharge of an official duty, or only the kind of person?
  - Assumed: It includes the on-duty condition (`describedByB1`, not `describedByB1StatusOnly`).
  - Search: No opinion construes 'a person described by Subsection (b-1)' in (b-2)(1). Briggs mentions (b-2) only in passing.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **b1OneOnDutyIsVictim** (PE 49.09): In § 49.09(b-1)(1), does 'while in the actual discharge of an official duty' describe the firefighter or EMS victim (as (b-1)(2) says expressly for officers and judges)?
  - Assumed: Yes: the victim must be on duty (`s4909b_1_1`).
  - Search: No opinion construes (b-1)(1) (firefighter/EMS on duty). Briggs (2018) cites (b-2) only for a peace-officer intoxication manslaughter plea and decides plea voluntariness.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **withinTenYearsOf** (PE 49.09): Under former § 49.09(e)(3) (2001–2005), is a conviction 'within 10 years of the latest date under Subdivision (2)' one entered in the ten years after that date, or also one entered before it (for example while the person was still on community supervision)?
  - Assumed: Another conviction entered from the prior's judgment up to ten years after the latest date (`barred2001`).
  - Search: Getts (2005) construes former (e)(3) but only for an intervening conviction entered more than ten years after the latest date. It does not decide whether a conviction entered before the latest date (e.g., during community supervision) counts. Sparks' 1988 example is dicta, and Weaver applied the …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **b1OneTime** (PE 49.09): Does § 49.09(b)(1) 'previously been convicted ... one time of an offense under Section 49.08' reach a person with two or more such prior convictions?
  - Assumed: Yes: 'one time' means at least once (`s4909b1` with `exactly := false`).
  - Search: No opinion decides whether § 49.09(b)(1) 'one time' reaches two or more prior § 49.08 convictions. Roemer (2007) concerns whether former § 19.05(a)(2) involuntary manslaughter counts under (b)(1), not how many.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **b2TwoTimes** (PE 49.09): Does § 49.09(b)(2) 'two times of any other offense' reach a person with three or more such prior convictions?
  - Assumed: Yes: 'two times' means two or more (`s4909b2`).
  - Search: No holding that 'two times' reaches three or more priors. Tamez (2000) decides only what may be read and proved to the jury when the defendant stipulates. Gibson's 'two (or more)' and Weaver's remark about indicting the two most recent convictions are explanatory statements, not holdings on this …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **minimumCarryover** (PE 49.04): When § 49.04(d) makes a DWI with an open container a Class A misdemeanor, does the six-day minimum of § 49.04(c) still apply?
  - Assumed: No: only the minimum stated with the governing grade applies (`minHours`, not `carriedMinHours`).
  - Search: No opinion addresses whether the six-day minimum of § 49.04(c) carries over when (d) makes the offense Class A. Grep of the corpus found no opinion construing 49.04(c)/(d) in this sense.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **otherStateManslaughterCounts** (PE 49.09): Does a prior conviction under another state's law substantially similar to § 49.08 count as an offense 'relating to the operating of a motor vehicle while intoxicated' for § 49.09(a) and the second (b-2)(2), given that (c)(1)(F) reaches only laws that prohibit operating while intoxicated?
  - Assumed: Yes: it is counted with the other priors (`priors`).
  - Search: No opinion addresses whether an out-of-state conviction substantially similar to § 49.08 counts under (a) or the second (b-2)(2). Roemer concerns former Texas § 19.05(a)(2) under (b)(1).
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichGradeGoverns** (PE 49.04, PE 49.045, PE 49.061, PE 49.09): When the clauses give more than one grade for the same facts (for example § 49.04(c) and (d), § 49.04(e) and § 49.09(a), or § 49.09(b-1)(2) and (b-4)), which grade governs?
  - Assumed: The highest grade any met clause gives (`grade`).
  - Search: No candidate decides which grade governs when several clauses apply. Benson (2015) and the other candidates concern double jeopardy, elements, or other subsections. Several of the overlaps (49.04(d) from 2011, 49.04(e) from 2025, b-4) postdate nearly all candidates.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.Escape</b> (1) — <code>TxLaw/Rules/PE/Escape.lean</code></summary>

- **highestGradeGoverns** (PE 38.06): § 38.06(b) is 'except as provided in Subsections (c), (d), and (e)'. When facts meet more than one of them, such as a felony arrestee who causes bodily injury, which grade is the offense?
  - Assumed: The highest one met (`grade`); the text does not say.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.EvadingArrest</b> (4) — <code>TxLaw/Rules/PE/EvadingArrest.lean</code></summary>

- **doesBDash1Lower** (PE 38.04, PE 20.05): (b-1) applies 'Notwithstanding Subsection (b)', so on the words a death case in the course of § 20.05(a)(2) smuggling is third degree, not second. Is (b-1) a replacement or a floor?
  - Assumed: A replacement, as the words go (`bDash1`); `bDash1Floor` is the other reading.
  - Search: No opinion on disk construes subsection (b-1) (the smuggling provision under 20.05(a)(2)). A grep of all 3,103 opinions finds no citation of 38.04(b-1). The packet's candidates (Guzman, Calton, Oliva, Jones, Pue, Hobbs, Carner, Jenschke, etc.) do not address it.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichSubsectionBGoverns** (PE 38.04, GV 311.025, CN 3.36, PE 1.05): § 38.04 prints two subsections (b) from 2011 acts of one session. They differ on a first vehicle flight, on watercraft and on tire deflation devices. Under Gov't Code § 311.025(c), text reenacted because of Tex. Const. art. III, § 36 'is not considered to be irreconcilable with additions or omissions in the same text made by another amendment', regardless of the dates of enactment. The watercraft and tire-device differences look like such additions. Is either version's vehicle grade a change or a mere reenactment of the pre-2011 text (not in this corpus)? Only if both are changes does § …
  - Assumed: Nothing: every result above names its version (`bDash1 .v1`, `bDash1 .v2`, `withBothAdditions .v1`, `withBothAdditions .v2`). The watercraft and tire-device additions are probably reconcilable under § 311.025(c); the vehicle grade is left open.
  - Search: No opinion on disk decides which of the two 2011 subsections (b) controls under Gov't Code 311.025(b)/(c). The closest is Ex parte Jones, 440 S.W.3d 628 (Tex. Crim. App. 2014) (opinion 2949519). It decides only that S.B. 1416 (ch. 920) does not violate the single-subject rule. It says that if that …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **doesOfficerIncludeInvestigator** (PE 38.04): In the second (b), does 'the officer from whom the actor is fleeing' include a federal special investigator?
  - Assumed: No, read literally (`officer`).
  - Search: No opinion decides whether 'the officer from whom the actor is fleeing' in the second (b) includes a federal special investigator. Guerra, 432 S.W.3d 905 (Tex. Crim. App. 2014) (opinion 2949435) discusses special investigators' arrest powers under CCP art. 2.122 and quotes 38.04(a) in a footnote, …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whichExceptionGoverns** (PE 38.04, GV 311.021): When more than one exception in (b) is met, which grade governs?
  - Assumed: The highest (`bGrade`), so that the whole statute has effect (§ 311.021(2)).
  - Search: No candidate or other opinion on disk citing 38.04 says which grade governs when more than one exception in (b) is met. Alejos (1977) is about pre-1974-code in pari materia with Art. 6701d. Mancuso is about state-jail enhancement under 12.42(d). Carner concerns the date a prior conviction must …
  - Wider search: no further candidate

</details>

<details><summary><b>PE.Harassment</b> (3) — <code>TxLaw/Rules/PE/Harassment.lean</code></summary>

- **highestGradeGoverns** (PE 42.07): When facts meet more than one of § 42.07(c)(1)-(3), which grade is the offense?
  - Assumed: The highest one met (`grade`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **classAIncrease** (PE 12.501, PE 42.07): § 12.501(b) raises punishment to the next higher category and (d) gives a Class A misdemeanor a 180-day minimum. Is a Class A offense also raised to a state jail felony?
  - Assumed: No: it stays Class A with the minimum (`grade`, `minJailDays`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **repeatedRinging** (PE 42.07): § 42.07(a)(4) reads 'causes the telephone of another to ring repeatedly or makes repeated telephone communications anonymously or in a manner reasonably likely to harass'. Do the last words qualify causing a telephone to ring repeatedly too?
  - Assumed: No: they qualify the repeated communications only (`paragraph`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.IdentityAndCardFraud</b> (3) — <code>TxLaw/Rules/PE/IdentityAndCardFraud.lean</code></summary>

- **deceasedChild** (PE 32.51): Does § 32.51(b)(3) (identifying information of a child younger than 18) reach information about a deceased child, or is such information governed only by (b)(2), which requires that it be used without legal authorization?
  - Assumed: Only by (b)(2): `b3` is limited to a living child.
  - Search: No opinion on disk answers whether § 32.51(b)(3) covers a deceased child's information. The candidates either quote § 32.51(b) in full without reading (b)(3) against (b)(2), or decide other questions. Jones v. State, 396 S.W.3d 558 (Tex. Crim. App. 2013) is about in pari materia with § 38.02. Ex …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **paymentBeforeNotice** (PE 32.41): Under § 32.41(b)(2), does a payment in full made before the issuer receives notice of the refusal count as paying the holder in full 'within 10 days after receiving notice'?
  - Assumed: Yes: `failedToPay` treats any payment on or before the tenth day after receipt as timely.
  - Search: No opinion on disk decides whether paying in full before the issuer receives notice of the refusal counts as paying 'within 10 days after receiving notice' under § 32.41(b)(2). The candidates are about other things. Christiansen and Cheney: § 32.41 vs. theft. Esquivel: what 'issuance' means. Gawlik …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **presumedReceiptOnAWeekend** (PE 32.41, PE 32.31, GV 311.014): If the fifth day after a notice is sent is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) move the latest presumed day of receipt under § 32.41(d) or § 32.31(c) to the next business day?
  - Assumed: No: `checkD` and `cardC` give the fifth day itself; the presumption dates a receipt and sets no time to act. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.InterferenceWithDuties</b> (1) — <code>TxLaw/Rules/PE/InterferenceWithDuties.lean</code></summary>

- **disclosureAsSpeech** (PE 38.15): § 38.15(d) makes it a defense that the interference 'consisted of speech only'. (d-1) presumes interference from intentionally disseminating an officer's home address or other information. Is such a dissemination 'speech only', so that (d) defeats (d-1)?
  - Assumed: (d) applies to whatever is found to be speech only, a dissemination included; whether it is one is the finding `speechOnly`. The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.MoneyLaundering</b> (1) — <code>TxLaw/Rules/PE/MoneyLaundering.lean</code></summary>

- **agreementAsContribution** (EL 251.001, EL 253.094): A 'contribution' includes 'an agreement made ... to make a transfer'. Can an agreement between two committees to exchange corporate money for money from individuals be an unlawful corporate contribution when neither the corporations nor the candidates are parties to it? (DeLay raised both points and did not resolve them.)
  - Assumed: Not reached: the taint is tested on a contribution a corporation or union made.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.NecessityAndCausation</b> (1) — <code>TxLaw/Rules/PE/NecessityAndCausation.lean</code></summary>

- **concurrentCauseProviso** (PE 6.04): § 6.04(a) requires but-for cause and then excepts a clearly sufficient concurrent cause with clearly insufficient conduct. Does the exception ever excuse conduct that is a but-for cause?
  - Assumed: It is applied as written to a but-for cause (`causes`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>PE.ProstitutionGrading</b> (3) — <code>TxLaw/Rules/PE/ProstitutionGrading.lean</code></summary>

- **whichGrade021Governs** (PE 43.021): When an actor with a prior conviction under § 43.021(a) solicits a person described in § 43.021(b)(2) (under 18, represented or believed to be), does (b)(1) (third degree) or (b)(2) (second degree) govern?
  - Assumed: The higher grade, second degree under (b)(2) (`grade021`).
  - Search: None of the 11 candidates (all intermediate courts of appeals; none from the highest court) involves an actor who had a prior § 43.021(a) conviction and also solicited someone under 18. Carrillo-Velasquez (10786660, Waco 2025) holds only that an offer, without an agreement, cannot be punished under …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **within1000Inclusive** (PE 43.021): Does "within 1,000 feet" in § 43.021(b-1)(1) and (2) include a location exactly 1,000 feet from the premises?
  - Assumed: Yes: inclusive, distance ≤ 1,000 whole feet (`within1000`).
  - Search: No candidate opinion mentions § 43.021(b-1) or '1,000 feet'. A grep of all 3,103 opinions on disk for '43.021(b-1)' and for the school-premises wording found nothing. The stub is unchanged.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **formerA02Counts** (PE 43.02): Does a conviction under § 43.02(a) as it read before September 1, 2021 count as a prior "offense under Subsection (a)" for § 43.02(c), given that § 43.021(b)(1) names an earlier version of § 43.02 by date and § 43.02(c) does not?
  - Assumed: Yes: any conviction under § 43.02(a), with no line by date (`PriorOffense.prostitution`, `underA02`).
  - Search: The candidates are Court of Criminal Appeals cases from 1976 to 1987 (Cravens, Mattias, Kass, Etchieson, Ozack, Robinson, Morris, Ringer, Milczanowski, Trippell). They cite § 43.02 on other points, such as impeachment by occupation and the elements of the offense, and are decades older than the …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.PublicIntoxication</b> (2) — <code>TxLaw/Rules/PE/PublicIntoxication.lean</code></summary>

- **priorPublicIntoxication** (PE 49.02, AL 106.071): § 49.02(e) punishes a person under 21 'in the same manner as if the minor committed an offense to which Section 106.071' applies. Does an earlier public intoxication conviction of a minor then count as a prior 'offense to which this section applies' under § 106.071(c)?
  - Assumed: No: § 106.071(a) lists only Alcoholic Beverage Code sections, so only those priors count (`result`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **repeatMinor** (PE 49.02, PE 12.43): § 12.43(c) reaches an offense 'punishable as a Class C misdemeanor under Section 42.01 or 49.02'. Does it reach a person under 21, whom § 49.02(e) punishes as under Alcoholic Beverage Code § 106.071?
  - Assumed: No: such a person is punished under (e) only (`result`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.PunishmentIncreases</b> (3) — <code>TxLaw/Rules/PE/PunishmentIncreases.lean</code></summary>

- **smugglingFirstDegree** (PE 12.50): In § 12.50(d), does 'punishable as a felony of the first degree' look to the \ category before or after other increases, and does a first degree § 20.07 offense get the \ 10-year minimum?
  - Assumed: As it stands when § 12.50 is reached, and no (`smugglingMinimum`). The case \ law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **severalIncreases** (PE 12.47, PE 12.48, PE 12.49, PE 12.50, PE 12.501): When more than one of §§ 12.47–12.501 applies, is the punishment raised once or \ once for each, and in what order?
  - Assumed: Once for each, in section order (`punishment`). The case law has not been \ searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **classAIncrease** (PE 12.50, PE 12.501): §§ 12.50(a) and 12.501(b) raise punishment to the next higher category, and \ §§ 12.50(c) and 12.501(d) give a Class A misdemeanor a 180-day minimum, without excepting \ Class A in words as §§ 12.47 and 12.49 do. Is a Class A offense also raised to a state jail \ felony?
  - Assumed: No: it stays Class A with the minimum (`increase`), a state jail felony already \ having that minimum. A web search on 2026-12-23 found no decision.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.RepeatFelonyOffenders</b> (10) — <code>TxLaw/Rules/PE/RepeatFelonyOffenders.lean</code></summary>

- **overlappingEnhancements** (PE 12.42, PE 12.425): Where more than one of § 12.42(a), (b), (c), (d), (e) and § 12.425(a), (b), (c) applies to the same facts and the text has no ordering clause between them (e.g. (e) and (a), (d) and (b), (c)(4) and (a), § 12.425(b) and (a)), which punishment governs?
  - Assumed: The heavier one (`punishment`): (e) over (a), (b) and § 12.425(c); (d) over (a), (b), (c)(1) and § 12.425(c); (c)(2) and (c)(4) over § 12.425(c); (c)(4) over (a); § 12.425(b) over § 12.425(a).
  - Search: No opinion picks which punishment governs when two subsections with no ordering clause both apply: (e) and (a), (d) and (b), (c)(4) and (a), or § 12.425(b) and (a). Cases routinely apply (d) to a defendant with two sequential priors, but none decides the choice against (b) as a contested issue. In …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **juvenileStateJailUnderFormerE** (PE 12.42): Former § 12.42(f) made a juvenile adjudication with commitment a final felony conviction for (a), (b), (c) (from 2003 only (c)(1)) and (e), and former (e) (1996–2011) barred from (b), (c) and (d) "a previous conviction for a state jail felony punished under Section 12.35(a)". Did the bar take in an adjudication for state jail felony conduct, which was never punished under § 12.35(a)?
  - Assumed: No, by the words "punished under" (`Dated.priorForBC`): it counts under (b) and (c)(1).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **juvenileConductUnder425** (FA 51.13, PE 12.425): S.B. 511 (83R) added "or Section 12.425" to Family Code § 51.13(d) and, by its § 12, applies "only to conduct that occurs on or after" 1 December 2013. Is that the juvenile's delinquent conduct, so that an adjudication for earlier conduct never counts under § 12.425, or the conduct on trial? § 51.13(d) as it now reads puts the December 2013 date only beside commitments under § 54.04011.
  - Assumed: The juvenile's conduct, whichever the commitment (`S425.counts`): an adjudication for earlier conduct does not count under § 12.425, however late the offense on trial.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **dYieldsToC2** (PE 12.42): Does § 12.42(d)'s "Except as provided by Subsection (c)(2), (c)(4), or (e)" exclude (d) whenever the conditions of (c)(2) are met, even where (c)(3) or (e) displaces (c)(2)'s punishment; and does it exclude (d) where (c)(4)'s conditions are met but (c)(3) displaces (c)(4)?
  - Assumed: (d) gives way whenever (c)(2)'s conditions are met, but to (c)(4) only where (c)(4) itself governs (`S42.d`).
  - Search: No candidate construes § 12.42(d)'s 'Except as provided by Subsection (c)(2), (c)(4), or (e)' clause or how it works with (c)(3). Childress, Mancuso, Oliva, Ex parte Rich, Ex parte Pue, Griffith and Brooks quote (d) only in passing or deal with other issues: enhancing non-Penal-Code offenses, state …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **thirdDegreeByCategory** (PE 12.42, PE 12.35, PE 12.425): Is a state jail felony "punished for a third degree felony" under § 12.35(c) on "trial of a felony of the third degree" within § 12.42(a), so that (a) and its "(c)(2)" exception apply to it?
  - Assumed: No: (a) is read by the offense's own category; § 12.425(c) alone governs that case (`S42.a`).
  - Search: Campbell v. State, 49 S.W.3d 874 (Tex. Crim. App. 2001) (1463831) construed the pre-2011 § 12.42(a)(1)-(3). That text named a '12.35(c)' state jail felony and a third-degree felony separately, and Campbell decided whether state jail priors count under (a)(2), not this question. Ford v. State, 334 …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **capitalFelonyOnTrial** (PE 12.42, PE 12.31): § 12.42(d) and (e) reach "a felony offense other than a state jail felony punishable under Section 12.35(a)", which in words includes a capital felony. Do they displace § 12.31 for a capital felony on trial?
  - Assumed: No: a capital felony on trial is punished under § 12.31 (`punishment`).
  - Search: No opinion decides whether § 12.42(d) or (e) displaces § 12.31 for a capital felony on trial. Searching opinions that cite both 12.42 and 12.31 finds only Wallace (1981) and the Brooks dissent (1997). Both mention § 12.31's two capital punishment options in other contexts. Stub left.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **enhancedStateJailUnderFormerE** (PE 12.42): Former § 12.42(e) (1996–2011) barred from (b), (c) and (d) "a previous conviction for a state jail felony punished under Section 12.35(a)". Could a state jail felony whose punishment had been enhanced under former (a)(1) or (a)(2), and so was not punished under § 12.35(a), be used under (b), (c) or (d)?
  - Assumed: Yes, by the words "punished under" (`Dated.priorForBC`). *Campbell* and *Ex parte Dotson* say such a conviction stays a state jail felony, but they read (a), not (e).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **c2OverStateJail** (PE 12.42, PE 12.35, PE 22.011): Does § 12.42(c)(2)'s mandatory life sentence apply to a § 22.011 offense that is a state jail felony punishable under § 12.35(a), which § 12.35 and § 12.425 do not except?
  - Assumed: Yes: (c)(2), as the special provision, is followed over § 12.35(a) (`punishment`).
  - Search: No candidate addresses § 12.42(c)(2) applied to a § 22.011 offense that is a state jail felony punishable under § 12.35(a). Griffith v. State, 116 S.W.3d 782 (Tex. Crim. App. 2003) (1795674) decides only that the pre-1983 rape statutes count as (c)(2)(B) priors. Ford, Pue, Jordan, Mancuso, Oliva …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **ownMinimumSurvives** (PE 12.42, PE 12.425): Where the offense's own section fixes a minimum term higher than the minimum of the enhanced range under § 12.42 or § 12.425, does that higher minimum still apply?
  - Assumed: Yes: the higher of the two minimums is the floor (`floor`).
  - Search: No candidate decides whether an offense's own higher minimum survives a § 12.42 or § 12.425 enhanced range. Jordan (2008) holds that an insufficiency error on a (d) enhancement is subject to harm analysis. Williams v. State, 253 S.W.3d 673 (Tex. Crim. App. 2008) (1769978) decides whether …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **subsequentSameDay** (PE 12.42, PE 12.425): Under § 12.42(d) and § 12.425(b), is a second offense committed on the same day the first conviction became final one that "occurred subsequent to" it becoming final?
  - Assumed: No: time is counted in whole days and "subsequent" means a strictly later day (`sequenced`).
  - Search: No candidate decides whether an offense committed on the same day the earlier conviction became final 'occurred subsequent to' it under § 12.42(d) or § 12.425(b). Jordan v. State, 256 S.W.3d 286 (Tex. Crim. App. 2008) (2344470), only restates the sequence the State must prove and then decides harm …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.ResistingArrest</b> (1) — <code>TxLaw/Rules/PE/ResistingArrest.lean</code></summary>

- **weaponAgainstTransportation** (PE 38.03): § 38.03(a) reaches resisting an arrest, search or transportation, but (d) makes the offense a third degree felony only when a deadly weapon is used 'to resist the arrest or search'. Is a deadly weapon used to resist a transportation a felony under (d)?
  - Assumed: No: (d) is read as written (`grade`), not extended to a transportation (`gradeWithTransportation`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.RobberyAndBurglary</b> (4) — <code>TxLaw/Rules/PE/RobberyAndBurglary.lean</code></summary>

- **drugTheftInDwelling** (PE 30.02): Is a burglary to steal drugs from a commercial building that is also a habitation a third degree felony under (c-1) rather than second degree under (c)(2)?
  - Assumed: Yes, as written: (c) applies "except as provided in Subsection (c-1)".
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **violenceForTheTheft** (PE 29.02): Must the violence or threat be for the purpose of the theft, or is it enough that it happens in the course of the theft while the actor intends to obtain or keep the property?
  - Assumed: It is enough (`theftNexus`): the words of § 29.02(a) name no purpose for the violence, and Sorrells v. State, 343 S.W.3d 152 (Tex. Crim. App. 2011), holds that whether the assault was meant to facilitate the theft is not itself an element.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **mentalStateForEntry** (PE 30.02, PE 6.02): In a burglary under § 30.02(a)(3), is a reckless entry enough?
  - Assumed: Yes, as § 6.02(c) is written (`s3002a3`). Day v. State, 532 S.W.2d 302 (Tex. Crim. App. 1976), n.1, says the entry must be knowing or intentional. Later authority was not checked.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **knowledgeOfAge** (PE 29.03): Must the State prove the actor knew the other person was 65 or older, or disabled, under § 29.03(a)(3)?
  - Assumed: No: the person's actual age or condition is enough (`s2903a3`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.SelfDefense</b> (6) — <code>TxLaw/Rules/PE/SelfDefense.lean</code></summary>

- **nighttimeInFleeingClause** (PE 9.42): In § 9.42(2)(B), does 'during the nighttime' limit only theft, or also burglary, robbery and aggravated robbery?
  - Assumed: Only theft (`s9_42_2B` with its default).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **mistakeBeyondMentalState** (PE 8.02): Does § 8.02(a) reach a mistake that negates no culpable mental state of the offense but bears on a justification, such as a mistake about whose home it was?
  - Assumed: No: only a mistake that negates intent or knowledge counts under § 8.02 (`negatesCulpability`); other mistakes count only inside §§ 9.31–9.32, in what the actor reasonably believed.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **whoseJustification** (PE 9.33): When only the third person (or only the actor) provoked or was committing a crime, does § 9.33(1) ask whether the actor would be justified, as it says, or whether the third person would be, as the Court of Criminal Appeals states it (Morales v. State, 357 S.W.3d 1)?
  - Assumed: The third person, as Morales states it (`s9_33`); the actor's own provocation or crime is not counted. Before 1 September 2007 the retreat finding is likewise the third person's (`s9_33On`). The words' reading is kept as `s9_33Words` and `s9_33WordsOn`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **threatAsUseOfForce** (PE 9.31, PE 9.32): Is a threat, such as a robbery by threat with no force used or attempted, itself a 'use or attempted use of unlawful force' under § 9.31(a), so that § 9.32(a)(1) is met?
  - Assumed: No, not the threat by itself: `believedForceNecessary` is true only where the actor believed force was needed against force being used or attempted.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **mistakenPremises** (PE 9.32, PE 9.31, PE 8.02): Can a reasonable but mistaken belief that another's home is one's own give the actor 'reason to believe' that the resident had unlawfully and with force entered 'the actor's occupied habitation'?
  - Assumed: The words ask what the actor knew or had reason to believe, so it can; whether the actor had that reason is a finding of fact (`knewForcibleEntry`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **mistakenRightToBePresent** (PE 9.31, PE 9.32, PE 8.02): Does a reasonable but mistaken belief that one is in one's own home give the 'right to be present at the location' of §§ 9.31(e) and 9.32(c)?
  - Assumed: No: the words ask for a right, not a belief (`rightToBePresent` reads the place as it was).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.SexualOffenses</b> (7) — <code>TxLaw/Rules/PE/SexualOffenses.lean</code></summary>

- **stateJailBothSubsections** (PE 22.011): § 22.011(f)(2) makes an offense a state jail felony if it "is committed under Subsection (a)(1)" and express consent under (b)(12) is missing. Is it still a state jail felony when the same act is also an offense under (a)(2)?
  - Assumed: No: it is a felony of the second degree.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **consentListExclusive** (PE 22.011, PE 22.021, PE 1.07): Is a sexual assault of an adult "without consent" only under a circumstance listed in § 22.011(b), or also whenever there was no assent in fact (§§ 22.011(c)(1-a), 1.07)?
  - Assumed: Only under a circumstance of § 22.011(b).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **stateJailReach** (PE 22.011): § 22.011(f)(2) makes an (a)(1) offense a state jail felony if "the actor has not received express consent as described by Subsection (b)(12)". Which (a)(1) offenses is that?
  - Assumed: Only one that is without consent by (b)(12) and no other circumstance.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **causedContactText1999** (PE 21.11): Acts 1999, 76th Leg., ch. 1415, § 23 amended § 21.11. From 1 September 1999 to 31 August 2001, did Subsection (a)(1) still read "engages in sexual contact with the child", with no words reaching an actor who caused a child to touch the child's own body?
  - Assumed: Yes, as Pizzo v. State quotes it: there is no offense by contact.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **registrationClauses** (PE 22.011, PE 21.11): § 22.011(e)(2)(A) and § 21.11(b)(3) join "was not required ... to register for life" and "was not a person who ... had a reportable conviction" with "or". Must the actor satisfy only one?
  - Assumed: Yes, as written: the defense is lost only by an actor who is both.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **childTouchesActorBefore2001** (PE 21.01, PE 21.11): Before 1 September 2001, did an actor "engage in sexual contact with the child" when the child's body touched the actor's genitals and the child's own anus, breast or genitals were not touched?
  - Assumed: The dated rules do not decide it (`none`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **firstDegreeOrStateJail** (PE 22.011): § 22.011(f)(1) makes an offense a first degree felony if the victim was within § 25.01 or § 25.02, and (f)(2) makes it a state jail felony if express consent under (b)(12) is missing. Which governs when both do?
  - Assumed: (f)(1): it is a felony of the first degree.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.Stalking</b> (2) — <code>TxLaw/Rules/PE/Stalking.lean</code></summary>

- **onlyFeelingsSuffice** (PE 42.072): Subsection (a)(2)(B) makes it enough that the conduct caused the victim to feel 'annoyed' or 'offended', and (a)(3)(D) asks the same of a reasonable person. Does the offense then need conduct that is also threatening or § 42.07 harassment under (a)(1)?
  - Assumed: Yes: (a)(1) is an independent element, so feelings alone without conduct of the (a)(1) kind do not complete the offense (`s42072_a1` and `s42072_a2` are both required).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **similarityOnlyForOtherLaws** (PE 42.072): Subsection (b) raises the grade for a prior conviction 'of an offense under this section or of an offense under any of the following laws that contains elements that are substantially similar'. Does 'substantially similar' qualify only the offenses under the listed laws, or the prior stalking conviction as well?
  - Assumed: Only the listed laws: a prior conviction under this section is the same offense and needs no similarity (`raises` is `true` for `.thisSection`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.TamperingWithEvidence</b> (1) — <code>TxLaw/Rules/PE/TamperingWithEvidence.lean</code></summary>

- **destroyedPrivilegedThing** (PE 37.09): § 37.09(b) says the section does not apply if the record, document or thing 'concealed' is privileged or work product. Does it also cover one that was altered or destroyed, or take away other offenses in the same facts?
  - Assumed: No: only a concealed thing, and only as to that thing (`privilegeApplies`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.TheftOfServiceAndMisapplication</b> (6) — <code>TxLaw/Rules/PE/TheftOfServiceAndMisapplication.lean</code></summary>

- **d4ShowingRefutes** (PE 31.04): Under § 31.04(d-4), does a showing that the defendant intended to return the property and was unable to return it defeat the failure-to-return presumption as a matter of law, or does it only permit the fact finder to treat the presumption as refuted?
  - Assumed: The showing defeats the (b)(4) and (b)(5) presumptions for rent-to-own property (`presumptionStands`).
  - Search: No opinion on disk cites § 31.04(d-4), a recent amendment. The candidates (Daugherty 2013, Thomas, Larue, Gawlik, Ortega and others) deal with theft by check or deception, sufficiency of evidence or probable cause. None deals with refuting a failure-to-return presumption for rent-to-own property.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **b3NoticeForm** (PE 31.04): Because § 31.04(c) lists (b)(2), (b)(4) and (b)(5) but not (b)(3), may the "notice demanding payment" of (b)(3) be given in any form (for example by e-mail)?
  - Assumed: Yes: any notice that demands payment will do (`anyPaymentNotice` in `s3104b3`).
  - Search: No opinion on disk construes the 'notice demanding payment' of § 31.04(b)(3), which was added by a later amendment, or the fact that (c) leaves it out. Larue (2000) quotes the older (c) notice rule for (b)(2) only in a footnote while deciding probable cause for a search. The other candidates …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **rentToOwnIsRentalAgreement** (PE 31.04, GV 311.021, GV 311.026): Is property held under a rent-to-own agreement described by § 31.04(d-2)(1)-(3) held under a "rental agreement" for the presumptions of § 31.04(b)(3) and (b)(4), or does (b)(5) alone reach it?
  - Assumed: No: (b)(5) alone reaches it (`Reading.excludesRentToOwn` in the worked cases); `Reading.includesRentToOwn` is kept as the other reading.
  - Search: No opinion on disk reads § 31.04(d-2) or (b)(3)-(b)(5) for rent-to-own agreements. Those provisions were added in amendments from 2011 to 2025, and every packet candidate is older than that or about something else: Thomas (1988), Larue (2000), and civil cases such as Robinson and Quick that cite …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **businessDayPeriodExtended** (PE 31.04, PE 1.05, GV 311.014, GV 311.026): When the fifth business day under § 31.04(b)(5)(A) and (d-5) falls on a Saturday (which (d-5) counts as a business day), does Gov't Code § 311.014(b), applied by Penal Code § 1.05(b), extend the period to the next day that is not a Saturday, Sunday or legal holiday?
  - Assumed: Yes: (d-5) picks the days counted and § 311.014(b) then extends the period (`failedWithinBusiness`), not (d-5) alone (`failedWithinBusinessAlone`).
  - Search: Nesbit (2007), Ex parte Reynoso (2008), Garza v. TABC (2002) and Edwards Aquifer (2009) apply Gov't Code § 311.014 to other periods: the end of community supervision, habeas filing deadlines and administrative appeals. None reads § 31.04(b)(5) or (d-5), and none addresses a Saturday that the …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **b1CircumstancesClause** (PE 31.04): In § 31.04(b)(1), does "in circumstances where payment is ordinarily made immediately upon rendering of the service" qualify "absconded without paying" as well as "expressly refused to pay"?
  - Assumed: Yes, it qualifies both (`s3104b1`), not only the last antecedent (`s3104b1LastAntecedent`).
  - Search: The 'expressly refused to pay' alternative in § 31.04(b)(1) was added by a later amendment, and no opinion on disk contains that phrase. Prowell (1976), Littlefield (1979), Reger (1980), Manley (1982) and Laflore (1980) read the older one-alternative text, where 'absconded' was the only branch. …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **d5HolidaysAreLegalHolidays** (PE 31.04, GV 311.014): Are the "state or federal holiday[s]" excluded from business days by § 31.04(d-5) the same days as the "legal holiday[s]" of Gov't Code § 311.014(b)?
  - Assumed: Yes: one list of holiday days serves both (`s3104d_5` and `closed`).
  - Search: No opinion on disk reads § 31.04(d-5)'s 'state or federal holiday', which came in a 2023 or later amendment, or compares it with § 311.014's 'legal holiday'. Nesbit, Reynoso, Garza v. TABC and Edwards Aquifer only apply § 311.014 to unrelated deadlines.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.UnlawfulCarryingWeapons</b> (6) — <code>TxLaw/Rules/PE/UnlawfulCarryingWeapons.lean</code></summary>

- **leapDayAnniversary** (PE 46.04, PE 46.02, PE 1.05, GV 311.014): When the release date in § 46.04(a)(1) or (b), or the prior offense date in § 46.02(a)(2)(B), is February 29, is the fifth anniversary in a non-leap year February 28 (as Gov't Code § 311.014(c), applied by § 1.05(b), would give for a month-counted period) or does it fall after February 28?
  - Assumed: After February 28 and before March 1 (`fifth`: the date number plus 5_00_00), so February 28 is still before the anniversary.
  - Search: No opinion decides when the fifth anniversary of a February 29 date falls under § 46.04 or § 46.02. Nesbit v. State (227 S.W.3d 64) concerns computing a probation term under Gov't Code § 311.014. Leap years come up only in the dissent's discussion, which is not a holding and not about these …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **a7TwoBars** (PE 46.02, PE 46.04): When an actor under § 46.02(a-7) is prohibited under § 46.04(a) and also under § 46.04(b) or (c), does (e)(1) (second degree, five-year minimum) or (e)(2) (third degree) govern?
  - Assumed: (e)(1), the higher (`a7Sentence`).
  - Search: § 46.02(a-7) and (e)(1)/(e)(2) were added by the 2021 act. No opinion on disk cites them: searches for 'a-7' and '46.02(e)' in § 46.02 opinions returned nothing. The packet's candidates (Tapps, Cuellar, Mason, Johnson, Uribe and others) are all older and address other points. Stub left.
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **holsterReading** (PE 46.02): In § 46.02(a-1)(1), does 'and the handgun is carried in a holster' qualify both '21 years of age or older' and 'licensed', or only 'licensed'?
  - Assumed: Both (`a11`), not only the licence (`a11Other`).
  - Search: The holster clause of § 46.02(a-1)(1) dates from the 2021 act. Chiarini v. State (2014), the only candidate that mentions a holster, predates it and only mentions a holster in its recital of the facts. In the 2026 First District opinions (11312742/11312743), a holster appears only in a deputy's …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **felonyBefore2009** (PE 46.04, PE 1.07): For a firearm possessed before September 1, 2009, before § 46.04(f) and (g), which prior offenses made a person 'convicted of a felony': is it judged when the prior was committed or when the firearm was possessed, and does an out-of-state offense count for having the elements of a Texas felony?
  - Assumed: Judged when committed, by § 1.07(a)(23): designated a felony, or punishable in a penitentiary; matching elements alone do not count (`isFelonyBefore2009`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **lookbackBoundary** (PE 46.02): Under § 46.02(a)(2)(B), does 'the five-year period preceding the date the instant offense was committed' include the calendar date exactly five years before?
  - Assumed: Yes (`inLookback`: prior < t and t ≤ fifth anniversary of prior). Gov't Code § 311.014(a) and (c), applied by § 1.05(b), point this way by analogy but address days and months, not a period of years.
  - Search: § 46.02(a)(2)(B)'s five-year look-back on prior offenses under §§ 22.01(a)(1), 22.05, 22.07 and 42.01(a)(7)-(8) was added by the 2021 act. The packet's candidates (Johnson 1978, Arnold 1993, Salas 1987 and others) all construe the older unlawful-carrying text and never reach this boundary-day …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **noReleaseWindow** (PE 46.04): Under § 46.04(a)(1) and (b), when does the five-year window end for a person who was never confined and never on community supervision, parole or mandatory supervision (for example, a fine-only sentence), so that there is no release to measure from?
  - Assumed: There is no window: (a)(1) and (b) do not apply, and a felon is at once in the period after (a)(1), barred only away from home under (a)(2) (`within` on `noDate`).
  - Search: No opinion on disk decides when the § 46.04(a)(1)/(b) window ends for a felon who was never confined and never supervised. Several Court of Criminal Appeals cases construe § 46.04(a)(1), but each on a different point. Cuellar v. State (9656920) holds that a conviction set aside under art. 42.12 § …
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.UnlawfulRestraint</b> (3) — <code>TxLaw/Rules/PE/UnlawfulRestraint.lean</code></summary>

- **threeYearsOlder** (PE 20.02): § 20.02(e) asks that the actor be 'not more than three years older than the child'. Is that measured from birth day to birth day, or in completed years of age?
  - Assumed: Birth day to birth day: a day over three years is more (`plusYears`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **otherNonconsent** (PE 20.01): § 20.01(1) says restraint is 'without consent' if 'it is accomplished by' force, intimidation or deception, or by any means against a young child, an incompetent person or a child taken far out of state. Can a competent adult's restraint be without consent when none of these accomplished it, for example by moving a sleeping or unconscious person?
  - Assumed: No: the listed ways are the only ones (`withoutConsent`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it
- **highestGradeGoverns** (PE 20.02): When facts meet more than one of § 20.02(c)(1)-(3), which grade is the offense? Only (c)(3) says it applies over another.
  - Assumed: The highest one met (`gradeOfOffense`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PE.VoluntaryIntoxication</b> (1) — <code>TxLaw/Rules/PE/VoluntaryIntoxication.lean</code></summary>

- **involuntaryMitigation** (PE 8.04): § 8.04(a) speaks of voluntary intoxication and (b) of 'intoxication'. Does (b) reach temporary insanity from involuntary intoxication too?
  - Assumed: Yes: (b) does not say 'voluntary' (`admissibleInMitigation`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, the top 3 read in excerpts, none found to decide it

</details>

<details><summary><b>PR.EvictionNotice</b> (5) — <code>TxLaw/Rules/PR/EvictionNotice.lean</code></summary>

- **dayOfDeliveryCounts** (PR 24.005): A landlord must give 'at least three days' written notice ... before the landlord files'. If the notice is delivered on the 4th, is suit on the 7th allowed, or only on the 8th?
  - Assumed: Only on the 8th: the day of delivery is excluded and the last day included (Gov't Code § 311.014(a)), so the tenant has all of the 7th (`earliestFiling`). A last day on a weekend or holiday rolls forward (§ 311.014(b)). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whoGetsThirtyDays** (PR 24.005): The 30-day sentence sits in Subsection (b), on tenants at will or by sufferance, but speaks of 'a residential tenant' and the 'tenant's lease'. Does it reach a tenant whose written lease (a) also describes?
  - Assumed: Yes: any residential tenant with a lease (`foreclosurePurchaser`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: 3110822/3110824, 3120332 and 4295044 are memorandum opinions about foreclosed former owners.
- **leaseShortensForeclosure30** (PR 24.005): Subsection (b) lets the parties contract for a shorter or longer notice period, then gives a foreclosure purchaser 'at least 30 days'. Can a lease signed before the foreclosure shorten the 30 days?
  - Assumed: No: the 30 days is a floor for that purchaser, and a longer contracted period still applies (`requiredDays`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **forcibleEntryDeadline** (PR 24.005): Subsection (d) lets the notice name a deadline to vacate, and requires only that notice be given before suit. May suit be filed before the deadline named?
  - Assumed: No: not before the deadline, and on the day of an immediate notice (`earliestFiling`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **mailedNoticeDay** (PR 24.005): Since S.B. 38 repealed former Subsection (g), is a mailed notice 'given' on the day it is mailed or the day it arrives?
  - Assumed: Not decided here: `noticeGiven` is the day the caller relies on.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.HomesteadSize</b> (9) — <code>TxLaw/Rules/PR/HomesteadSize.lean</code></summary>

- **proceedsPeriodWeekend** (PR 41.001, PR 1.002, GV 311.014): When the last of the six months of § 41.001(c) is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) extend the protection of sale proceeds to the next day that is not?
  - Assumed: Yes: (b) speaks of 'any period' (`s41001cOn`; `s41001c` is the period before it).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **manufacturedHomeConversion** (PR 41.001, CN 16.50): May a lien for the conversion and refinance of a manufactured home under art. XVI, § 50(a)(8) be enforced against a homestead although Property Code § 41.001(b) does not list it?
  - Assumed: Yes: § 50(a)(8) excepts it from the protection from forced sale (`properlyFixed`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **repairLaterSignature** (PR 53.254): Under § 53.254(b)-(c), is a married owner's improvement or repair contract 'executed before the material is furnished or the labor is performed' when one spouse signs before that day and the other after it?
  - Assumed: No: it is executed when the last required signature is on it (`s41001b`; for `.improvements`, the caller gives that day).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **municipalProvisionScope** (PR 41.002): In § 41.002(c)(2), does 'provided by a municipality or under contract to a municipality' qualify only the services listed in (A)-(E), or also police and fire protection?
  - Assumed: Only (A)-(E); police and fire protection may come from any provider (`s41002c2`).
  - Search: No opinion decides whether 'provided by a municipality or under contract to a municipality' in § 41.002(c)(2) also covers police and fire protection. Smith v. Hennington (Tex. App.-Eastland 2008) paraphrases (c) and holds only that the evidence supported an implied finding that the property was …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **urbanTestExclusive** (PR 41.002): Is § 41.002(c) ('considered to be urban if') the whole test, so that a homestead failing (c)(1) or (c)(2) is used for the purposes of a rural home under (b)?
  - Assumed: Yes: `statuteLimit` reads (c) as 'if and only if', taking rural use whenever (c) fails.
  - Search: No opinion holds whether § 41.002(c) is the whole test, so that a homestead failing (c) is rural. A search of all 3,103 opinions for '41.002(c)' found only Smith v. Hennington, which applies (c) to find the property urban. It does not consider whether failing (c) makes property rural. Majeski (Tex. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **notOtherwiseEntitledScope** (PR 41.002, PR 41.005): In § 41.002(a), does 'not otherwise entitled to a homestead' qualify only 'a single, adult person', or also 'a family'?
  - Assumed: Only a single adult, as (b)(2) and § 41.005(b), (c)(2) place it (`s41002a` gives a family 10 acres regardless).
  - Search: No opinion on disk decides whether 'not otherwise entitled to a homestead' in § 41.002(a) also qualifies 'a family'. Riley v. Riley, 972 S.W.2d 149 (Tex. App.-Texarkana 1998), applies the phrase only to a single adult under (b)(2). It does not address (a) or families. Norris v. Thomas (Tex. 2007), …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **repairWithoutApplication** (CN 16.50): Under art. XVI, § 50(a)(5)(B), may a contract to repair or renovate a homestead be executed at once when the owner makes no written application for an extension of credit?
  - Assumed: Yes: with no application there is no fifth day to wait for (`s50a5B`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **proceedsPeriodBounds** (PR 41.001, GV 311.014): Does § 41.001(c)'s protection 'for six months after the date of sale' cover the date of sale itself and the last day of the six-month period computed under § 311.014(c)?
  - Assumed: Both, inclusive: protected from the date of sale through the period's last day (`s41001c`).
  - Search: No opinion decides whether § 41.001(c)'s six months include the date of sale and the last day of the period. Taylor v. Mosty Bros. (Tex. App.-San Antonio 1989), Fairfield v. Synnott (Tex. App.-Austin 2009), London v. London (Tex. App.-Houston [14th] 2011) and Michelena (Tex. App.-Corpus Christi …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **burialLotNotHomestead** (PR 41.001): Under § 41.001(a), can any creditor reach a burial lot that is not homestead property, given that the exception names only 'encumbrances properly fixed on homestead property'?
  - Assumed: No: such a lot is exempt from every creditor's claim (`s41001aBurial false _ = false`).
  - Search: No opinion on disk construes the burial-lot clause of § 41.001(a). A search of all opinions for 'place of burial', 'burial lot' and 'cemetery lot' turned up only a will listing cemetery lots and a brief appendix quoting the statute. The packet's candidates are Inwood North, Norris, Fairfield v. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.LandlordLockoutRemedies</b> (4) — <code>TxLaw/Rules/PR/LandlordLockoutRemedies.lean</code></summary>

- **statedDateBinds** (PR 92.0081): Must a lock change under § 92.0081(b)(3) come on or after the earliest date the (d)(3)(A) notice states, or may it come earlier once the (d)(3) lead time has run?
  - Assumed: It must: a change before the stated date means the notice did not state the earliest proposed date, so (d)(3) is unmet (`d3A`, `lawful`), not as in `lawfulLoose`.
  - Search: None of the candidate opinions decides whether a § 92.0081(b)(3) lock change may come before the earliest date the (d)(3)(A) notice states. Charette v. Fitzgerald (213 S.W.3d 505), Gluck v. Hadlock and Vaughn v. Li decide only whether a (b) exclusion happened, with the tenant not delinquent or the …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **lateKeyViolatesF** (PR 92.0081): Is a key delivered more than two hours after the tenant's call to the (c)(1) number a violation of § 92.0081(f), earning the additional penalty of (i), or only a failure of the (c)(1) notice?
  - Assumed: Only a failure of (c)(1) (`c1`); (f) is violated only if no key is provided or it is provided only on payment (`f`), not as in `fStrict`.
  - Search: No opinion on disk construes § 92.0081(f) or (i), or the two-hour key statement in (c)(1). A search for '92.0081(f)', '92.0081(i)' and 'two hours' alongside lockout terms found nothing relevant. Jespersen paraphrases the (c) door notice, but the court decided the claim on abandonment and did not …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **offsetReachesI** (PR 92.0081): Does the § 92.0081(h)(2) deduction of 'any delinquent rent or other sums for which the tenant is liable' also reduce the additional civil penalty of (i)?
  - Assumed: No: the deduction reduces only the (h)(2) amounts (`recovery`), not as in `recoveryOffsetAll`.
  - Search: Several opinions quote the (h)(2) clause 'less any delinquent rent or other sums' (Aaron Rents, Mojtahedi, Vaughn v. Li). Charette mentions a trial-court offset of statutory penalties, but the court of appeals decided only the (b) violation and attorney's fees. No opinion decides whether that …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **uncollectedKeyViolatesF** (PR 92.0081): A landlord arrives in time with the new key, finds the tenant absent and leaves the § 92.0081(g) notice, and the tenant never collects the key. Has the landlord failed to provide it under (f), earning the additional penalty of (i)?
  - Assumed: No: unless the tenant goes to the stated address, or calls the (c)(1) number again, and is not given the key, the landlord has done what (f) requires (`gKept`, `f`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.MechanicsLienDeadlines</b> (3) — <code>TxLaw/Rules/PR/MechanicsLienDeadlines.lean</code></summary>

- **residentialRetainage** (PR 53.052): When a claimant other than an original contractor claims a lien for retainage arising from a residential construction project, does § 53.052(c) or (d) set the affidavit deadline?
  - Assumed: Subsection (d) (`S052.derivative`).
  - Search: not searched
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **retainagePartlyNoticed** (PR 53.057): Under § 53.057(a), when unpaid retainage is partly included in a § 53.056 notice, is a § 53.057 notice needed for the rest?
  - Assumed: Yes, for the part not included (`S057.a`).
  - Search: not searched
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **leapDayAnniversary** (PR 53.158, PR 1.002, GV 311.014): What is the anniversary under § 53.158(a) or (a-2) of February 29 in a year that has none?
  - Assumed: February 28 (`Date.plusYears`): an anniversary read as a count of 12 months per year, which Gov't Code § 311.014(c), applied by Prop. Code § 1.002, ends on the month's last day.
  - Search: not searched
  - Wider search: no further candidate

</details>

<details><summary><b>PR.NonjudicialForeclosure</b> (1) — <code>TxLaw/Rules/PR/NonjudicialForeclosure.lean</code></summary>

- **lateStart** (PR 51.002): § 51.002(a) requires a sale 'held between 10 a.m. and 4 p.m.' and (c) lets it begin up to three hours after the noticed time. May a sale noticed near 4 p.m. begin after it?
  - Assumed: Yes: (a) is read to bound the noticed time, and (c) the start.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>PR.PersonalPropertyExemption</b> (12) — <code>TxLaw/Rules/PR/PersonalPropertyExemption.lean</code></summary>

- **familyOrSingleExclusive** (PR 42.001): Are § 42.001(a)(1) (property 'provided for a family') and (a)(2) (property 'owned by a single adult, who is not a member of a family') exclusive, and which limit applies to property that a single adult outside any family owns but provides for a family?
  - Assumed: Exclusive: each debtor is one `Holder`, family or single adult, and `limit` gives that case's $100,000 or $50,000.
  - Search: No opinion on disk decides whether § 42.001(a)(1) and (a)(2) exclude each other, or which limit applies to property a single adult owns but provides for a family. The candidates only restate the $60,000/$30,000 (older) limits in passing: Bechem 2983358, Dryden 2921203, Kornman 3080661, Basley …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **tackForEachAnimalKept** (PR 42.002): In § 42.002(a)(10)(A), does 'a saddle, blanket, and bridle for each' mean one set for each horse, mule or donkey kept, or one for each of the two allowed whether or not kept?
  - Assumed: Each animal kept (`s002a10A`), not up to two in any case (`s002a10AUpToTwo`).
  - Search: No opinion construes 'a saddle, blanket, and bridle for each.' The phrase appears only in Ulbrich's (3111381) description of an application. 'Saddles and bridles' appears in passing in 2430947 (camper truck case). The other 'saddle' hits use the word in unrelated senses.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **lessorSeizedBible** (PR 42.001): Does § 42.001(e) ('may not be included in the aggregate limitations') exempt a bible seized by a lessor after breach or abandonment, or only keep it out of the aggregate when it is otherwise exempt under § 42.001(a) as § 42.002 property?
  - Assumed: Only the latter: such a bible is protected only if it is § 42.002 property (`Item.qualifiesUnder002`) and designated (`designable`, `protects`), and then does not count.
  - Search: The only file mentioning sacred writings together with § 42.001 is 4044496, a party's brief (an ACCEPTED filing), not an opinion. No court construes § 42.001(e).
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **heirloomJewelry** (PR 42.002): Is jewelry that is a family heirloom subject to the 25 percent jewelry limit of § 42.002(a)(6), or exempt without that limit as 'home furnishings, including family heirlooms' under § 42.002(a)(1)?
  - Assumed: Subject to (a)(6): it is `Kind.jewelry`; (a)(1) reaches only heirlooms that are home furnishings.
  - Search: No opinion addresses heirloom jewelry under (a)(1) versus (a)(6). The 'heirloom' hits are lists of categories (Ulbrich 3111381, Gutman 6319154) or unrelated facts (11309555, 5287893, 9961166).
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **jewelryNetOfLiens** (PR 42.002): Is the 25 percent limit on jewelry in § 42.002(a)(6) measured net of liens or at fair market value?
  - Assumed: Net of liens (`s002a6`), not fair market value (`s002a6Gross`).
  - Search: No opinion on disk construes the (a)(6) jewelry limit. It appears only in lists: a Gutman 6319154 footnote, Ulbrich 3111381's description of an application, and brief 4044496. Kornman 3080661 mentions jewelry values only as facts.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **liensItemByItem** (PR 42.001): Under § 42.001(a)(1)-(2), is 'exclusive of the amount of any liens' applied item by item (a lien larger than its item reduces nothing else) or to the whole (all value less all liens)?
  - Assumed: Item by item (`net`, `aggregate`), not pooled (`aggregatePooled`).
  - Search: No opinion applies 'exclusive of the amount of any liens' item by item or pooled. Kornman (3080661, Dallas 2014 memorandum opinion) declined to reach the debtor's argument about the effect of a federal tax lien, under Tex. R. App. P. 47.1. The only discussions of the lien clause are Attorney …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **commissionsNetOfLiens** (PR 42.001): Is the 25 percent limit on unpaid commissions in § 42.001(d) measured net of liens or before them?
  - Assumed: Net of liens (`s001d` uses `valueOf`, which uses `net`).
  - Search: The § 42.001(d) cases (Keathley 3068335, Pamplin 9384540, Leibman 1759512) decide whether funds are commissions for personal services at all. None addresses whether the 25 percent is measured net of liens.
  - Wider search: no further candidate
- **securedCreditorExceptB4** (PR 42.001): Does 'Except as provided by Subsection (b)(4)' in § 42.001(c) do anything more than keep a secured creditor from seizing a bible that (b)(4) protects?
  - Assumed: No: `s001c` lets a secured creditor through for every item except a bible that `s001b4` protects.
  - Search: No opinion on disk cites § 42.001(c) or construes its 'Except as provided by Subsection (b)(4)' clause. Dryden 2921203 says only in general terms that §§ 42.001–.002 protect against unsecured creditors, and it decides a § 42.005 child-support question.
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **aggregateIsACap** (PR 42.001, PR 42.003): Is the § 42.001(a) aggregate value test a cap on what the debtor keeps, or does property worth more than the limit in aggregate lose the exemption altogether?
  - Assumed: A cap, put to the property designated as kept (`s001a`), as § 42.003(b) suggests.
  - Search: No court decides whether the aggregate works as a cap on what is kept or whether exceeding it forfeits the exemption. Kornman (3080661, memorandum opinion) rests on burden of proof and says only that the debtor had to show itemized property 'not to exceed $60,000.' That is dicta, not a ruling on …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
  - Attorney General (agrees): Tex. Att'y Gen. Op. No. DM-125 (1992): The § 42.001(a) aggregate value test is applied to the property the debtor chooses to exempt, not to everything the debtor owns: the debtor may keep any combination of § 42.002 items so long as the value of the items claimed stays within the limit. So owning more than the limit does not forfeit the …
- **itemsKeptWhole** (PR 42.001, PR 42.003): When a single item is worth more than the room left under the § 42.001(a) limit, may the debtor keep an exempt part of its value (§ 42.003(b) 'the portion of the property')?
  - Assumed: No: items are kept whole, and `allowed` rejects a designation whose items exceed the cap.
  - Search: No opinion decides whether a debtor may keep part of the value of one item that exceeds the room left under the cap. The 42.003 discussions (Keathley 3068335 and Hickey v. Couchman 2416930/9769195) concern designation and notice only.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichAggregateLimitation** (PR 42.001, PR 42.002): In § 42.001(d) and § 42.002(a)(6), is '25 percent of the aggregate limitations prescribed by' § 42.001(a) 25 percent of the one limitation that applies to this debtor?
  - Assumed: Yes: `quarter` is one quarter of the debtor's own `limit` ($25,000 for a family, $12,500 for a single adult).
  - Search: Keathley (3068335, 6th COA 2015) quotes § 42.001(d) and says in a footnote that the limit for a married couple is $60,000. It decides the case on the ground that settlement funds are not commissions, and never addresses what '25 percent of the aggregate limitations' means. Ulbrich 3111381 and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **tradeVehicleOutsideA9** (PR 42.002): Is a motor vehicle used in a trade or profession exempt under § 42.002(a)(4) without regard to the one-per-licensed-member count of § 42.002(a)(9)?
  - Assumed: Yes: it is `Kind.tradeTools`, and `s002a9` counts only `Kind.motorVehicle`.
  - Search: Leibman 1759512 decides that a sailboat was not a tool of the trade under (a)(4) and that a car was exempt under (a)(9). Mata 4024396 and Holland 2839551 apply (a)(4) to tools, trailers and corporate property. Klinek 9409165 applies (a)(9) to a single car. None addresses whether a trade vehicle …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.RentLateFees</b> (3) — <code>TxLaw/Rules/PR/RentLateFees.lean</code></summary>

- **whatIsTrebled** (PR 92.019): Under § 92.019(c), is 'three times the amount of the late fee collected in violation of this section' three times the whole combined late fee of (b), or only three times the part above what (a) and (a-1) would have allowed?
  - Assumed: The whole combined late fee (`c` trebles `b f`).
  - Search: No opinion decides whether (c) trebles the whole combined fee or only the unlawful excess. Mosaic v. Cessor (Tex. 2023) only quotes (c) in reproducing the statute. Its version reads 'charged' rather than the current 'collected', and the court decided only class certification. The other candidates …
  - Wider search: 7 more candidates, read in excerpts, none found to decide it
- **howFullDaysCount** (PR 92.019, GV 311.014): How are the 'two full days after the date the rent was originally due' in § 92.019(a)(3) counted: are they calendar days excluding the due date and the day of payment or collection, and does Government Code § 311.014(b) extend the period when its last day is a Saturday, Sunday or legal holiday?
  - Assumed: Calendar days strictly between the due date and the earlier of full payment and collection (`fullDaysUnpaid`), consistent with § 311.014(a); the § 311.014(b) weekend and holiday extension is not applied (`a3`).
  - Search: No opinion construes § 92.019(a)(3)'s 'two full days'. The candidates (Nesbit v. State, Ex parte Reynoso, Garza v. TABC, Edwards Aquifer Auth. v. Chemical Lime, Dorchester Master v. Hunt, Ex parte Vieira) apply Gov't Code § 311.014 to other statutes (probation periods, limitations, agency …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **isA1Exclusive** (PR 92.019): § 92.019(a-1) says a late fee 'is considered reasonable if' (1) or (2). Can a fee above both the (a-1)(1) percentage and the landlord's related damages under (a-1)(2) still be 'reasonable' under (a)(2) on some other ground, or is (a-1) the whole test?
  - Assumed: (a-1) is sufficient, not exclusive: a fee failing (a-1) is reasonable only on a separately supplied finding (`a2`, `foundReasonableOtherwise`, false unless stated), not never (`a2Exclusive`).
  - Search: No opinion on disk decides whether (a-1) is the exclusive test of reasonableness. Mosaic Baybrook One, L.P. v. Cessor (Tex. 2023, opinion 9388967) is a class-certification appeal. It quotes the pre-2019 text and expressly declines to decide § 92.019's merits questions: it 'assume[s]' the Fifth …
  - Wider search: no further candidate

</details>

<details><summary><b>PR.RepairAndDeductRemedies</b> (9) — <code>TxLaw/Rules/PR/RepairAndDeductRemedies.lean</code></summary>

- **subsectionGExcusesIndependence** (PR 92.0561): Under § 92.0561(f), does an agreement under (g) that lets the tenant's side make the repair also excuse the first sentence's requirement that repairs be made by "an independent company, contractor, or repairman"?
  - Assumed: No: every sentence of (f) is a separate restriction, and (g) lifts only the third (`S0561.f`, used by `S0561.a`), not the first as well (`S0561.fByAgreement`).
  - Search: No opinion discusses § 92.0561(f)'s independent-repairman requirement or (g) agreements. The candidates cite § 92.0561 only through § 92.056(g) lease-language class claims (Berry, Tex. 2023 and Austin 2021; Topletz, Dallas 2023), quoted lease text (Farahmand), or passing references (Goss, Holloway, …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **subsequentNoticeApplicable** (PR 92.056): Under § 92.056(b)(4), is the tenant's subsequent notice "applicable" (so the landlord gets a reasonable time after it) when the first notice was sent by tracked mail under (b)(3) and a subsequent notice was sent anyway?
  - Assumed: Only when (b)(3) required it, that is, when the first notice was not tracked (`S056.b4`), not whenever one was given (`S056.b4AllNotices`).
  - Search: No opinion decides whether a subsequent notice sent after a tracked first notice is 'applicable' under § 92.056(b)(4). Bradford Place (Dallas 2024, 10552397) and Bharadwaja v. Hays (El Paso 2025, 11083772) quote (b)(1)-(5) and (d), but they decide sufficiency of evidence and diligence on other …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **closedUnitNeedsLiability** (PR 92.055, PR 92.056): A landlord gives the § 92.055(a) closing notice after the tenant's repair notice but before a reasonable time to repair has run. Does § 92.055(c)(2) give the tenant the § 92.0563(a)(3)-(5) remedies without that time running, or only limit the remedies to those once § 92.056(b) is met?
  - Assumed: It only limits: the kept remedies still need liability under § 92.056(b), a reasonable time to repair included (`S055.available`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **waterParagraphReference** (PR 92.0561, PR 92.0562): § 92.0561(e)(2) speaks of "a cessation of potable water as referred to in Paragraph (A)" of (d)(3), but potable water is Paragraph (B). Is the reference read as Paragraph (B), so a tenant may repair a total water cutoff after three days?
  - Assumed: Yes: (e)(2) is read as referring to Paragraph (B) (`S0561.e2`, used by `S0561.mayRepair`).
  - Search: No opinion in the corpus construes § 92.0561(e)(2) or its reference to 'Paragraph (A)' (a grep for 'potable water' together with § 92.05x found nothing). The candidates (Berry, Goss, Farahmand, Kumar, Topletz, Holloway) cite § 92.0561 only in general terms, in lease text, or in class-certification …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **contractingAuthorityLimit** (PR 92.0561): Under § 92.0561(i), is "what the tenant may deduct under this section" the full (b) per-deduction limit, or the (c) monthly cap less what the tenant has already repaired and deducted that month?
  - Assumed: The (c) monthly cap less what was already deducted this month (`S0561.i`).
  - Search: No opinion construes § 92.0561(i) or the (b)/(c) deduction limits. The candidates are the same general § 92.0561 citations (Berry, Goss, Farahmand, Topletz, Holloway, Kumar, Berry court of appeals), and none addresses contracting authority or deduction caps.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **sameDayClosingNotice** (PR 92.055): When the landlord gives the closing notice on the same day the tenant gives the repair notice, and the order within the day is not counted, is it given 'before' the repair notice under § 92.055(c)(1), so that no remedy of the subchapter applies?
  - Assumed: No: it is not before, and (c)(2)-(3) limit the remedies without removing them (`S055.c1`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **insuranceDelayReach** (PR 92.054, PR 92.056): For an insured casualty loss, § 92.054(a) says "the period for repair does not begin until the landlord receives the insurance proceeds". Does that postpone every period § 92.056(b) measures (the reasonable time before a subsequent notice under (b)(3) as well as the reasonable time to repair under (b)(4)), or only the time to repair?
  - Assumed: Every period § 92.056 measures starts no earlier than receipt of the proceeds (`S056.start`).
  - Search: No opinion decides how far § 92.054(a)'s insurance delay reaches. Churchill Forge v. Brown, 61 S.W.3d 368 (Tex. 2001) (1588959, 9656746) mentions § 92.054 only to show that a fire is a condition covered by subchapter B, in a case about § 92.006. Bradford Place (10552397) only quotes § 92.056(a). …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **subsectionEExclusive** (PR 92.0561): Are § 92.0561(e)(1)-(4) the exclusive list of when a tenant who meets (d) may repair and deduct, so the tenant must wait the three or seven days (e) sets, even though (a) and (e) are phrased as grants ("may")?
  - Assumed: Yes: a (d)-qualified tenant may repair only as (e)(1)-(4) allow (`S0561.mayRepair`).
  - Search: No opinion holds that § 92.0561(e)(1)-(4) are or are not exclusive. Goss (Austin 2023, 9401439) says in passing that a tenant 'may repair' if the landlord does not respond in seven days, citing (a) and (e)(4). It uses this only to reject an argument about notices to vacate, so it is dicta on …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **coveredByParagraph** (PR 92.0561): In § 92.0561(e)(4), is a condition "covered by Paragraph (A), (B), or (C)" of (d)(3) only when that paragraph's event has occurred, or whenever it is the kind of condition the paragraph addresses (sewage or flooding, water stopped, inadequate heat or cooling) even if the paragraph's other elements fail?
  - Assumed: Only when that paragraph's event has occurred (`S0561.e4`), not by kind (`S0561.e4ByKind`).
  - Search: No opinion construes 'not covered by Paragraph (A), (B), or (C)' in § 92.0561(e)(4). Goss v. Alvesteffer (Austin 2023, 9401439) paraphrases (a) and (e)(4) in one passing sentence when rejecting an unrelated notice-to-vacate argument. That is not a holding on this question.
  - Wider search: no further candidate

</details>

<details><summary><b>PR.SecurityDeposit</b> (7) — <code>TxLaw/Rules/PR/SecurityDeposit.lean</code></summary>

- **sumNeedsAPortion** (PR 92.109): Is the § 92.109(a) sum ($100, three times the portion wrongfully withheld, and fees) owed when the portion wrongfully withheld is zero, for example after a late but complete refund?
  - Assumed: No: with no portion wrongfully withheld nothing is owed under (a) (`s109a`).
  - Search: No candidate opinion decides whether the $100 and fees under § 92.109(a) are owed when nothing was wrongfully withheld, for example after a late but complete refund. In every case that awarded the sum, some portion was still withheld.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **balanceOwed** (PR 92.103, PR 92.104, PR 92.109): For whether the landlord failed to refund under §§ 92.103(a) and 92.109(d), is the balance he owes the deposit less the deductions he claims, or less only the deductions § 92.104(a)-(b) allow?
  - Assumed: Less the deductions he claims, lawful or not; a forbidden deduction is reached through § 92.109(a) instead (`s104cBalance`, `s103aLate`).
  - Search: No opinion decides whether the balance owed is figured after the deductions the landlord claims or only after lawful ones. Schneider v. Whatley (El Paso 2017) and Reed v. Ford (Dallas 1988) found no presumption where the landlord gave a timely list claiming the whole deposit. But their stated …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **listDeadline** (PR 92.104, PR 92.103, PR 92.109): § 92.104(c) names no day for the written description and itemized list, which goes 'together with' the balance. By what day is it owed?
  - Assumed: The § 92.103(a) refund deadline (day 30, extended past a weekend or holiday, when the address was given by then), the day § 92.109(d) names (`s104cLate`).
  - Search: Courts repeat that the list is due 'within thirty days' of surrender (Pulley, Leskinen, Hardy). In each case the deposit was also not refunded in time, so the list's own deadline did not decide anything. No opinion decides when the list is due if the forwarding address comes after day 30, or apart …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **forfeitureMakesAllWrongful** (PR 92.109, PR 92.104): After a § 92.109(b)(1) forfeiture of 'the right to withhold any portion of the security deposit', is every deduction the landlord keeps, including lawful ones under § 92.104(a), part of 'the portion of the deposit wrongfully withheld' trebled under (a)?
  - Assumed: Yes: with `forfeited` every deduction kept counts (`wrongfullyWithheld`).
  - Search: Hardy v. 11702 Memorial, 176 S.W.3d 266, trebled the whole deposit after citing § 92.109(b)(1)'s forfeiture. But it found no more than a scintilla of evidence supporting any deduction, so it never decided whether lawful deductions are trebled after a forfeiture. No other opinion decides this.
  - Wider search: 8 more candidates, a lead not recorded: Thweatt v. Dudley (trebles the whole deposit after forfeiture) is a memorandum opinion. Ackerman trebled the whole deposit under art. 5236e without discussing lawful deductions; Wilson and Williams do not decide it. 4039066 is a brief.
- **whenRetentionViolates** (PR 92.109, PR 92.103, PR 92.107): When does a landlord first 'retain a security deposit in violation of this subchapter' (§ 92.109(a)): only once he has returned the balance, given the list, or let the § 92.103(a) deadline pass after a forwarding address (§ 92.107(a)), or earlier?
  - Assumed: Only then; before it nothing he holds is wrongfully withheld (`settled`, `wrongfullyWithheld`).
  - Search: No candidate opinion decides when retention first becomes 'in violation of this subchapter' while the landlord's time is still running or before a forwarding address is given. Lopez v. Larochelle (memorandum opinion) holds only that the tenant must prove the address was given; it does not decide …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whatFailsMeans** (PR 92.109, PR 92.103, PR 92.104, PR 92.107): Does § 92.109(d)'s presumption arise whenever, by day 30, the landlord has not returned the deposit or not given a written description (word for word, either one), or only when he has failed a duty §§ 92.103(a), 92.104(c) and 92.107(a) then imposed?
  - Assumed: Only on failing a duty then owed: a balance owed and not returned, or a list owed and not given, each by the deadline, and nothing before a forwarding address is given (`s109d`, `s103aLate`, `s104cLate`).
  - Search: No published holding picks one reading of 'fails either ... or'. Hardy, 176 S.W.3d at 271, quoting Wilson v. O'Connor, says a prima facie case is made by showing either failure, but both failed in Hardy, so this is dicta. Reed v. Ford, 760 S.W.2d at 30, and Schneider v. Whatley, 535 S.W.3d 236 (El …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **withheldMeasuredWhen** (PR 92.109, PR 92.103): Is 'the portion of the deposit wrongfully withheld' (§ 92.109(a)) measured as of suit, so that a late but complete refund leaves nothing, or as of the § 92.103(a) deadline, so that the late-refunded balance still counts?
  - Assumed: As of the day of suit (`wrongfullyWithheld` with `lateBalance`): a late full refund leaves no portion wrongfully withheld.
  - Search: No candidate opinion involves a late but complete refund where the court decided whether the refunded amount still counts as 'wrongfully withheld'. The cases on disk involve deposits never refunded, or partial refunds. In Johnson v. Waters at Elm Creek the bad-faith presumption was rebutted, so …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.SellerDisclosure</b> (1) — <code>TxLaw/Rules/PR/SellerDisclosure.lean</code></summary>

- **beforeReceipt** (PR 5.008): § 5.008(f) lets a purchaser who contracted without the notice terminate 'within seven days after receiving the notice'. May the purchaser terminate before receiving it, including when the seller never delivers one?
  - Assumed: Yes: the words set a last day, not a first (`mayTerminate`). The case law has not been searched for this block.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PR.TenancyTermination</b> (2) — <code>TxLaw/Rules/PR/TenancyTermination.lean</code></summary>

- **dayOfTermination** (PR 91.001): § 91.001(d) makes the tenant liable for rent 'only up to the date of termination'. Is rent owed for that day itself?
  - Assumed: No: days are counted from the period's first day to the day before termination.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noticeDayCounts** (PR 91.001, GV 311.014): § 91.001(c)(2) ends a tenancy of less than a month on 'the day following the expiration of the period beginning on the day on which notice is given'. Is the day notice is given the first day of that period, or is it excluded as Gov't Code § 311.014(a) counts days?
  - Assumed: It is the first day (`earliest`), so a seven-day period from 1 June ends 7 June.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>PW.BoatOperatorAgeAndEducation</b> (8) — <code>TxLaw/Rules/PW/BoatOperatorAgeAndEducation.lean</code></summary>

- **fEquivalencyExam** (PW 31.109, PW 31.108): Under § 31.109(f), does passing the course equivalency examination of § 31.108(a)(3) count as completing 'a boater education course approved by the department'?
  - Assumed: No: only the two courses (f) names count (`s109_fDeferral` uses `courseCounts false`).
  - Search: No opinion cites §§ 31.108 or 31.109, and none addresses whether the equivalency examination counts as a course.
  - Wider search: no further candidate
- **possessesCardParse** (PW 31.110, PW 31.109): In § 31.110(a)(2), does 'or possesses a boater identification card' describe the supervisor (who is 18 and exempt or a card holder) or the operator (so that any card holder is exempt from § 31.109, including its photo identification requirement)?
  - Assumed: It describes the supervisor (`s110_a2Sup`); the operator parse (`s110_a2OperatorParse`) is not adopted.
  - Search: No opinion cites §§ 31.109 or 31.110, and no opinion on disk parses § 31.110(a)(2).
  - Wider search: no further candidate
- **otherwiseExempt** (PW 31.110, PW 31.109): In § 31.110(a)(2), is a supervisor 'otherwise exempt from the requirements of Section 31.109' only when an exemption of § 31.110(a) applies to the supervisor, or also when § 31.109 never reached the supervisor (for example, born before September 1, 1993)?
  - Assumed: Only an exemption of the supervisor's own under § 31.110 (`s110_a2Sup`), not the broader reading (`s110_a2SupBroad`).
  - Search: No opinion in the CourtListener slice cites §§ 31.109 or 31.110. A full-text search of the opinions directory for 31.108, 31.109, 31.110 and "boater education" or "boater identification" found only Newkumet. Newkumet does not address § 31.110(a)(2).
  - Wider search: no further candidate
- **within50Feet** (PW 31.106): Under § 31.106(a)(4), is a personal watercraft exactly 50 feet from another vessel, person, object or shore 'within 50 feet' of it?
  - Assumed: Yes: exactly 50 feet is within (`within50ft`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **fNinetyDaysStart** (PW 31.109): Under § 31.109(f), from when do the '90 days to present written evidence' run: the offense, the motion, or the court's deferral?
  - Assumed: From the day the court defers the proceedings (`s109_fDeferral`).
  - Search: No opinion cites § 31.109(f), and none addresses when its 90 days start to run.
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **sameDayCard** (PW 31.109): Under § 31.109(d)–(e), is a boater identification card issued on the day of the offense 'valid at the time of the offense', whatever the hour of issue?
  - Assumed: Yes: a card is valid on every day from its issue day, the issue day included (`s109_d`).
  - Search: No opinion cites § 31.109, and none addresses when a card issued on the day of the offense is valid.
  - Wider search: no further candidate
- **leapDayBirthday** (PW 31.106, PW 31.107): Under §§ 31.106(a)(5) and 31.107, when does a person born on February 29 reach a given age in a common year: on February 28 or on March 1?
  - Assumed: On March 1: a year is counted on each anniversary of birth (`ageOn`).
  - Search: The packet has two candidates. Newkumet v. Allen (11th Dist. Eastland 2007, op. 2913974) cites § 31.107 only to note that a 13-year-old who has passed the safety course may operate a motorboat; it was a negligent-entrustment case and says nothing about when a person born on February 29 reaches an …
  - Wider search: no further candidate
- **eWhichDocument** (PW 31.109, PW 1.002, GV 311.021, GV 311.023): Under § 31.109(e), must the document produced be the one whose absence was charged, or does any document required by § 31.109(b) that was issued to the person and valid at the offense (such as the photo identification already carried) require dismissal?
  - Assumed: It must be the document whose absence was charged (`s109_eMissing`), not any (b) document (`s109_eLiteral`).
  - Search: The packet lists 15 candidates, all decided by the highest courts: Muniz, Boykin, Clinton, Cortez, Scoggan, TNRCC v. Sierra Club, Osterberg, Crabtree, Hernandez v. Ebrom, Garza and Tapps. They were picked because they cite the general construction provisions, Gov't Code §§ 311.021 and 311.023, and …
  - Wider search: no further candidate

</details>

<details><summary><b>PW.HunterEducation</b> (6) — <code>TxLaw/Rules/PW/HunterEducation.lean</code></summary>

- **ninetyDaysStart** (PW 62.014): Under § 62.014(l), do the 90 days to present evidence of completion run from the request or from the court's deferral of proceedings?
  - Assumed: From the deferral (`lDismiss`), not the request (`lDismissFromRequest`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **accompaniedNeedsNoCertificate** (PW 62.014, PW 1.002, GV 311.021): § 62.014(d) says persons who cannot participate in the program (minimum age or other requirements) 'can only hunt ... if they are accompanied' by a licensed person 17 or older. Must such a person who is so accompanied still possess a certificate under (d)?
  - Assumed: No: for a person 17 or older who cannot take the course, requiring its certificate as well would leave that sentence permitting nothing, short of a comparable course the commission accepts (`dMustCarry`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **requestAfterCharge** (PW 62.014): § 62.014(k) lets a person present a request 'if the person is charged'. Does a request presented before the charge (for example at the stop, before a citation is filed) count?
  - Assumed: No: `k` counts only a request presented on or after the day of the charge.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **howAgeIsReckoned** (PW 62.014): Under § 62.014(d), is a person '17 years of age' on the 17th anniversary of birth, or on the day before it as under the common-law rule (which would move the 1988 cutoff birth date to September 2, 1971)?
  - Assumed: On the anniversary itself (`reached`); a February 29 birthday is reached on March 1.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **lRefersToK** (PW 62.014): § 62.014(l) applies to a person who 'requests a hunter safety training course as provided by Subsection (d)', but (d) provides for no request by a charged person to a court (its only 'request' is residents requesting a class in a county); the court request is in (k). Does (l) mean the request under (k)?
  - Assumed: Yes: (l) is triggered by a timely (k) request (`lDefer`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **withMeansAccompanied** (PW 62.014): In § 62.014(d), is 'hunting with' a licensed person 17 or older (the certification exemption) the same as being 'accompanied by' one (the minimum-age rule)?
  - Assumed: Yes: both read the single fact `Hunt.companion`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>PW.HuntingFishingLicenseFees</b> (6) — <code>TxLaw/Rules/PW/HuntingFishingLicenseFees.lean</code></summary>

- **ageReckoning** (PW 42.0175, PW 42.012, PW 46.004): On what day does a person become 16, 17 or 65 for §§ 42.012(b), 42.0175(b) and 46.004(b): on the birthday or on the day before?
  - Assumed: On the birthday (`ageOn`).
  - Search: Neither packet candidate answers it. Shrieve v. TPWD (2870084, Austin 2005) and Harwell v. Schrieve (2906772, Beaumont 2008) cite § 42.0175 only in passing on managed-lands deer permits and say nothing about age. I grepped the corpus for age-reckoning language ('day before ... birthday', …
  - Wider search: no further candidate
- **militaryForcesMeaning** (PW 42.012, PW 46.004, PW 42.001, PW 46.0011): Are 'the United States military forces' of §§ 42.012(b) and 46.004(c) the same persons as 'the United States armed forces' of §§ 42.001(1)(B) and 46.0011(1)(B)?
  - Assumed: Yes; both are `Force.usMilitary` (`sec42_001_1`, `sec46_0011_1`).
  - Search: The packet lists no Texas opinion citing §§ 42.012, 46.004, 42.001 or 46.0011 on this point. A corpus grep for 'hunting license' and 'fishing license' found only incidental mentions, such as a fishing license found in a boat (2451426) and the § 42.002 license exemption in a dog/coyote-killing case …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **sixMonthsResidence** (PW 42.001, PW 46.0011, GV 311.014): How are the 'more than six months immediately before applying' of §§ 42.001(1)(A) and 46.0011(1)(A) counted: forward from the day residence began, as Gov't Code § 311.014(c) counts months, or back from the day of applying? The two differ around the ends of months.
  - Assumed: Forward from the day residence began; the individual is a resident when applying after the day the six months end (`residedMoreThanSixMonths`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **compensationReach** (PW 42.012, PW 46.004): In § 42.012(c), does 'and who is receiving compensation from the United States for the disability' govern both the loss-of-use-of-a-lower-extremity prong and the 50-percent-rating prong, or only the rating prong it follows?
  - Assumed: Both prongs: a veteran who lost the use of a lower extremity must also be receiving compensation (`sec42_012c`).
  - Search: The packet lists no Texas opinion citing § 42.012(c) or § 46.004, and the corpus grep found no opinion that reads the compensation clause of § 42.012(c).
  - Wider search: no further candidate
- **fishingWaiverReach** (PW 46.004): Which fees does 'the fee' in § 46.004(b) and (c) mean: the resident fee of (a), the nonresident fee of (e), the lifetime fee of (d), the collection and issuance fees of (f)? In particular, does (c) waive the nonresident fee for a nonresident qualified veteran, and the lifetime fee?
  - Assumed: The annual fees of (a) and (e), including for a nonresident qualified veteran; not (d) or (f) (`discretionary`, `mandatory`).
  - Search: The packet lists no Texas opinion citing § 46.004, and the corpus grep found no opinion that addresses which fees the § 46.004(b)-(c) waivers reach.
  - Wider search: no further candidate
- **lowerFeeBelowFloor** (PW 42.012, PW 46.004): May a 'lower fee' set under § 42.012(b) or § 46.004(b) fall below the $8 that § 42.012(a) and § 46.004(a) make the fee 'whichever amount is more'?
  - Assumed: Yes: (b) is the narrower provision and its 'waive the fee' already reaches $0, so its 'lower fee' is read as unbounded by the (a) floor (`fee`). Gov't Code § 311.026(a) would also allow a bounded reading ($8 at most up to the commission's amount).
  - Search: The packet lists no Texas opinion citing § 42.012 or § 46.004 on this point, and the corpus grep found no opinion that addresses whether a 'lower fee' may fall below the $8 floor of subsection (a).
  - Wider search: no further candidate

</details>

<details><summary><b>PW.OysterLocationLeases</b> (7) — <code>TxLaw/Rules/PW/OysterLocationLeases.lean</code></summary>

- **restorationAcreage** (PW 76.007, PW 76.022): Does acreage a person holds under a restoration certificate of location (§ 76.022) count toward the 300 acres of § 76.007(b) when he applies for, or holds, other certificates, or toward the aggregate of the persons for whom an agent acts?
  - Assumed: No: § 76.022(b) takes that program outside § 76.007 (`Holder.ownAcres` and `Holder.principalsAcres` leave the acreage out).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **lateFeeRounding** (PW 76.017): When 10 percent of an amount due under § 76.017(c) is not a whole number of cents (for a commission-set amount, or $6 an acre on a location of fractional acreage), how is the penalty rounded?
  - Assumed: Down to the cent (`c17_lateFee`).
  - Search: The only candidate is a Texas Attorney General opinion (4129444), and those never count. No court opinion on disk addresses rounding of the 10 percent late penalty under § 76.017(c).
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **latePenaltyDueDate** (PW 76.017): § 76.017(d) terminates the lease for failure to pay a late penalty fee 'within 90 days of the due date', but (c) gives the penalty no due date. From what day do the 90 days run for the penalty?
  - Assumed: From the due date of the fee the penalty is charged on (`d17_terminated`).
  - Search: The only candidate is a Texas Attorney General opinion (4129444), and those never count. No court opinion on disk addresses when the 90 days of § 76.017(d) run for the late penalty fee.
  - Wider search: no further candidate
- **march1OnClosedDay** (PW 76.017, GV 311.014): When March 1 falls on a Saturday, Sunday, or legal holiday, is rent paid on the next open day 'paid when due' under § 76.017(b)–(c), by Gov't Code § 311.014(b), and do the 90 days of § 76.017(d) then run from that day?
  - Assumed: No: the due date is March 1 itself (`b17_late`), and the 90 days run from it; only the last day of the 90-day period is extended (`d17_lastDay`).
  - Search: No court opinion on disk applies Gov't Code § 311.014(b) to the March 1 rent due date of Parks & Wildlife Code § 76.017. The candidates (Nesbit, Ex parte Reynoso, Edwards Aquifer Auth. v. Chemical Lime, Garza v. TABC, Carpinteyro v. Gomez, Dorchester Master v. Hunt, Ex parte Vieira) deal with other …
  - Wider search: no further candidate
- **provisoAcreage** (PW 76.007): The proviso of § 76.007(b) admits an agent who does not hold 'more than 300 acres of land', without the first sentence's 'covered by water under certificates of location'. Is it the same measure as the first sentence's?
  - Assumed: Yes: own acreage under certificates of location (`b7_mayActAsAgent` uses `b7_withinCap`).
  - Search: In re Sustainable Texas Oyster Resource Management, 575 S.W.3d 339 (Tex. 2019) (opinion 4396121) mentions § 76.007 only in passing: it says the section limits each person to 300 acres. It does not construe the agent proviso or its '300 acres of land' wording. The other candidate is an Attorney …
  - Wider search: no further candidate
- **lowerCommissionFigure** (PW 76.017): § 76.017(a) lets the commission set the payment 'in a greater amount' in lieu of $6 per acre. If a figure the commission sets is not greater than $6 per acre for some location, does it govern that location?
  - Assumed: No: the $6 rate stands for that location (`a17_rent` takes the greater of the two).
  - Search: The only candidate is a Texas Attorney General opinion (4129444), and those never count. No court opinion on disk construes the 'greater amount' clause of § 76.017(a).
  - Wider search: no further candidate
- **overCapAgent** (PW 76.007): § 76.007(b) says a person not over 300 acres 'may act as an agent' for persons who in the aggregate hold more than 300. May a person who holds more than 300 acres act as agent for those persons, or for persons who in the aggregate hold 300 acres or less?
  - Assumed: Not for principals over 300 (by implication from the proviso's condition); yes, so far as this section goes, for principals at 300 or less (`b7_mayActAsAgent`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>SD.CompetitiveBiddingThresholdTemplate</b> (5) — <code>TxLaw/Rules/SD/CompetitiveBiddingThresholdTemplate.lean</code></summary>

- **waiverRelievesOwnForce** (LG 375.221, WA 49.002, SD 3878.214, SD 3878.101): If WA ch. 49 applies to the district on its own force (where LG § 375.223 does not reach, as assumed for chapter 3878), does a waiver under LG § 375.221(b), where § 375.221 applies (above the floor), relieve the contract from own-force § 49.273 as well?
  - Assumed: No, on the `alsoOwnForce` reading (`ownForce` ignores `b375`); `ownForceWaivable` records the other view. The main computation `viaFloor` does not take the own-force route at all.
  - Search: No relevant opinion. No opinion on disk addresses a waiver under LG § 375.221(b), or whether it relieves a contract from Water Code § 49.273 that applies on its own force. The § 49.002 cases concern unrelated conflicts (BexarMet service area; quo warranto under § 49.066).
  - Wider search: no further candidate
- **ownForceSubjectMatter** (WA 49.273, LG 375.221): On the own-force route, does § 49.273(a) ("construction and repair and renovation of district facilities and ... equipment, materials, machinery, and all things that constitute ... the plant, works, facilities, or improvements") cover the same contracts as LG § 375.221(a) ("construction work, equipment, materials, or machinery")?
  - Assumed: The same contracts: `ownForce` tests `a375`.
  - Search: No relevant opinion. Friendswood names §§ 49.271-49.273 only to presume an argument 'without deciding' (n.21). Boyer only lists § 49.273(i) among the provisions TRA cited and holds that none of them limit the waiver of immunity. Neither compares the subject matter of § 49.273(a) with LG § …
  - Wider search: no further candidate
- **gReachesThreeBidSplit** (WA 49.273): Does § 49.273(g) ("may not subdivide work to avoid the advertising requirements") forbid splitting work to avoid only the three-bid rule of (e), given that (f) separates "advertise" from "seek competitive bids"?
  - Assumed: No: (g) reaches only the advertising of (d) (`gForbids`), not (e) (`gForbidsBroad`).
  - Search: No relevant opinion. No opinion on disk interprets § 49.273(g)'s ban on subdividing work. Boyer mentions only § 49.273(i), the change orders, and Friendswood cites §§ 49.271-49.273 in passing without deciding anything.
  - Wider search: no further candidate
- **valueIsContractAmount** (SD 3819.105, SD 3842.159, SD 3878.214, WA 49.273): Is a contract's "value" under the SD floor sections (e.g. § 3819.105, "a contract that has a value greater than $25,000") the same figure as the contract amount by which WA § 49.273(d)-(f) sort "contracts over" a sum?
  - Assumed: Yes: one figure, `Contract.value`, is tested by both `floorMet` and `band`.
  - Search: No relevant opinion. The candidates are Clear Lake City Water Auth. v. Friendswood Dev. (256 S.W.3d 735, 2347931/2934400) and Boyer v. Trinity River Auth. (279 S.W.3d 354, 2341880/2854770/2854771). Both are court of appeals cases on immunity from suit. Neither interprets 'value' in an SD floor …
  - Wider search: no further candidate
- **subchIReachOnlyThroughFloor** (SD 3842.159, SD 3842.002, SD 3842.007, SD 3878.002, SD 3878.101, SD 3878.214, LG 375.221, LG 375.223, WA 49.001, WA 49.002, WA 49.273): Does WA ch. 49, subch. I reach a management district only through LG § 375.221 as limited by the district's floor section, or also on its own force under WA §§ 49.001(a)(1) and 49.002(a), so that a contract at or below the floor (e.g. $40,000 under § 3878.214) is still subject to § 49.273(e)? And does LG § 375.223 reach a district, like chapter 3878's, that does not apply LG ch. 375 generally?
  - Assumed: Only through LG § 375.221 as limited by the floor (`viaFloor`). In chapters 3819, 3820 and 3842, which apply ch. 375, § 375.223 supersedes other law on contract award (`requiredIn`). In chapter 3878 § 375.223 is not taken to apply (`lg375_223`), but the floor section is a special Act that controls in a direct conflict under § 49.002(a), as § 49.273(m) presupposes. If both routes apply, both bind …
  - Search: No relevant opinion. No opinion on disk deals with management districts, LG § 375.221 or the SD floor sections. The § 49.002(a) 'direct conflict' cases (the BexarMet line: 1654685, 2357451, 2873037, 3896675) and Friendswood/Jonah Water are about other subjects: service outside a district's …
  - Wider search: 6 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>SD.DirectorCompensationTemplate</b> (2) — <code>TxLaw/Rules/SD/DirectorCompensationTemplate.lean</code></summary>

- **twelveMonthsFromADay** (GV 311.005, GV 311.014, SD 3793.0207): How are the '12 consecutive months' of GV § 311.005(12) counted from a given day, in particular from 29 February?
  - Assumed: Up to, not including, the same date a year on, or the last day of that month if it has no such date (`plusMonths`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **reimbursementCumulative** (SD 3793.0207, SD 3862.058, LG 375.070, GV 311.026): In chapters 3793 and 3862, where no subsection like § 4013.0202(c) excludes LG § 375.070, does § 3793.0207(b) / § 3862.058(b) (reimbursement for 'necessary and reasonable expenses' of the board's duties) displace LG § 375.070 (reimbursement for 'necessary expenses' of a director's duties), or do both entitlements apply together?
  - Assumed: Both apply together (`reimbursed`): an expense is reimbursed if either (b) or, where (c) does not exclude it, LG § 375.070 grants it; the (b)-only reading is `reimbursedBOnly`.
  - Search: No opinion on disk addresses the question. All 15 packet candidates are there only because they cite Gov't Code § 311.026, the general rule for conflicts between a general and a specific provision, and they apply it to unrelated statutes: Tax Code jurisdiction in Allcat, workers' comp subrogation …
  - Wider search: no further candidate

</details>

<details><summary><b>SD.DirectorElectionNoticeTemplate</b> (3) — <code>TxLaw/Rules/SD/DirectorElectionNoticeTemplate.lean</code></summary>

- **electionWeekend** (SD 1004.152, SD 1005.053, SD 1008.052, SD 1015.302, EL 1.002, EL 1.006): When the last day for the (first) publication under § 1004.152(b), § 1005.053, § 1008.052 or § 1015.302(b) is a Saturday, Sunday or legal state or national holiday, does Election Code § 1.006(a) make publication on the next regular business day timely?
  - Assumed: Yes (`timelyEL`, `compliesEL`); `timely` and `complies` are the sections read alone.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **atLeastCounting** (SD 1005.053, SD 1008.052, SD 1015.302, GV 311.014): Does 'at least 35 days before the date' of the election (§§ 1005.053, 1015.302(b); 30 days in § 1008.052) count days under GV § 311.014(a), so that publication on the 35th day before is enough, or does it require 35 clear days, making the last day the 36th day before?
  - Assumed: Days are counted under GV § 311.014(a): publication on the 35th (or 30th) day before the election is timely (`atLeastDaysBefore`, not `atLeastDaysBeforeClear`).
  - Search: No candidate opinion construes SD §§ 1005.053, 1008.052 or 1015.302. All 15 candidates cite only GV § 311.014, and on other questions: Nesbit, Pino and Vieira deal with monthly or yearly computation under § 311.014(c) for community supervision and limitations; Reynoso and Dorchester deal with …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **oneTime** (SD 1005.053, SD 1008.052): Does 'published one time' (§§ 1005.053, 1008.052) mean exactly one publication, or at least one timely publication, so that a district may also publish again later (for example within the EL § 4.003(a)(1) window)?
  - Assumed: At least one publication on or before the deadline; a later extra publication is neither required nor forbidden (`s1005_053` and `s1008_052` ignore `secondPub`).
  - Search: The packet says no Texas opinion in the CourtListener slice cites SD § 1005.053 or § 1008.052, and a grep of the opinions directory for those section numbers found none. Stub left unchanged.
  - Wider search: no further candidate

</details>

<details><summary><b>SD.DistrictBondPreconditionsTemplate</b> (6) — <code>TxLaw/Rules/SD/DistrictBondPreconditionsTemplate.lean</code></summary>

- **nothingCalledFor** (SD 3798.905, SD 3798.906): Is a percentage-completion test of § 3798.905(2) or § 3798.906(1), (3) or (4) met when the district has none of the listed improvements, facilities, plants or roads (nothing is called for), or is the test then unmet or inapplicable?
  - Assumed: Met: `atLeastPct` holds when `total = 0`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **eachKindOrTotal** (SD 3798.906): In § 3798.906(1) and (3), is 'at least 95 percent' measured separately for each listed kind (water, wastewater, drainage; lift station, water plant, sewage treatment plant) or over all the listed kinds taken together?
  - Assumed: Each kind separately (`s906_1`, `s906_3`), not the aggregate (`s906_3Aggregate`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **levelOrDecreasingMeaning** (SD 3798.905): Does 'level or decreasing' in § 3798.905(1)(B)(iii) mean the projected rate never rises from one year to the next, or that it is either flat throughout or falling every year?
  - Assumed: Never rises (`levelOrDecreasing`), not `levelOrStrictlyDecreasing`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **interestFirstTwoYears** (SD 3798.905): Does § 3798.905(1)(B)(ii) ('interest income is only shown on the ending balance for debt service for the first two years') mean that no interest income may be shown in any year after the second year of the analysis?
  - Assumed: Yes: `s905_1Bii` requires zero interest income in every year after the second, and puts no limit on years 1 and 2.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **analysisCoversBondLife** (SD 3798.905): Does § 3798.905(1)(B)(iii) ('for the life of the bonds') require the cash flow analysis to project the rate for at least the whole life of the bonds?
  - Assumed: Yes: `s905_1Biii` fails when the analysis has fewer years than `bondLife`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **lastYearBalance** (SD 3798.905): § 3798.905(1)(B)(i) compares each ending balance with 'the following year's' debt service. Is the last year of the analysis, which has no following year, tested at all?
  - Assumed: No: `s905_1Bi` tests only consecutive pairs of years, so the last year is not tested.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>SD.DistrictSalesTaxElectionTemplate</b> (2) — <code>TxLaw/Rules/SD/DistrictSalesTaxElectionTemplate.lean</code></summary>

- **majorityOfWhom** (SD 3792.0602, SD 3847.154): When the tax proposition is voted on together with another district election (§ 3792.0602(b)), does 'a majority of the voters of the district voting at an election' (§ 3792.0602(a), § 3847.154(a)) mean a majority of the votes cast on the proposition, or more than half of everyone who voted at the election, counting those who left it blank?
  - Assumed: A majority of the votes cast on the proposition: more for than against (`Sec3792_0602.a`, `Sec3847_154.a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **boardOrderOnly** (SD 3792.0602): § 3792.0602(b) says the board 'by order may call' the election. Is a call by board order the only way the election may be called, or may it be called some other way?
  - Assumed: Only by board order: `Sec3792_0602.b` requires `byBoardOrder`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>SD.DivisionOfDistrictTemplate</b> (1) — <code>TxLaw/Rules/SD/DivisionOfDistrictTemplate.lean</code></summary>

- **continuationUnderGeneralWording** (SD 3959.0110, SD 7892.0307, SD 8304.107): Under the general wording, "divided into two or more new districts" (§ 3959.0110(a), § 7892.0307(a), § 8304.107(a)), may the original district continue beside the new ones (so that a single new district could be carved out of it)? The orders ((e)/(f)) speak only of new districts, but § 7892.0307(h) has property revert to "the original district". And does "only if" in (a) make "two or more new districts" a condition of every division under (d), or does a division of another shape fall outside (a) and so escape the debt and tax precondition?
  - Assumed: The original district may not continue, and every division must produce two or more new districts and meet the precondition (`a_shape`, `mayDivide`): a carve-out from a continuing district is not allowed under the general wording.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>SD.EminentDomainLetterTemplate</b> (4) — <code>TxLaw/Rules/SD/EminentDomainLetterTemplate.lean</code></summary>

- **expiryDay** (GV 2206.101): Under § 2206.101(c), authority that 'expires on September 1, 2013': may it still be exercised on September 1, 2013?
  - Assumed: No: it is gone on that day (`gvC` requires a day before September 1, 2013, not `gvCInclusive`).
  - Search: The only candidate is Miles (Tex. 2022, opinion 6495150). It paraphrases § 2206.101(c) as authority expiring 'on September 1, 2013' but never decides whether the authority could still be used on that day. The question was not before the court. No other opinion on disk cites § 2206.101.
  - Wider search: no further candidate
- **lettersBeforeEffective** (SD 7937.051, GV 311.022): § 7937.051(a) sets only a latest date ('not later than December 31, 2015'). Does a letter meeting § 2206.101(b)'s content and mailing requirements that was sent after December 31, 2012 but before the section took effect on September 1, 2015 count as one the district 'submits' under (a), or must it be sent on or after September 1, 2015?
  - Assumed: It counts (`a` has no earliest date); the power still begins no earlier than September 1, 2015 (`b` requires `effective ≤ t`).
  - Search: The candidates (Quick, Grimes, Nichols, Arancibia, Whittington, Fidelity & Deposit, Likes, Cash America) cite § 311.022 or the Code Construction Act generally, on unrelated statutes. None considers whether a letter sent before § 7937.051 took effect on September 1, 2015 can satisfy subsection (a). …
  - Wider search: no further candidate
- **whenSubmitted** (SD 7937.051, GV 2206.101): Is a letter 'submit[ted]' to the comptroller under § 7937.051(a)-(b) and § 2206.101(b) on the day it is sent by certified mail, or on the day the comptroller receives it?
  - Assumed: On the day it is mailed (`Submitted.mailed`), in every worked case; the general theorems take either reading.
  - Search: Only one opinion on disk cites § 2206.101 or the § 7937.051 family: Miles v. Texas Central Railroad (Tex. 2022, opinion 6495150). It notes that a letter was submitted on December 26, 2012, but it never says whether a letter counts as submitted on the day it is mailed or the day the comptroller …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **weekendWait** (SD 7937.051, SD 1.002, GV 311.014, GV 311.003): SD § 1.002 applies Government Code ch. 311, and § 311.014(b) extends 'any period' ending on a Saturday, Sunday or legal holiday. Does § 311.003 ('rules ... not exclusive') let a court decline to apply § 311.014(b) to § 7937.051(b)'s 90-day waiting period, which delays a power rather than setting a deadline for an act?
  - Assumed: No: § 311.014(b) applies as written, so the power begins on the next day that is not a Saturday, Sunday or legal holiday (`b` through `lastDay`, not `bUnextended`).
  - Search: The candidates apply § 311.014 only to filing deadlines or probation terms: Reynoso (Tex. Crim. App. 2008, art. 11.071 extension), Nesbit (Tex. Crim. App. 2007, probation anniversary), Garza (Tex. 2002, ten-day rule), Dorchester (Tex. 1990, TRAP 5). Chemical Lime (Tex. 2009) gives § 311.014(b) a …
  - Wider search: no further candidate

</details>

<details><summary><b>SD.HospitalDistrictLimits</b> (6) — <code>TxLaw/Rules/SD/HospitalDistrictLimits.lean</code></summary>

- **blankBallotsAreVotersVoting** (SD 1038.301): In § 1038.301(a), are voters who cast a ballot but leave the dissolution proposition blank among "the district voters voting"?
  - Assumed: Yes: blank ballots are counted among the voters voting (`a301`).
  - Search: No Texas opinion in the slice cites SD § 1038.301. The packet lists no candidates, so the stub stays.
  - Wider search: no further candidate
- **vacancyFillingNeedsNoQuorum** (SD 1038.055, GV 311.013, GV 311.026): May "the remaining directors" fill a vacancy under § 1038.055 when fewer than four directors remain, so that there is no quorum of the seven fixed by statute under § 311.013(b)?
  - Assumed: Yes: § 1038.055 is a special provision given effect alongside § 311.013 (§ 311.026(a)), so filling vacancies needs no quorum.
  - Search: The candidates (State v. Harper, Quick v. City of Austin, City of Dallas v. Mitchell, Lomax, and others) cite Gov't Code § 311.026 only for the general rule that a specific provision controls a general one. None of them mentions vacancies, and only Harper mentions quorum, once and in passing. None …
  - Wider search: no further candidate
- **theTaxIsWholeTax** (SD 1038.252, SD 1038.251, SD 1038.202): Does the voter-approved limit of § 1038.252(a) ("the tax") cap the whole § 1038.251 tax, operations and debt service together, or only the maintenance and operations tax?
  - Assumed: The whole tax, operations plus debt (`a252` on `TaxSetting.total`), as § 1038.202(b) says for the bond tax.
  - Search: No Texas opinion in the CourtListener slice cites SD §§ 1038.252, 1038.251 or 1038.202. The packet lists no candidates, so the stub stays.
  - Wider search: no further candidate
- **tieUnder304b** (SD 1038.304, SD 1038.301): Does § 1038.304(b) ("a majority of the votes ... do not favor dissolution") apply on a tie, so that the one-year bar on another election runs, or only when a majority vote against dissolution?
  - Assumed: It applies whenever no majority favors dissolution, ties included (`b304` = not `a304`), not only on a majority against (`b304Against`).
  - Search: No Texas opinion in the slice cites SD §§ 1038.304 or 1038.301. The packet lists no candidates, so the stub stays.
  - Wider search: no further candidate
- **blankBallotsAreNotVotes** (SD 1038.304, SD 1038.303): In § 1038.304(a) and (b), are "the votes" only ballots marked for or against the proposition, or does a ballot left blank on the proposition count as a vote?
  - Assumed: Only votes for or against count; a blank ballot is not a vote (`a304`).
  - Search: No Texas opinion in the slice cites SD §§ 1038.304 or 1038.303. The packet lists no candidates, so the stub stays.
  - Wider search: no further candidate
- **leapDayAnniversary** (SD 1038.207, SD 1038.304, GV 311.014): When the start date is February 29, is the "anniversary" of §§ 1038.207(c) and 1038.304(b) in a non-leap year February 28 (as § 311.014(c) computes years) or March 1?
  - Assumed: February 28: an anniversary is 12 months per year computed under § 311.014(c) (`plusYears` in `c207` and `b304MayHoldAgain`), not March 1 (`b304MayHoldAgainRollForward`).
  - Search: Every candidate cites only Gov't Code § 311.014. Nesbit v. State, 227 S.W.3d 64 (Tex. Crim. App. 2007) (opinions 1753542, 9677841 and 9677842) decides whether community supervision ends on the anniversary or on the day before it. It does not decide where a period that starts on February 29 ends. …
  - Wider search: no further candidate

</details>

<details><summary><b>SD.HospitalDistrictNoticeAndMaturityTemplate</b> (5) — <code>TxLaw/Rules/SD/HospitalDistrictNoticeAndMaturityTemplate.lean</code></summary>

- **fortyYears** (SD 1007.204, GV 311.005, GV 311.014): Is "40 years after the date of issuance" computed as 480 months under Government Code §§ 311.005(12) and 311.014(c)?
  - Assumed: Yes (`latestMaturity`); it agrees with the calendar anniversary on every real date (`two_ways_agree`).
  - Search: No opinion construes SD § 1007.204's 40-year bond maturity limit. Nesbit v. State (Tex. Crim. App. 2007) applies the calendar-year rule to when a community supervision term ends. That is a different statute and a different question, so it does not answer whether 40 years under § 1007.204 equals 480 …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **whichWeeks** (SD 1012.302, GV 311.005): Does "once a week for two consecutive weeks" require the second publication 7 to 13 days after the first, or only in the next seven-day period of some division into weeks?
  - Assumed: Weeks counted from the first publication (`a`).
  - Search: No candidate opinion construes SD § 1012.302 or the phrase "once a week for two consecutive weeks". The candidates (Nesbit v. State, 227 S.W.3d 64; Entergy v. Summers; In re Allcat; Travis CAD v. Norman; City of Murphy v. City of Parker; State v. Rosenbaum; and others) cite GV § 311.005 or § …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **electionWeekend** (SD 1012.302, EL 1.002, EL 1.006): Does Election Code § 1.006(a) make a first publication under § 1012.302(b) timely on the next regular business day when the 35th day before the election is a Saturday, Sunday or legal holiday?
  - Assumed: Yes (`bEL`, used by `complies`); `b` is § 1012.302 read alone.
  - Search: No court opinion applies EL § 1.006(a) to the § 1012.302(b) publication deadline or to any similar notice deadline counted back from an election. The candidates are briefs or unpublished filings (Jenkins, Cary, Taylor v. Margo filings, In re Bishop), election contests on residency (Jones v. King, …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **effectiveOnAdoptionDay** (SD 1005.152): Under § 1005.152(e), "effective only after adoption by the board", may the budget be in effect on the day it is adopted, or only from the following day?
  - Assumed: On the day of adoption (`e1005` allows a day of adoption `≤ day`).
  - Search: The packet lists no candidate opinions for SD § 1005.152(e), and a grep of the opinions directory for "1005.152" found nothing.
  - Wider search: no further candidate
- **weekendDeadline** (SD 1005.152, SD 1.002, GV 311.014): When the 10th day before a budget hearing falls on a Saturday, Sunday or legal holiday, does Government Code § 311.014(b) move the notice deadline, and if so forward to the next business day or back to the preceding one?
  - Assumed: It does not move (`b1005`); `b1005Fwd` and `b1005Back` are the other readings.
  - Search: No opinion applies GV § 311.014(b) to a deadline counted backward from an event, such as SD § 1005.152's "not later than the 10th day before the date of the hearing". Ex parte Reynoso, Garza v. TABC, Dorchester v. Hunt, Suretec v. Myrex (a court of appeals case) and Danesh deal with forward-running …
  - Wider search: no further candidate

</details>

<details><summary><b>SD.HospitalDistrictTaxRateTemplate</b> (6) — <code>TxLaw/Rules/SD/HospitalDistrictTaxRateTemplate.lean</code></summary>

- **shallImposeMeansPositiveRate** (SD 1007.251, SD 1014.251): Does 'the board shall impose a tax' in §§ 1007.251(a) and 1014.251(a) require a positive rate every year, or may the board set a rate of zero (for example when other income suffices, § 1014.252(b))?
  - Assumed: A positive total rate is required (`a1007_251`, `a1014_251`).
  - Search: The packet has no Texas opinion citing §§ 1007.251 or 1014.251. The only source that deals with a zero hospital-district rate is AG Op. KP-0515 (Hood County, chapter 1042), and AG opinions do not count.
  - Wider search: no further candidate
- **revenueBondTax1014** (SD 1014.251, SD 1014.205): May a chapter 1014 district impose its tax to pay revenue bonds, given § 1014.251(b)(1) ('indebtedness issued') and § 1014.205(h)?
  - Assumed: Yes, on the literal words of § 1014.251(b)(1) (`b1014_251`). This is the weaker reading: § 1014.205, the specific provision, points the other way (`b1014_251_specific`).
  - Search: The packet has no Texas opinion citing §§ 1014.251 or 1014.205, and a grep of the corpus for these sections and for Collingsworth hospital district found nothing.
  - Wider search: no further candidate
- **voterLimitCoversBondTax** (SD 1013.252, SD 1013.202, CN 9.11): Does the voter-approved limit of § 1013.252(a) cap the general obligation bond tax of § 1013.202(a) as well as the operating tax?
  - Assumed: Yes: the total rate must stay within the voters' limit (`a1013_252`), as Const. Art. IX, § 11(c) makes the bonds payable from the § 11(b) tax.
  - Search: The packet has no Texas opinion citing §§ 1013.252, 1013.202 or Const. Art. IX, § 11, and a corpus grep for Castro County hospital district and these sections found nothing.
  - Wider search: no further candidate
- **bondNeedAboveCap** (SD 1013.202, SD 1014.202, CN 9.9, CN 9.11): If a chapter 1013 or 1014 district issues general obligation bonds that need a tax above 75 cents per $100 to pay them as they mature, is the issue void, or valid with a duty to levy that cannot lawfully be met in full?
  - Assumed: The 75-cent cap holds and no levy passes (`lawful1013`, `lawful1014`); the file does not model the effect on the bonds.
  - Search: The court opinions among the candidates are Montgomery County Hosp. Dist. v. Smith, 181 S.W.3d 844 (Tex. App.-Beaumont 2005), and its duplicate 2905137; Huckabay v. Irving Hosp. Auth., 879 S.W.2d 64 (Tex. App.-Dallas 1993); and Anderson v. Stiniker, 525 S.W.3d 440 (Tex. App.-Amarillo 2017). Each …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **theTaxIncludesBondRate** (SD 1007.251, SD 1007.252, SD 1014.251, SD 1014.252, CN 9.9): Does the 75-cent limit on 'the tax' in §§ 1007.252 and 1014.252(a) cover the whole tax, including the rate for bonds and assumed indebtedness (§§ 1007.251(b)(1), 1014.251(b)(1)), or only the operating tax?
  - Assumed: The whole tax, bond rate included (`s1007_252`, `a1014_252`), as Const. Art. IX, § 9 caps bonds, assumed debt and operations together; not `s1007_252_moOnly` or `a1014_252_moOnly`.
  - Search: The candidate court opinions are Huckabay, Montgomery County Hosp. Dist. v. Smith and Anderson v. Stiniker. Each cites Art. IX, § 9 only as the source of a hospital district's existence and status, not on what the 75-cent limit covers. The rest are AG opinions. A grep of the corpus found no court …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **bondSectionCapOnlyWithBonds** (SD 1013.202, SD 1014.202): Do §§ 1013.202(b) and 1014.202(b) ('the tax required by this section together with any other ad valorem tax') limit the district's taxes in a year when no general obligation bonds have been issued under §§ 1013.201 or 1014.201?
  - Assumed: No: they apply only once general obligation bonds are issued (`b1013_202`, `b1014_202`); §§ 1013.252(b) and 1014.252(a) still cap the rate.
  - Search: The packet has no Texas opinion citing §§ 1013.202 or 1014.202, and a corpus grep for these sections found nothing.
  - Wider search: no further candidate

</details>

<details><summary><b>SD.ManagementDistrictAssessments</b> (7) — <code>TxLaw/Rules/SD/ManagementDistrictAssessments.lean</code></summary>

- **whichQuorumRule** (SD 3791.0205, SD 3791.0107, LG 375.071, WA 49.053, WA 49.002): With an even number of directors counted under § 3791.0205, is the quorum 'one-half of the serving directors' (LG § 375.071(a)) or 'a majority of the membership' (Water Code § 49.053), given that Water Code § 49.002(a) yields only to a directly conflicting specific provision?
  - Assumed: LG § 375.071(a) controls (`hasQuorum`, `quorumLG`), not Water Code § 49.053 (`quorumWA`).
  - Search: None of the 15 candidates decides whether the quorum is 'one-half of the serving directors' (LG § 375.071) or 'a majority of the membership' (Water Code § 49.053). The court opinions (Lazy Nine MUD, the BexarMet cases, Clear Lake City Water Authority, Tarrant Appraisal Dist.) cite Water Code ch. 49 …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **abstainerCountsAsPresent** (SD 3791.0205, LG 375.071): Does a director who attends but is not counted under § 3791.0205(2) or (3) (abstaining for a conflict, or nonvoting) count toward meeting the quorum that § 3791.0205 computes without him?
  - Assumed: No: only counted directors are present for quorum and vote purposes (`Board.present`).
  - Search: The packet has no candidate opinions. No opinion on disk cites § 3791.0205 or LG § 375.071 on whether a director who attends but is not counted helps make the quorum.
  - Wider search: no further candidate
- **oneHalfRoundsUp** (LG 375.071): When the number of serving directors is odd, is 'one-half of the serving directors' in LG § 375.071(a) rounded up (three of five) or met by the whole number just below half (two of five)?
  - Assumed: Rounded up: the quorum is (c + 1) / 2 of the c counted directors (`quorumLG`).
  - Search: The packet has no candidate opinions. A grep of all opinions on disk for 'serving directors' and § 375.071 found no court opinion on how 'one-half' is rounded.
  - Wider search: no further candidate
- **assessmentLienOverOtherTaxLiens** (SD 3791.0402, TX 32.05, GV 311.026): Is the § 3791.0402(b)(2) assessment lien superior to a tax lien of a taxing unit other than a county, school district or municipality, as (b)(2) says, or inferior to it, as Tax Code § 32.05(b) says of every tax lien?
  - Assumed: Superior: the local provision controls under Gov't Code § 311.026(b) (`rank`: excepted tax liens, then the assessment lien, then other tax liens, then the rest).
  - Search: All 15 candidates (Allcat, Horizon/CMS v. Auld, Dillehey, Lexington v. Strayhorn, Reata, Lomax, Harper, Jackson v. SOAH and others) cite Gov't Code § 311.026 only for the general rule that a specific statute controls a general one, in unrelated settings. None addresses a management-district …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **votersVotingAtElection** (SD 3791.0502, WA 49.107): Does 'a majority of the district voters voting at an election' in § 3791.0502(a) count only votes cast for or against the O&M proposition, or everyone who voted at the election?
  - Assumed: Only votes for or against the proposition (`a502`), not all who voted at the election (`a502AtElection`).
  - Search: All 6 candidates are Attorney General opinions (on the STWA tax rate, dual office holding and district dissolution), which never count, and none construes 'a majority of the district voters voting at an election'. A grep of the opinions on disk for that phrase found no court opinion.
  - Wider search: no further candidate
- **lienOnDayOfPayment** (SD 3791.0402): Under § 3791.0402(c), 'effective ... until the date the assessment is paid', is the lien still in effect on the day of payment?
  - Assumed: No: the lien ends on the day of payment (`c`).
  - Search: The packet has no candidate opinions. No opinion on disk construes 'until the date the assessment is paid' in § 3791.0402(c).
  - Wider search: no further candidate
- **majorityOfAQuorum** (LG 375.071): Does 'a concurrence of a majority of a quorum of directors' in LG § 375.071(a) mean a majority of the directors present, or a majority of the number that makes a quorum?
  - Assumed: A majority of the counted directors present (`carries`), not of the quorum number (`carriesByNumber`).
  - Search: The packet has no candidate opinions. The only opinion on disk with the phrase 'majority of a quorum' is an Attorney General opinion on Gov't Code § 551.127 (3898614), which does not count and is about a different statute.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>SD.ManagementDistrictDissolutionTemplate</b> (1) — <code>TxLaw/Rules/SD/ManagementDistrictDissolutionTemplate.lean</code></summary>

- **contractForEachFunction** (SD 3792.0901): Under § 3792.0901(c)(3), when a district owns, operates, or maintains public works, does a contract with another person for any one of ownership, operation, or maintenance lift the bar, or must there be a contract for each function the district performs?
  - Assumed: A contract for each function the district performs (`c3`), not any one (`c3Any`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>SD.MudBoardAndDirectors</b> (6) — <code>TxLaw/Rules/SD/MudBoardAndDirectors.lean</code></summary>

- **appointmentDate** (SD 7887.0202): Under § 7887.0202(a), (c)(2) and (d), the commission "shall appoint" the persons named but no time is set: is the "date of the appointment or reappointment" from which the fourth anniversary in (c)(2) runs the day the petition is submitted, or a later day the commission acts?
  - Assumed: The appointment is dated the day the petition is submitted (`Petition.submitted`, `s0202cEnd`, `s0202d`).
  - Search: The packet reports that no Texas opinion in the corpus cites § 7887.0202. A grep of the opinions directory for '7887.' and 'temporary directors' turned up only Lazy 9 MUD (1655649). That case is about whether a district's enabling bill is constitutional, not when a commission appointment is dated. …
  - Wider search: no further candidate
- **nextElectionAfterMayConfirmation** (WA 49.102, WA 49.103): When the confirmation and directors election is held on the May uniform election date of an even-numbered year, is "the next directors election" in Water Code § 49.102(h) the May election two years later, or is the confirmation election itself the § 49.103(b) election for that year?
  - Assumed: Two years later; the confirmation election is not its own next (`nextDirectorsElection`, so `firstTerms { year := 2022 } 3 = [48, 48, 48, 24, 24]`).
  - Search: The only court candidate is Clear Lake City Water Authority (2545861 and 3129217), which cites § 49.102 only in passing about board makeup. The other candidates (4129497, 3897711, 3896675 and more) are Attorney General opinions, which do not count. They mention § 49.103 election dates only in …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **expiresOnTheDay** (SD 7887.0202): When a temporary director's term ends on a day under § 7887.0202(b) or (c), have "the terms of the temporary directors ... expired" in (c) on that day, so that successors may be appointed under (d) the same day, or only on the day after?
  - Assumed: Expired on that day (`s0202c` tests `prevEnd ≤ t`).
  - Search: The packet lists no candidate opinions. A grep of the corpus found no opinion that construes when the terms of temporary directors under § 7887.0202(b) or (c) expire. Stub left in place.
  - Wider search: no further candidate
- **simpleMajority** (WA 49.102): Does "a simple majority of the elected directors" in Water Code § 49.102(h) mean any number more than half (three, four or five of five), or exactly the bare majority (three of five)?
  - Assumed: Any number more than half (`wa49_102h_majority`); the bare-majority reading is stated separately as `wa49_102h_bareMajority`.
  - Search: The only court candidate is Clear Lake City Water Authority, a passing citation of § 49.102 that does not construe 'a simple majority of the elected directors' in § 49.102(h). The remaining candidates are Attorney General opinions, which do not count. Stub left in place.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **electionOrDeclarationDate** (SD 7887.0202, WA 49.102): Is "the date permanent directors are elected under Section 7887.0103" in § 7887.0202(b)(1) and (c)(1) the day of the election, or the later day the temporary board canvasses the returns and declares the winners elected under Water Code § 49.102(d), (g)?
  - Assumed: The election day (`District.elected`, used by `s0202b`, `s0202cEnd`, `electedBy`).
  - Search: The only court opinions among the candidates are the two copies of Clear Lake City Water Authority v. Clear Lake Country Club, L.P., 340 S.W.3d 27 (Tex. App.—Houston [1st Dist.] 2011) (opinions 2545861 and 3129217). They cite Water Code § 49.102 only to describe who sat on the board. They never …
  - Wider search: no further candidate
- **meaningOfStaggered** (SD 7887.0201, WA 49.103): What does "staggered" require of directors' terms in § 7887.0201(b) and Water Code § 49.103(a): only that terms beginning together do not all end together, or a stronger pattern such as roughly half the seats up at each biennial election?
  - Assumed: Only that the terms do not all end together (`staggered`).
  - Search: All of the candidates (3896675, 4128740, 3897711, 4129497) are Attorney General opinions, which do not count. A grep of the corpus for 'staggered terms' found only AG opinion 4128380 and no court opinion that defines 'staggered' under § 7887.0201(b) or Water Code § 49.103(a). Stub left in place.
  - Wider search: no further candidate

</details>

<details><summary><b>SD.MudTaxesAndBonds</b> (10) — <code>TxLaw/Rules/SD/MudTaxesAndBonds.lean</code></summary>

- **aOrBGoverns** (SD 7887.0401, SD 7887.0501, WA 54.505): When a bond is secured by both ad valorem taxes and other revenue, so that § 7887.0401(a) permits it without an election and § 7887.0401(b) requires one, which governs?
  - Assumed: (b) governs: it is mandatory, (a) permissive, and Water Code § 54.505 confines the no-election route to bonds payable solely from revenues (`mayIssue`).
  - Search: The only candidates are Texas Attorney General opinions (3899770, 4128017), which never count. No court opinion addresses how § 7887.0401(a) and (b) interact, or Water Code § 54.505.
  - Wider search: no further candidate
- **twoThirdsAtLeast** (SD 7887.0401): Does "a two-thirds majority" in § 7887.0401(c) mean at least two-thirds or more than two-thirds, and does an election with no votes for the proposition approve it?
  - Assumed: At least two-thirds, and an election with zero yes votes approves nothing (`Tally.twoThirds`).
  - Search: No Texas opinion in the slice cites § 7887.0401, and no opinion I found construes "a two-thirds majority" in this statute.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whoAreVotersVoting** (SD 7887.0401, SD 7887.0403, WA 54.505): In § 7887.0401(c) and § 7887.0403(a), do "the district voters voting" include voters who cast a ballot at the election but left the proposition blank?
  - Assumed: No: only votes for or against count (`Tally.majority`, `Tally.twoThirds`), not all ballots cast (`Tally.twoThirdsOfAllVoting`).
  - Search: The only candidates are two Texas Attorney General opinions (3899770, 4128017), which never count, and neither one addresses blank ballots. I also searched the opinions for "voters voting". It turns up only Neeley v. West Orange-Cove (894693/9512900) and In re Allcat (895375/9513183), which quote …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **refundingTaxBonds** (SD 7887.0401, WA 54.505, WA 54.514, GV 1207.003, GV 311.026): Do refunding bonds payable from ad valorem taxes need an election under § 7887.0401(b), which states no exception, given Water Code §§ 54.505 and 54.514(g) and Gov't Code § 1207.003(a)?
  - Assumed: No: harmonized under Gov't Code § 311.026(a), refunding tax bonds are excepted from (b)'s bond limb (`bBondsHarmonized`).
  - Search: The candidates (State v. Mancuso, Dillehey, Quick v. City of Austin, Horizon/CMS v. Auld, Lomax, Allcat, and others) cite Gov't Code § 311.026 only as a general rule for reading statutes, in unrelated contexts. None of them addresses refunding bonds, Water Code §§ 54.505/54.514 or Gov't Code § …
  - Wider search: no further candidate
- **refundedDebtInCap** (SD 7887.0503, WA 54.514, GV 1207.033): When road bonds payable from ad valorem taxes are refunded, does the "total principal amount" of § 7887.0503 at the time of issuance count the principal being refunded as well as the refunding principal?
  - Assumed: No: principal the refunding issue discharges by payment, exchange or a deposit under Water Code § 54.514(e) or Gov't Code ch. 1207 is not counted (`RoadDebt.discharging`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whichDebtsTotalled** (SD 7887.0503): Does "the total principal amount of bonds or other obligations issued or incurred" in § 7887.0503 count road debt already paid off, or only debt still outstanding plus this issue?
  - Assumed: Outstanding road debt plus this issue (`RoadDebt.outstandingWith`), not everything ever issued (`RoadDebt.everIssuedWith`).
  - Search: No Texas opinion in the slice cites § 7887.0503, and I found no opinion that construes "total principal amount ... issued or incurred" for the road-debt cap.
  - Wider search: no further candidate
- **oneElectionBothTests** (SD 7887.0401, WA 49.106): May the same election and proposition supply both the majority vote of § 7887.0401(b) and the two-thirds vote of (c), which must be "at an election held for that purpose"?
  - Assumed: Yes: one tally answers both tests (`mayIssue`), since Water Code § 49.106(c) lets one election carry several propositions.
  - Search: No Texas opinion in the slice cites § 7887.0401 or Water Code § 49.106, and I found no opinion that addresses one election serving both the (b) and (c) votes.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whatIsOtherRevenue** (SD 7887.0401, SD 7887.0501): Are impact fees, grants and other district money listed in § 7887.0501 "revenue other than ad valorem taxes" under § 7887.0401(a)(1)?
  - Assumed: Yes (`Obligation.otherRevenue`, `a1`).
  - Search: No Texas opinion in the slice cites §§ 7887.0401 or 7887.0501. A grep of the opinions for 7887., 54.505, 54.514 and 1207.003 found only the two AG opinions.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **roadVoteReach** (SD 7887.0401, SD 7887.0303, SD 7887.0503, CN 3.52, GV 1207.003): Does the two-thirds vote of § 7887.0401(c), which names only "bonds", reach other tax-backed road obligations and refunding road bonds, given § 7887.0303 and art. III, § 52(b)?
  - Assumed: Yes: every obligation § 7887.0503 counts needs the two-thirds vote, refunding road bonds included (`roadVote`).
  - Search: The candidates (In re BACALA, City of Seabrook v. Port of Houston Authority, Zimmerman v. City of Austin, State v. City of San Antonio, Bennett, Chisholm Trail SUD, and others) cite art. III § 52 about lending of credit, navigation districts or other subjects. None of them decides whether the …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **payablePartlyFromTaxes** (SD 7887.0401, SD 7887.0502, WA 54.505): Are bonds payable partly from ad valorem taxes and partly from other revenue "bonds payable from ad valorem taxes" under § 7887.0401(b)?
  - Assumed: Yes, as § 7887.0502 and Water Code § 54.505 say "wholly or partly" (`bBonds`).
  - Search: The only candidates are Texas Attorney General opinions (3899770, 4128017), which never count. No court opinion on disk construes § 7887.0401(b), § 7887.0502 or Water Code § 54.505.
  - Wider search: 6 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.AutomatedMotorVehicles</b> (9) — <code>TxLaw/Rules/TN/AutomatedMotorVehicles.lean</code></summary>

- **monitorIsHumanDriver** (TN 545.451, TN 545.455): Under § 545.451(7), is a natural person in the vehicle who only monitors the vehicle and roadway, without steering, braking or accelerating, one who "controls all or part of the dynamic driving task", so that the operation is not "without a human driver" under § 545.455(c)?
  - Assumed: Yes: monitoring is part of the task by § 545.451(6)(A)(i), so such a person is a human driver (`humanDriver`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **level3Citation** (TN 545.454, TN 521.021): When a Level 3 automated driving system is engaged, § 545.454(a) makes it the operator, but § 545.454(b) and (c) speak only of automated motor vehicles (Level 4 or 5). Who is cited for a traffic violation, and must the person in the driver's seat be licensed?
  - Assumed: This subchapter does not say (`cited454` gives `notSaid`); the license exemption of (c) does not apply (`licenseExempt454`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **cIncorporatesB** (TN 545.455): § 545.455(c) applies "In addition to satisfying the requirements of Subsection (b)". Is a commercial driverless operation that meets (c)(1)-(2) but fails a condition of (b) operated "in violation of Subsection (c)" under (d)?
  - Assumed: No: (d) reaches only a failure of (c)(1) or (c)(2) (`violatesC`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **hearingWithoutReview** (TN 545.459, GV 2001.003): Under § 545.459(k), may an authorization holder who did not ask for review under (h), so that the decision "becomes a final determination on the 11th day", still request a contested-case hearing as one "aggrieved by an action of the department under Subsection (h)"?
  - Assumed: Yes (`hearingAvailable`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **unitOfProsecution** (TN 545.455): Under § 545.455(d)-(e), when a person runs several automated motor vehicles in violation of (c) on one day, is that one offense or one per vehicle?
  - Assumed: One per day (`offensesByDay`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **localCmvRules** (TN 545.452, TN 545.458): § 545.458(b) requires an automated commercial motor vehicle to operate in accordance with laws "of this state or a political subdivision of this state governing the operation of a commercial motor vehicle"; § 545.452(b) forbids a political subdivision to "impose a franchise or other regulation related to the operation of an automated motor vehicle". May a city enforce a general commercial vehicle rule, such as a truck route, against an automated truck?
  - Assumed: Yes: § 545.452(b) bars franchises and rules aimed at automated vehicles; general commercial vehicle rules apply through § 545.458(b) (`barred452`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **sanctionScope** (TN 545.459, TN 545.456): A § 545.459 sanction suspends, revokes or cancels "the authorization issued under this subchapter for the vehicle". § 545.456(c) issues one authorization to an applicant for its automated motor vehicles. Does a § 545.459 sanction stop only the vehicle found not in safe condition, or the holder's whole authorization?
  - Assumed: Only the vehicle named (`reaches459`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **finalityAfterExtension** (TN 545.459, GV 311.014): § 545.459(h) gives 10 days to ask for review and makes an unreviewed decision a "final determination on the 11th day". When the 10th day is a Saturday, Sunday or legal holiday, Gov't Code § 311.014(b) carries the time to ask past the 11th day. Is an unreviewed decision then final on the 11th day, or on the day after the extended time ends?
  - Assumed: On the 11th day: it is a day the text names, not the last day of a period (`finalOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **whoOperates** (TN 545.455, TN 545.454, TN 541.001): § 545.454(a) makes the automated driving system, when engaged, "the operator of the vehicle, including for purposes of assessing compliance with applicable traffic or motor vehicle laws". Does a person "operate" an automated motor vehicle under § 545.455(c)-(d) when it runs without a human driver, and if so who: the authorization holder, the owner, or the person conducting the commercial enterprise?
  - Assumed: Yes: (d) reaches the person who conducts the commercial operation, the one (c)(1) requires to hold the authorization; § 545.454(a) governs traffic-law compliance, not (c) and (d) (`commits`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.DrivingWhileLicenseInvalid</b> (8) — <code>TxLaw/Rules/TN/DrivingWhileLicenseInvalid.lean</code></summary>

- **occupationalDrivingIsNoOffense** (TN 521.457, TN 521.249): Is driving within an occupational-license order (on the license, or on a copy of the order as a restricted license until the 45th day) outside § 521.457, which states no exception, and does a 45th day on a weekend or holiday carry to the next business day?
  - Assumed: Yes to both (`restricted`, `a249a`); driving outside the restrictions remains an offense under § 521.457, and for one who holds the license also under § 521.253.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Herald v. State: driving outside the restrictions is still an offense; driving within them and the 45th-day point are not decided.
- **dExclusionReading** (TN 521.457, TN 521.341): In § 521.457(d), does 'other than an offense under Section 521.341' name the offense prosecuted (so it never applies, § 521.341 defining no offense) or the offense behind the order, so that no order resulting from a conviction for a § 521.341 offense, including a revocation, supports the notice defense?
  - Assumed: The offense prosecuted; only (c)'s carve-out for suspensions applies (`d`).
  - Search: No opinion construes the (d) exclusion 'other than an offense under Section 521.341'. The opinions that quote (c) and (d) are all unpublished: Medrano (1st Dist. 2009 memorandum opinion, 2842869), Mondy (6th Dist. 2017, Do Not Publish, 4120694) and Arthur (5th Dist. 2019, Do Not Publish, 4423719). …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **cdlScope** (TN 521.457): Does § 521.457(i)(1), '(h) does not apply to a commercial driver's license issued under Chapter 522', take only the CDL out of (h), or every license of a person who holds a CDL?
  - Assumed: Only the CDL: (h) is lost when the license to be suspended or extended is a Chapter 522 CDL (`i`).
  - Search: No opinion on disk cites § 521.457(h) or (i). Both were added in 2023 by H.B. 2190 and H.B. 842, effective September 1, 2023. Every candidate predates them, and none discusses a commercial driver's license under (i)(1).
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **occupationalDefenseScope** (TN 521.249, GV 311.014): Is the affirmative defense of § 521.249(a-1) available for driving that does not keep to the court order's restrictions, that comes before the person applied, or that follows a revocation or the end of the suspension, and does its 10th day run past a weekend or holiday?
  - Assumed: Yes to all (`a249a1`): the text states no such condition, and Gov't Code § 311.014(b) extends the period; driving before the order was issued is not reached.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **fOrF2Governs** (TN 521.457): An uninsured driver who causes a collision resulting in serious bodily injury or death meets both § 521.457(f)(2) (Class B) and (f-2) (Class A). Which grade applies?
  - Assumed: (f-2), the specific provision: Class A (`grade`).
  - Search: No opinion decides whether (f)(2) Class B or (f-2) Class A governs when both are met. (f-2) shows up in only one opinion on disk: Oliva v. State, 548 S.W.3d 518 (Tex. Crim. App. 2018) (4278815). There it sits in a footnote string-cite of statutes that use 'if it is shown on the trial' grading …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **renewalDenialIsProhibition** (TN 521.457): Is a denial of renewal of a driver's license, the ground of § 521.457(a)(4), a 'prohibition order relating to the person's license' within (d), so that lack of actual notice of the denial is an affirmative defense to a charge under (a)(4)?
  - Assumed: No: a denial of renewal is not a prohibition order, so (a)(4) carries no notice defense (`orderFor`, `dListed`).
  - Search: No opinion decides whether a denial of renewal counts as a 'prohibition order' for the (d) notice defense. The only opinion construing (a)(4) is Bierwirth v. State (3rd Dist. 2019, 4367390), a 'Do Not Publish' memorandum opinion. It addresses what counts as a denial of renewal, not the notice …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **a3NoticeOfSuspension** (TN 521.457): For a charge under § 521.457(a)(3) (license expired during a suspension), is the (d) defense available for lack of actual notice of that suspension?
  - Assumed: Yes: the order whose notice matters under (a)(3) is the suspension (`orderFor`).
  - Search: No opinion addresses the (d) notice defense on a charge under (a)(3). Stautzenberger, 232 S.W.3d 323 (14th Dist. 2007, published) discusses (a)(3) only in deciding whether the evidence was sufficient (license lost before it expired, treated as a revocation under (a)(2)). It says nothing about …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **gDate** (TN 521.457): In § 521.457(g), does 'after August 31, 1987' date the operation of the motor vehicle or the conviction?
  - Assumed: The operation of the motor vehicle (`g`).
  - Search: No opinion on disk contains the phrase 'August 31, 1987' or construes § 521.457(g). Jones v. State, 77 S.W.3d 819 (Tex. Crim. App. 2002) (2099512) deals with when a conviction becomes final for an automatic suspension. It does not decide whether (g) dates the driving or the conviction.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.FinancialResponsibilityMinimums</b> (5) — <code>TxLaw/Rules/TN/FinancialResponsibilityMinimums.lean</code></summary>

- **reducedFineFloor** (TN 601.191): Under § 601.191(d), may the court 'reduce the fine to less than $175' all the way to $0, or is there a floor (some fine must still be imposed)?
  - Assumed: No floor: any amount under $175, $0 included, is allowed (`d191`).
  - Search: No court decides whether § 601.191(d) has a floor. The 'Court of Criminal Appeals' item, Curry (4040417/4041250), only quotes the statute, and its text reads like a party's brief, not a court's opinion. Searching all opinions for 'less than $175', '601.191(d)' and 'economically unable' turns up …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **allocationOf500** (TN 601.072): When three or more persons are injured in one collision, whose 'first $250' makes up the $500 that § 601.072(b)(2) lets the policy exclude, subject to (b)(1)?
  - Assumed: The $500 is taken from the persons in the order listed, at most $250 (the per-person exclusion) from each, until it is used up (`bodilyPaid`).
  - Search: No opinion on disk discusses the $500 exclusion in § 601.072(b)(2) or whose $250 shares make it up when three or more people are hurt. The candidates are the same passing citations of the minimum limits, mostly in UM/UIM and liability-coverage cases.
  - Wider search: no further candidate
- **subdivisionOneAmount** (TN 601.072): In § 601.072(a-1)(2) and (b)(2), does 'subject to the amount provided by Subdivision (1)' mean the statutory $30,000 and $250, or the per-person limit and exclusion the policy actually carries?
  - Assumed: The policy's own per-person limit and per-person exclusion (`paysBodily` passes `p.perPerson` and `p.exclPerson`); for a policy at the minimums the two agree.
  - Search: No opinion on disk construes 'subject to the amount provided by Subdivision (1)' in § 601.072(a-1)(2)/(b)(2). Critchfield and Jankowiak (courts of appeals) only paraphrase the statute ('subject to the $20,000.00 minimum') in a footnote while describing UM/UIM limits. That is a restatement, not a …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **governmentVehicleOffDuty** (TN 601.007): Does § 601.007(a), 'This chapter does not apply to a government vehicle', excuse anyone who operates such a vehicle, or only, as (b) suggests for officers, agents and employees, operation in the course of government employment?
  - Assumed: Anyone who operates it (`s007a`), so (b) adds nothing.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **exclusionOffLiabilityOrLimit** (TN 601.072): When a policy excludes 'the first $250 of liability' under § 601.072(b)(1) or (b)(3) (or the first $500 under (b)(2)), is that amount taken off the insured's liability before the (a-1) limit applies, or off the limit itself (so a minimum policy pays at most $29,750 for one person)?
  - Assumed: Off the liability; the limit then applies to what remains, so the full $30,000 / $60,000 / $25,000 can still be paid (`bodilyPaid`, `paysBodily`, `paysProperty`), not `paysOnePersonOffLimit`.
  - Search: No opinion on disk decides whether the 'first $250 of liability' exclusion in § 601.072(b) comes off the liability or off the limit. Each candidate cites § 601.072 only in passing, for the minimum coverage amounts ($20,000/$40,000 or $30,000), in UM/UIM, family-member-exclusion, PIP-offset or …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.LanesSignalsAndSpecimens</b> (2) — <code>TxLaw/Rules/TN/LanesSignalsAndSpecimens.lean</code></summary>

- **ownInjury** (TN 724.012): § 724.012(a-1)(4) speaks of 'any individual' who died or was seriously hurt. Does the arrested person's own injury count?
  - Assumed: Yes, as written.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)
- **oneLaneOffenseOrTwo** (TN 545.060): Does § 545.060(a) state two duties, so that failing to stay within a lane offends even when every movement was safe, or one offense needing a movement not made safely?
  - Assumed: Two duties (`laneViolation`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: not run (question added since)

</details>

<details><summary><b>TN.LearnerLicense</b> (1) — <code>TxLaw/Rules/TN/LearnerLicense.lean</code></summary>

- **whoCommitsG** (TN 521.222): Subsection (g) reaches 'a person who occupies the seat in a vehicle by a holder of a learner license'. Does it reach a passenger who does not meet (d)(2) at all, such as a 16-year-old beside the driver who falls asleep?
  - Assumed: Yes: (g) speaks of 'a person who occupies the seat', not of a qualified person, so `offense` does not test `qualified` for the defendant.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>TN.MotorVehicleRecords</b> (5) — <code>TxLaw/Rules/TN/MotorVehicleRecords.lean</code></summary>

- **fraudPreventionScope** (TN 730.007): Does 'any requested personal information' in § 730.007(e) override the three-item limit of § 730.007(b)?
  - Assumed: Yes.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **shallAndMayOverlap** (TN 730.005, TN 730.007): For a safety, theft or recall matter, must the agency disclose all personal information to any requestor under § 730.005, or may it disclose only name, address, birth date and license number, to an identified requestor, under § 730.007(a), (b)?
  - Assumed: § 730.005 governs: it is mandatory and unqualified.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **redisclosureByTheSubject** (TN 730.003, TN 730.013): Is a person who receives their own information an 'authorized recipient' bound by § 730.013(b)'s limit on redisclosure?
  - Assumed: Yes, on the words of § 730.003(1-a).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **secondHandRedisclosure** (TN 730.003, TN 730.013): Is a person who receives personal information from an authorized recipient under § 730.013(b), not from an agency, bound by the limits of § 730.013(a) and (b) on format and use, or only by the limit of (c-1) on who may receive it?
  - Assumed: By all three.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **photoExceptionReach** (TN 730.004, TN 730.007): § 730.007(c) says § 730.007 does not prohibit disclosing a photograph to a law enforcement agency and others, but § 730.004 forbids any disclosure except as §§ 730.005-730.007 provide, and § 730.007(b) lists no photograph. May the agency disclose a photograph to a recipient (c) names?
  - Assumed: Yes: (c) excepts that disclosure from the prohibition, without the conditions of § 730.007(a) and (b).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.OccupantRestraints</b> (8) — <code>TxLaw/Rules/TN/OccupantRestraints.lean</code></summary>

- **operatorIsRiding** (TN 545.413): Is the operator of a passenger vehicle 'riding in a passenger vehicle while the vehicle is being operated' under § 545.413(a)(1)(B)?
  - Assumed: Yes: `a1B` and `a1` reach the operator as well as passengers.
  - Search: No opinion construes 'riding in a passenger vehicle' in § 545.413(a)(1)(B). Two published courts of appeals opinions treat an unbelted driver as violating § 545.413 to support a stop or arrest: State v. West, 20 S.W.3d 867 (Tex. App.—Dallas 2000; 1383334) and Morrison v. State, 71 S.W.3d 821 (Tex. …
  - Wider search: 8 more candidates, a lead not recorded: Rodriguez v. State, 776 S.W.2d 715 (Corpus Christi 1989): an unbelted driver violated predecessor art. 6701d § 107C(b), but the point was uncontested and under the predecessor statute. Melton v. State is a criminal memorandum opinion.
- **a2WithoutMotion** (TN 545.413, TN 541.001): Does § 545.413(a)(2) reach the operator of a school bus who is unbelted while the bus is not in motion, given that (a)(2), unlike (a)(1)(B), says nothing of the vehicle 'being operated' and § 541.001(1-a) makes an operator anyone who 'drives or has physical control'?
  - Assumed: Yes: `a2` does not test `operated`.
  - Search: No candidate opinion addresses § 545.413(a)(2) (school bus operator) or whether a bus must be in motion. The candidates concern civil seat-belt evidence or traffic stops of passenger cars and trucks.
  - Wider search: 6 more candidates, read in excerpts, none found to decide it
- **defensesToOperatorUnderB** (TN 545.413): In a prosecution under § 545.413(b) for an unbelted child, do the defenses of § 545.413(e) turn on the defendant operator's own facts (the operator's physician statement or occupation), since (e) speaks of 'the person'?
  - Assumed: Yes: `defended413` takes the defendant's facts in every prosecution under the section, including (b).
  - Search: No candidate opinion construes the § 545.413(e) defenses at all, much less whether they turn on the operator's own facts in a prosecution under (b).
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **seatDeemedEquipped** (TN 545.413, TN 547.601): Under § 545.413(c), is every seat of a vehicle that § 547.601 requires to have (front) safety belts 'considered to be equipped with a safety belt', or only a seat that has one?
  - Assumed: Every seat of such a vehicle (`cSeat`); the seat-by-seat reading is kept as `cSeatOwn` and `bOwn`.
  - Search: No published opinion construes § 545.413(c) or its tie to § 547.601. The only case that raises whether a rear seat was 'equipped with a safety belt' is Morrow v. State (Tex. App.—Austin 2023; 9405315). It held the point was not preserved and did not reach it, and it is marked 'Do Not Publish'.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **requiringNotBelting** (TN 545.413): Under § 545.413(b)(2), is the offense 'without requiring the child to be secured by a safety belt' committed by what the operator required, or by the child in fact being unbelted?
  - Assumed: What the operator required (`operatorRequired`, defaulting to whether the child was belted), in `b2With` and `b`.
  - Search: No opinion interprets 'without requiring the child to be secured' in § 545.413(b)(2). Hyundai Motor Co. v. Vasquez (Tex. 2006; ids 9512908, 894707) only quotes (b)(2) in a footnote. Nabors Well Services v. Romero (Tex. 2015; 5283708) gives background, saying drivers must 'make sure' minors are …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **notRequiredUnder412a** (TN 545.413, TN 545.412): Is a child 'not required to be secured in a child passenger safety seat system under Section 545.412(a)' (§ 545.413(b)(2), (b-1)) when § 545.412(e) makes the section inapplicable (a for-hire vehicle, all positions occupied), or only when the child falls outside (a)'s age and height description?
  - Assumed: Only (a)'s description of the child counts (`notRequired`); the reading that applies the (e) exemptions is kept as `requiredInFact` and `bInFact`.
  - Search: No opinion decides whether the exemptions in § 545.412(e) make a child 'not required ... under Section 545.412(a)' for § 545.413(b)(2) or (b-1). Lerma v. State (Tex. Crim. App. 2018; 6108281) cites § 545.412(a) only as a further traffic offense. State v. Johnson (Tex. Crim. App. 2007; 1423539, …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **statementDueOnAWeekend** (TN 545.413, GV 311.014): When the 10th day after the offense under § 545.413(e)(2) is a Saturday, Sunday, or legal holiday, does Gov't Code § 311.014(b) let the physician's statement be presented to the court on the next day that is none of these?
  - Assumed: Yes: `e2On` carries the 10th day past weekends and holidays; `e2` is the count to the day the statute names. The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **childNotOperator** (TN 545.413): Can the 'child who is younger than 17' of § 545.413(b)(2) and (b-1) be the operator, so that a 15- or 16-year-old driver who is unbelted also 'allows' a child to ride unbelted?
  - Assumed: No: the child is someone other than the operator (`!r.isOperator` in `b2With` and `b_1`).
  - Search: No candidate opinion addresses whether the 'child' of § 545.413(b)(2) or (b-1) can be the operator. The candidates are about seat-belt evidence in civil trials (Vasquez, Nabors, Agbor, Loera, Bay, Cooper Tire) or traffic stops (West, Morrison, Berrett). None of them construes (b) or (b-1) on this …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.PrimaFacieSpeedLimits</b> (7) — <code>TxLaw/Rules/TN/PrimaFacieSpeedLimits.lean</code></summary>

- **eitherSideMeansOne** (TN 545.352): In § 545.352(d)(3), does "on either side of the highway" mean the spaced structures on one side are enough, or must both sides qualify?
  - Assumed: One side is enough, tested side by side for use, spacing and run (`d3`, not `d3BothSides`).
  - Search: No opinion on disk construes 'on either side of the highway' in § 545.352(d)(3). Grepping for the phrase finds only unrelated uses (fencing, shoulder boundaries, the 'and' canon in Hardin). The candidates (TXI v. Perry, Le, Simmons, Tollett and others) do not address the urban-district test.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **isUrbanHighwayAStreet** (TN 541.302, TN 545.352): Is a numbered highway or a county road inside an urban district "a street other than an alley" for the 30 mph limit of § 545.352(b)(1)?
  - Assumed: Yes, because § 541.302(5) defines "highway or street" as one term; `b1Street` gives 30 on every non-alley highway in an urban district.
  - Search: No published opinion decides whether a numbered highway or county road inside an urban district is 'a street other than an alley' under (b)(1). Flores v. State (1st Dist. 2014, opinion 3110805) only quotes (b)(1) and is an unpublished memorandum opinion. Simmons, Le and Liverman discuss (b)(2) or …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **doesAlleyLimitNeedUrbanDistrict** (TN 545.352): Does "in an urban district" in § 545.352(b)(1) govern "15 miles per hour in an alley" too, or is the 15 mph alley limit good in any alley?
  - Assumed: Only in an urban district (`b1Alley`); a rural alley takes 60 under (b)(3).
  - Search: No opinion on disk construes the 15 mph alley clause of § 545.352(b)(1). Grepping all opinions that cite § 545.352 for 'alley' finds only Flores (unpublished), which quotes the street clause.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whichLimitOnDeclaredBeachRoad** (TN 545.352, GV 311.026): On a county road adjacent to a public beach where the commissioners court has declared 15 mph, § 545.352(b)(6) states 15 and (b)(1) or (b)(3) states 30 or 60: which is the prima facie limit?
  - Assumed: The lower, 15, under (b)(6) as the special provision (`limit` takes the minimum).
  - Search: The candidates (Harper, Butler, Allcat, Bradley and others) apply Gov't Code § 311.026 to unrelated statutes. None deals with § 545.352(b)(6) against (b)(1)/(b)(3) on a declared county beach road.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **reducedSpeedSituationsAlternative** (TN 545.351, GV 311.021): Are the five situations of § 545.351(c)(1)-(5), joined by "and", each enough by itself to require an appropriate reduced speed, or must all be present at once?
  - Assumed: Each is enough by itself (`c351`, not `c351AsWritten`).
  - Search: No court decides whether the five situations in § 545.351(c), joined by 'and', are alternatives. Werner v. Blake and Lozada v. Posada (Tex. 2025) paraphrase (c)(5) by itself ('must reduce speed if a special hazard exists...') when describing the standard of care, but neither raised or decided the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **whatSpecialHazardRequiresSlower** (TN 545.351, TN 545.352): When does "a special hazard exist that requires a slower speed for compliance with Section 545.351(b)" under § 545.352(b): whenever the reasonable and prudent speed under § 545.351(b)(1) is below the listed limit, or only for a hazard of the kind in § 545.351(c)(5)?
  - Assumed: Whenever the prudent speed is below the limit (`hazardRequiresSlower`).
  - Search: No opinion decides what 'special hazard' in § 545.352(b) means. Nam Hoai Le v. State (13th Dist. 1998) only paraphrases the clause while holding that speeding is strict liability. Queeman (Tex. Crim. App. 2017) quotes § 545.351(a)-(b) on gross negligence. Lozada v. Posada and Werner v. Blake (Tex. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **isBeachAHighway** (TN 541.302, TN 542.001, TN 545.352): Is a beach open to vehicles a "highway or street" under § 541.302(5), so that § 545.352(b)(1), (b)(3) or (b)(4)(B)(i) (and § 545.351) can apply there besides (b)(5)?
  - Assumed: No: a beach is not a highway (`Site.isHighway`), so on a beach only (b)(5) states a speed (`beach_states_only_15`).
  - Search: No opinion on disk decides whether a beach is a 'highway or street' under § 541.302(5). State v. Cortez (Tex. Crim. App. 2018) and Mahaffey (Tex. Crim. App. 2010 and 2012) construe § 541.302 for shoulders, fog lines and lane changes, not beaches. Tex. Dep't of Pub. Safety v. Jones (13th Dist. 2016, …
  - Wider search: 8 more candidates, a lead not recorded: DPS v. Jones (13th Dist. 2016) is a memorandum opinion and the argument was not raised.

</details>

<details><summary><b>TN.PropertyDamageCollision</b> (2) — <code>TxLaw/Rules/TN/PropertyDamageCollision.lean</code></summary>

- **movedWithoutInformation** (TN 550.022, TN 550.023): A driver on a metropolitan freeway moves as § 550.022(b) requires and then refuses to give the information § 550.023 requires. Is that only the Class C offense of (c-1), or also an offense under (c) for not complying with (a)?
  - Assumed: Only (c-1): (b) takes the place of (a) once the driver has moved (`bDisplacesA`). Another reading is that (b) changes only where the driver must stop.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noStopOnFreeway** (TN 550.022): § 550.022(a) applies 'Except as provided by Subsection (b)'. Does a driver on a metropolitan freeway who never stops commit the (c) offense, or only (c-1)?
  - Assumed: (c) too: 'does not stop' reaches a case under (b) (`offenseC`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.RecklessDriving</b> (1) — <code>TxLaw/Rules/TN/RecklessDriving.lean</code></summary>

- **noNoticeIssued** (TN 542.404, TN 545.401): Under § 542.404(a) ('and any written notice to appear issued for the offense states on its face that workers were present'), does the fine for an offense under § 545.401 double when no written notice to appear was issued, or only when a notice was issued and says so?
  - Assumed: It doubles with no notice: the words condition any notice that is issued and do not require one (`a404`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.RefusalLicenseSuspension</b> (6) — <code>TxLaw/Rules/TN/RefusalLicenseSuspension.lean</code></summary>

- **tenYearsInclusive** (TN 724.035): Subsection (b) counts contacts 'during the 10 years preceding the date of the person's arrest'. Is a contact on the tenth anniversary of the arrest date inside the ten years?
  - Assumed: Yes: ten calendar years back to and including the same date (`arrest ≤ plusYears c 10`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **unlicensedNonresident** (TN 724.035, TN 521.001): Subsection (a)(2) denies a license to 'a resident without a license'. Is the operating privilege of a nonresident who holds no license suspended under (a)(1)?
  - Assumed: Yes: § 521.001(6) makes that privilege a 'license' (`action`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **contactDate** (TN 724.035, TN 524.001): § 524.001(3) makes a contact a suspension, disqualification or prohibition order. Which date places it within the 10 years: the order's, or the conduct's?
  - Assumed: Not decided here: `contacts` holds the dates the caller relies on.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **periodCounting** (TN 724.035): A suspension takes effect on the 40th day and lasts 180 days. Is the effective day the first of the 180?
  - Assumed: No: it is excluded and the 180th day after it is the last (`periodEnd`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **acquittalAndDenial** (TN 724.048, TN 724.035): § 724.048(c) says after an acquittal 'the suspension ... may not be imposed'. Does it also undo a denial under § 724.035(a)(2)?
  - Assumed: No: it speaks only of a suspension.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **twoYearsCalendar** (TN 724.035): Subsection (b) makes the period 'two years'. Is that two calendar years from the start (so 730 or 731 days), or 730 days?
  - Assumed: Two calendar years (`plusYears start 2`), the way Gov't Code § 311.005(12) counts a year as 12 months.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TN.SchoolBusAndMoveOver</b> (6) — <code>TxLaw/Rules/TN/SchoolBusAndMoveOver.lean</code></summary>

- **holidayExtension** (TN 545.066, TN 545.157, GV 311.014): Does Gov't Code § 311.014(b) ('If the last day of any period is a Saturday, Sunday, or legal holiday, the period is extended') lengthen the five-year lookback of § 545.066(c)(1) and § 545.157(c)(1) when its last day falls on such a day?
  - Assumed: No: the period ends on the day § 311.014(c) gives, with no extension (`within5`, not `within5b`).
  - Search: The candidates citing Gov't Code § 311.014 are Nesbit (CCA 2007), Reynoso, Garza, Edwards Aquifer, Dorchester and Danesh. They count probation terms, limitations or filing deadlines. None decides whether § 311.014(b)'s weekend/holiday extension applies to the five-year lookback of § 545.066(c)(1) …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **priorsSameSection** (TN 545.157): In § 545.157(c)(1), which unlike § 545.066(c)(1) does not say 'under this section', must the 'most recent preceding offense' be an offense under § 545.157?
  - Assumed: Yes: only offenses under § 545.157 are counted (`Case.priors`, `c1`).
  - Search: No opinion addresses whether the 'most recent preceding offense' in § 545.157(c)(1) must be an offense under § 545.157. All candidates citing § 545.157 deal with (a)/(b) conduct, reasonable suspicion, tort causation or vagueness. In re Shaw does not involve the section's punishment scheme.
  - Wider search: no further candidate
- **whichSubdivisionGoverns** (TN 545.066, TN 545.157): When more than one of (c)(1)-(3) of § 545.066 or § 545.157 fits one offense (for example a repeat within five years that also causes injury), which punishment applies?
  - Assumed: The most serious: (c)(3), then (c)(2), then (c)(1) (`punish066`, `punish157`).
  - Search: No candidate opinion decides which of (c)(1)-(3) of § 545.066 or § 545.157 applies when more than one fits. The opinions on disk that cite these sections do other things. Grisham and Ryder are tort-claims cases. Boggs, Heard, Castaneda, Zavala, Rascoe and Larry are reasonable-suspicion stops. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noNoticeIssued** (TN 542.404, TN 545.066, TN 545.157): Under § 542.404(a) ('and any written notice to appear issued for the offense states on its face that workers were present'), does the fine double when no written notice to appear was issued for the offense, or only when a notice was issued and says so?
  - Assumed: It doubles with no notice: the words condition any notice that is issued and do not require one (`a404`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **previouslyConvictedWhen** (TN 545.066, TN 545.157): Under § 545.066(c)(3) ('has been previously convicted under Subdivision (2)') and § 545.157(d-1) ('shown on the trial ... has previously been convicted'), must the earlier conviction come before the present offense was committed, or only before its trial?
  - Assumed: Before the trial of the present offense (`Prior.convicted`, `c066_3`, `d1_157`).
  - Search: No opinion decides whether the prior conviction in § 545.066(c)(3) or § 545.157(d-1) must come before the present offense or only before trial. Oliva (CCA, PD-0398-17) lists § 545.066(c)(3) in a footnote among statutes using 'if it is shown on the trial of' while deciding a DWI …
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **secondOffenseUnder2** (TN 545.157): Under § 545.157(c)(3), is 'a second or subsequent offense punishable under Subdivision (2)' any repeat offense that itself results in bodily injury, or must an earlier offense also have been punishable under (c)(2)? The parallel wording of (c)(1), whose modifier describes only the present offense, favours the first.
  - Assumed: Any earlier offense under the section, with the present one punishable under (c)(2) (`c157_3`), not an earlier (c)(2) offense too (`c157_3both`).
  - Search: No opinion construes § 545.157(c)(3) ('second or subsequent offense punishable under Subdivision (2)'). Zuniga only describes (c) generally while deciding a vagueness claim. The other candidates are traffic-stop, tort or unpublished memorandum opinions that cite § 545.157(a) or (b).
  - Wider search: no further candidate

</details>

<details><summary><b>TN.TextingWhileDriving</b> (6) — <code>TxLaw/Rules/TN/TextingWhileDriving.lean</code></summary>

- **d2Scope** (TN 545.4251): Does § 545.4251(d)(2) exempt an FCC licensee's use of a portable wireless communication device while the licensee is also operating another radio frequency device, or only the use of that other device?
  - Assumed: The literal reading: the operator is exempt while so operating (`d2`).
  - Search: Only four opinions on disk cite § 545.4251. Bryan (13th COA, 2023) rests on a city ordinance and expressly declines to reach § 545.4251(b). Conexiones Tornado (5th COA, 2024) only recites a pleading. Williams (5th COA, 2022) decides an in pari materia argument under (g) and is marked 'Do Not …
  - Wider search: no further candidate
- **defensePurpose** (TN 545.4251): Under § 545.4251(c), "the operator used a portable wireless communication device" for a listed purpose: must that purpose be the purpose of the very use charged under (b), or does a contemporaneous listed use of the device (for example (c)(2) navigation or (c)(6) music) suffice?
  - Assumed: The purpose of the use charged: each `Defense` field is about the use in `Conduct`, so a simultaneous navigation or music use does not defend a text (`Defense`).
  - Search: No opinion on disk construes the § 545.4251(c) affirmative defenses. The four citing opinions deal with reasonable suspicion under an ordinance, a pleading recital, in pari materia under (g), and a civil negligence verdict.
  - Wider search: no further candidate
- **fAndOrBoth** (TN 545.4251, PE 1.03, PE 12.21): § 545.4251(f) makes the offense "a Class A misdemeanor punishable by a fine not to exceed $4,000 and confinement in jail". Must every sentence under (f) include both a fine and jail, or, because (f) classifies the punishment, does § 1.03(b) apply the § 12.21 Class A range of fine, confinement, or both?
  - Assumed: The § 12.21 range: fine, confinement, or both (`fPermitsOrBoth`), not the bare "and" (`fPermitsAnd`).
  - Search: Among the candidates, Childress, Colyandro, Butler, Lyles, Samudio, Mizell, Price, Mangrum and Batten discuss § 1.03(b) or punishment ranges generally. None decides whether an outside statute's 'fine ... and confinement' wording, attached to a Penal Code class label, requires both or gives way to …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **unitOfProsecution** (TN 545.4251): Under § 545.4251(b), "to read, write, or send an electronic message", is reading a message and then replying to it one offense or two?
  - Assumed: One act per charge: reading and replying are two acts, each charged separately (`Act`, `Conduct.act`).
  - Search: None of the four opinions that cite § 545.4251 (Bryan, Conexiones Tornado, Williams, Gonzalez) considers whether reading a message and then replying is one offense or two. No other opinion on disk addresses the unit of prosecution under (b).
  - Wider search: no further candidate
- **class1241** (TN 545.4251, PE 12.41): For Penal Code Chapter 12, Subchapter D, is a conviction under § 545.4251(e) Class C (fine only as applied) or Class B (jail is affixed to the offense by § 545.4251(f))?
  - Assumed: Per range applied: Class C under (e) (`classify1241`).
  - Search: No opinion decides whether an (e) fine-only conviction is classified by the range applied or by the offense as a whole, given that (f) attaches jail when death or serious bodily injury is shown. Phifer v. State, 787 S.W.2d 395 (Tex. Crim. App. 1990), and Jones v. State, 796 S.W.2d 183 (Tex. Crim. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noNoticeIssued** (TN 542.404, TN 545.4251): Under § 542.404(a) ('and any written notice to appear issued for the offense states on its face that workers were present'), does the fine for an offense under § 545.4251 double when no written notice to appear was issued, or only when a notice was issued and says so?
  - Assumed: It doubles with no notice: the words condition any notice that is issued and do not require one (`workZone`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.DelinquentTaxPenalty</b> (5) — <code>TxLaw/Rules/TX/DelinquentTaxPenalty.lean</code></summary>

- **noticeBeforeDelinquencyRolls** (TX 1.06, TX 33.01): § 33.01(e)(2) requires written notice before the date the tax becomes delinquent. When the day before that date is a weekend or holiday, does § 1.06 allow the notice on the next business day?
  - Assumed: Yes (`e2On`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **deferredAfterEvent** (TX 31.02, TX 33.01): Does § 31.02(b) (and so § 33.01(f)) reach a tax that first becomes delinquent after the discharge or return under § 31.02(b)(1)-(3) that starts the 60 days, but on or before the 60th day?
  - Assumed: Yes: any tax delinquent on or before the 60th day is deferred (`s3301_f_deferred`); one first delinquent after the 60th day is not.
  - Search: No opinion interprets the military deferral in § 31.02(b) or § 33.01(f). The packet candidates cite § 31.02(a) only, for the February 1 delinquency date (Aldine ISD v. Ogg, Corpus Christi People's Baptist Church, and others). The Carrollton-Farmers Branch v. Edgewood footnote mentions § 31.02's …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **interestBase** (TX 33.01): Is § 33.01(c) interest (and § 33.01(f)(1) interest) simple interest on the amount of the tax alone, or does it run on accrued penalty or interest as well?
  - Assumed: Simple interest on the tax alone (`totalDue`).
  - Search: No opinion decides whether § 33.01(c) interest runs on the tax alone or also on accrued penalty or interest. The candidates paraphrase § 33.01(c) ('interest at a rate of one percent for each month ... the tax remains unpaid') without deciding what the interest is computed on. 'Simple interest' …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **centRounding** (TX 33.01): When the § 33.01(a) penalty or § 33.01(c) interest comes to a fraction of a cent, how is it rounded, and is it rounded separately for penalty and interest?
  - Assumed: Fractions of a cent are dropped, separately for the penalty and the interest (`pctOf`).
  - Search: No opinion in the packet or in the wider corpus of opinions citing § 33.01 says how a fraction of a cent of penalty or interest is rounded. A search for 'rounded', 'round up/down/off', 'nearest cent' and 'fraction of a cent' found only unrelated matches (for example, 'grounded' in Civ. Prac. & Rem. …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **whichJuly1** (TX 33.01): In the second sentence of § 33.01(a), does "a tax delinquent on July 1" mean delinquent on any July 1, or only on July 1 of the year in which it becomes delinquent (the words of the first sentence), for a tax whose delinquency date falls after July 1?
  - Assumed: Any July 1 (`s3301_a`), not only that year's (`s3301_a_sameYear`).
  - Search: No candidate opinion decides the issue. The candidates (Richardson ISD v. GE Capital, 58 S.W.3d 290; City of Houston v. First City, 827 S.W.2d 462; Spring Branch ISD v. Siebert, 100 S.W.3d 520; City of Bellaire v. Sewell, 426 S.W.3d 116; and others) only quote or paraphrase § 33.01(a). In none of …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.FederalExemption</b> (2) — <code>TxLaw/Rules/TX/FederalExemption.lean</code></summary>

- **revocationInSeptember** (TX 23.12): When a notice revoking a § 23.12(f) application is filed during September, is "the next September following the date" the rest of that month or September of the next year?
  - Assumed: September of the next year (`revokedFrom`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **changeOfOwnership** (TX 23.12): From which tax year does a change of ownership end a § 23.12(f) application, and does a change between 1 September and 1 January end it for the year about to begin?
  - Assumed: It ends for every tax year that begins after the change, including the year about to begin (`electionApplies`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.FranchiseTaxThresholds</b> (8) — <code>TxLaw/Rules/TX/FranchiseTaxThresholds.lean</code></summary>

- **cpiProductCutToCents** (TX 171.006): In § 171.006(b), is the amount multiplied by the CPI percentage change cut to whole cents before it is rounded to the nearest $10,000, or rounded from the exact product?
  - Assumed: It is cut to whole cents first (`s171006_b_amount`); this matters only at a tie.
  - Search: No opinion construes the CPI adjustment in § 171.006(b). The candidates cite § 171.006 only for the older apportionment provision (General Dynamics, TGS-NOPEC, Graphic Packaging) or quote it inside briefs.
  - Wider search: no further candidate
- **taxRoundedToCents** (TX 171.002): When the tax computed under § 171.002(a) or (b) is not a whole number of cents, how is it rounded to the amount owed?
  - Assumed: A fraction of a cent is dropped (`taxCents`).
  - Search: No candidate opinion addresses how a fractional-cent tax under § 171.002(a)-(b) is rounded. The candidates cite the section only for the rates or the general structure.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **latestDeterminationGoverns** (TX 171.006): § 171.006(c) applies each determination to reports originally due on or after the date it is made, so several determinations apply to a later report. Which governs?
  - Assumed: The latest determination made on or before the report's original due date (`determinedFor`).
  - Search: No opinion addresses which § 171.006 determination governs a report. One opinion (4518137) quotes § 171.006(e) ('final and may not be appealed') only as an example of the Legislature granting the Comptroller discretion. That is dicta about a different question. The other candidates concern the old …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **onlyIfIsSufficient** (TX 171.002): § 171.002(c) says an entity is primarily engaged in retail or wholesale trade "only if" (1), (2) and (3) hold. Is an entity that meets all three so engaged, or may something more be required?
  - Assumed: Meeting (c)(1), (c)(2) and (c)(3) is sufficient as well as necessary (`s171002_c`).
  - Search: No court decided whether the 'only if' in (c) could require anything beyond (c)(1)-(3). Two published courts of appeals treat meeting the test as enough to get the lower rate: Rent-A-Center, Inc. v. Hegar, 468 S.W.3d 220 (Tex. App.-Austin 2015, no pet.) (5284255), and Hegar v. Xerox Corp. (Tex. …
  - Wider search: 8 more candidates, a lead not recorded: Rent-A-Center v. Hegar (Tex. App.--Austin 2015) renders the 0.5% rate after analyzing only (c)(1); (c)(2)-(3) not discussed.
- **determinedAmountReplaces** (TX 171.002, TX 171.006): In § 171.002(d)(2), "$2.47 million or the amount determined under Section 171.006": when an applicable determined amount is lower than $2.47 million, does it replace $2.47 million, or may revenue under either figure qualify?
  - Assumed: The determined amount replaces $2.47 million, as § 171.006(b) says the (d)(2) amount "is increased or decreased" (`d2Amount`).
  - Search: No opinion construes the phrase '$2.47 million or the amount determined under Section 171.006' in § 171.002(d)(2). Titan Transportation (2958699) mentions the no-tax-due threshold only in passing. The only other matches are briefs quoting session-law text (4040696, 10797851), and briefs never count.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **shortPeriodScaling** (TX 171.002): § 171.002(d)(2) gives its figure "per 12-month period on which margin is based". For a period that is not 12 months, how is the figure applied?
  - Assumed: It is scaled by whole months: revenue × 12 ≤ figure × months (`s171002_d2`).
  - Search: No opinion addresses how the figure 'per 12-month period on which margin is based' applies to a period that is not 12 months. A search of the whole opinions directory found the phrase only in briefs.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **roundingOfAdjustment** (TX 171.006): In § 171.006(b), is the change or the adjusted amount "rounded to the nearest $10,000", and which way is an exact $5,000 tie rounded?
  - Assumed: The change is rounded, and on a tie its size is rounded up, so a tied decrease takes the total down (`s171006_b`, `roundChange true`).
  - Search: No opinion addresses rounding 'to the nearest $10,000' under § 171.006(b). A search of the whole opinions directory for 'nearest $10,000' found nothing relevant. The candidates cite § 171.006 for the old apportionment text only.
  - Wider search: no further candidate
- **groupFiftyEightBothSides** (TX 171.002): Under § 171.002(c-1), is revenue from Major Group 58 retail activities taken out of both sides of the (c)(2) 50 percent comparison, or only out of the own-products side, or does (c-1) lift (c)(2) altogether for a Group 58 retailer?
  - Assumed: Out of both sides; if no non-Group-58 retail or wholesale revenue remains, (c)(2) is met (`s171002_c2`).
  - Search: No candidate opinion construes § 171.002(c-1) or Major Group 58. The candidates cite § 171.002 only for the rates or the general tax structure: Nestle, TGS-NOPEC, Rent-A-Center, Xerox, Titan, Sunstate and the rest. A search of the whole opinions directory for 'Major Group 58' and '(c-1)' found only …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.HomesteadAppraisalCap</b> (5) — <code>TxLaw/Rules/TX/HomesteadAppraisalCap.lean</code></summary>

- **requalifyingOwner** (TX 23.23, TX 11.13): After the limitation expires under § 23.23(c) because no qualifying person held the exemption for a year, does it take effect again on January 1 of the year after the owner qualifies under § 11.13 again?
  - Assumed: No: 'the first tax year the owner qualifies' happens once, so an expired limitation stays expired (`cInEffect`), not restarted (`cInEffectAfresh`).
  - Search: No opinion on disk decides whether an expired limitation takes effect again when the same owner later qualifies under § 11.13 again. Denton Central Appraisal District v. Gladden, 554 S.W.3d 749 (Tex. App.-Fort Worth 2018) (opinion 4292561) construes § 23.23(c) only for the first year the cap …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **appraisedIsCeiling** (TX 23.23, TX 23.01): Section 23.23(a) says the appraisal office 'may increase' the appraised value 'to an amount not to exceed' the lesser of (a)(1) and (a)(2). When the limitation applies, is the appraised value the ceiling itself, or may the office set any lower amount?
  - Assumed: The ceiling itself (`appraised`), because § 23.01(a) and § 23.23(b)(1) require appraisal at market value; when the limitation does not apply, market value.
  - Search: No opinion on disk decides whether the office may set an appraised value below the § 23.23(a) ceiling. The closest is Dallas Central Appraisal District v. Cunningham, 161 S.W.3d 293, 296-97 (Tex. App.-Dallas 2005) (opinion 2342723). It says that when market value is higher than the capped sum, 'the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **f2OnlyIfIsIff** (TX 23.23): Is 'only if' in § 23.23(f)(2) also 'if': is a replacement structure that meets (f)(2)(A) or (B) a new improvement, or does (f)(2) only state a necessary condition?
  - Assumed: If and only if (`f2`), since the opening words of (f), 'except as provided by Subdivision (2)', make (f)(2) the way back into 'new improvement'.
  - Search: No Texas court opinion on disk construes § 23.23(f) or its 'only if' language. Of the full-text opinions, only Attorney General opinions (3899019, 4128136 and others) discuss subsection (f), and they never count. Bader, Cunningham, Martinez, Gladden and Covert cite § 23.23 for other points.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
  - Attorney General (agrees): Tex. Att'y Gen. Op. No. GA-0805 (2010): Yes, 'only if' works as 'if' too: in the Attorney General's third Hurricane Ike scenario (a homestead rendered uninhabitable and rebuilt with more square footage or a better exterior), (f)(2) 'requires that the replacement structure be treated as a new improvement', so its market value is added …
- **gWholeStructure** (TX 23.23): When a replacement structure remains a new improvement under § 23.23(f)(2) and (g), including one built beyond what the program required, does (a)(2)(C) count the market value of the whole structure, or only the value of what the disaster recovery program did not make necessary ('only to the extent necessary')?
  - Assumed: The whole structure (`a2C`), because (f)(2) says 'the replacement structure is considered to be a new improvement'; the apportioned reading is `a2CApportioned`.
  - Search: No opinion on disk decides whether (a)(2)(C) counts the whole replacement structure or only the part the disaster recovery program did not make necessary under § 23.23(f)(2) and (g). Martinez v. Dallas CAD (339 S.W.3d 184) and Bader (139 S.W.3d 778) treat the residence homestead as a single unit …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **gExcusesOwnFeature** (TX 23.23): Under § 23.23(g), when the disaster recovery program made one feature necessary (larger footage, (g)(1), or better exterior, (g)(2)) and the structure also has the other feature of (f)(2) that the program did not require, is the structure still a new improvement?
  - Assumed: Yes: read with 'only to the extent necessary', a necessity excuses only its own feature, (f)(2)(A) by (g)(1) and (f)(2)(B) by (g)(2), and only as far as the program required it, so more of a required feature than that also keeps the structure new (`f2`).
  - Search: No opinion on disk construes § 23.23(g), the disaster recovery program provision. The candidates cite § 23.23 for unrelated points (land and improvement as one unit, market versus appraised value, proportional ownership, first year of the cap), or are Attorney General opinions or unpublished.
  - Wider search: no further candidate

</details>

<details><summary><b>TX.HotelOccupancyTax</b> (2) — <code>TxLaw/Rules/TX/HotelOccupancyTax.lean</code></summary>

- **thirtyDaysByExtension** (TX 156.101): Under § 156.101, when a right to a room reaches 30 consecutive days only by extension, are the days before the 30th exempt, or only stays for which the right to 30 days existed from the start?
  - Assumed: The whole stay is exempt once the right, as it actually ran, reaches 30 consecutive days with no interruption of payment (`s101`).
  - Search: No opinion decides whether a right that reaches 30 consecutive days only by extension qualifies under Tax Code § 156.101. Olley v. HVM, 449 S.W.3d 572 (Tex. App.—Houston [14th Dist.] 2014, opinions 5283392 and 2741935) holds only that § 156.101 does not give a hotel guest a right to possess the …
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **thresholdUsesPrice** (TX 156.051, TX 156.052): Is a room 'costing $15 or more each day' under § 156.051(a) measured by the price as § 156.051(b) limits it (leaving out food and non-cleaning personal services), or by everything the hotel bills each day?
  - Assumed: By the (b) price (`a`), not the whole bill (`aBilled`).
  - Search: No candidate opinion decides whether the $15-a-day threshold of Tax Code § 156.051(a) is measured by the (b) price or by the whole bill. Jbrice Holdings v. Wilcrest Walk (Tex. 2022, opinion 6334458) mentions § 156.051(a) only in a background footnote about short-term rentals. DTWC Corp. v. Combs, …
  - Wider search: no further candidate

</details>

<details><summary><b>TX.MotorVehicleSalesTax</b> (8) — <code>TxLaw/Rules/TX/MotorVehicleSalesTax.lean</code></summary>

- **whichWeight** (TX 152.0215): § 152.0215(a) reaches an on-road diesel motor vehicle "over 14,000 pounds" without saying which weight (empty, gross, or rated). Which weight is meant?
  - Assumed: A single figure supplied as a fact (`Vehicle.weightLb`), compared strictly against 14,000 in `s0215a`; no particular weight is chosen.
  - Search: No opinion in the slice cites § 152.0215, and a grep for the surcharge's wording also came up empty.
  - Wider search: no further candidate
- **surchargeUseFrequency** (TX 152.0215, TX 152.026, TX 152.002): § 152.0215(a) imposes the surcharge on "every retail sale, lease, or use". Is it charged once per acquisition (sale, out-of-state purchase, a new resident's entry, a § 152.001(1)(D) sale), or also on each rental and each later use of a vehicle already surcharged? And is the base 0 for an even exchange and a qualifying gift?
  - Assumed: Once per acquisition; rentals and later use are not separately surcharged; the base is 0 for an even exchange (§ 152.002(b)(5)) and a § 152.025 gift (`surchargeBase`).
  - Search: The only court candidates are off point. Hegar v. Autohaus (3d COA 2015, op. 4069812) is a franchise-tax cost-of-goods-sold case that mentions § 152.026 only inside a quoted rule. Nationwide of Fort Worth v. Wigington, 945 S.W.2d 883 (Tex. App.—Waco 1997) refuses to borrow § 152.002(b)(4) to read …
  - Wider search: no further candidate
- **newResidentFallback** (TX 152.023, TX 152.022): A new resident's vehicle that was neither registered in the resident's name elsewhere nor leased elsewhere does not meet § 152.023(a). What tax applies: the § 152.022 use tax if it was bought at retail outside the state, and none otherwise?
  - Assumed: § 152.022 at 6-1/4 percent if `purchasedAtRetailOutside`, otherwise 0 (`baseTax`), treating the resident as a Texas resident using the vehicle on Texas public highways.
  - Search: No opinion in the slice cites §§ 152.022 or 152.023 on this point.
  - Wider search: no further candidate
- **rounding** (TX 152.021, TX 152.023, TX 152.026, TX 152.0215): §§ 152.021–152.026 and 152.0215 set percentages of amounts in cents without saying how a result that is a fraction of a cent is rounded. Is it rounded, and how?
  - Assumed: Not rounded: amounts are kept exactly in ten-thousandths of a cent (`Exact`).
  - Search: The candidates are only AG opinions, which do not count, and Hegar v. Autohaus, a franchise-tax case that quotes § 152.026 in passing. Nothing addresses rounding.
  - Wider search: no further candidate
- **exemptionReachesSurcharge** (TX 152.094, TX 152.0215): § 152.094(b) says "the taxes imposed by this chapter do not apply" to an estate-to-distributee or survivorship transfer. Is the § 152.0215 surcharge one of those taxes, given that § 152.0215(b) speaks of the surcharge and "the tax imposed under this chapter" as two things?
  - Assumed: Yes: the exemption reaches the surcharge, so such a transfer has surcharge base 0 (`surchargeBase`).
  - Search: No opinion in the slice cites § 152.094 or decides whether the § 152.0215 surcharge is one of 'the taxes imposed by this chapter'.
  - Wider search: no further candidate
- **rentalPartDays** (TX 152.026): § 152.026(b) taxes a rental "for 30 days or less" at 10 percent and one "for longer than 30 days" at 6-1/4 percent. How is a part day counted in the length of the rental?
  - Assumed: The rental's term is counted in whole days, supplied as a fact (`s026b_short`, `s026b_long`).
  - Search: The candidates are only AG opinions and Hegar v. Autohaus, which mentions § 152.026 only in a quoted franchise-tax rule. Nothing decides how a part day is counted.
  - Wider search: no further candidate
- **unpaidPortion** (TX 152.046, TX 152.026): § 152.046(a) requires an owner who ceases to use a vehicle for rental to remit "any unpaid portion of gross rental receipts tax imposed by Section 152.026". Does that mean the shortfall from the § 152.026(c) minimum, or also receipts tax collected but not yet remitted?
  - Assumed: The shortfall from the § 152.026(c) minimum after the § 152.046(c) credit (`s046a`, `s026c_shortfall`); nothing is due under (a) while rental use continues.
  - Search: The candidates are only Hegar v. Autohaus, a franchise-tax case, and AG opinions. No opinion construes § 152.046(a). A grep for 'gross rental receipts' found only appellate briefs and record excerpts, not opinions.
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **evenExchangeWhichTaxes** (TX 152.024): § 152.024(c): "no transfer of title in an even exchange shall be accomplished until the taxes have been paid." Must both parties' $5 taxes be paid before either title passes, or may each party's title pass once that party's own tax is paid?
  - Assumed: Both parties' taxes must be paid before either title passes (`s024c`).
  - Search: No opinion in the slice cites § 152.024. A grep for 'even exchange' found no court opinion on § 152.024(c).
  - Wider search: no further candidate

</details>

<details><summary><b>TX.PropertyTaxProtestDeadline</b> (5) — <code>TxLaw/Rules/TX/PropertyTaxProtestDeadline.lean</code></summary>

- **filingBeforeDelinquencyRolls** (TX 1.06, TX 41.44): § 41.44(c), (c-1) and (c-2) allow a filing made before the date the taxes become delinquent. When the day before that date is a weekend or holiday, does § 1.06 allow filing on the next business day?
  - Assumed: Yes (`hearingOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **noValueNotice** (TX 41.44, TX 25.19): Under § 41.44(a)(1), when no notice under § 25.19 was delivered, is the deadline May 15?
  - Assumed: Yes: with no delivery date, 'whichever is later' leaves May 15 (`a1`).
  - Search: No opinion decides the (a)(1) deadline when no § 25.19 notice was delivered. Tymrak (Tex. 1993), Willacy County (Tex. 2018), Pastusek, Teel, Sowell and CIT Leasing describe the deadline only in general terms. The lack-of-notice cases (CIT Leasing, MAG-T, Industrial Communications, Vitol, Harris …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **specificOverGeneral** (TX 41.44): Does a protest named in § 41.44(a)(2)-(5) (for example, a change in the appraisal records) also have the benefit of (a)(1)'s later of May 15 or 30 days after the § 25.19 notice, given that (a)(1) is not limited by kind of protest and the list is joined by 'or'?
  - Assumed: No: the specific subdivision's 30-day deadline alone applies (`deadlineA`).
  - Search: No opinion on disk decides whether a protest named in § 41.44(a)(2)-(5) also gets the later deadline of (a)(1). The candidate opinions only summarize the statute in passing. MAG-T, 161 S.W.3d 617 (Austin 2005), says the owner 'has 30 days' under (a)(2). Willacy County (Tex. 2018, 6109716) gives a …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **postponedDateReach** (TX 41.44, TX 41.4115): When the board finds under § 41.44(c-3) that all taxing units failed to timely deliver a tax bill, does the postponed delinquency date ('for the purposes of this section') apply to (c), (c-1) and (c-2), so that a § 41.411 protest filed before the postponed date gets a full hearing under (c), even though (c-3) begins 'Notwithstanding Subsection (c)' and grants a hearing 'solely on the issue' of the bill?
  - Assumed: Yes: the postponed date replaces the delinquency date in (c), (c-1) and (c-2), and a (c-3) filing is re-tested under (c) (`delinquencyDate`, `hearing`).
  - Search: No court decides whether the postponed delinquency date in (c-3) carries over to (c), (c-1) and (c-2). Heritage Operating v. Barbers Hill ISD, 496 S.W.3d 318 (Houston [14th] 2016, opinion 5285741), only describes the taxing units' argument that (c-3) 'would have pushed the delinquency date back'. …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **landUseAfterApproval** (TX 41.44): Does the second sentence of § 41.44(c) (an (a)(3) protest is heard 'without regard to whether the appraisal records are approved') lift the records-approval cutoff of (b) for a late (a)(3) protest shown to have good cause?
  - Assumed: No: it confirms that a timely (a)(3) protest is heard after approval; (b) keeps its cutoff (`b`, not `bWide`).
  - Search: No opinion on disk quotes or construes the second sentence of § 41.44(c), 'without regard to whether the appraisal records are approved'. A grep of all opinions finds the phrase nowhere. Collin County AD v. Northeast Dallas Associates, 855 S.W.2d 843 (Dallas 1993), cites the old § 41.44(a)(3) only …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.ResidenceHomesteadExemption</b> (9) — <code>TxLaw/Rules/TX/ResidenceHomesteadExemption.lean</code></summary>

- **qAmountAfterChange** (TX 11.13): Under § 11.13(q), if the taxing unit later increases, decreases or repeals its (d) exemption under (f), is the surviving spouse's exemption still the amount for which the deceased spouse qualified, or does it follow the change?
  - Assumed: The amount for which the deceased spouse qualified, fixed (`q`, `Survivor.deceasedAmount`).
  - Search: No relevant opinion. No opinion on disk reads § 11.13(q). Copeland v. Tarrant Appraisal Dist. (906 S.W.2d 148) decides whether a surviving spouse's life estate makes the home a residence homestead, which is a (j) ownership question, not the (q) amount. Willacy County Appraisal Dist. v. Sebastian …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **formerChapter22** (TX 11.13, ED 11.301): § 11.13(b) limits the exemption to $5,000 for former Chapters 17, 18, 25, 26, 27 and 28, while Education Code § 11.301, which (b) cites, also names former Chapter 22. Does an entity operating under former Chapter 22 get $140,000 or $5,000?
  - Assumed: $140,000: only the chapters in (b)'s own list are limited (`b`, `formerChaptersInB`).
  - Search: No relevant opinion. No opinion on disk reads the former-chapter list in § 11.13(b) or says whether former Chapter 22 is covered. The opinions that mention § 11.301 or former Chapters 18 and 26 (Busse 11323652; Carrollton-Farmers Branch 2452027 and its dissent 9775883) deal with school finance and …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **aRevivesUnderI** (TX 11.13): When the assessor disregards the (d) exemption under § 11.13(i) for a tax pledged to debt, does (g) still deny the county § 1-a exemption under (a) to a person eligible for (d), or does (a) apply because (d) is not deducted?
  - Assumed: (g) still displaces (a); eligibility for (d) is unchanged (`totalIfDisregarded`).
  - Search: No relevant opinion. No opinion on disk reads § 11.13(g) or (i). A search of the whole directory for those subsections and for wording about pledged taxes and contract impairment found nothing on point.
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **cAtFormerChapterEntity** (TX 11.13, ED 11.301): Does the § 11.13(b) limit to $5,000 for an entity operating under a former Education Code chapter also reduce the $60,000 exemption in (c), or does (c) apply in full?
  - Assumed: (c) applies in full; the limit in (b) speaks only of "the exemption" in (b) (`c`).
  - Search: No relevant opinion. None of the candidates (West Orange-Cove I and II, Neeley, Norris v. Thomas, Bexar Appraisal Dist. v. Johnson, Kilgore ISD v. Axberg, White Deer ISD v. Martin, Busse v. South Texas ISD and others) says whether the $5,000 former-chapter limit in § 11.13(b) also applies to (c). …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **nOverTwentyPercent** (TX 11.13): If a taxing unit adopts a percentage above the 20 percent § 11.13(n) allows, is the adoption void, or does it take effect at 20 percent?
  - Assumed: Not decided: `nLawful` only tests the adopted percentage; `n` applies whatever percentage was adopted and is not capped.
  - Search: No relevant opinion. Kilgore ISD v. Axberg (Tex. App.—Texarkana, 535 S.W.3d 21 and 572 S.W.3d 244) and White Deer ISD v. Martin (Tex. App.—Amarillo, 2019) mention the 20 percent cap only while describing the background. They decide whether a repeal or reduction of an existing local option exemption …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **nFractionOfCent** (TX 11.13): When the percentage under § 11.13(n) yields a fraction of a cent, is the exemption rounded down, rounded to nearest, or rounded up?
  - Assumed: Rounded down: the fraction is dropped (`n`).
  - Search: No relevant opinion. No opinion on disk deals with rounding the § 11.13(n) percentage exemption. The (n) cases (Kilgore ISD v. Axberg 4213105 and 4366530; White Deer ISD v. Martin 4453263) only describe (n) and decide (n-1) repeal and reduction issues.
  - Wider search: no further candidate
- **adultIsEighteen** (TX 11.13, CP 129.001, FA 1.104): § 11.13(a)-(c) give exemptions to an 'adult' without defining the word. Is an adult a person 18 or older (the age of majority, Civil Practice and Remedies Code § 129.001), and is a younger person who is married (Family Code § 1.104, 'the capacity and power of an adult') or whose disabilities of minority were removed an adult for this section?
  - Assumed: An adult is a person 18 or older, and no one younger is (`Claimant.adult`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **exemptionAboveValue** (TX 11.13, TX 1.04): When the § 11.13 exemptions add up to more than the value of the homestead, is taxable value zero, with the excess lost, rather than carried to other property or another exemption?
  - Assumed: Taxable value stops at zero and the excess is lost (`taxable`).
  - Search: No relevant opinion. The candidates for this question (Norris v. Thomas, Gifford-Hill v. Wise County Appraisal Dist., Bosque Disposal, Matagorda County Appraisal Dist. v. Coastal Liquids, EXLP Leasing, TML Risk Pool, Bexar Appraisal Dist. v. Johnson) cite § 1.04 or § 11.13 on other points, such as …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **rSameUnit** (TX 11.13): Does § 11.13(r) bar the surviving spouse's (q) exemption from a taxing unit only when the spouse receives a (d) exemption from that same unit, or when the spouse receives a (d) exemption from any unit?
  - Assumed: Only from the same unit (`r`), not any unit (`rAnyUnit`).
  - Search: No relevant opinion. No opinion on disk reads § 11.13(r). Bexar Appraisal Dist. v. Johnson (9985323) reads (h) and (j) in deciding the disabled-veteran exemption under § 11.131, not whether (r) applies per taxing unit.
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>TX.SalesTaxRates</b> (5) — <code>TxLaw/Rules/TX/SalesTaxRates.lean</code></summary>

- **asAResultOf** (TX 321.101, TX 321.103): Is § 321.101(f)'s 'if as a result of the adoption or increase of the tax the combined rate ... would exceed two percent' tested on the rates as they would stand after the change, whatever they were before, and does (f) reach only adoptions and increases, leaving a reduction to § 321.103(a)-(b)?
  - Assumed: Yes to both: `f` tests `withinCap` on the new rates whenever either § 321.101 tax rises, and allows any change that raises neither.
  - Search: No court opinion addresses when § 321.101(f)'s two percent cap is tested, or whether it reaches reductions. The candidates are Combs v. City of Webster (a sale-location and jurisdiction dispute that cites § 321.101 only in passing), Fifteenth Court of Appeals briefs (not opinions), and AG opinions, …
  - Wider search: no further candidate
- **wholeDollarPrice** (TX 151.053, TX 151.051, TX 321.201, TX 323.201): § 151.053(a) states its half-cent rounding rule 'If the sales price involves a fraction of a dollar'. Where no local sales tax applies, how is a fraction of a cent of state tax on a whole-dollar price treated (for example $1.00 at 6-1/4 percent, which is 6.25 cents)?
  - Assumed: The same way: less than one-half cent is not collected, and one-half cent or more is collected as one cent (`taxOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **whatGExcludes** (TX 321.101): Does § 321.101(g) only take open-water areas out of what counts as another subdivision's 'territory' in the municipality (so the subdivision's tax is left out of the (f) sum), or does it also take those areas out of the 'locations in the municipality' at which (f) tests the combined rate?
  - Assumed: Only the first: a subdivision in the municipality only over qualifying open water is not counted (`counted`), and the set of locations is unchanged (`withinCap`).
  - Search: No court opinion decides it. Three kinds of candidates came up. The City of Coppell and City of Aledo documents (11157697, 11157698, 11211593, 11211595, 11239644) are party briefs filed in the Fifteenth Court of Appeals, not opinions. The Texas Attorney General opinions (3898356, 4129964, 3897364, …
  - Wider search: no further candidate
- **whenCountyIncludesNoTerritory** (TX 323.103, TX 301.002, GV 311.012): Is § 323.103's 'a county that includes no territory within the limits of a municipality' tested on the facts at each time the tax is imposed, or fixed when the county adopts the tax, given the present-tense rule of Government Code § 311.012(a) applied by § 301.002?
  - Assumed: Tested on the facts as they stand at any time (`countyRate` reads `hasMunicipalTerritory` as it currently is).
  - Search: No opinion construes § 323.103. The candidates (Watson, Iglehart, State v. T.S.N., Posey, Cadena Comercial, Roberts, Crawford, In re Nabors, Brown v. Blum, Neesley, Parker) cite Government Code § 311.012 on tense or number in unrelated statutes. None decides whether § 323.103's 'includes no …
  - Wider search: no further candidate
- **isZeroARate** (TX 321.103): Is zero 'a rate that is an increment of one-eighth of one percent' under § 321.103(a)-(b), or does a tax imposed under those subsections need a positive rate?
  - Assumed: A positive rate is needed (`isIncrement` excludes 0); repeal and abolition are left to § 321.101(a) and (d).
  - Search: The only candidates are Texas Attorney General opinions (DM-218, 3898356 / 4129964), which never count. No court opinion on disk construes § 321.103(a)-(b)'s 'increment of one-eighth of one percent' language.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>Theft</b> (3) — <code>TxLaw/Rules/Theft.lean</code></summary>

- **replicaManufacturedBefore1899** (PE 46.01, PE 31.03): In § 46.01(3)(B), 'a replica of an antique or curio firearm manufactured before 1899', does 'manufactured before 1899' describe the firearm that is copied, or the replica?
  - Assumed: The firearm that is copied (`Device.replicaOfOneMade`, `Device.isFirearm`): a modern replica of a pre-1899 firearm is not a firearm unless it uses rim fire or center fire ammunition.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Lovett is at most a passing paraphrase.
- **whenPenaltyHApplies** (PE 31.03, PE 12.50): In § 31.03(f-3), does 'the penalty described by Subsection (e)(4)(H) applies' reach every theft whose facts meet (e)(4)(H), or only one punished as a state jail felony on those facts? What if another state jail subdivision is also met, another is charged, or (f) raises the grade above state jail?
  - Assumed: Only where the facts meet (e)(4)(H) and the grade under (e) is state jail, whichever state jail subdivision is also met (`f3Bars1250`). A volunteer's theft graded higher under (e), or charged lower by value, can still be raised under § 12.50; one that (f) raises above state jail cannot.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **doIncreasesStack** (PE 31.03): When more than one of § 31.03(f), (f-1) and (f-2) is shown, is the offense increased once, or once for each?
  - Assumed: Once (`punishedAs`), not once for each (`punishedAsStacked`).
  - Search: No opinion on disk answers this. (f-1) took effect in 2023 (SB 224) and (f-2) in 2025 (SB 1646), and every candidate in the packet predates them: Thomas 1981, McNew 1978, Mangrum 1978, Byrd 2011, Allen 1993 and others. None of them deals with more than one of (f), (f-1) and (f-2) applying to the …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>UT.GasPipelineSafetyPenalties</b> (4) — <code>TxLaw/Rules/UT/GasPipelineSafetyPenalties.lean</code></summary>

- **guidelinesBinding** (UT 121.206): § 121.206(e) requires the guidelines to allow a penalty over $5,000 for an (a)(3) violation only on justified enhancement, but (c) says only that the commission 'shall consider' the guidelines. Is the $5,000 limit binding on an assessment?
  - Assumed: Yes: an (a)(3) penalty over $5,000 per violation requires justified enhancement (`e`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **jailForWhichOffense** (UT 121.310): In § 121.310(b), does 'the offense may be punishable by confinement in jail' reach every offense under the section, or only one related to pipeline safety, named in the sentence just before?
  - Assumed: Every offense under the section (`bJail`), not `bJailSafetyOnly`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **singleOffenseMaximum** (UT 121.310): In § 121.310(c), is 'the maximum amount imposed on conviction of a single offense under this section' the statutory maximum ($2 million under (b)) or the largest fine actually imposed on one of the offenses?
  - Assumed: The statutory maximum, $2 million (`singleOffenseMax`, `c`), not `cOther`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **b1SeriesCap** (UT 121.206): Does § 121.206(b-1), 'notwithstanding Subsection (b)', displace (b)'s $2 million cap on a related series of violations for rules adopted under § 121.2015(a)(3), or only (b)'s $200,000 per-violation cap?
  - Assumed: It displaces all of (b): no series cap for (a)(3) violations (`b1`), not `b1WithSeriesCap`.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>UT.GasUtilityTaxPenalties</b> (9) — <code>TxLaw/Rules/UT/GasUtilityTaxPenalties.lean</code></summary>

- **dueAndUnpaidWhen** (UT 122.202, UT 122.205): Is 'the amount of the tax due and unpaid' (§ 122.202) and the amount drawing § 122.205 interest measured at the due date, or as later part payments reduce it?
  - Assumed: Measured at the due date: the tax less what was paid by then (`unpaid`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **rateReliefAndGasUtilityTax** (UT 104.375, UT 122.051): Is the Chapter 122 gas utility tax one of the 'utility gross receipts taxes and assessments' from which § 104.375(b) exempts a gas utility's receipt of customer rate relief charges?
  - Assumed: Yes: the charges are left out of gross receipts (`s104_375b`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **dueOnAWeekend** (UT 122.103, UT 122.201, UT 122.202, GV 311.014): When the 20th, or the 30th day after the date required, is a weekend or holiday, does Gov't Code § 311.014(b) extend it, and do the §§ 122.201(2) and 122.202(2) days run from the extended due date or from the 20th?
  - Assumed: Both are extended, and the 30 days run from the extended due date (`daysAfterDueOn`). The case law has not been searched for this.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **costsAboveReceipts** (UT 122.052, UT 122.001): When a gas utility's § 122.052 costs exceed its gross receipts for a quarter, is its gross income zero, or may the excess be carried to another quarter?
  - Assumed: Gross income is zero and nothing carries over (`s122_052`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **broadReading203** (UT 122.203, UT 122.201): Does § 122.203 ('fails to make the report and to pay the tax') reach a report made late and a tax paid late or in part, or only a report never made and a tax never paid?
  - Assumed: The broad reading: any failure to report on time together with any failure to pay on time (`s122_203`); the narrow reading is kept only for comparison (`s122_203narrow`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **reportNeedsPayment** (UT 122.102, UT 122.201): Under § 122.102(a) ('shall include with the tax payment a report'), is a report filed on time without any payment a report made 'as required by' § 122.102 for § 122.201?
  - Assumed: No: the report counts as made on the later of its filing day and the first day any payment was made (a part payment by the due date counts as day 0); when the tax is zero the report stands alone (`s122_102a`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **roundingToCent** (UT 122.051, UT 122.201, UT 122.202): How are fractions of a cent in the § 122.051(b) tax and the five percent penalties of §§ 122.201 and 122.202 rounded?
  - Assumed: Down to the cent, for the tax (`s122_051b`) and the penalties (`fivePct`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **interestMethod** (UT 122.205): Is the § 122.205 interest at '12 percent a year' simple or compound, on what day-count basis, and does it run on penalties as well as on the tax?
  - Assumed: Simple interest on a 365-day year, rounded down to the cent, on the tax only, not on penalties (`s122_205`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **delinquencyStart** (UT 122.205): On what day does a tax 'become delinquent' for § 122.205, and so on which day does interest begin 'on the 60th day after' it?
  - Assumed: Delinquent on the day after the due date, so interest runs from day 61 after the due date to the day paid, excluding the day paid (`interestDays`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate

</details>

<details><summary><b>UT.GrossReceiptsAssessment</b> (6) — <code>TxLaw/Rules/UT/GrossReceiptsAssessment.lean</code></summary>

- **dueDateOnAWeekend** (UT 16.002, UT 1.002, GV 311.014): § 16.002 says the assessment is due on a named date. If that date is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) make payment on the next business day timely, with no fee under § 16.003?
  - Assumed: Yes: lateness is counted from the next business day (`dueOn`, `daysLateOn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **rounding** (UT 16.001, UT 16.003): § 16.001(b) sets the assessment at one-sixth of one percent of gross receipts, and § 16.003 sets a fee of 10 percent and interest at 12 percent a year. How are fractions of a cent rounded?
  - Assumed: Each is rounded down to a whole cent (`s001b`, `s003a`, `interestOn`).
  - Search: None of the three candidates deals with rounding fractions of a cent. Opinions 2873315 and 2873316 (Evercom, Austin Court of Appeals, 2007) decide only whether a non-dominant interexchange carrier is subject to the gross receipts assessment. Oncor v. Giovanni Homes (3092268) mentions chapter 16 …
  - Wider search: no further candidate
- **whoMayPayQuarterly** (UT 16.002, UT 16.001, UT 11.004, UT 31.002, UT 51.002): § 16.002(b) lets 'a public utility' pay quarterly. May a retail electric provider or electric cooperative, both assessed under § 16.001(a) but excluded from 'electric utility' by § 31.002(6)(G)-(H), also pay quarterly? May an interexchange carrier that is not a certificated local exchange company, assessed under § 16.001(a) but not a 'dominant carrier' (§ 51.002(2)(B)) and so not a 'public utility' (§ 51.002(8))?
  - Assumed: No for all three: only a public utility as § 11.004 defines it (`s002b`); an entity with kind := .other and interexchangeCarrier := true is assessed but `planAllowed` refuses it the quarterly plan.
  - Search: No opinion decides who may pay quarterly under section 16.002(b). Evercom (2873315/2873316, Austin Court of Appeals, 2007) holds that section 16.001(a) assesses non-dominant interexchange carriers even though they are not public utilities under section 51.002. That is the coverage question, which …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **interestStart** (UT 16.003, UT 1.002, GV 311.014): Under § 16.003(b), once an assessment is delinquent for more than 30 days, does interest run from the due date or only from the 31st day? If the 30th day is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) carry it to the next business day?
  - Assumed: Only from the 31st day, for daysLate - 30 days (`s003b`), not from the due date (`s003bFromDue`); the 30th day is not carried forward.
  - Search: No Texas opinion in the CourtListener slice cites section 16.003. A grep of the opinions directory found nothing on when section 16.003(b) interest starts to run.
  - Wider search: 4 more candidates, read in excerpts, none found to decide it
- **quarterlyAmounts** (UT 16.002, UT 16.003): § 16.002(b) allows 'quarterly payments' but does not say how much each must be, nor whether § 16.003 reckons the fee and interest on each late installment separately.
  - Assumed: One fourth each, rounded down, with the remainder in the May payment (`installment`); the fee and interest run on each late installment (`owedOnPlan`).
  - Search: The only candidate, opinion 2862007 (Austin Court of Appeals, 1999, no reporter citation), cites section 16.002 only to say the assessment is due August 15, as background for a limitations analysis. It says nothing about the size of quarterly installments or how the fee and interest apply to late …
  - Wider search: no further candidate
- **interestMethod** (UT 16.003): § 16.003(b) gives 'an annual rate of 12 percent'. Is that simple interest, and on what day count?
  - Assumed: Simple interest on a 365-day year (`interestOn`).
  - Search: No Texas opinion in the CourtListener slice cites section 16.003. Nothing in the directory addresses whether the 12 percent annual rate is simple or compound interest, or what day count it uses.
  - Wider search: no further candidate

</details>

<details><summary><b>UT.UtilityPenaltyCaps</b> (11) — <code>TxLaw/Rules/UT/UtilityPenaltyCaps.lean</code></summary>

- **dLimitScope** (UT 15.023): Does the $5,000 limit for violations outside the highest class in § 15.023(d) also bind the $1,000,000 caps of (b-1) and (b-2), which are 'notwithstanding Subsection (b)' only, and is the $5,000 measured per violation (each day where the text makes each day a separate violation)?
  - Assumed: Yes to both: (d) applies to (b), (b-1) and (b-2), per violation (`d`, `perViolationMax`).
  - Search: The only candidates are TXU Generation v. PUC (3d COA 2005, opinions 2870021/2870023) and In re Oncor / In re CenterPoint (Tex. 2021). Each cites § 15.023 only in passing, to say what remedies PURA authorizes or that the PUC can impose administrative penalties. None addresses § 15.023(d) or how it …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **b2PerDay** (UT 15.023): Section 15.023(b-2) omits the sentence in (b) and (b-1) that each day a violation continues or occurs is a separate violation. Is each day of a continuing § 39.360 failure a separate violation for the $1 million cap?
  - Assumed: Yes: `exposure` counts (b-2) violations per day (`DayReading.perDay`).
  - Search: The only candidates are In re Oncor, In re CenterPoint (Tex. 2021) and TXU Generation (3d COA 2005). They cite § 15.023 generally. None addresses (b-2) or § 39.360, or whether each day is a separate violation.
  - Wider search: no further candidate
- **designChangeBeforeReview** (UT 15.023): Under § 15.023(f) a voluntary mitigation plan must be reviewed 'not later than the 90th day after the implementation date of a wholesale market design change'. Does a review held on or after a design change's implementation date but within those 90 days satisfy that requirement for the change?
  - Assumed: Yes: a change implemented on or before the last review is answered by that review (`fReviewDue`).
  - Search: The candidates (In re Oncor, In re CenterPoint, TXU Generation) cite § 15.023 generally. No opinion addresses the review deadline for voluntary mitigation plans in § 15.023(f).
  - Wider search: no further candidate
- **payPhonePerDay** (UT 15.028): Section 15.028(c) makes each day a separate violation only for 'a public utility or affiliate'. Is each day of a customer-owned pay telephone service provider's continuing conduct also a separate violation under § 15.028(b)?
  - Assumed: Yes: `combinedMax` counts a provider's violations per day (`civilViolations .perDay`).
  - Search: The packet lists no candidate opinions. No opinion on disk construes § 15.028(c) or the per-day counting for pay telephone providers.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **payPhoneOwnGround** (UT 55.178, UT 15.028): Is § 55.178(c) ('A provider that violates this section ... is subject to a civil penalty as provided by Section 15.028 unless' it cures within 14 days) its own ground of civil liability without the knowledge element of § 15.028(a), or does it only add a cure to § 15.028(a)?
  - Assumed: Its own ground, with no knowledge element (`PayPhoneReading.ownGround`, used by `combinedMax`).
  - Search: The packet lists no candidate opinions, and no opinion on disk cites Util. Code § 55.178.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **noNoticeNoPenalty** (UT 55.178, UT 15.028): Under § 55.178(c) a provider may avoid the civil penalty by correcting not later than the 14th day after it receives written notice of the violation. Is a provider that has received no written notice, and has not yet corrected, subject to a penalty?
  - Assumed: No: the time to cure has not begun (`cureOpen`). The other reading is that it is subject at once, defeasibly, until it corrects in time.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **disgorgementWithoutPenalty** (UT 15.023, UT 15.024): Section 15.023(e) requires disgorgement for a § 39.157 violation 'in addition to the assessment of a penalty'. Must the commission order disgorgement when it finds a § 39.157 violation but assesses no penalty?
  - Assumed: Yes: the duty attaches whenever a § 39.157 violation is found (`e`, `minDisgorgement`), since § 15.024(f) speaks of 'a penalty or disgorgement order'.
  - Search: In re Oncor (Tex. 2021, opinion 4698905, n.48) only lists disgorgement under § 15.023(e) among the Commission's powers, in a footnote. No court decides whether disgorgement is required when no penalty is assessed.
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **reviewDueOnAWeekend** (UT 15.023, UT 1.002, GV 311.014): Section 15.023(f) requires a voluntary mitigation plan to be reviewed 'at least once every two years' and by the 90th day after a design change. If the last day is a weekend or holiday, does Gov't Code § 311.014(b) allow the review on the next business day?
  - Assumed: Yes for both limits (`fReviewDue`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **knowinglyScope** (UT 15.028): In § 15.028(a), does 'knowingly' modify only 'violates this title', or also 'fails to perform a duty imposed on it' and 'fails or refuses to obey an order ...'?
  - Assumed: Only 'violates this title' (`KnowinglyReading.firstVerbOnly`, used by `combinedMax`).
  - Search: The packet lists no candidate opinions. A grep of all 3,103 opinions finds § 15.028 cited only in TXU Generation (3d COA 2005), as a remedy citation that does not construe 'knowingly'.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **b1ReachesRules** (UT 15.023, UT 35.0021, UT 38.075): Is a violation of a commission rule adopted under § 35.0021 or § 38.075 'a violation of ... a provision of Section 35.0021 or 38.075' under § 15.023(b-1), so that the $1,000,000 cap applies rather than the $25,000 cap of (b)?
  - Assumed: Yes: `exposure` uses `WeatherReading.includesRules`.
  - Search: The candidates (ERCOT v. Panda 2023, Aspire Power Ventures 2024, In re Luminant 2023, In re Oncor, In re CenterPoint, TXU Generation 2005) cite §§ 35.0021 and 38.075 only as S.B. 3 codifications or as a source of PUC duties. No opinion construes the § 15.023(b-1) cap or decides whether it reaches …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **electricCooperativeIsPerson** (UT 15.035, UT 11.003, UT 15.023): Section 11.003(14) says a 'person' does not include an electric cooperative; § 15.035(3) says that for administrative penalties 'person' includes one. Is an electric cooperative a 'person' who may be penalized under § 15.023(a)?
  - Assumed: Yes: § 15.035, the specific and later provision, prevails (`isPerson`); an entity neither section names is treated as not shown to be a person.
  - Search: No opinion on disk cites Util. Code § 15.035 or decides whether an electric cooperative may get an administrative penalty. The candidates (Chaparral, In re Oncor, In re CenterPoint 2021, City of Dallas 2014, CPS Energy 2017, Giovanni Homes 2025 and others) quote § 11.003(14)'s definition of …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it

</details>

<details><summary><b>WA.CleanAirActOffenses</b> (2) — <code>TxLaw/Rules/WA/CleanAirActOffenses.lean</code></summary>

- **burning7188** (WA 7.187, WA 7.188): Does § 7.188 double the maximum punishment of an outdoor-burning conviction graded under § 7.187(b), when the defendant was previously convicted of the same offense? For: § 7.188 covers offenses under the subchapter unless 'the section creating the offense' (§ 7.177(a)(5)) specifies otherwise, and it does not; § 7.187(b) overrides only 'Section 7.177(a)(5)', not 'any other law' as § 7.1831(b) does; (b) counts prior violations, § 7.188 a prior conviction. Against: (b) speaks of 'an offense under Section 382.018' and makes it 'punishable as a Class B misdemeanor' (or C or A), whose range Penal …
  - Assumed: No, against the more literal reading of § 7.188: § 7.187(b) alone sets the punishment (`burningMaxFine`, not `burningMaxFineDoubled`).
  - Search: No opinion on disk decides whether § 7.188 doubles the punishment for an outdoor-burning conviction graded under § 7.187(b). Ford v. State, 313 S.W.3d 434 (Tex. App.—Waco 2010) (1890247/3101444) and Reinke v. State, 348 S.W.3d 373 (Tex. App.—Austin 2011) (2542211/2953740/2953741) only quote § 7.188 …
  - Wider search: no further candidate
- **burningOverlap** (WA 7.187): A second or subsequent outdoor-burning violation involves both a § 7.187(b)(1) substance and a (b)(2)(A)(ii) substance, and no prior violation involved either. (b)(2)(B) makes it Class B and (b)(3)(A) Class A. Which governs?
  - Assumed: Class A under (b)(3)(A) (`burningGrade` takes the higher grade).
  - Search: No opinion on disk decides how to grade a repeat burning that involves both a (b)(1) substance and a (b)(2)(A)(ii) substance after clean priors (whether (b)(2)(B) or (b)(3)(A) governs). Blankenship v. State (Tex. App.—Fort Worth 2022) (6500629/8483494) is the only opinion that construes § 7.187(b). …
  - Wider search: no further candidate

</details>

<details><summary><b>WA.DisposalWellPenalties</b> (2) — <code>TxLaw/Rules/WA/DisposalWellPenalties.lean</code></summary>

- **perDayAndPerAct** (WA 27.101): Under § 27.101(a), is the $5,000 cap 'for each day of noncompliance and for each act of noncompliance' applied once for each act on each day, or once for each day plus once for each act?
  - Assumed: Once for each act on each day: $5,000 × acts × days (`max101`).
  - Search: No opinion decides how § 27.101(a)'s cap of $5,000 'for each day of noncompliance and for each act of noncompliance' is counted. In State v. Malone Service Co., 829 S.W.2d 763 (Tex. 1992) (opinions 1576005 and 9654927), the court only describes the jury giving $5,000 for each of 418 occasions of …
  - Wider search: no further candidate
- **scopeOf27_1011** (WA 27.1011, WA 27.101, WA 27.102, WA 27.105, WA 27.1013): Does § 27.1011(a), which lets the railroad commission assess a penalty for violating 'the provisions of this chapter or a rule, order, license, permit, or certificate issued under this chapter', reach violations under the jurisdiction of the Texas Commission on Environmental Quality, which § 27.101(a) makes enforceable under Chapter 7? Context for the narrower reading: §§ 27.101(a), 27.102(a)-(b) and 27.105(a) each split enforcement by jurisdiction and send the commission's violations to Chapter 7, and § 27.1013(a) speaks of 'the permittee'.
  - Assumed: Yes, read as written (`a1011`), not limited to the railroad commission's jurisdiction (`a1011RailroadOnly`).
  - Search: No opinion decides whether § 27.1011(a) reaches violations under TCEQ jurisdiction. No opinion on disk cites § 27.1011 at all; the grep matched none. Texas Ass'n of Business v. Texas Air Control Bd., 852 S.W.2d 440 (Tex. 1993) (1515115, 9645242), and the two Bunker v. Strandhagen entries (4040778, …
  - Wider search: no further candidate

</details>

<details><summary><b>WA.GroundwaterPermitFinality</b> (2) — <code>TxLaw/Rules/WA/GroundwaterPermitFinality.lean</code></summary>

- **secondRequestForRehearing** (WA 36.412, WA 36.413): Is a written decision rendered after rehearing final when rendered, under § 36.413(a)(2)(B), or must a party file a further request for rehearing before suing?
  - Assumed: Final when rendered (`finalOn` takes `renderedAfterRehearing`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Lost Pines GCD v. LCRA involves a second motion for rehearing but is a memorandum opinion decided on a different ground (APA deadline, bound by End Op).
- **boardTimeExtended** (WA 36.412, GV 311.014): When the board's time to grant or deny a request for rehearing ('before the 91st day' after submission) ends on a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) give the board through the next business day, so that the denial by operation of law, and finality, come later?
  - Assumed: Yes: § 311.014(b) speaks of 'the last day of any period' (`actionInTime`, `denialByLawDay`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 8 more candidates, a lead not recorded: Pecos County v. Fort Stockton Holdings (El Paso 2014) holds Gov't Code § 311.014 applies to the 60-day filing deadline of § 36.413(b); it does not decide whether the board's own 91-day period is extended.

</details>

<details><summary><b>WA.IrrigationAssessmentCollectionTemplate</b> (8) — <code>TxLaw/Rules/WA/IrrigationAssessmentCollectionTemplate.lean</code></summary>

- **notPaidByFirstDay** (WA 51.313, WA 51.310, WA 55.363, WA 58.313): Under § 51.313(a), is an assessment paid on the first day of the month following the due date paid "by" that day, or is it already delinquent on that day?
  - Assumed: Delinquent on the first day itself, agreeing with § 51.310 (`S313.aDelinquent`; the other reading is `S313.aDelinquentInclusive`).
  - Search: The only candidate is Herrera v. Mata (Tex. App.—Corpus Christi 2023, opinion 9388941). It is a published court of appeals opinion, but it decides only whether ultra vires claims about notice under § 58.306 survive a plea to the jurisdiction. It quotes § 58.313(a) but never says whether a payment …
  - Wider search: no further candidate
- **paidOnRemovalDay** (WA 51.307, WA 55.356, WA 58.307): Under § 51.307(b), is payment made on the same day the crop is removed from the county made "before the crop is removed"?
  - Assumed: Yes: a payment on the day of removal counts as before it (`S307.bTimely`, `S307.bTimelyOn`).
  - Search: The packet finds no Texas opinion in the corpus that cites §§ 51.307, 55.356 or 58.307. A grep of the opinions directory found none either.
  - Wider search: no further candidate
- **feeBaseDay** (WA 51.313, WA 55.363, WA 58.313): The § 51.313(b) fee is 15 percent "on the unpaid assessment, penalty, and interest", and interest keeps running: is that base measured on the day suit is filed (or the attorney takes the claim), or on the day of payment or judgment?
  - Assumed: On the same day as the amount owed is measured (`owed`); the suit-day reading is `owedFeeFixedAtSuit`.
  - Search: Herrera (9388941) is the only candidate. It quotes the § 58.313(b) collection fee clause and holds only that a failure to give notice pleads an ultra vires claim. It does not say on which day the fee's base is measured.
  - Wider search: no further candidate
- **specialNoticeSameDay** (WA 51.306, WA 55.355, WA 58.306, GV 311.014): Is notice of a special assessment given on the day of the levy itself given "within 10 days after the assessment is levied" under § 51.306(c)?
  - Assumed: Yes: any day from the levy through the 10th day after counts (`S306.c`).
  - Search: The candidates (Nesbit, Ex parte Reynoso, Garza v. TABC, Vieira, Reme, Edwards Aquifer Auth. v. Chemical Lime, Dorchester v. Hunt, Arias v. Brookstone) cite Gov't Code § 311.014 for general time-counting rules. None construes § 51.306(c), § 55.355 or § 58.306. Arias v. Brookstone (Houston [1st …
  - Wider search: 1 more candidates, read in excerpts, none found to decide it
- **lienCoversPenalty** (WA 51.309, WA 51.313, WA 55.359, WA 58.309): Does the § 51.309(a) crop lien, which secures "an assessment ..., interest, and collection or attorney's fees", also secure the § 51.313(a) penalty "added to the amount due"?
  - Assumed: No: the penalty is outside the listed items, while the fee keeps its § 51.313(b) base including the penalty (`lienPenaltyOut`; the other reading is `lienPenaltyIn`).
  - Search: The packet finds no Texas opinion in the corpus that cites §§ 51.309, 55.359 or 58.309. A grep of the opinions directory found none either.
  - Wider search: no further candidate
- **interestMethod** (WA 51.313, WA 55.363, WA 58.313): § 51.313(a)'s interest "at the rate of 15 percent a year": simple or compound, on what base (the assessment alone, or also the penalty), on what day-count, and how rounded?
  - Assumed: Simple interest on the unpaid assessment only, whole days over a 365-day year, rounded down to the cent (`S313.aInterest`).
  - Search: Herrera (9388941) is the only candidate. It quotes the 15 percent a year interest clause of § 58.313(a) as background. It says nothing about simple versus compound interest, the base, the day-count or rounding.
  - Wider search: no further candidate
- **lienForServiceCharges** (WA 51.309, WA 51.302, WA 55.359, WA 55.358, WA 58.309, WA 58.302): § 51.309(a)'s crop lien secures an assessment "under Section 51.305(a)", but § 51.302(d) speaks of that lien "for the service furnished to the person". Does the lien also secure a water-use charge not imposed under § 51.305(a)?
  - Assumed: No: § 51.309(a) names only § 51.305(a) assessments, and § 51.302(d) only says a contract does not waive the lien (`lienPenaltyOut`, `lienPenaltyIn`).
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: no further candidate
- **penaltyAboveCap** (WA 51.313, WA 55.363, WA 58.313): If a district sets the § 51.313(a) penalty above the "up to 15 percent" the text allows, is the penalty void, or collectible up to 15 percent?
  - Assumed: Collectible up to 15 percent: the rate is read down to the cap (`S313.aPenalty`).
  - Search: Herrera (9388941) is the only candidate. It does not discuss the penalty of up to 15 percent, or a penalty set above it. No other opinion on disk addresses this.
  - Wider search: no further candidate

</details>

<details><summary><b>WA.WaterRightNonuseCancellation</b> (9) — <code>TxLaw/Rules/WA/WaterRightNonuseCancellation.lean</code></summary>

- **diligenceStandards** (WA 11.146): Do § 11.146(b) "work diligently" and § 11.146(f) "prosecuted ... with all reasonable diligence" set the same standard of diligence?
  - Assumed: Yes: one fact, `Permit.diligent`, serves both (`S146.b`, `S146.f`).
  - Search: No opinion compares § 11.146(b) 'diligently' with § 11.146(f) 'all reasonable diligence.' The only hits are the Ware briefs (statute printouts, not an opinion), the LCRA (1982) majority and dissent, which discuss § 11.146(e) and unappropriated water, and Brazos River Auth. (2021), which mentions § …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **wholeRightExemptions** (WA 11.173): Do § 11.173(b)(2), (b)(3) and (b)(4) exempt the whole permit, certified filing or certificate, or only a portion of it (for (b)(2), the portion used under the regional-plan recommendation)?
  - Assumed: The whole right (`S173.wholeExempt`).
  - Search: No opinion decides whether § 11.173(b)(2)–(4) exempt the whole right or only a portion. The Brazos River Auth. majority (op. 4701230) quotes § 11.173(b)(4) when discussing property interests but does not decide its scope. The Brazos passage on § 11.173(b) generally is from Justice Goodwin's dissent …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **nonuseMeasure** (WA 11.173): Under § 11.173(a), is the part of the water "not ... put to beneficial use at any time during the 10-year period" the authorized amount less the most used in any one year of the period?
  - Assumed: Yes: `S173.nonuse` is the authorized amount less the peak yearly use in the window.
  - Search: No opinion says how to measure the nonuse under § 11.173(a). LCRA (1982) paraphrases the statute: if some water was used, the right 'is subject to cancellation to the extent of his non-use.' That is a description, not a holding on peak-year use. The Brazos River Auth. passage (op. 4701229) is from …
  - Wider search: 7 more candidates, read in excerpts, none found to decide it
- **exemptionsReach177** (WA 11.173, WA 11.177): Do the § 11.173(b) exemptions limit the commission's duty under § 11.177(a) to "cancel ... to the extent that it finds" the matters listed in § 11.177(a)(1) and (2)?
  - Assumed: Yes: `s177a` cancels only `S173.cancellable`, which applies § 11.173(b).
  - Search: No opinion decides whether the § 11.173(b) exemptions limit § 11.177(a). The only hit is the Brazos River Auth. dissent (op. 4701229), which mentions § 11.177(a) in passing, says the City 'may be correct,' and does not decide anything. The Ware hits are statute printouts in a party brief.
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **justificationWithoutDiligence** (WA 11.177): Under § 11.177(a)(2), must the commission cancel for nonuse when the holder "has not used reasonable diligence" but the nonuse is justified, given the words "or is otherwise unjustified in the nonuse"?
  - Assumed: Yes: either part meets the finding (`s177a2`), so only a holder who was both diligent and justified is safe.
  - Search: no Texas opinion in the slice cites these sections
  - Wider search: 2 more candidates, read in excerpts, none found to decide it
- **startOnDeadlineDay** (WA 11.146, WA 11.145): Under § 11.146(a), is construction begun on the last day of the time specified in § 11.145 begun "within the time"?
  - Assumed: Yes: only a start after the last day is late (`S146.a`, `S146.f`).
  - Search: No opinion decides whether a start on the last day counts as 'within the time.' Brazos River Auth. v. City of Houston (op. 4701230, Tex. App.—Austin 2021) only describes § 11.145/§ 11.146 in general terms ('authorizes cancellation of a permit if the permittee fails to begin construction on time') …
  - Wider search: 8 more candidates, read in excerpts, none found to decide it
- **youngRight** (WA 11.172, WA 11.173): Can a right held for less than ten years before the proceedings be cancelled under § 11.173(a) for nonuse since it was granted, or does "10 years nonuse" (§ 11.172, § 11.173(a)) require a full ten years?
  - Assumed: A full ten years is required (`S173.a`), not `S173.aLiteral`.
  - Search: No opinion decides whether a right held for less than ten years can be cancelled. The Brazos River Auth. passage that quotes '10 years nonuse' is from a dissent (op. 4701229). LCRA (1982) and the Ware briefs only paraphrase §§ 11.172–11.173. Texas Water Rights Comm'n v. Wright (464 S.W.2d 642) and …
  - Wider search: 3 more candidates, read in excerpts, none found to decide it
- **fLimitsCancellationUnderB** (WA 11.146): Does § 11.146(f)'s bar on construing the code to authorize "the forfeiture of any rights" protect a permittee who began in time and prosecutes with reasonable diligence from cancellation under § 11.146(b) for failing to work continuously?
  - Assumed: Yes: (b) cancellation is a forfeiture, so (f) governs where both apply (`S146.subject`), not `S146.subjectAlt`.
  - Search: No opinion decides whether § 11.146(f) limits cancellation under (b). LCRA v. TDWR (638 S.W.2d 557) says only that the § 11.146 cancellation applies 'on the narrow ground that a permit holder has failed timely to commence and pursue construction.' That is a general description, not a ruling on (b) …
  - Wider search: 5 more candidates, read in excerpts, none found to decide it
- **noticeShould** (WA 11.146): Is § 11.146(c)'s "should give ... 30 days notice" a requirement for a valid forfeiture, and does it mean at least 30 days between notice and hearing?
  - Assumed: Yes to both: `S146.c` requires notice at least 30 days before the hearing, and `S146.mayForfeit` requires `S146.c`.
  - Search: No opinion addresses § 11.146(c)'s 'should give ... 30 days notice.' The candidates (LCRA 1982 majority and dissent, the Ware briefs, Brazos River Auth. 2021) do not discuss § 11.146(c) at all.
  - Wider search: no further candidate

</details>

Houston ordinance blocks: 464 open questions in 121 blocks (`TxLaw/Rules/Houston/`); list them with `grep -rn "theorem .*: Settled" TxLaw/Rules/Houston`.

### 1.6 Smaller interpretive choices

1,108 comments in the state-law blocks mark a reading as "**A choice**" without making it an open question: a boundary day counted or not, a rounding, which of two overlapping provisions applies. Full list: `results/choices.csv` (file, line, text). By block, most first:

| Block | Choices |
|---|---|
| `TxLaw/Rules/BC/DtpaDamagesAndNotice.lean` | 22 |
| `TxLaw/Rules/AL/AlcoholHoursOfSale.lean` | 17 |
| `TxLaw/Rules/ES/SmallEstateAffidavit.lean` | 16 |
| `TxLaw/Rules/FA/ProtectiveOrderDuration.lean` | 14 |
| `TxLaw/Rules/IN/PreferredProviderPromptPay.lean` | 14 |
| `TxLaw/Rules/BC/SalesDepositAndLimitations.lean` | 13 |
| `TxLaw/Rules/LA/WorkersCompIncomeBenefits.lean` | 13 |
| `TxLaw/Rules/NR/OilGasProceedsTiming.lean` | 13 |
| `TxLaw/Rules/CN/LegislativeVoteThresholds.lean` | 12 |
| `TxLaw/Rules/ED/ClassSizeAndOperatingMinutes.lean` | 12 |
| `TxLaw/Rules/ES/IntestateShares.lean` | 12 |
| `TxLaw/Rules/FA/StandardPossessionSchedule.lean` | 12 |
| `TxLaw/Rules/PR/PersonalPropertyExemption.lean` | 12 |
| `TxLaw/Rules/HS/AdministrativePenaltyResponseTemplate.lean` | 11 |
| `TxLaw/Rules/IN/ResidentialPropertyClaimAttorneyFees.lean` | 11 |
| `TxLaw/Rules/LA/PaydayLawDeadlines.lean` | 11 |
| `TxLaw/Rules/PR/HomesteadSize.lean` | 11 |
| `TxLaw/Rules/UT/GasUtilityTaxPenalties.lean` | 11 |
| `TxLaw/Rules/FI/ConsumerLoanRateBrackets.lean` | 10 |
| `TxLaw/Rules/GV/PromptPaymentAct.lean` | 10 |
| `TxLaw/Rules/LA/UnemploymentBenefitAmount.lean` | 10 |
| `TxLaw/Rules/PR/RepairAndDeductRemedies.lean` | 10 |
| `TxLaw/Rules/SD/HospitalDistrictTaxRateTemplate.lean` | 10 |
| `TxLaw/Rules/TN/PrimaFacieSpeedLimits.lean` | 10 |
| `TxLaw/Rules/AG/InspectionFeeLatePenalties.lean` | 9 |

(201 blocks in all.)

### 1.7 Defects in the statutes themselves

Found in the official text by the reference checks; a lawyer confirms, the Legislature fixes.

- 19 tagged references that name no section or chapter (kernel-proved): `results/dangling-refs.csv`
- 6 links whose words name one code and whose target is another: `results/link-word-mismatch.csv`
- 727 citations in plain words to a section that does not exist: `results/plain-citation-faults.csv`
- 25 references to a subsection the cited section does not have: `results/internal-ref-faults.csv`
- 21 links that name a code but no section: `results/link-defects.csv`
- 19 chapter files sharing a number with another: `results/chapters-sharing-a-number.csv`
- 501 amendments not yet in effect (most on 2027-04-01): `results/future-effective.csv`
- 243 section labels that occur twice in one code: the text says which version each is 123, no note in the text 68, in another chapter of the same number 52. `results/duplicate-sections.csv`
- Conflicts the kernel proved inside single sections (two grades for one theft, increases that may or may not stack, gaps between "less than" and "more than"): search the blocks for theorems named `*_differ`, `*_gap`, `*_two_grades`, or see the tables in the README.

## 2. Sources missing or incomplete

- **Texas Administrative Code**: 13,384 rules in 466 of 1,467 chapters are on disk (`data/derived/text/TAC-<title>.jsonl`), 9,866 of them from Cornell LII's copy, which is not official and can trail the Secretary of State. The other chapters are not fetched: `tools/fetch_tac_lii.py` takes one page every 10 seconds (LII's `Crawl-delay`), and the Secretary of State sends one chapter per emailed request. Agency rules are not formalized.
- **Session laws**: 12,982 of 12,985 documents linked from source notes are on disk (`data/raw/session-laws/`); the other 3 links are wrong in the statute HTML and the bills the notes name are on disk. `tools/session_laws.py` parses them (141,161 dated records for 94,354 sections; 172 directives not understood), answers what a section said on a day, and `tools/case.py` quotes that for stale claims. Of 81,600 sections, the newest parsed act matches today's text exactly for 96.8%; the rest (`results/session-laws/summary.json`) are not all explained. Still missing: the bills of acts that source notes cite only by session and chapter, with no link (mostly older acts), so the text before them often cannot be given; dated Lean rules are still written by hand.
- **Court rules**: 1,073 rules in 10 sets, split by `tools/court_rules.py` and held as data with their cross-references checked (`TxLaw/CourtRulesData/`). 6 citations of statutes and 14 citations of rules name nothing: stale citations, misprints, history and defects in the rules' own words, each explained in `results/court-rules.json`. 17 blocks (`TxLaw/Rules/Court/`) read 71 rules and formalize their deadlines and other computable parts; **no block reads the other 1,002**, and there is none for the rules of professional or judicial conduct.
- **Case law**: the slice is CourtListener's (691,439 Texas opinions; Harvard's Caselaw Access Project is excluded by its robots.txt). The wider search of 2026-12-23 ranked every citing opinion, not only the best 15. Of the 1,644 questions still open, 926 have new candidates, all read only in short excerpts (217 of them only the top 3); 482 have none beyond those first read; no opinion was found for 68 by citation, earlier article number or phrase; 236 were added after the search and are not searched.
- **Outside entities**: 10,040 places name one of 66 stub entities. Each stub now has a meaning cited to provisions on disk (`TxLaw/Entities/Meanings.lean`), but not every place is defined by it: 6,752 name something Texas law creates or recognizes (the Governor, the courts, the houses, the State, Houston, Harris County); 45 are reached by a provision that defines the words; **3,131 name something outside Texas law that it only classifies** (the federal government and federal law, other states, Mexico, any neighboring state), whose own content is not here; and 112 use the words for something else (the U.S. Supreme Court, another state's governor or, in a compact, each party state's; Colorado County), which has no meaning recorded. Which case a mention falls in is decided by patterns in `tools/entities.py`, not proved, and has not been read place by place. The Administrative Code is not scanned (`results/entities/refs.csv`, `counts.json`, `coverage.json`).
- **Counties and cities**: 19 of 1,478 Texas counties and incorporated places are in Lean (Angus, Arlington, Blue Ridge, Combine, Cooper, Dallas County, Frost, Ganado, Gholson, Harris County, Hillcrest Village, Houston, Kingsville, Lake Tanglewood, Lexington, Mountain City, Palisades, Sabinal, Travis County); 665 have no recorded source yet. 566 of the located codes are with publishers that close their sites to Claude (Municode, American Legal, eCode360, Code Publishing, and Franklin Legal, whose address now redirects to General Code), so people save them in a browser (`local/README.md`, `local/jurisdictions.csv`). What an automated pass over the jurisdictions' own websites found, and which sites refused it, is in `results/local/website-pass.csv`.

## 3. Work to do

### 3.1 Dated rules

1415 of 3638 case claims are stale: the case is governed by an older text and the block models only today's. A dated version of the block (written from the enrolled bill that changed it, as `TxLaw/Rules/Theft.lean` § 4 does) turns them into tests. Blocks by the number of cases waiting:

| Block | Cases |
|---|---|
| CR.JuryChargeAndPunishment | 105 |
| CR.StatementsAndSuppression | 54 |
| PE.RepeatFelonyOffenders | 45 |
| CR.AppealsArrestAndStrikes | 41 |
| CR.CriminalLimitations | 33 |
| PE.CulpabilityAndParties | 31 |
| CP.CommonClaims | 29 |
| CP.AppellateJurisdiction | 21 |
| CR.PleasAndWaivers | 18 |
| Theft | 17 |
| PE.SexualOffenses | 15 |
| CR.HabeasCorpus | 13 |
| CP.CivilLimitations | 11 |
| HS.ControlledSubstancePossession | 10 |
| GV.ComputationOfTime | 8 |
| CP.ExemplaryDamagesCap | 7 |
| CR.DnaTesting | 7 |
| CP.ProportionateResponsibility | 6 |
| PE.AssaultGrading | 6 |
| CR.JurySizeAndPeremptoryChallenges | 6 |
| PE.EvadingArrest | 6 |
| BC.DtpaDamagesAndNotice | 5 |
| LA.EmploymentDiscriminationRemedies | 4 |
| AL.FurnishingAlcoholAndDramShop | 4 |
| CP.TcpaMotionTimeline | 4 |
| PE.CriminalMischief | 4 |
| PE.RobberyAndBurglary | 4 |
| CR.CommunitySupervisionPeriods | 4 |
| IN.InsurancePromptPayment | 3 |
| PE.SelfDefense | 3 |
| CR.ReleaseBecauseOfDelay | 3 |
| PE.UnlawfulCarryingWeapons | 3 |
| PE.IdentityAndCardFraud | 3 |
| CP.AgeVerification | 2 |
| BC.GeneticTesting | 2 |
| GV.JuryServiceQualificationsAndPay | 2 |
| CP.AdversePossessionPeriods | 2 |
| GV.HandgunLicenseEligibility | 2 |
| BC.TelephoneSolicitation | 2 |
| GV.PublicInformationDeadlines | 2 |
| GV.PersonalInformationExceptions | 2 |
| EL.MailBallotEligibility | 2 |
| HS.MarihuanaGrading | 2 |
| PE.DwiGrading | 2 |
| HS.ControlledSubstanceDelivery | 2 |
| FI.MoneyServices | 1 |
| PR.HomesteadSize | 1 |
| EL.PrimaryFilingFeeAndPetition | 1 |
| PR.MechanicsLienDeadlines | 1 |
| NR.OilGasProceedsTiming | 1 |
| PR.RepairAndDeductRemedies | 1 |
| FA.ParentagePresumptionAndLimits | 1 |
| CR.ExpunctionWaitingPeriods | 1 |
| CP.TheftLiabilityAct | 1 |
| ES.WillFormalitiesAndProbateDeadline | 1 |
| EL.EarlyVotingPeriod | 1 |
| SD.EminentDomainLetterTemplate | 1 |
| FA.SpousalMaintenance | 1 |
| CN.TaxSaleRedemption | 1 |
| BO.ChargingOrder | 1 |
| FA.JuvenileTransfer | 1 |
| WA.GroundwaterPermitFinality | 1 |
| HS.HeartbeatActLimitations | 1 |
| CP.CertificateOfMerit | 1 |
| LG.PublicPurchasingThresholds | 1 |
| PE.CapitalMurder | 1 |
| AL.AlcoholHoursOfSale | 1 |
| WA.CleanAirActOffenses | 1 |
| PE.TheftOfServiceAndMisapplication | 1 |
| PE.MoneyLaundering | 1 |
| EL.JudicialContributionLimits | 1 |
| EL.AttorneyGeneralProsecution | 1 |
| EL.IllegalVoting | 1 |
| LG.ConsolidatedCourtCosts | 1 |
| CR.CapitalSentencing | 1 |

Claims a dated rule does not reach (no version for the day):

- [tex-2010-bennett-v-reynolds](../cases/tex-2010-bennett-v-reynolds/case.md): Stealing ten or more head of cattle under $100,000: a third-degree felony (§ 31.03(e)(5)(A), as in 2000) (governing date 2000-06-01)
- [texcrimapp-1975-diamond-v-state-2376538](../cases/texcrimapp-1975-diamond-v-state-2376538/case.md): Third degree felony under former § 31.03(d)(4)(C) (governing date 1974-06-01)
- [texcrimapp-1975-nitcholas-v-state-2407693](../cases/texcrimapp-1975-nitcholas-v-state-2407693/case.md): Theft of property worth over $200 and under $10,000 is a third degree felony (dated rule) (governing date 1974-03-09)
- [texcrimapp-1977-tucker-v-state-1794507](../cases/texcrimapp-1977-tucker-v-state-1794507/case.md): Third degree felony theft (governing date 1976-04-10)
- [texcrimapp-1980-koah-v-state-2387962](../cases/texcrimapp-1980-koah-v-state-2387962/case.md): The offense requires intent, knowledge or recklessness (governing date 1973-06-30)
- [texcrimapp-1988-tolbert-v-state-2364092](../cases/texcrimapp-1988-tolbert-v-state-2364092/case.md): Aggravated sexual assault under the text in force at the offense (governing date 1984-01-01)
- [texcrimapp-1994-thomason-v-state](../cases/texcrimapp-1994-thomason-v-state/case.md): Theft of property over $20,000, § 31.03(e)(5)(B), punished under § 12.33: a second-degree felony (dated rule) (governing date 1990-01-09)

### 3.2 Coverage

Share of each code's lines of text cited by a passing rules block (`results/coverage.csv`; an upper bound on what is modelled). Least covered codes, largest first:

| Code | Sections | Covered | Lines covered |
|---|---|---|---|
| SD | 31,729 | 197 | 0.72% |
| GV | 14,748 | 214 | 2.34% |
| HS | 8,549 | 167 | 3.16% |
| IN | 7,832 | 75 | 1.43% |
| OC | 7,010 | 77 | 3.01% |
| ED | 5,065 | 38 | 1.54% |
| HR | 1,623 | 20 | 3.2% |
| AG | 2,158 | 40 | 3.13% |
| NR | 2,297 | 47 | 4.07% |
| CV | 267 | 7 | 0.44% |
| I1 | 53 | 0 | 0.0% |
| WL | 69 | 0 | 0.0% |

### 3.3 Other

- Apply the court readings in § 1.2 to their blocks, with a `Ruling` each.
- Read the case-law candidates the wider search found and nobody has read (`results/caselaw-wide.json`, `results/caselaw-reading/`).
- Court rules: formalize the deadlines in the rules no block in `TxLaw/Rules/Court/` reads (§ 2), such as those of the ancillary writs and of execution.
- Session laws: map the acts that source notes cite only by chapter number to their bills, so the dated lookup (`tools/session_laws.py . text`) can answer for them, and read the unexplained mismatches (§ 2).
- Keep `tools/check_rules.py` green: 415 of 415 rules files pass now.

