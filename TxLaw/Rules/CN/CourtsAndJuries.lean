import TxLaw.Rules.Core
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
import TxLaw.Rules.CR.PleasAndWaivers

/-!
# Texas Constitution art. V §§ 8, 12, 13, 17: district and county courts, charges, juries

Written from the official text as downloaded, with Note 3 of the appendix of
temporary provisions.

**Modelled.**
* § 8: the district court's residual jurisdiction and its exception, the writ
  power, and appellate jurisdiction and supervisory control over the
  commissioners court;
* § 12(a): judges as conservators of the peace; § 12(b): what an indictment and
  an information are, and what presentment does;
* § 13: the size of grand and petit juries, the grand jury's quorum, civil
  verdicts by nine, signatures, verdicts by the remainder of a jury, and the
  Legislature's power to change the less-than-whole rule;
* § 17: county court terms, how prosecutions are commenced, grand juries and
  misdemeanor indictments, what happens when one is quashed, and county court
  juries, demand and fee;
* Appendix Note 3(b)–(c), the transition provision of the 2001 amendments named
  in the notes to §§ 13 and 17.

Set beside them, where an answer turns on it: art. V § 19 (justice courts'
exclusive civil jurisdiction), Gov't Code §§ 24.007(b), 26.042(a), 27.031(a)
and 62.201, Code of Criminal Procedure arts. 4.05, 4.07, 20A.301, 20A.303, 21.22 and
28.04, and Tex. R. Civ. P. 292(a) (court rules are not in the citation corpus, so
it is not in `cites`). Art. 33.01 and the art. 1.14(b) view of a charging instrument are
taken from `CR.JurySizeAndPeremptoryChallenges` and `CR.PleasAndWaivers`, and
the theorems show that this file agrees with them.

**Versions.** The definitions read the current text. The notes give: § 8 last
amended November 5, 1985; § 12 November 5, 1985; § 13 September 13, 2003; § 17
November 6, 2001. Earlier texts are **not** modelled. In particular § 13 as
quoted in an opinion filed in Hatch v. State (1997), before the 2003 amendment,
had no six-person petit jury and let nine jurors return a verdict in a
misdemeanor trial in district court as well as in a civil one. Opinions on
jurisdiction decided before the 1985 amendments read a different § 8 and § 12.

**Not modelled.**
* § 8: which statutes or constitutional provisions confer which jurisdiction
  (a finding, apart from the money claim used as an example); the presumption of
  jurisdiction courts apply; the standard of review of a commissioners court's
  orders; statutory county courts' amount limits (Gov't Code § 25.0003(c)) and
  the other grants in ch. 24–27;
* § 12: what a conservator of the peace may do (the section says nothing); the
  right to a grand jury indictment for a felony (art. I § 10, art. 1.141);
  contents, amendment and sufficiency of instruments, which the section leaves
  to law (see `CR.DiscoveryAndChargingInstruments`);
* § 13: how jurors are chosen, qualified or replaced by alternates; when a juror
  is "disabled from sitting" (a finding); art. 36.29(c), which lets eleven
  return a felony verdict by agreement after the charge is read; unanimity for
  exemplary damages (Civ. Prac. & Rem. Code § 41.003(d));
* § 17: the number of county court terms (art. V § 29 asks at least four a
  year); the amount and date of the jury fee, and a contest of the affidavit,
  which are "prescribed by law" (facts here); juries in statutory county courts.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.CourtsAndJuries

open TxLaw.Rules.CR

/-- The trial courts of art. 33.01: district, county, justice, municipal. -/
abbrev TrialCourt := JurySizeAndPeremptoryChallenges.Court

/-! ## § 8: jurisdiction of district courts -/

/-- "on some other court, tribunal, or administrative body" -/
inductive OtherBody where
  | court | tribunal | administrativeBody
  deriving DecidableEq, Repr

/-- "by this Constitution or other law" -/
inductive Source where
  | thisConstitution | otherLaw
  deriving DecidableEq, Repr

/-- "exclusive, appellate, or original jurisdiction" -/
inductive ConferredKind where
  | exclusive | appellate | original
  deriving DecidableEq, Repr

/-- Jurisdiction of the matter conferred on some body other than the district
court. -/
structure Conferral where
  source : Source
  body : OtherBody
  kind : ConferredKind
  deriving DecidableEq, Repr

/-- Does a conferral take the matter out of the district court? "except in cases
where exclusive, appellate, or original jurisdiction may be conferred ... on
some other court, tribunal, or administrative body". **A choice:** only an
exclusive grant does. An appellate or original grant that is not exclusive is
held alongside the district court (`CaseLaw.concurrentGrantKeepsDistrictCourt`).
The words taken alone would except every such grant (`districtHasLiterally_8`). -/
def displaces (c : Conferral) : Bool := c.kind == .exclusive

/-- § 8, first sentence: "District Court jurisdiction consists of exclusive,
appellate, and original jurisdiction of all actions, proceedings, and remedies,
except in cases where ... jurisdiction may be conferred ... on some other
court, tribunal, or administrative body." `grants` are the conferrals on others
that reach the matter. -/
def districtHas_8 (grants : List Conferral) : Bool := !grants.any displaces

/-- The same sentence with the exception taken at its word: any conferral on
another body, of any of the three kinds, takes the matter away. Not the reading
used; kept to show what it would do (`literal_reading_gives_two_answers`). -/
def districtHasLiterally_8 (grants : List Conferral) : Bool := grants.isEmpty

