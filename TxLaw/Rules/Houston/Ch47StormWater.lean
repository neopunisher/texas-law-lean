import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Article XII: storm water discharges

Written from the printed code (Supplement No. 92), Article XII (§§ 47-601 to
47-760), in three passes:

1. **Types** – acres in hundredths, days, a few percentages.
2. **The text, clause by clause** – who is covered (§§ 47-601, 47-631, 47-632),
   penalties (§ 47-602), stop orders, suspensions and hearings (§§ 47-604,
   47-606 to 47-608), records (§§ 47-609, 47-727), the storm water quality
   permit, its bond, term, renewal and amendment (§§ 47-652 to 47-658, 47-672,
   47-673), construction and industrial notices (§§ 47-693 to 47-696, 47-711 to
   47-713), high-risk facilities (§§ 47-722 to 47-726), and illicit discharges
   (§ 47-741).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A renewal gap.** § 47-657: renewal applications are filed "not more than 30
  days but not less than five days prior to expiration"; § 47-658 accepts a
  late application "within the 30 day period following the permit expiration
  date". An application four days before expiration, or on the day itself, is
  in neither window (`renewal_gap`).
* **Five acres or one?** § 47-601 excludes from "new development" a single
  dwelling on "an undeveloped and undivided parcel of one acre or more";
  § 47-631(b) refers back to a parcel "previously excluded from the definition
  of new development because it was development on an existing undeveloped and
  undivided parcel of five acres or more". A three-acre homestead is excluded
  by the definition but not described by § 47-631(b) (`homestead_acreage_mismatch`).
* **A permit number that does not exist.** § 47-724 asks whether a facility "is
  eligible for coverage under TPDES permit number TRX05000" and uses a form
  under "TXR05000"; §§ 47-712, 47-713, 47-723 name "TXR050000"
  (`permit_number_mismatch`).
* **An undefined class.** § 47-723(c) sets monitoring for "a type 2 facility";
  no section of the article defines a type 2 (or type 1) facility
  (`type_two_undefined`).
* **A citation to an Insurance Code article.** § 47-652(a)(7): the bond "must
  meet the requirements of Article 7.19-1(b) of the Insurance Code". No Article
  7.19-1 is in the corpus (`insurance_article_missing`), but the corpus holds
  no article-numbered Insurance Code provisions at all
  (`insurance_articles_absent`), so this shows only that the reference cannot
  be checked here; whether the article survives recodification is not settled
  by this file. Not counted as a finding about the text.
* **The same exemption twice.** § 47-741(b)(21) and (24) both exempt "Pavement
  wash water[s] provided cleaning chemicals are not used"; (21) only "until such
  time as TCEQ issues a general permit", (24) without that limit
  (`pavement_wash_overlap`).
* **Harris County treated differently.** § 47-632(a): a parcel partly in
  unincorporated Harris County needs a permit only if part of it drains into the
  MS4; a parcel partly in another county needs one regardless
  (`county_asymmetry`).
* **The illicit-discharge fine.** § 47-602(a): $4,000 for § 47-741; LG
  § 54.001(b) allows that only for "the dumping of refuse" (`illicit_fine_cap`).

Choices, each marked "**A choice:**" where made.

Not modelled: definitions not used in a rule, judicial remedies and nuisance
declarations (§§ 47-603, 47-605, 47-611, 47-612), regulations and forms
(§§ 47-610, 47-725), the permit application contents (§ 47-651), recording
(§ 47-676); the scope, plan and notice-filing sections §§ 47-633, 47-671,
47-691, 47-693 to 47-695, 47-711, 47-721, 47-728 are not written out. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47StormWater

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The municipal fine ceilings. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-601", "47-602", "47-604", "47-606", "47-607", "47-608", "47-609", "47-613", "47-631",
   "47-632", "47-634", "47-635", "47-636", "47-637", "47-652", "47-653", "47-654", "47-655",
   "47-656", "47-657", "47-658", "47-672", "47-673", "47-692", "47-696", "47-712", "47-713",
   "47-722", "47-723", "47-724", "47-726", "47-727", "47-741"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Coverage -/