/-- § 8: "District Court judges shall have the power to issue writs necessary to
enforce their jurisdiction." Whether § 8 itself grants the writ; statutes may
grant others (Gov't Code § 24.011). -/
def writPower_8 (courtHasJurisdiction necessaryToEnforceIt : Bool) : Bool :=
  courtHasJurisdiction && necessaryToEnforceIt

/-- § 8, second paragraph: "The District Court shall have appellate jurisdiction
and general supervisory control over the County Commissioners Court, with such
exceptions and under such regulations as may be prescribed by law." -/
def overCommissionersCourt_8 (exceptedByLaw followsPrescribedRegulations : Bool) : Bool :=
  !exceptedByLaw && followsPrescribedRegulations

/-! ### A claim for money

The example the exception is tested on: a civil claim for money that no special
statute assigns elsewhere. -/

/-- art. V § 19: justice courts have "exclusive jurisdiction in civil matters
where the amount in controversy is two hundred dollars or less". -/
def justiceExclusive_19 (amount : Cents) : Bool := amount ≤ 200_00

/-- The conferrals on lower courts that reach the claim: § 19 up to $200; above
it and to $20,000, the justice court (Gov't Code § 27.031(a)(1)) and the county
court (§ 26.042(a), "concurrent jurisdiction with the justice courts"), neither
to the exclusion of the district court. -/
def moneyGrants (amount : Cents) : List Conferral :=
  if justiceExclusive_19 amount then [⟨.thisConstitution, .court, .exclusive⟩]
  else if amount ≤ 20_000_00 then [⟨.otherLaw, .court, .original⟩]
  else []

/-- Gov't Code § 24.007(b): "A district court has original jurisdiction of a
civil matter in which the amount in controversy is more than $500, exclusive of
interest." (Subsection (a) gives it the jurisdiction of art. V § 8.) -/
def district_24_007b (amount : Cents) : Bool := 500_00 < amount

#guard displaces ⟨.otherLaw, .tribunal, .exclusive⟩ && !displaces ⟨.otherLaw, .court, .original⟩
#guard districtHas_8 [] && !districtHas_8 [⟨.otherLaw, .administrativeBody, .exclusive⟩]
#guard districtHasLiterally_8 [] && !districtHasLiterally_8 [⟨.otherLaw, .court, .original⟩]
#guard districtHas_8 [⟨.otherLaw, .court, .original⟩, ⟨.thisConstitution, .court, .appellate⟩]
#guard !districtHas_8 (moneyGrants 200_00) && districtHas_8 (moneyGrants 200_01)
#guard !district_24_007b 500_00 && district_24_007b 500_01
#guard writPower_8 true true && !writPower_8 true false && !writPower_8 false true
#guard overCommissionersCourt_8 false true && !overCommissionersCourt_8 true true

/-! ## § 12: conservators of the peace; indictments and informations -/

/-- Whose office is asked about. "All judges of courts of this State". -/
inductive Office where
  | judgeOfCourtOfThisState
  /-- a judge of a federal court or of another state's court -/
  | judgeOfOtherCourt
  | notAJudge
  deriving DecidableEq, Repr

/-- § 12(a): "All judges of courts of this State, by virtue of their office, are
conservators of the peace throughout the State." `placeInTexas` is where the
judge is acting; the county or district of the court is not asked. -/
def conservator_12a (office : Office) (placeInTexas : Bool) : Bool :=
  office == .judgeOfCourtOfThisState && placeInTexas

/-- Who presents the instrument. -/
inductive Presenter where
  | grandJury
  | attorneyForState
  | someoneElse
  deriving DecidableEq, Repr

/-- A paper said to charge an offense. -/
structure Instrument where
  /-- "a written instrument" -/
  written : Bool := true
  /-- "presented to a court" -/
  presentedToCourt : Bool := true
  /-- "by a grand jury" or "by an attorney for the State" -/
  presenter : Presenter
  /-- "charging a person" -/
  chargesPerson : Bool := true
  /-- "with the commission of an offense" -/
  chargesOffense : Bool := true
  /-- every element is alleged: the section does not ask -/
  allElementsAlleged : Bool := true
  /-- contents, sufficiency and requisites, which "are as provided by law", are met -/
  meetsStatutoryRequisites : Bool := true
  deriving DecidableEq, Repr

/-- § 12(b): "An indictment is a written instrument presented to a court by a
grand jury charging a person with the commission of an offense." **A choice:**
an instrument that omits an element still charges the offense
(`CaseLaw.presentmentDespiteMissingElement`). -/
def isIndictment (i : Instrument) : Bool :=
  i.written && i.presentedToCourt && i.presenter == .grandJury &&
    i.chargesPerson && i.chargesOffense

/-- § 12(b): "An information is a written instrument presented to a court by an
attorney for the State charging a person with the commission of an offense." -/
def isInformation (i : Instrument) : Bool :=
  i.written && i.presentedToCourt && i.presenter == .attorneyForState &&
    i.chargesPerson && i.chargesOffense

/-- § 12(b): "The presentment of an indictment or information to a court invests
the court with jurisdiction of the cause." **A choice:** only a court that may
have jurisdiction of such an offense is invested; `courtCompetent` is that
finding, from the face of the instrument (`CaseLaw.presentmentNeedsCompetentCourt`).
"The practice and procedures relating to the use of indictments and
informations, including their contents, amendment, sufficiency, and requisites,
are as provided by law", so failing a statutory requisite does not of itself
undo this. -/
def vests_12b (i : Instrument) (courtCompetent : Bool) : Bool :=
  (isIndictment i || isInformation i) && courtCompetent

#guard isIndictment { presenter := .grandJury } && isInformation { presenter := .attorneyForState }
#guard !isIndictment { presenter := .grandJury, written := false }
#guard !isInformation { presenter := .attorneyForState, chargesPerson := false }
#guard !vests_12b { presenter := .someoneElse } true
#guard !vests_12b { presenter := .grandJury, presentedToCourt := false } true
#guard vests_12b { presenter := .grandJury, allElementsAlleged := false } true
#guard !vests_12b { presenter := .grandJury } false
#guard conservator_12a .judgeOfCourtOfThisState true && !conservator_12a .judgeOfOtherCourt true

/-! ## § 13: grand and petit juries in the district courts -/

/-- "Grand ... juries in the District Courts shall be composed of twelve persons". -/
def grandJurySize_13 : Nat := 12

/-- What a district court petit jury is trying. -/
inductive CaseKind where
  | civil
  | criminal (grade : Grade)
  deriving DecidableEq, Repr

/-- "Grand and petit juries in the District Courts shall be composed of twelve
persons, except that petit juries in a criminal case below the grade of felony
shall be composed of six persons". -/
def petitSize_13 : CaseKind → Nat
  | .civil => 12
  | .criminal g => if g.isFelony then 12 else 6

/-- "nine members of a grand jury shall be a quorum to transact business and
present bills." -/
def quorum_13 (present : Nat) : Bool := 9 ≤ present

/-- Code of Criminal Procedure art. 20A.301: "If at least nine grand jurors concur in
finding the bill". The section of the Constitution fixes a quorum, not a vote. -/
def billFound_20A_301 (concurring : Nat) : Bool := 9 ≤ concurring

/-- art. 20A.303: "At least nine grand jurors must be present to deliver the
indictment." -/
def mayDeliver_20A_303 (present : Nat) : Bool := quorum_13 present

/-- Why a juror is no longer sitting. -/
inductive Departure where
  | died
  /-- "be disabled from sitting": the judge's finding -/
  | disabled
  | otherReason
  deriving DecidableEq, Repr

/-- "When, pending the trial of any case, one or more jurors not exceeding
three, may die, or be disabled from sitting, the remainder of the jury shall
have the power to render the verdict". `departed` lists the jurors lost during
the trial; with none lost the whole jury sits. -/
def remainderPower_13 (departed : List Departure) : Bool :=
  departed.length ≤ 3 && departed.all (· != .otherReason)

/-- "In trials of civil cases in the District Courts, nine members of the jury,
concurring, may render a verdict, but when the verdict shall be rendered by less
than the whole number, it shall be signed by every member of the jury
concurring in it." **A choice:** "the whole number" is the twelve the jury was
composed of, so a unanimous remainder of eleven must still sign
(`CaseLaw.wholeNumberIsTwelve`). This is the Constitution's own number, which
the Legislature "may change" (`civilVerdict_292`). -/
def civilVerdict_13 (departed : List Departure) (concurring : Nat) (signedByAllConcurring : Bool) :
    Bool :=
  remainderPower_13 departed && 9 ≤ concurring && concurring ≤ 12 - departed.length &&
    (concurring == 12 || signedByAllConcurring)

/-- A criminal verdict of the jurors sitting. The section gives nine-juror
verdicts to civil cases only, and "the remainder of the jury" renders when
jurors are lost. All who sit must concur: the text does not say so, and a court has
answered it for felonies (`CaseLaw.felonyUnanimity_ruling`; for a misdemeanor
the rule is statutory). Art. 36.29 is the Legislature's own rule for a felony
jury that loses members, with its signatures, and is not modelled here. -/
def criminalVerdict_13 (grade : Grade) (departed : List Departure) (concurring : Nat) : Bool :=
  remainderPower_13 departed && concurring == petitSize_13 (.criminal grade) - departed.length

/-- May the trial go on with the jurors left? By the Constitution's remainder
clause, or by agreement under Gov't Code § 62.201: "the parties may agree to try
a particular case with fewer than 12 jurors." The second rests on the statute
and art. I § 15, not on § 13 (`CaseLaw.twelveByAgreement`). -/
def mayProceed (departed : List Departure) (partiesAgree : Bool) : Bool :=
  remainderPower_13 departed || partiesAgree

/-- The proviso: "the Legislature may change or modify the rule authorizing less
than the whole number of the jury to render a verdict." The change now in force
for civil cases is Tex. R. Civ. P. 292(a): "the concurrence ... of the same ten
or more members of an original jury of twelve", but "where as many as three
jurors die or be disabled from sitting and there are only nine of the jurors
remaining of an original jury of twelve, those remaining may render and return
a verdict"; less than twelve must sign. That the same jurors concur in every
answer is not modelled, and neither is (b), exemplary damages
(`CaseLaw.civilConcurrence`). -/
def civilVerdict_292 (departed : List Departure) (concurring : Nat) (signedByAllConcurring : Bool) :
    Bool :=
  remainderPower_13 departed && concurring ≤ 12 - departed.length &&
    (10 ≤ concurring || (departed.length == 3 && concurring == 9)) &&
    (concurring == 12 || signedByAllConcurring)

#guard petitSize_13 .civil == 12 && petitSize_13 (.criminal .stateJail) == 12
#guard petitSize_13 (.criminal .classA) == 6 && grandJurySize_13 == 12
#guard quorum_13 9 && !quorum_13 8
#guard billFound_20A_301 9 && !billFound_20A_301 8 && mayDeliver_20A_303 9
#guard remainderPower_13 [.died, .disabled, .died]
#guard !remainderPower_13 [.died, .died, .died, .died] && !remainderPower_13 [.otherReason]
#guard civilVerdict_13 [] 9 true && !civilVerdict_13 [] 9 false && !civilVerdict_13 [] 8 true
#guard civilVerdict_13 [] 12 false && !civilVerdict_13 [.died] 11 false
#guard criminalVerdict_13 .third [.disabled] 11 && !criminalVerdict_13 .third [] 11
#guard mayProceed [.otherReason] true && !mayProceed [.otherReason] false
#guard civilVerdict_292 [] 10 true && !civilVerdict_292 [] 9 true
#guard civilVerdict_292 [.died, .died, .died] 9 true && !civilVerdict_292 [.died, .died] 9 true

/-! ## § 17: county court: terms, prosecutions, juries -/

/-- "The County Court shall hold terms as provided by law." The section sets no
term itself; whether a term was held as law provides is the finding. -/
def termValid_17 (heldAsProvidedByLaw : Bool) : Bool := heldAsProvidedByLaw

/-- How a prosecution in county court is said to begin. -/
inductive Route where
  | informationByCountyAttorney
  | informationByOtherStateAttorney
  | affidavit
  | other
  deriving DecidableEq, Repr

/-- "Prosecutions may be commenced in said court by information filed by the
county attorney, or by affidavit, as may be provided by law." Whether this
sentence authorizes the route; it does not forbid others, and § 12(b) speaks of
any "attorney for the State". **A choice:** "as may be provided by law" governs
both routes, not only the affidavit (`CaseLaw.asProvidedByLawScope`). What the
law now provides asks for both papers: "No information shall be presented until
affidavit has been made by some credible person charging the defendant with an
offense" (Code Crim. Proc. art. 21.22). -/
def commencedBy_17 (route : Route) (lawProvides : Bool) : Bool :=
  match route with
  | .informationByCountyAttorney | .affidavit => lawProvides
  | .informationByOtherStateAttorney | .other => false

/-- "Grand juries empaneled in the District Courts shall inquire into
misdemeanors". -/
def grandJuryInquires_17 (grade : Grade) : Bool := grade.isMisdemeanor

/-- "all indictments therefor returned into the District Courts shall forthwith
be certified to the County Courts or other inferior courts, having jurisdiction
to try them for trial". `inferiorCourtMayTry` is whether some inferior court has
that jurisdiction; where none has, nothing is certified. For a misdemeanor
involving official misconduct the statutes do not plainly say: Code Crim. Proc.
art. 4.05 gives the district court jurisdiction without calling it exclusive,
art. 4.07's words reach the county court, and Gov't Code § 26.045(a) only leaves
it out of the county court's exclusive jurisdiction. **A choice:** where an
inferior court may try it, `inferiorCourtMayTry` is true and it is certified
like any other misdemeanor (`CaseLaw.officialMisconductCertified`). -/
def mustCertify_17 (grade : Grade) (inferiorCourtMayTry : Bool) : Bool :=
  grade.isMisdemeanor && inferiorCourtMayTry

/-- The duty was met. "forthwith" is not defined: a finding. -/
def certified_17 (grade : Grade) (inferiorCourtMayTry done forthwith : Bool) : Bool :=
  !mustCertify_17 grade inferiorCourtMayTry || (done && forthwith)

/-- A misdemeanor charge that has been quashed. -/
structure Quashed where
  /-- a grand jury's indictment certified from district court ("such indictment") -/
  certifiedIndictment : Bool
  court : TrialCourt
  probableCauseOfGuilt : Bool
  deriving DecidableEq, Repr

/-- "and if such indictment be quashed in the County, or other inferior court,
the person charged, shall not be discharged if there is probable cause of guilt,
but may be held by such court or magistrate to answer an information or
affidavit." `true`: the person must not be discharged, and may be held. It says
nothing where there is no probable cause, or where an information is quashed. -/
def notDischarged_17 (q : Quashed) : Bool :=
  q.certifiedIndictment && q.court != .district && q.probableCauseOfGuilt

/-- art. 28.04: "If the motion to set aside or the exception to an indictment or
information is sustained, the defendant in a misdemeanor case shall be
discharged, but may be again prosecuted within the time allowed by law." -/
def discharged_28_04 (_ : Quashed) : Bool := true

/-- Is the defendant discharged? **A choice:** where § 17 speaks, the
Constitution governs over art. 28.04; elsewhere the statute does
(`CaseLaw.quashedDischargeConflict`). -/
def discharged (q : Quashed) : Bool := !notDischarged_17 q && discharged_28_04 q

/-- "A jury in the County Court shall consist of six persons". -/
def countyJurySize_17 : Nat := 6

/-- A civil case in county court and its jury. -/
structure CivilJuryDemand where
  /-- "demanded by one of the parties" -/
  demanded : Bool
  /-- the fee "as may be prescribed by law" -/
  feePrescribed : Cents
  feePaid : Cents := 0
  /-- the day it was paid, if it was -/
  paidOn : Option Day := none
  /-- the last day the law allows for paying in advance (weekends and holidays
  already taken into account) -/
  lastDayToPay : Day
  /-- "the party makes affidavit that the party is unable to pay the jury fee" -/
  affidavitOfInability : Bool := false
  deriving DecidableEq, Repr

/-- "who shall pay such jury fee therefor, in advance, as may be prescribed by
law". On the last day is in time. -/
def feePaidInAdvance (d : CivilJuryDemand) : Bool :=
  d.feePrescribed ≤ d.feePaid && d.paidOn.any (· ≤ d.lastDayToPay)

/-- "no jury shall be empaneled to try a civil case unless demanded by one of
the parties, who shall pay such jury fee therefor, in advance ... unless the
party makes affidavit that the party is unable to pay the jury fee." -/
def mayEmpanelCivil_17 (d : CivilJuryDemand) : Bool :=
  d.demanded && (feePaidInAdvance d || d.affidavitOfInability)

#guard termValid_17 true && !termValid_17 false
#guard commencedBy_17 .affidavit true && !commencedBy_17 .affidavit false
#guard !commencedBy_17 .informationByOtherStateAttorney true
#guard grandJuryInquires_17 .classB && !grandJuryInquires_17 .third
#guard mustCertify_17 .classA true && !mustCertify_17 .classA false && !mustCertify_17 .third true
#guard certified_17 .classB true true true && !certified_17 .classB true true false
#guard notDischarged_17 ⟨true, .county, true⟩ && !notDischarged_17 ⟨true, .county, false⟩
#guard !notDischarged_17 ⟨true, .district, true⟩ && discharged ⟨false, .county, true⟩
#guard !discharged ⟨true, .justice, true⟩ && countyJurySize_17 == 6
#guard discharged_28_04 ⟨false, .county, false⟩

-- A $5 fee due 2 March 2026: paid that day, in time; the next day, late.
#guard mayEmpanelCivil_17 ⟨true, 5_00, 5_00, some (date 2026 3 2), date 2026 3 2, false⟩
#guard !mayEmpanelCivil_17 ⟨true, 5_00, 5_00, some (date 2026 3 3), date 2026 3 2, false⟩
#guard !mayEmpanelCivil_17 ⟨true, 5_00, 4_99, some (date 2026 3 2), date 2026 3 2, false⟩
#guard mayEmpanelCivil_17
  { demanded := true, feePrescribed := 5_00, lastDayToPay := date 2026 3 2,
    affidavitOfInability := true }

/-! ## Appendix Note 3: the 2001 amendments

H.J.R. No. 75, 77th Legislature, Regular Session, 2001, amended §§ 13 and 17
(and § 29) among others. Subsection (a) applies the note to those amendments. -/

/-- (b): "The reenactment of any provision of this constitution for purposes of
amendment does not revive a provision that may have been impliedly repealed by
the adoption of a later amendment." Is the reenacted provision in force? -/
def note3_b (impliedlyRepealedByLaterAmendment : Bool) : Bool :=
  !impliedlyRepealedByLaterAmendment

/-- (c): "The amendment of any provision of this constitution does not affect
vested rights." `none`: the note says nothing of a right not vested. -/
def note3_c (rightVested : Bool) : Option Bool := if rightVested then some true else none

#guard !note3_b true && note3_b false && note3_c true == some true && note3_c false == none

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CN, "5.8"), (.CN, "5.12"), (.CN, "5.13"), (.CN, "5.17"), (.CN, "5.19"), (.CN, "5.29"),
   (.CN, "1.10"), (.CN, "1.15"),
   (.GV, "24.007"), (.GV, "24.011"), (.GV, "25.0003"), (.GV, "26.042"), (.GV, "26.045"),
   (.GV, "27.031"), (.GV, "62.201"), (.GV, "62.301"),
   (.CR, "1.14"), (.CR, "1.141"), (.CR, "4.05"), (.CR, "4.07"), (.CR, "20A.301"), (.CR, "20A.303"),
   (.CR, "21.22"), (.CR, "21.26"), (.CR, "28.04"), (.CR, "33.01"), (.CR, "36.29"), (.CP, "41.003")]