/-- § 47-601: "New development shall mean development of an undeveloped parcel
of land one acre or larger", not including "development on an undeveloped and
undivided parcel of one acre or more of one dwelling unit and one or more
accessory structures", nor a detention basin with a water quality feature.
Acres in hundredths. -/
def newDevelopment (acres : Nat) (undeveloped singleHomestead detentionBasin : Bool) : Bool :=
  undeveloped && 100 ≤ acres && !singleHomestead && !detentionBasin

/-- § 47-601: "Significant redevelopment shall mean increase of 0.2 acre or more
to the impervious surface on a one acre or larger developed parcel". -/
def significantRedevelopment (acres addedImpervious : Nat) (developed detentionBasin : Bool) : Bool :=
  developed && 100 ≤ acres && 20 ≤ addedImpervious && !detentionBasin

/-- § 47-631(b): the homestead exclusion it refers back to – "five acres or
more". -/
def homesteadDescribedIn631 (acres : Nat) : Bool := 500 ≤ acres

/-- The homestead exclusion as § 47-601 states it – "one acre or more". -/
def homesteadExcludedBy601 (acres : Nat) : Bool := 100 ≤ acres

/-- § 47-631(a): excluded are major thoroughfares and collectors on the Major
Thoroughfare Plan and their utilities; a governmental entity is covered only
for "a structure, parking or storage area, or park or recreational facility";
(c) not demolition ordered under chapter 10. -/
def divisionTwoApplies (privateParty majorThoroughfare governmentalListedUse ch10Demolition : Bool) : Bool :=
  !ch10Demolition && ((privateParty && !majorThoroughfare) || (!privateParty && governmentalListedUse))

/-- § 47-632(a): a parcel partly in the city and partly in unincorporated
Harris County needs a permit if any part drains into the MS4; partly in another
county's unincorporated area, it needs one in any case. -/
def straddlingParcelNeedsPermit (harris drainsToMS4 : Bool) : Bool :=
  if harris then drainsToMS4 else true

/-- § 47-601: "Substantial deviation" – flow up more than five percent, storage
up or down more than five percent, water surface more than six inches, or more
100-year flood risk. Percent changes; inches. -/
def substantialDeviation (flowUpPct storageChangePct surfaceChangeIn : Nat) (floodRisk : Bool) : Bool :=
  5 < flowUpPct || 5 < storageChangePct || 6 < surfaceChangeIn || floodRisk

/-- § 47-601: a representative storm event is "greater than one-tenth of an inch"
and "at least 72 hours after" the previous measurable event. Hundredths of an
inch; hours. -/
def representativeStorm (rainHundredths hoursSincePrior : Nat) : Bool :=
  10 < rainHundredths && 72 ≤ hoursSincePrior

/-! ## 2. Penalties, orders and hearings -/

/-- § 47-602(a): "not less than $250.00 nor more than $2,000.00", except § 47-741
"not more than $4,000.00". -/
def fineRange (illicitDischarge : Bool) : Cents × Cents :=
  if illicitDischarge then (0, 4_000_00) else (250_00, 2_000_00)

/-- § 47-604(b): on request, a hearing "within three business days" unless an
extension is asked. -/
def stopOrderHearingTimely (businessDays : Nat) (extensionRequested : Bool) : Bool :=
  extensionRequested || businessDays ≤ 3

/-- §§ 47-606(e), 47-607(b), 47-653(c), 47-655(b): a hearing is requested "not
later than the tenth day". -/
def hearingRequestTimely (day : Nat) : Bool := day ≤ 10

/-- § 47-607(b): with a timely request, no suspension "until after the hearing
officer renders a decision"; § 47-608: decision "within five days after the
close of the hearing". -/
def nonEmergencySuspensionAllowed (requested decidedForCity : Bool) : Bool :=
  !requested || decidedForCity

def decisionTimely (days : Nat) : Bool := days ≤ 5

/-- § 47-606(d): reinstatement only after proof that the discharge "has been
eliminated and its cause determined and corrected", with the city's response
costs and its reinstatement costs paid or assured; § 47-607(c) needs the proof
and the reinstatement costs. -/
def emergencyReinstate (eliminated responsePaid reinstatePaid causeCorrected : Bool) : Bool :=
  eliminated && causeCorrected && responsePaid && reinstatePaid

def nonEmergencyReinstate (eliminated reinstatePaid causeCorrected : Bool) : Bool :=
  eliminated && causeCorrected && reinstatePaid

/-- §§ 47-609(e), 47-727: monitoring kept "for three years". -/
def recordYears : Nat := 3

/-- § 47-613(c): no extension to correct a violation "if ... a significant risk
is posed". -/
def extensionAllowed (significantRisk : Bool) : Bool := !significantRisk

/-! ## 3. The storm water quality permit -/

/-- §§ 47-632(a), 47-635(a), 47-636, 47-637: covered development needs a SWQ
permit or an industrial activity certification for utility service, a
certificate of occupancy, or a construction permit (which may need more:
`constructionPermitIssuable`); § 47-634: plats of single-family lots need a SWQ
permit. -/
def mayProceed (swqPermitCompliant iac : Bool) : Bool := swqPermitCompliant || iac

/-- What § 47-635 asks about an application for a construction permit. -/
structure PermitApplication where
  swqPermitCompliant : Bool
  iac : Bool
  /-- the SWQMP "includes one or more structural controls" -/
  structuralControls : Bool
  /-- a permit "for streets, public utilities, demolition or storm water controls" -/
  earlyWork : Bool
  /-- "the requirements of section 47-652 of this Code have been met" (the bond) -/
  bondMet : Bool
  /-- "the city engineer has confirmed the proper installation of all structural
  controls" -/
  installationConfirmed : Bool
  /-- the § 47-672(a) certificate and attestation -/
  certificateFiled : Bool
  /-- the § 47-672(b) attestation -/
  attestationFiled : Bool
  deriving DecidableEq, Repr