#guard citesExist cites

/-! ### § 8 -/

/-- **The district court is the default.** It lacks a matter exactly when some
conferral on another body displaces it. -/
theorem district_lacks_iff (grants : List Conferral) :
    districtHas_8 grants = false ↔ ∃ c ∈ grants, c.kind = .exclusive := by
  simp [districtHas_8, displaces]

/-- A claim of $200 or less is beyond the district court, by art. V § 19. -/
theorem small_claim_not_district (amount : Cents) (h : amount ≤ 200_00) :
    districtHas_8 (moneyGrants amount) = false := by
  have : justiceExclusive_19 amount = true := by simpa [justiceExclusive_19] using h
  simp [moneyGrants, this, districtHas_8, displaces]

/-- Every claim above $200 stays within § 8. -/
theorem larger_claim_district (amount : Cents) (h : 200_00 < amount) :
    districtHas_8 (moneyGrants amount) = true := by
  have : justiceExclusive_19 amount = false := by
    simp only [justiceExclusive_19, decide_eq_false_iff_not]; exact Nat.not_le.mpr h
  simp only [moneyGrants, this, Bool.false_eq_true, ite_false]
  split <;> simp [districtHas_8, displaces]

/-- **Everything § 24.007(b) gives, § 8 leaves.** -/
theorem statute_within_constitution (amount : Cents) (h : district_24_007b amount = true) :
    districtHas_8 (moneyGrants amount) = true := by
  have h' : 500_00 < amount := by simpa [district_24_007b] using h
  exact larger_claim_district amount (Nat.lt_trans (by decide) h')

/-- **Between $200 and $500 the two texts part.** § 8 leaves a $300 claim with
the district court; § 24.007(b) does not reach it
(`CaseLaw.minimumAmount`). -/
theorem three_hundred_dollars :
    districtHas_8 (moneyGrants 300_00) = true ∧ district_24_007b 300_00 = false := by decide

/-- **The literal exception contradicts the statute.** Read to except any
conferral at all, § 8 would take a $1,000 claim from the district court, which
§ 24.007(b) says it has. -/
theorem literal_reading_gives_two_answers :
    districtHasLiterally_8 (moneyGrants 1_000_00) = false ∧ district_24_007b 1_000_00 = true := by
  decide

/-! ### § 12 -/

/-- One paper is not both. -/
theorem not_both (i : Instrument) : ¬(isIndictment i = true ∧ isInformation i = true) := by
  obtain ⟨_, _, p, _, _, _, _⟩ := i
  cases p <;> simp [isIndictment, isInformation]

/-- **Statutory requisites and missing elements do not unmake the instrument**
for § 12(b): jurisdiction does not depend on either field. -/
theorem requisites_do_not_matter (i : Instrument) (a r competent : Bool) :
    vests_12b { i with allElementsAlleged := a, meetsStatutoryRequisites := r } competent =
      vests_12b i competent := rfl

/-- **Agreement with `CR.PleasAndWaivers`**: for a written paper presented by a
grand jury or the State's attorney, § 12(b) as read here and the art. 1.14(b)
test there are the same test. -/
theorem agrees_with_art_1_14 (i : Instrument) (x : PleasAndWaivers.Charging)
    (hw : i.written = true) (hp : i.presentedToCourt = true) (hby : i.presenter ≠ .someoneElse)
    (h1 : x.accusesPerson = i.chargesPerson) (h2 : x.offenseIdentifiable = i.chargesOffense) :
    vests_12b i x.showsCourtJurisdiction = PleasAndWaivers.isChargingInstrument x := by
  obtain ⟨w, pr, p, cp, co, _, _⟩ := i
  simp only at hw hp hby h1 h2
  subst hw hp
  simp only [vests_12b, isIndictment, isInformation, PleasAndWaivers.isChargingInstrument, h1, h2]
  generalize x.showsCourtJurisdiction = c
  cases p <;> cases cp <;> cases co <;> cases c <;> first | rfl | exact absurd rfl hby

/-! ### § 13 -/

/-- **Six only for a criminal case below felony.** -/
theorem six_iff (k : CaseKind) :
    petitSize_13 k = 6 ↔ ∃ g, k = .criminal g ∧ g.isMisdemeanor = true := by
  cases k with
  | civil => simp [petitSize_13]
  | criminal g => cases g <;> simp [petitSize_13, Grade.isFelony, Grade.isMisdemeanor, Grade.rank]

/-- **§ 13 and art. 33.01 give the same size in district court.** -/
theorem agrees_with_art_33_01 (t : JurySizeAndPeremptoryChallenges.Trial)
    (h : t.court = .district) :
    petitSize_13 (.criminal t.grade) = JurySizeAndPeremptoryChallenges.jurySize t := by
  obtain ⟨c, g, _, _, _⟩ := t
  cases c <;> simp at h
  cases g <;> simp [petitSize_13, JurySizeAndPeremptoryChallenges.jurySize,
    JurySizeAndPeremptoryChallenges.size_b, JurySizeAndPeremptoryChallenges.size_a,
    Grade.isFelony, Grade.isMisdemeanor, Grade.rank]

/-- Nine jurors who concur in a bill are a quorum, so they can present it. -/
theorem vote_implies_quorum (present concurring : Nat) (h : concurring ≤ present)
    (hv : billFound_20A_301 concurring = true) : mayDeliver_20A_303 present = true := by
  simp [billFound_20A_301, mayDeliver_20A_303, quorum_13] at *; omega

/-- **Losing four ends the remainder's power**, civil or criminal. -/
theorem four_lost (departed : List Departure) (h : 4 ≤ departed.length) (g : Grade) (n : Nat)
    (s : Bool) : civilVerdict_13 departed n s = false ∧ criminalVerdict_13 g departed n = false := by
  have : remainderPower_13 departed = false := by
    have : ¬ departed.length ≤ 3 := by omega
    simp [remainderPower_13, this]
  simp [civilVerdict_13, criminalVerdict_13, this]

/-- **"Not exceeding three" is not tied to the size of the jury**: a district
court misdemeanor jury of six may fall to three and still render. -/
theorem six_may_fall_to_three :
    criminalVerdict_13 .classB [.died, .died, .disabled] 3 = true := by decide

/-- **A civil verdict under § 13 has at least nine concurring**, and one of
fewer than twelve is signed. -/
theorem civil_needs_nine (d : List Departure) (n : Nat) (s : Bool)
    (h : civilVerdict_13 d n s = true) : 9 ≤ n ∧ (n < 12 → s = true) := by
  simp [civilVerdict_13] at h
  obtain ⟨⟨⟨_, h9⟩, _⟩, hs⟩ := h
  refine ⟨h9, fun hn => ?_⟩
  rcases hs with hs | hs
  · omega
  · exact hs

/-- **The rule only narrows**: a verdict Rule 292(a) allows, § 13 allows. -/
theorem rule_within_constitution (d : List Departure) (n : Nat) (s : Bool)
    (h : civilVerdict_292 d n s = true) : civilVerdict_13 d n s = true := by
  simp [civilVerdict_292] at h
  obtain ⟨⟨⟨hp, hle⟩, hn⟩, hs⟩ := h
  have h9 : 9 ≤ n := by omega
  simp [civilVerdict_13, hp, hle, h9, hs]

/-- **Nine of twelve: two answers.** § 13's own number allows it; the rule made
under the proviso does not. -/
theorem nine_of_twelve : civilVerdict_13 [] 9 true = true ∧ civilVerdict_292 [] 9 true = false := by
  decide

/-! ### § 17 -/

/-- § 17 and art. 33.01(a) (and Gov't Code § 62.301) give six in county court. -/
theorem county_six : countyJurySize_17 = JurySizeAndPeremptoryChallenges.size_a .county := rfl

/-- A felony indictment is never certified down. -/
theorem felony_stays (g : Grade) (h : g.isFelony = true) (b : Bool) : mustCertify_17 g b = false := by
  cases g <;> simp [mustCertify_17, Grade.isFelony, Grade.isMisdemeanor, Grade.rank] at *

/-- **§ 17 and art. 28.04 give two answers** for a certified indictment quashed
in county court with probable cause. -/
theorem quash_two_answers :
    notDischarged_17 ⟨true, .county, true⟩ = true ∧
    discharged_28_04 ⟨true, .county, true⟩ = true := by decide

/-- Outside that case the statute's answer stands. -/
theorem otherwise_discharged (q : Quashed) (h : notDischarged_17 q = false) :
    discharged q = true := by simp [discharged, discharged_28_04, h]

/-- **No demand, no civil jury**, fee or not. -/
theorem no_demand (d : CivilJuryDemand) (h : d.demanded = false) : mayEmpanelCivil_17 d = false := by
  simp [mayEmpanelCivil_17, h]

/-- The affidavit takes the place of the fee, not of the demand. -/
theorem affidavit_suffices (d : CivilJuryDemand) (hd : d.demanded = true)
    (ha : d.affidavitOfInability = true) : mayEmpanelCivil_17 d = true := by
  simp [mayEmpanelCivil_17, hd, ha]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `displaces`, `districtHas_8`. -/
def concurrentGrantKeepsDistrictCourt : OpenQuestion where
  sections := [(.CN, "5.8")]
  question := "Art. V § 8 excepts cases where 'exclusive, appellate, or original jurisdiction \
    may be conferred' on another body. Does a grant that is not exclusive leave the district \
    court its jurisdiction?"
  assumed := "Yes: only an exclusive grant takes the matter from the district court."

theorem concurrentGrantKeepsDistrictCourt_settled : Settled concurrentGrantKeepsDistrictCourt :=
  sorry

/-- `three_hundred_dollars`. -/
def minimumAmount : OpenQuestion where
  sections := [(.CN, "5.8"), (.CN, "5.19"), (.GV, "24.007")]
  question := "Has a district court jurisdiction of a money claim over $200 but not over $500, \
    where § 24.007(b) speaks only of more than $500 and § 8 gives all that is not conferred \
    elsewhere?"
  assumed := "Yes under § 8: no other court's jurisdiction of it is exclusive."

theorem minimumAmount_settled : Settled minimumAmount := sorry

/-- `isIndictment`, `isInformation`, `vests_12b`. -/
def presentmentDespiteMissingElement : OpenQuestion where
  sections := [(.CN, "5.12")]
  question := "Is an instrument that omits an element of the offense still one 'charging a \
    person with the commission of an offense', so that its presentment invests jurisdiction?"
  assumed := "Yes."

def presentmentDespiteMissingElement_ruling : Ruling presentmentDespiteMissingElement :=
  { citation := "Flowers v. State, 815 S.W.2d 724, 728 (Tex. Crim. App. 1991) (per curiam)"
    opinion := 2461314
    court := .highest
    words := "we concluded that these changes meant that an indictment would still be an \
      indictment even though defective in matters of “substance,” such as the absence of an \
      element."
    holding := "A missing element does not keep the instrument from being an indictment under \
      art. V, § 12(b) (following Studer v. State)."
    changed := false
    currency := "§ 12 has not been amended since November 5, 1985. The paper must still charge \
      a person with an offense; how clearly it must identify the offense is a later line of \
      cases not quoted here." }

/-- `vests_12b`'s `courtCompetent`. -/
def presentmentNeedsCompetentCourt : OpenQuestion where
  sections := [(.CN, "5.12"), (.CR, "4.05"), (.CR, "21.26")]
  question := "§ 12(b) says presentment invests 'the court' with jurisdiction of the cause. \
    Does it do so for an offense that court has no power to try?"
  assumed := "No: the instrument must show an offense within the court's jurisdiction."

def presentmentNeedsCompetentCourt_ruling : Ruling presentmentNeedsCompetentCourt where
  citation := "State v. Hall, 829 S.W.2d 184, 187-88 (Tex. Crim. App. 1992)"
  opinion := 1575753
  court := .highest
  words := "There is nothing in the legislative history of Article V, § 12(b), suggesting that it was \
    believed that that article would automatically vest subject matter jurisdiction in any \
    court in which an indictment was presented ... the district court wherein the original \
    indictments against appellee were presented was not a court of competent jurisdiction by \
    way of Article V, § 12(b)"
  holding := "Presenting an indictment does not give a court jurisdiction of an offense it has no power \
    to try. A district court given indictments that charged only county-court misdemeanors was \
    not a court of competent jurisdiction (decided for tolling of limitations). Teal v. State, \
    230 S.W.3d 172 (2007), likewise asks whether the charged penal provision is one that vests \
    jurisdiction in that court."
  changed := false
  currency := "CN 5.12(b) was last amended in 1985 and CR 4.05 in 1983, both before the opinion. CR 21.26 \
    is unchanged since 1965."

/-- `criminalVerdict_13`. -/
def felonyUnanimity : OpenQuestion where
  sections := [(.CN, "5.13"), (.CR, "36.29")]
  question := "§ 13 gives nine-juror verdicts to civil cases but does not say that a criminal \
    verdict must be unanimous. Must all the jurors sitting concur in a felony verdict?"
  assumed := "Yes."

def felonyUnanimity_ruling : Ruling felonyUnanimity :=
  { citation := "Romero v. State, 396 S.W.3d 136 (Tex. App.—Houston [14th Dist.] 2013, no pet.)"
    opinion := 2987863
    court := .appeals
    words := "Our state constitution requires that a jury verdict in a felony case be \
      unanimous, and under our state statutes, unanimity is required in all criminal cases."
    holding := "Art. V, § 13 requires a unanimous felony verdict; unanimity in other criminal \
      cases is statutory."
    changed := false
    currency := "§ 13 has not been amended since September 13, 2003." }

/-- `mayProceed`. -/
def twelveByAgreement : OpenQuestion where
  sections := [(.CN, "5.13"), (.GV, "62.201")]
  question := "§ 13 composes a district court felony or civil jury of twelve. May the parties \
    agree to fewer, as Gov't Code § 62.201 says?"
  assumed := "Yes (`mayProceed`)."

def twelveByAgreement_ruling : Ruling twelveByAgreement :=
  { citation := "Hatch v. State, 958 S.W.2d 813, 815 (Tex. Crim. App. 1997)"
    opinion := 9857789
    court := .highest
    words := "since the second sentence of Article 1, Section 15, authorizes the statutory \
      waiver of a jury trial in these felonies, then it also authorizes the waiver of a jury \
      composed of twelve persons in these felonies."
    holding := "A defendant may waive a twelve-person jury in a non-capital felony case, with \
      the agreement § 62.201 asks. The court did not decide a capital case in which death is \
      sought."
    changed := false
    currency := "§ 13 was amended in 2001 and 2003; felony juries remain twelve, and Gov't \
      Code § 62.201 is unchanged since 1985. Art. 36.29 has since been amended." }

/-- `civilVerdict_292`, `nine_of_twelve`. -/
def civilConcurrence : OpenQuestion where
  sections := [(.CN, "5.13")]
  question := "§ 13 lets nine jurors return a civil verdict, subject to change by the \
    Legislature. How many of an original twelve must concur today?"
  assumed := "Ten, as Tex. R. Civ. P. 292(a) provides, or all nine if only nine remain."

def civilConcurrence_ruling : Ruling civilConcurrence :=
  { citation := "Palmer Well Servs., Inc. v. Mack Trucks, Inc., 776 S.W.2d 575, 576 (Tex. \
      1989) (per curiam)"
    opinion := 1775696
    court := .highest
    words := "In all but one instance ... where the jury is originally composed of twelve \
      jurors, a minimum of ten members of the original jury must concur in the verdict."
    holding := "Rule 292 asks ten of an original twelve, except where three have died or been \
      disabled and nine remain. The opinion applies the rule without discussing § 13."
    changed := false
    currency := "Rule 292 was reworded in 2005, keeping ten or more and the nine-remaining \
      exception. § 13's civil sentence was amended in 2001 and 2003 and still says nine. \
      Exemplary damages now need a unanimous jury (CP § 41.003(d))." }

/-- `civilVerdict_13`'s signature. -/
def wholeNumberIsTwelve : OpenQuestion where
  sections := [(.CN, "5.13")]
  question := "A verdict 'rendered by less than the whole number' must be signed. Is the whole \
    number the twelve first sworn, or the jurors still sitting?"
  assumed := "The twelve: a unanimous remainder of eleven signs."

theorem wholeNumberIsTwelve_settled : Settled wholeNumberIsTwelve := sorry

/-- `commencedBy_17`. -/
def asProvidedByLawScope : OpenQuestion where
  sections := [(.CN, "5.17")]
  question := "In 'by information filed by the county attorney, or by affidavit, as may be \
    provided by law', does the last phrase govern the information as well as the affidavit?"
  assumed := "Yes, both."

theorem asProvidedByLawScope_settled : Settled asProvidedByLawScope := sorry

/-- `mustCertify_17`'s `inferiorCourtMayTry`. -/
def officialMisconductCertified : OpenQuestion where
  sections := [(.CN, "5.17"), (.CR, "4.05"), (.CR, "4.07"), (.CR, "21.26"), (.GV, "26.045")]
  question := "Must an indictment for a misdemeanor involving official misconduct, returned into \
    the district court, be certified to an inferior court? Art. 4.07's words give the county court \
    jurisdiction of it, so § 17 would send it there, while art. 21.26 transfers only an offense \
    over which the district court has no jurisdiction."
  assumed := "Yes, where an inferior court may try it (a county court, under art. 4.07): pass \
    `inferiorCourtMayTry` as true. The Constitution's 'all indictments therefor' governs although art. 21.26 orders no \
    transfer."

theorem officialMisconductCertified_settled : Settled officialMisconductCertified := sorry

/-- `discharged`, `quash_two_answers`. -/
def quashedDischargeConflict : OpenQuestion where
  sections := [(.CN, "5.17"), (.CR, "28.04")]
  question := "A misdemeanor indictment is quashed in county court and there is probable cause. \
    § 17 says the person 'shall not be discharged'; art. 28.04 says a misdemeanor defendant \
    'shall be discharged'. Which governs?"
  assumed := "§ 17: the person is not discharged."

def quashedDischargeConflict_statute : StatuteAnswer quashedDischargeConflict where
  citation := "Tex. Const. art. V, § 17"
  code := .CN
  sect := "5.17"
  words := "if such indictment be quashed in the County, or other inferior court, the person charged, \
    shall not be discharged if there is probable cause of guilt"
  holding := "The person is not discharged. Art. V, § 17 addresses this case: when a misdemeanor \
    indictment certified from district court is quashed in the county or other inferior court \
    and there is probable cause of guilt, the person 'shall not be discharged' and may be held \
    to answer an information or affidavit. The constitutional command prevails over Code Crim. \
    Proc. art. 28.04. It does not reach a quashed information."
  changed := false

end CaseLaw

end TxLaw.Rules.CN.CourtsAndJuries