/-- § 47-635: (a) no permit without an IAC or a SWQ permit complied with.
(b)–(d) turn on "the SWQMP on which the SWQ permit is based", so they reach a
SWQ permit: with structural controls, (b) the bond for street, utility,
demolition and storm water permits, (c) confirmed installation and § 47-672(a)
for all others; without them, (d) § 47-672(b). (c) does not repeat the bond, but
§ 47-652(a)(8) wants it "prior to the issuance of a construction permit for any
construction on the parcel", so every permit with structural controls asks
`bondMet` (which § 47-652(d)'s no-bond case satisfies). -/
def constructionPermitIssuable (a : PermitApplication) : Bool :=
  mayProceed a.swqPermitCompliant a.iac &&
    (!a.swqPermitCompliant ||
      (if !a.structuralControls then a.attestationFiled
       else a.bondMet && (a.earlyWork || (a.installationConfirmed && a.certificateFiled))))

/-- § 47-635(c): a building permit waits for the controls to be confirmed, though
the SWQ permit is complied with; (b) a street permit needs only the bond; and
§ 47-652(a)(8) holds back the building permit too while the bond is wanting. -/
example :
    constructionPermitIssuable ⟨true, false, true, false, true, false, false, false⟩ = false ∧
    constructionPermitIssuable ⟨true, false, true, false, true, true, true, false⟩ = true ∧
    constructionPermitIssuable ⟨true, false, true, false, false, true, true, false⟩ = false ∧
    constructionPermitIssuable ⟨true, false, true, true, true, false, false, false⟩ = true ∧
    constructionPermitIssuable ⟨true, false, true, true, false, false, false, false⟩ = false ∧
    constructionPermitIssuable ⟨true, false, false, false, false, false, false, false⟩ = false := by
  decide

def platReleasable (singleFamily swqPermit : Bool) : Bool := !singleFamily || swqPermit

/-- § 47-652(a)(2): the bond is at least "the total estimated costs of the
controls"; (6) the surety gives "30 days" notice and the permittee has "21
days" to replace; (c) released "one year after" the inspection; (d) no bond if
controls are finished and certified before more construction. -/
def bondRequired (structural completedFirst : Bool) : Bool := structural && !completedFirst

def bondAmountOk (bond estimatedCost : Cents) : Bool := estimatedCost ≤ bond

def replacementTimely (daysAfterNotice : Nat) : Bool := daysAfterNotice ≤ 21

/-- § 47-656: "valid for one year"; renewals the same. -/
def termYears : Nat := 1

/-- § 47-657: renewal filed "not more than 30 days but not less than five days
prior to expiration". Days before expiration. -/
def timelyRenewal (daysBefore : Nat) : Bool := 5 ≤ daysBefore && daysBefore ≤ 30

/-- § 47-658: a late application "within the 30 day period following the permit
expiration date", on a showing of error or misunderstanding. Days after
expiration. -/
def lateRenewalAccepted (daysAfter : Nat) (errorNotIndifference : Bool) : Bool :=
  1 ≤ daysAfter && daysAfter ≤ 30 && errorNotIndifference

/-- When an application is filed, relative to expiration: before (days) or
after (days); day 0 of "before" is the expiration date. -/
inductive Filed where
  | before (days : Nat)
  | after (days : Nat)

/-- §§ 47-657, 47-658: taken if timely, or late on the § 47-658 showing; but
§ 47-657: "The city engineer shall deny a renewal application if it is found
that the SWQ permittee failed to seek an amendment to its SWQ permit if required
to do so pursuant to section 47-654". -/
def renewalAccepted (f : Filed) (errorNotIndifference : Bool)
    (failedToSeekAmendment : Bool := false) : Bool :=
  !failedToSeekAmendment &&
    (match f with
     | .before d => timelyRenewal d
     | .after d => lateRenewalAccepted d errorNotIndifference)

example : renewalAccepted (.before 10) true true = false := by decide

/-- § 47-654(b): an ownership or third-party transfer amendment "within 30 days
after any such transfer"; other amendments "before commencement". -/
def transferAmendmentTimely (days : Nat) : Bool := days ≤ 30

/-- § 47-655(a): grounds for revocation (the city engineer "shall revoke"):
(1) "The applicant knew or should have known that a statement made in the
application for the SWQ permit was false"; (2) a violation; (3) violence or a
threat of it against a city official; (4) issued in error. -/
def mustRevoke (falseStatement knewOrShouldHaveKnown violation violenceThreat issuedInError : Bool) :
    Bool :=
  (falseStatement && knewOrShouldHaveKnown) || violation || violenceThreat || issuedInError

example : mustRevoke true false false false false = false ∧
    mustRevoke true true false false false = true := by decide

/-- § 47-672(a): the engineer's certificate "within 14 days after the
structural controls ... have been installed". -/
def certificateTimely (days : Nat) : Bool := days ≤ 14

/-- § 47-673(a): before the first lot is sold, the owner transfers the duty to a
homeowners' association; the owner remains responsible until the city approves. -/
def ownerResponsible (transferApproved : Bool) : Bool := !transferApproved

/-! ## 4. Construction and industrial notices -/

/-- § 47-692: an offense to discharge construction storm water without an
NPDES or TPDES permit "or an approved SWPPP". -/
def constructionDischargeOffense (permit approvedSwppp : Bool) : Bool := !permit && !approvedSwppp

/-- § 47-696(b): time to fix a SWPPP is "not to exceed 30 days". -/
def swpppCureOk (days : Nat) : Bool := days ≤ 30

/-- § 47-712(b): a copy of the NOI "no later than 14 calendar days after
filing"; § 47-713(b): a copy of the NOT "no later than 24 calendar days". -/
def noiCopyTimely (days : Nat) : Bool := days ≤ 14
def notCopyTimely (days : Nat) : Bool := days ≤ 24

/-- § 47-722(b): designation "effective on the third day following the date
notice is deposited in the mail". Day of mailing = 0. -/
def designationEffective (daysSinceMailing : Nat) : Bool := 3 ≤ daysSinceMailing

/-- § 47-724: a no exposure certification "once every five years", and notice
"at least 14 days before" a change that would cause exposure. -/
def certificationCurrent (yearsSince : Nat) : Bool := yearsSince < 5
def changeNoticeTimely (daysBefore : Nat) : Bool := 14 ≤ daysBefore

/-- The permit numbers as printed: §§ 47-712, 47-713, 47-723 and § 47-724. -/
def generalPermit : String := "TXR050000"
def permitNamesIn724 : List String := ["TRX05000", "TXR05000"]

/-- § 47-726(a): exceedances reported "within 30 days after conducting the
monitoring"; (b) requested data within 30 days after mailing. -/
def exceedanceReportTimely (days : Nat) : Bool := days ≤ 30

/-- § 47-723(b): a high-risk facility without industrial storm water discharges
monitors at least eleven listed parameters (plus any limited in its permit)
each year; (c) a "type 2 facility" five. -/
def highRiskParameters : Nat := 12
def typeTwoParameters : Nat := 5

/-- Whether any section of chapter 47 defines a "type 2 facility". -/
def typeTwoDefined : Bool := false

/-! ## 5. Illicit discharges -/

/-- § 47-741(b): the exempt categories, numbered as printed (1)–(29). -/
def exemptCategories : List Nat := (List.range 29).map (· + 1)

/-- (21) and (24): both pavement wash water without cleaning chemicals; (21)
"until such time as TCEQ issues a general permit". -/
def pavementWashExempt (cat : Nat) (tceqGeneralPermitIssued : Bool) : Bool :=
  (cat == 21 && !tceqGeneralPermitIssued) || cat == 24

/-- § 47-741(a)–(c): an offense to discharge anything not entirely storm water;
an affirmative defense if every part is an exempt category, unless (c) the city
engineer determined it a pollutant source, gave written notice, and "The
discharge has continued after the expiration of the time given in the notice to
cease the discharge". -/
def illicitDischargeLiable
    (allStormWater allExempt determinedSource noticed continuedAfterDeadline : Bool) : Bool :=
  !allStormWater && (!allExempt || (determinedSource && noticed && continuedAfterDeadline))

/-- § 47-741(c)(3): a discharge stopped within the time given keeps the defense,
though the time has since run. -/
example : illicitDischargeLiable false true true true (continuedAfterDeadline := false) = false := by
  decide

/-! ## 6. Statements and proofs -/

/-- §§ 47-657, 47-658: an application four days before expiration, or on the
expiration date, is neither timely nor late. -/
theorem renewal_gap :
    renewalAccepted (.before 4) true = false ∧ renewalAccepted (.before 0) true = false := by decide

/-- Exactly the days 0–4 before expiration fall in the gap. -/
theorem renewal_gap_exact (d : Nat) : renewalAccepted (.before d) true = false ↔ d < 5 ∨ 30 < d := by
  simp only [renewalAccepted, timelyRenewal, Bool.not_false, Bool.true_and, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  omega

/-- §§ 47-601, 47-631(b): a three-acre homestead is excluded by the definition
but not the kind § 47-631(b) refers back to. -/
theorem homestead_acreage_mismatch :
    homesteadExcludedBy601 300 = true ∧ homesteadDescribedIn631 300 = false := by decide

/-- § 47-724 names neither spelling of the general permit used elsewhere. -/
theorem permit_number_mismatch : permitNamesIn724.all (· != generalPermit) = true := by decide

/-- § 47-723(c) monitors a class no section defines. -/
theorem type_two_undefined : typeTwoDefined = false := rfl

/-- § 47-652(a)(7): no Insurance Code section 7.19-1 is in the corpus. -/
theorem insurance_article_missing : citesExist [(.IN, "7.19-1")] = false := by decide +kernel

/-- No article-numbered Insurance Code provision (a label with a hyphen, like
"7.19-1") is in the corpus, so the check above cannot tell a stale citation
from a gap in the corpus. -/
def insuranceArticlesInCorpus : Bool :=
  (corpus .IN).any fun ch => ch.sections.any fun s => s.label.toList.contains '-'

#guard !insuranceArticlesInCorpus

theorem insurance_articles_absent : insuranceArticlesInCorpus = false := by decide +kernel

/-- § 47-741(b): after TCEQ issues a general permit, pavement wash water is still
exempt under (24) though (21) has lapsed. -/
theorem pavement_wash_overlap :
    pavementWashExempt 21 true = false ∧ pavementWashExempt 24 true = true := by decide

/-- § 47-632(a): a non-draining parcel straddling Harris County needs no permit;
the same parcel straddling another county does. -/
theorem county_asymmetry :
    straddlingParcelNeedsPermit true false = false ∧ straddlingParcelNeedsPermit false false = true := by
  decide

/-- The § 47-741 fine exceeds the LG § 54.001(b) health and sanitation cap
($2,000; $4,000 only for dumping refuse). -/
theorem illicit_fine_cap :
    stateCap .publicHealthSanitation < (fineRange true).2 ∧
      (fineRange false).2 = stateCap .publicHealthSanitation := by
  decide

/-- The general range is consistent: floor below ceiling. -/
theorem general_range_consistent : (fineRange false).1 ≤ (fineRange false).2 := by decide

/-- An exempt discharge stays a defense until all three conditions of (c) hold. -/
theorem defense_needs_all (a b c : Bool) (h : (a && b && c) = false) :
    illicitDischargeLiable false true a b c = false := by
  simp [illicitDischargeLiable, h]

/-- § 47-601: exactly one acre is new development; 0.99 is not. -/
example : newDevelopment 100 true false false = true ∧ newDevelopment 99 true false false = false := by
  decide

/-- § 47-601: adding exactly 0.2 acre of pavement is significant redevelopment. -/
example : significantRedevelopment 150 20 true false = true ∧
    significantRedevelopment 150 19 true false = false := by decide

/-- § 47-601: a 5% flow increase is not a substantial deviation; 6% is. -/
example : substantialDeviation 5 0 0 false = false ∧ substantialDeviation 6 0 0 false = true := by decide

/-- § 47-601: a 0.10-inch rain is not representative; 0.11 after 72 hours is. -/
example : representativeStorm 10 100 = false ∧ representativeStorm 11 72 = true ∧
    representativeStorm 11 71 = false := by decide

/-- § 47-658: day 30 after expiration is still accepted; day 31 is not. -/
example : renewalAccepted (.after 30) true = true ∧ renewalAccepted (.after 31) true = false := by decide

/-- § 47-722(b): mailed Monday, effective Thursday. -/
example : designationEffective 2 = false ∧ designationEffective 3 = true := by decide

/-- § 47-606/607: reinstatement after an emergency suspension needs the
response costs too. -/
example : emergencyReinstate true false true true = false ∧
    nonEmergencyReinstate true true true = true := by decide

/-- § 47-606(d)(1), § 47-607(c)(1): a stopped discharge whose cause is not
corrected is not reinstated. -/
example : emergencyReinstate true true true false = false ∧
    nonEmergencyReinstate true true false = false := by decide

/-- § 47-631: a city park is covered; a city major thoroughfare by a private
developer is not. -/
example : divisionTwoApplies false false true false = true ∧
    divisionTwoApplies true true false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def renewalWindow : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-657, 47-658: must the city accept a SWQ permit renewal \
    filed one to four days before, or on, the expiration date?"
  assumed := "As printed, neither section covers it (`renewal_gap`)."

def homesteadAcreage : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-601, 47-631(b): does § 47-631(b)'s change-of-use \
    trigger reach a homestead of one to five acres excluded by the § 47-601 definition?"
  assumed := "Both acreages are modelled."

theorem renewalWindow_settled : Settled renewalWindow := sorry
theorem homesteadAcreage_settled : Settled homesteadAcreage := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47StormWater
