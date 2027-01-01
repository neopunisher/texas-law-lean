import TxLaw.Rules.Core

/-!
# Family Code §§ 6.709, 81.001, 107.021, 153.009, 154.066 and 157.002: temporary orders during a divorce appeal, entitlement to a protective order, ad litems, interviews in chambers, underemployment, and motions for enforcement

From the official text as downloaded (current through 2025), with the transition
sections of the acts that last changed the rules. A reading aid, not legal advice.

**Modelled.**
* § 6.709(a)–(n): what a temporary order during a divorce appeal may do, how an
  injunction against dissipation and a suspension of the property division are
  limited, security, the deadline for the motion, how long the trial court keeps
  jurisdiction, modification and review. Dated: orders rendered before
  1 September 2017 (the 30-day limit and four listed reliefs of the former (a);
  the power in (j) to modify, not to enforce, and the whole of (k); S.B. 1237,
  §§ 1, 14–15), and "court costs" in (a)(2), which reaches suits filed on or
  after 1 September 2025 (H.B. 2524, § 56).
* § 81.001: when a protective order must be rendered, with the former "and is
  likely to occur in the future" for orders rendered before 1 September 2023
  (H.B. 1432, § 8), and whom § 85.001(b) lets the order bind.
* § 107.021(a), (a-1), (b): who may or must be appointed, and on what findings.
* § 153.009(a)–(f): when a child must or may be interviewed in chambers, who may
  be present, and when a record must be made. § 105.002(c) says which of the
  subjects here a jury decides.
* § 154.066(a)–(c): applying the guidelines to earning potential, dated for (b)
  (1 September 2013; H.B. 3017, § 4) and (c) (1 September 2021; S.B. 286, § 14),
  with the duty of § 154.0655(c) when § 154.066 or § 154.068 is applied.
* § 157.002(a)–(e): what a motion for enforcement must and may contain.

**Not modelled.** What is "equitable and necessary", "significantly less",
"represented adequately", "ordinary and concise language" and the like, which
stay findings. S.B. 1237, § 13, which let a party whose appeal was noticed before
1 September 2017 move under the former § 6.709 until 30 October 2017. The former
§ 6.709(a)'s text apart from its deadline and list of reliefs. Dates for the
other subsections S.B. 1237 added: (b)–(h) and (l)–(n) are computed from the
current text whatever the order's date. Security to
supersede a judgment under other law (`TxLaw.Rules.CP.SupersedeasSecurityCap`).
What is family violence (§ 71.004, modelled in
`TxLaw.Rules.CR.SpecialEvidenceRules`), the presumption of § 81.0015, the order
after violation of an expired order without a new finding (§ 85.002), agreed
orders (§ 85.005), and how long an order lasts
(`TxLaw.Rules.FA.ProtectiveOrderDuration`). Appointments in suits by a
governmental entity (§§ 107.011–107.016) and the appointments § 107.022 bars.
The text of § 107.021 before suits filed on 1 September 2005 and of § 153.009
before 18 June 2005. The amount of child support once earning potential is used.
Time limits for enforcement (§§ 157.004–157.005) and the contents of the
enforcement order (§ 157.166).
-/

namespace TxLaw.Rules.FA.ProtectiveOrdersTemporaryOrdersAndAdLitem

/-! ## § 6.709: temporary orders during appeal -/

/-- The day S.B. 1237 (2017) took effect. It reaches "only ... an order that is
rendered on or after" that day. -/
def sb1237 : Day := date 2017 9 1

/-- The day H.B. 2524 (2025) took effect. It reaches "a suit that is filed on or
after" that day. -/
def hb2524 : Day := date 2025 9 1

/-- (a)(1)–(6). The list follows "including", so it is not closed: `other` is a
further provision. -/
inductive Relief where
  /-- (1) "requiring the support of either spouse" -/
  | spousalSupport
  /-- (2) attorney's fees, court costs, and expenses -/
  | feesCostsExpenses
  /-- (3) "appointing a receiver" -/
  | receiver
  /-- (4) "exclusive occupancy of the parties' residence pending the appeal" -/
  | exclusiveOccupancy
  /-- (5) "enjoining a party from dissipating or transferring the property
  awarded to the other party" -/
  | enjoinDissipation
  /-- (6) "suspending the operation of all or part of the property division that
  is being appealed" -/
  | suspendDivision
  /-- Anything else equitable and necessary. -/
  | other
  deriving DecidableEq, Repr

/-- The reliefs the text listed for an order rendered on a day: the former (a)
had (1)–(4). -/
def s709a_listed (rendered : Day) (r : Relief) : Bool :=
  match r with
  | .enjoinDissipation | .suspendDivision => decide (sb1237 ≤ rendered)
  | .other => false
  | _ => true

inductive FeeItem where
  | attorneysFees | courtCosts | expenses
  deriving DecidableEq, Repr

/-- (a)(2): "reasonable and necessary attorney's fees, court costs, and
expenses"; in a suit filed before 1 September 2025, "attorney's fees and
expenses". -/
def s709a2_items (suitFiled : Day) : List FeeItem :=
  if hb2524 ≤ suitFiled then [.attorneysFees, .courtCosts, .expenses]
  else [.attorneysFees, .expenses]

structure OrderRequest where
  /-- "In a suit for dissolution of a marriage" -/
  dissolutionSuit : Bool := true
  /-- "on the motion of a party" -/
  onPartyMotion : Bool := true
  /-- "or on the court's own motion" -/
  onCourtsMotion : Bool := false
  /-- "after notice and hearing" -/
  noticeAndHearing : Bool := true
  /-- "considered equitable and necessary for the preservation of the property" -/
  necessaryForProperty : Bool := true
  /-- "and for the protection of the parties during an appeal" -/
  necessaryForParties : Bool := true
  deriving DecidableEq, Repr

/-- (a), the conditions of any temporary order. **A choice:** the two purposes
are joined by "and", so both are required; compare "or" in (k)(2)
(`CaseLaw.preservationAndProtection`). -/
def s709a (q : OrderRequest) : Bool :=
  q.dissolutionSuit && (q.onPartyMotion || q.onCourtsMotion) && q.noticeAndHearing
    && q.necessaryForProperty && q.necessaryForParties

/-- (b)(1): an injunction under (a)(5) "may be rendered without" (A) a bond
between the spouses or (B) an affidavit or verified pleading of immediate and
irreparable injury. The text excuses these for that injunction only. -/
def s709b1_excused (r : Relief) : Bool := r == .enjoinDissipation

/-- (b)(2): it "is not required to" (A) define the injury or say why it is
irreparable, or (B) set the suit for trial on the merits. -/
def s709b2_excused (r : Relief) : Bool := r == .enjoinDissipation

/-- A use of property that an injunction might forbid. -/
structure PropertyUse where
  /-- "the property awarded to the other party in the trial court's property
  division" -/
  awardedToOtherParty : Bool := true
  /-- "for the purpose of suspending the enforcement of the property division
  that is the subject of the appeal" -/
  toSuspendEnforcement : Bool := false
  deriving DecidableEq, Repr

/-- (a)(5) and (b)(3): may the injunction forbid this use, transfer, conveyance
or dissipation? -/
def s709b3_mayForbid (u : PropertyUse) : Bool :=
  u.awardedToOtherParty && !u.toSuspendEnforcement

/-- The facts of an order that suspends all or part of the property division. -/
structure Suspension where
  /-- (c): "the trial court takes reasonable steps to ensure that the party
  awarded property ... is protected from the other party's dissipation or
  transfer of that property" -/
  reasonableSteps : Bool := true
  /-- (e): the court determines that the party awarded the property "can be
  adequately protected ... only if the other party provides security" -/
  onlySecurityProtects : Bool := false
  /-- The security the court requires under this section, if any. -/
  security : Option Cents := none
  /-- "the security that would otherwise be required by law" -/
  otherwiseRequired : Cents := 0
  deriving DecidableEq, Repr

/-- (c): a suspending order "may not be rendered unless" reasonable steps are
taken. -/
def s709c (s : Suspension) : Bool := s.reasonableSteps

/-- (d)(1)–(2): what the court "shall consider" on a request to suspend. -/
inductive SuspensionConsideration where
  /-- (1) whether relief under (a) is adequate to protect the party's interest -/
  | reliefUnderAAdequate
  /-- (2) whether the other party "should also be required to provide security" -/
  | securityAlsoRequired
  deriving DecidableEq, Repr

def s709d_mustConsider (requestToSuspend : Bool) : List SuspensionConsideration :=
  if requestToSuspend then [.reliefUnderAAdequate, .securityAlsoRequired] else []

/-- (e): on that determination the court "shall set the appropriate amount of
security". -/
def s709e_mustSetSecurity (s : Suspension) : Bool := s.onlySecurityProtects

/-- (f): the court "may require that the party who was not awarded the property
post all or only part of the security that would otherwise be required by law".
**A choice:** "all or only part" makes that sum a ceiling
(`CaseLaw.securityCeiling`). -/
def s709f_amountPermitted (amount otherwiseRequired : Cents) : Bool :=
  decide (amount ≤ otherwiseRequired)

/-- (f): "the trial court may grant any relief under Subsection (a), in addition
to requiring the party who was not awarded the property to post security". -/
def s709f_mayCombineWithSecurity (_r : Relief) : Bool := true

/-- (c), (e) and (f) together: is a suspending order permissible? **A choice:**
security is required only on the (e) determination
(`CaseLaw.suspensionWithoutSecurity`). -/
def s709_suspensionPermitted (s : Suspension) : Bool :=
  s709c s && (!s709e_mustSetSecurity s || s.security.isSome)
    && s.security.all (s709f_amountPermitted · s.otherwiseRequired)

/-- (g): the section "does not prevent" the other party from suspending
enforcement "as provided by law". -/
def s709g_maySuspendByLaw (rightByLaw _temporaryOrderRendered : Bool) : Bool := rightByLaw

/-- (h): a motion "seeking an original temporary order": (1) "may be filed before
trial"; (2) "may not be filed by a party after the date by which that party is
required to file the party's notice of appeal". The court's own motion is not a
filing by a party. -/
def s709h_motionTimely (byParty : Bool) (filed noticeOfAppealDue : Day) : Bool :=
  !byParty || decide (filed ≤ noticeOfAppealDue)

/-- (i): the day the 60 days run from. **A choice:** the first notice of appeal
any eligible party filed (`CaseLaw.sixtyDaysFromWhichNotice`). -/
def s709i_start : List Day → Option Day
  | [] => none
  | n :: rest => some (rest.foldl Day.earlier n)

/-- (i): "until the 60th day after" that date. **A choice:** the 60th day is
included, and a 60th day on a weekend or legal holiday extends to the next
business day, as Gov't Code § 311.014(b) does for periods of days
(`CaseLaw.sixtiethDay`). -/
def s709i_lastDay (holiday : Holidays) (noticeFiled : Day) : Day :=
  (noticeFiled.plus 60).rollPast fun d => isWeekend d || holiday d

/-- (i): may the court still hear and sign an original temporary order on `day`?
With no notice of appeal yet filed, the period has not begun to run. -/
def s709i_mayHearAndSign (holiday : Holidays) (notices : List Day) (day : Day) : Bool :=
  (s709i_start notices).all fun n => decide (day ≤ s709i_lastDay holiday n)

/-- The former (a), for an order rendered before 1 September 2017: "Not later
than the 30th day after the date an appeal is perfected". -/
def s709_formerLastDay (holiday : Holidays) (perfected : Day) : Day :=
  (perfected.plus 30).rollPast fun d => isWeekend d || holiday d

/-- Is an original temporary order signed on `rendered` within the time of the
text that governs it? -/
def s709_orderInTime (holiday : Holidays) (perfected : Day) (notices : List Day)
    (rendered : Day) : Bool :=
  if sb1237 ≤ rendered then s709i_mayHearAndSign holiday notices rendered
  else decide (rendered ≤ s709_formerLastDay holiday perfected)

/-- (j): jurisdiction to enforce continues "unless the appellate court, on a
proper showing, supersedes the trial court's order". The former text said the
same of enforcement, so no date is asked. -/
def s709j_mayEnforce (supersededOnProperShowing : Bool) : Bool :=
  !supersededOnProperShowing

/-- (j): jurisdiction "to modify", on the same condition. S.B. 1237 added the
words "modify and", and reaches "only ... an order that is rendered on or after"
1 September 2017. `rendered` is the day of the temporary order. **A choice:** the
date that counts is that of the order to be modified, not of the order modifying
it (`CaseLaw.modifyingAnEarlierOrder`). -/
def s709j_mayModify (rendered : Day) (supersededOnProperShowing : Bool) : Bool :=
  decide (sb1237 ≤ rendered) && !supersededOnProperShowing

structure Modification where
  /-- The day the previous temporary order was rendered. -/
  previousRendered : Day
  onPartyMotion : Bool := true
  onCourtsMotion : Bool := false
  noticeAndHearing : Bool := true
  /-- "a previous temporary order rendered under this section" -/
  previousOrderUnderSection : Bool := true
  /-- (1) "the circumstances of a party have materially and substantially changed
  since the rendition of the previous order" -/
  materialChange : Bool
  /-- (2) "equitable and necessary for the preservation of the property" -/
  necessaryForProperty : Bool
  /-- (2) "or for the protection of the parties during the appeal" -/
  necessaryForParties : Bool
  deriving DecidableEq, Repr

/-- (k): (1) and (2), and (2) is "property or ... parties". S.B. 1237 added (k):
an order rendered before 1 September 2017 "is governed by the law in effect
immediately before that date", which had no such subsection. -/
def s709k_mayModify (m : Modification) : Bool :=
  decide (sb1237 ≤ m.previousRendered)
    && (m.onPartyMotion || m.onCourtsMotion) && m.noticeAndHearing && m.previousOrderUnderSection
    && m.materialChange && (m.necessaryForProperty || m.necessaryForParties)

inductive ReviewRoute where
  /-- (l)(1) motion in the court of appeals "with jurisdiction or potential
  jurisdiction over the appeal" -/
  | motionInCourtOfAppeals
  /-- (l)(2) "proper assignment in the party's brief" -/
  | assignmentInBrief
  /-- (l)(3) "petition for writ of mandamus" -/
  | mandamus
  /-- (m) -/
  | interlocutoryAppeal
  deriving DecidableEq, Repr

/-- (l) and (m). -/
def s709l_mayReviewBy : ReviewRoute → Bool
  | .interlocutoryAppeal => false
  | _ => true

/-- (n): "The remedies provided in this section are cumulative of all other
remedies allowed by law." -/
def s709n_otherRemedyAvailable (allowedByLaw _remedyUnderSectionUsed : Bool) : Bool := allowedByLaw

/-! ## § 81.001: entitlement to a protective order -/

/-- The day H.B. 1432 (2023) took effect. It reaches "only ... a protective order
rendered on or after" that day. -/
def hb1432 : Day := date 2023 9 1

structure ViolenceFindings where
  /-- "the court finds that family violence has occurred" -/
  occurred : Bool
  /-- The former second finding: "and is likely to occur in the future". -/
  likelyInFuture : Bool := false
  deriving DecidableEq, Repr

/-- § 81.001: "A court shall render a protective order as provided by Section
85.001(b) if the court finds that family violence has occurred." `rendered` is
the day the order is rendered. -/
def s81_001_mustRender (rendered : Day) (f : ViolenceFindings) : Bool :=
  if hb1432 ≤ rendered then f.occurred else f.occurred && f.likelyInFuture

/-- § 85.001(b)(1): the order under § 85.022 "applying only to a person found to
have committed family violence" is mandatory. -/
def s85_001b1_mustBindUnder85022 (entitled foundToHaveCommitted : Bool) : Bool :=
  entitled && foundToHaveCommitted

/-- § 85.001(b)(2): the court "may" also render an order under § 85.021 "applying
to both parties that is in the best interest of" the protected person or a member
of that person's family or household. -/
def s85_001b2_mayRenderUnder85021 (entitled bestInterestOfProtected : Bool) : Bool :=
  entitled && bestInterestOfProtected

/-! ## § 107.021: discretionary appointments -/

/-- "an amicus attorney", "an attorney ad litem", "a guardian ad litem". -/
inductive Appointee where
  | amicusAttorney | attorneyAdLitem | guardianAdLitem
  deriving DecidableEq, Repr

structure ChildSuit where
  /-- "a suit in which the best interests of a child are at issue" -/
  bestInterestAtIssue : Bool := true
  /-- "filed by a governmental entity" -/
  filedByGovernment : Bool := false
  /-- "requesting termination of the parent-child relationship" -/
  requestsTermination : Bool := false
  /-- "or appointment of the entity as conservator of the child" -/
  requestsEntityAsConservator : Bool := false
  deriving DecidableEq, Repr

/-- (a): the suits in which the court "may appoint". -/
def s107_021a_reaches (s : ChildSuit) : Bool :=
  s.bestInterestAtIssue
    && !(s.filedByGovernment && (s.requestsTermination || s.requestsEntityAsConservator))

/-- (a-1): "a suit requesting termination of the parent-child relationship that
is not filed by a governmental entity". -/
def s107_021a1_reaches (s : ChildSuit) : Bool := s.requestsTermination && !s.filedByGovernment

/-- A party said to represent the child. -/
structure PartyRepresenting where
  /-- "the interests of the child will be represented adequately by" this party -/
  representsAdequately : Bool
  /-- whether the party's interests are "in conflict with the child's" -/
  interestsConflict : Bool
  deriving DecidableEq, Repr

/-- (a-1)'s exception: "a party to the suit whose interests are not in conflict
with the child's interests" will represent the child adequately. -/
def s107_021a1_excused (parties : List PartyRepresenting) : Bool :=
  parties.any fun p => p.representsAdequately && !p.interestsConflict

/-- (a-1): "the court shall ... appoint". -/
def s107_021a1_mustAppoint (s : ChildSuit) (parties : List PartyRepresenting) : Bool :=
  s107_021a1_reaches s && !s107_021a1_excused parties

/-- (a-1)(1)–(2): an amicus attorney or an attorney ad litem; a guardian ad litem
does not discharge the duty. -/
def s107_021a1_satisfies : Appointee → Bool
  | .amicusAttorney | .attorneyAdLitem => true
  | .guardianAdLitem => false

/-- (a), (a-1): "one of the following". **A choice:** one appointee in the suit,
counting (a) and (a-1) together (`CaseLaw.onlyOneAppointee`). `appointed` is
everyone appointed in it under either; `mayAppoint` tests one appointment taken
alone and does not ask who else has been appointed. -/
def s107_021_one (appointed : List Appointee) : Bool := decide (appointed.length ≤ 1)

structure AppointmentFindings where
  /-- (b)(1)(A): "due consideration to the ability of the parties to pay" -/
  consideredAbilityToPay : Bool := true
  /-- (b)(1)(B): balanced the child's interests against the cost, considering
  "the cost of available alternatives" -/
  balancedCost : Bool := true
  /-- (b)(2): "necessary to ensure the determination of the best interests of the
  child" -/
  necessary : Bool := false
  /-- (b)(3): the appointee is to serve with reasonable compensation -/
  reasonablyCompensated : Bool := true
  deriving DecidableEq, Repr

/-- (b)(1): what the court "shall" do "in determining whether to make an
appointment". -/
def s107_021b1 (f : AppointmentFindings) : Bool := f.consideredAbilityToPay && f.balancedCost

/-- (b)(2): necessity, "unless the appointment is otherwise required by this
code". -/
def s107_021b2 (requiredByCode : Bool) (f : AppointmentFindings) : Bool :=
  requiredByCode || f.necessary

/-- (b)(3): the court "may not require" service without reasonable
compensation. -/
def s107_021b3 (f : AppointmentFindings) : Bool := f.reasonablyCompensated

/-- Is this appointment within § 107.021? **A choice:** an appointment (a-1)
requires is one "otherwise required by this code", so needs no necessity finding
(`CaseLaw.requiredAppointmentNecessity`). Where (a-1) does not require one, (a)
governs. -/
def mayAppoint (s : ChildSuit) (parties : List PartyRepresenting) (f : AppointmentFindings)
    (a : Appointee) : Bool :=
  let required := s107_021a1_mustAppoint s parties && s107_021a1_satisfies a
  (required || s107_021a_reaches s) && s107_021b1 f && s107_021b2 required f && s107_021b3 f

/-! ## § 153.009: interview of child in chambers -/

inductive Proceeding where
  | nonjuryTrial | hearing | juryTrial
  deriving DecidableEq, Repr

/-- What the child's wishes are about. -/
inductive Subject where
  | conservatorship
  /-- "the person who shall have the exclusive right to determine the child's
  primary residence" -/
  | primaryResidence
  /-- § 105.002(c)(1)(E)–(F). -/
  | geographicRestriction
  | possession
  | access
  | otherIssue
  deriving DecidableEq, Repr

inductive Mover where
  | party | amicusAttorney | attorneyAdLitem | guardianAdLitem
  /-- "on the court's own motion" -/
  | court
  deriving DecidableEq, Repr

/-- "on the application of a party, the amicus attorney, or the attorney ad litem
for the child". A guardian ad litem is not named. -/
def s153_009_applicant : Mover → Bool
  | .party | .amicusAttorney | .attorneyAdLitem => true
  | .guardianAdLitem | .court => false

/-- (a)'s subjects. -/
def s153_009a_subject : Subject → Bool
  | .conservatorship | .primaryResidence => true
  | _ => false

/-- "In a nonjury trial or at a hearing". -/
def s153_009_setting (p : Proceeding) : Bool := p != .juryTrial

/-- (a): "the court shall interview in chambers a child 12 years of age or
older". `applications` are those who asked. -/
def s153_009a_must (p : Proceeding) (applications : List Mover) (subject : Subject)
    (age : Nat) : Bool :=
  s153_009_setting p && applications.any s153_009_applicant && s153_009a_subject subject
    && decide (12 ≤ age)

/-- (a): "may interview in chambers a child under 12" on application, and "on the
court's own motion for a purpose specified by this subsection" a child of any
age. -/
def s153_009a_may (p : Proceeding) (applications : List Mover) (subject : Subject)
    (age : Nat) : Bool :=
  s153_009_setting p && s153_009a_subject subject
    && ((applications.any s153_009_applicant && decide (age < 12)) || applications.contains .court)

/-- (b): "may interview the child in chambers" on "possession, access, or any
other issue", on application or the court's own motion, at any age. (a)'s two
subjects are left to (a), which already permits whatever (b) would. -/
def s153_009b_may (p : Proceeding) (applications : List Mover) (subject : Subject) : Bool :=
  s153_009_setting p && !s153_009a_subject subject
    && (applications.any s153_009_applicant || applications.contains .court)

/-- § 105.002(c)(1)–(2): is a party in a jury trial entitled to the jury's verdict
on this? `otherTried` answers for an issue § 105.002(c) does not name. -/
def s105_002c_juryIssue (otherTried : Bool) : Subject → Bool
  | .conservatorship | .primaryResidence | .geographicRestriction => true
  | .possession | .access => false
  | .otherIssue => otherTried

/-- (d): "In a jury trial, the court may not interview the child in chambers
regarding an issue on which a party is entitled to a jury verdict." -/
def s153_009d_forbidden (p : Proceeding) (entitledToVerdict : Bool) : Bool :=
  p == .juryTrial && entitledToVerdict

/-- (a), (b) and (d): may the court interview at all? **A choice:** (a) and (b)
give power only "in a nonjury trial or at a hearing", so a jury trial gives none,
even on an issue (d) does not forbid (`CaseLaw.juryTrialNonVerdictIssue`). -/
def s153_009_authorized (p : Proceeding) (applications : List Mover) (subject : Subject)
    (age : Nat) : Bool :=
  s153_009a_must p applications subject age || s153_009a_may p applications subject age
    || s153_009b_may p applications subject

/-- (c): an interview "does not diminish the discretion of the court in
determining the best interests of the child", so the child's wishes never bind. -/
def s153_009c_boundByWishes (_interviewed : Bool) : Bool := false

inductive Attendee where
  | attorneyForParty | amicusAttorney | guardianAdLitem | attorneyAdLitem
  | partyInPerson | other
  deriving DecidableEq, Repr

/-- (e): whom "the court may permit ... to be present". -/
def s153_009e_mayPermit : Attendee → Bool
  | .attorneyForParty | .amicusAttorney | .guardianAdLitem | .attorneyAdLitem => true
  | .partyInPerson | .other => false

/-- (f): "On the motion of a party, the amicus attorney, or the attorney ad litem
for the child, or on the court's own motion, the court shall cause a record of the
interview to be made when the child is 12 years of age or older." -/
def s153_009f_recordRequired (motions : List Mover) (age : Nat) : Bool :=
  (motions.any s153_009_applicant || motions.contains .court) && decide (12 ≤ age)

/-- (f): "A record of the interview shall be part of the record in the case." -/
def s153_009f_partOfRecord (recordMade : Bool) : Bool := recordMade

/-! ## § 154.066: intentional unemployment or underemployment -/

def hb3017 : Day := date 2013 9 1
def sb286 : Day := date 2021 9 1

/-- A proceeding to establish or modify child support. -/
structure SupportProceeding where
  filed : Day
  /-- The day it ceased to be pending in a trial court; `none` if still
  pending. -/
  concluded : Option Day := none
  deriving DecidableEq, Repr

/-- "pending in a trial court on or filed on or after the effective date". -/
def SupportProceeding.reachedBy (p : SupportProceeding) (effective : Day) : Bool :=
  decide (effective ≤ p.filed) || p.concluded.all fun d => decide (effective ≤ d)

structure Obligor where
  actualIncome : Cents
  /-- "what the obligor could earn" -/
  earningPotential : Cents
  /-- "significantly less" -/
  significantlyLess : Bool
  /-- Found intentionally unemployed or underemployed on a ground other than
  incarceration. **A choice:** the conduct that led to confinement counts as part
  of the incarceration, not as another ground
  (`CaseLaw.conductBehindIncarceration`). -/
  intentionalApartFromIncarceration : Bool
  /-- Incarceration is the ground offered. -/
  incarcerated : Bool := false
  /-- Whether the court would treat that incarceration as intentional, where
  (c) does not apply. -/
  incarcerationFoundIntentional : Bool := false
  /-- A purpose to reduce child support. Not an element: see
  `CaseLaw.intentionalNeedsPurpose_ruling`. -/
  purposeToReduceSupport : Bool := false
  deriving DecidableEq, Repr

/-- (c): "The court may not consider incarceration as intentional unemployment or
underemployment when establishing or modifying a support order." -/
def s154_066c_intentional (p : SupportProceeding) (o : Obligor) : Bool :=
  o.intentionalApartFromIncarceration
    || (!p.reachedBy sb286 && o.incarcerated && o.incarcerationFoundIntentional)

/-- (a): "the court may apply the support guidelines to the earning potential of
the obligor". -/
def s154_066a_mayUsePotential (p : SupportProceeding) (o : Obligor) : Bool :=
  decide (o.actualIncome < o.earningPotential) && o.significantlyLess
    && s154_066c_intentional p o

/-- The incomes the court may apply the guidelines to, as between the actual and
the potential. "May": the actual income always remains open. -/
def permittedIncomes (p : SupportProceeding) (o : Obligor) : List Cents :=
  if s154_066a_mayUsePotential p o then [o.actualIncome, o.earningPotential]
  else [o.actualIncome]

/-- (b)(1)–(2). -/
inductive VABenefit where
  /-- "disability benefits", 38 U.S.C. § 101(16) -/
  | disabilityCompensation
  /-- "non-service-connected disability pension benefits", § 101(17) -/
  | nonServiceConnectedPension
  deriving DecidableEq, Repr

/-- (b): "the court may consider evidence that the obligor is a veteran ... who is
seeking or has been awarded" either benefit. `true` means (b) names the
evidence; `false` does not mean other law bars it. -/
def s154_066b_names (p : SupportProceeding) (veteran : Bool) (seekingOrAwarded : Option VABenefit) :
    Bool :=
  p.reachedBy hb3017 && veteran && seekingOrAwarded.isSome

/-- § 154.0655(c): "In the absence of evidence of a party's resources, the court,
when applying Section 154.066 or 154.068, shall consider relevant background
circumstances regarding the obligor". Applying either section is enough. Added by
the 2021 act. -/
def s154_0655c_mustConsider (p : SupportProceeding)
    (applying154_066 applying154_068 evidenceOfResources : Bool) : Bool :=
  p.reachedBy sb286 && (applying154_066 || applying154_068) && !evidenceOfResources

/-! ## § 157.002: contents of a motion for enforcement -/

inductive Signer where
  | movant | movantsAttorney | someoneElse
  deriving DecidableEq, Repr

/-- One date of alleged contempt. (b)(2) -/
structure ContemptDate where
  amountDueStated : Bool := true
  /-- What was in fact paid. -/
  paid : Cents
  amountPaidStated : Bool := true
  deriving DecidableEq, Repr

/-- One occasion of failure to comply with conservatorship, possession or access.
(c) -/
structure Occasion where
  dateStated : Bool := true
  placeStated : Bool := true
  /-- "if applicable, the time" -/
  timeApplicable : Bool := false
  timeStated : Bool := false
  deriving DecidableEq, Repr

structure Motion where
  /-- "in ordinary and concise language" -/
  ordinaryConcise : Bool := true
  identifiesProvision : Bool := true
  statesNoncompliance : Bool := true
  statesRelief : Bool := true
  signature : Option Signer := some .movantsAttorney
  /-- "A motion for enforcement of child support" -/
  childSupport : Bool := false
  /-- A motion to enforce "conservatorship or possession of or access to a
  child". -/
  possessionOrAccess : Bool := false
  contemptRequested : Bool := false
  /-- (b)(1) "the amount owed as provided in the order" -/
  amountOwedStated : Bool := false
  /-- (b)(1) "the amount paid" -/
  amountPaidStated : Bool := false
  /-- (b)(1) "the amount of arrearages" -/
  arrearagesStated : Bool := false
  /-- (b)(2) "the portion of the order allegedly violated" -/
  portionStated : Bool := false
  contemptDates : List ContemptDate := []
  occasions : List Occasion := []
  /-- Pleads "that the underlying order is enforceable by contempt". (d) -/
  pleadsEnforceableByContempt : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1)–(4), for every motion. -/
def s157_002a (m : Motion) : Bool :=
  m.ordinaryConcise && m.identifiesProvision && m.statesNoncompliance && m.statesRelief
    && (m.signature == some .movant || m.signature == some .movantsAttorney)

/-- (b)(1). -/
def s157_002b1 (m : Motion) : Bool :=
  m.amountOwedStated && m.amountPaidStated && m.arrearagesStated

/-- (b)(2), one date: "the amount due and the amount paid, if any". **A choice:**
"if any" excuses stating a paid amount when nothing was paid
(`CaseLaw.paidIfAny`). -/
def ContemptDate.sufficient (d : ContemptDate) : Bool :=
  d.amountDueStated && (d.paid == 0 || d.amountPaidStated)

/-- (b)(2): "if contempt is requested". -/
def s157_002b2 (m : Motion) : Bool :=
  !m.contemptRequested || (m.portionStated && m.contemptDates.all ContemptDate.sufficient)

/-- (b)(3): a registry payment record "may" be attached; no motion fails for
lacking one. -/
def s157_002b3_attachmentRequired : Bool := false

/-- (b)(4)(A): may ask that the arrearages be paid under a court-approved plan,
"if the obligor owes arrearages for a child receiving assistance" under Part A of
Title IV. -/
def s157_002b4A_mayRequestPlan (owesArrearagesForAssistedChild : Bool) : Bool :=
  owesArrearagesForAssistedChild

/-- (b)(4)(B): may ask for work activities "if the obligor is already subject to a
plan and is not incapacitated". -/
def s157_002b4B_mayRequestWork (owesArrearagesForAssistedChild subjectToPlan incapacitated : Bool) :
    Bool :=
  owesArrearagesForAssistedChild && subjectToPlan && !incapacitated

/-- (c), one occasion: "the date, place, and, if applicable, the time". -/
def Occasion.sufficient (o : Occasion) : Bool :=
  o.dateStated && o.placeStated && (!o.timeApplicable || o.timeStated)

/-- (c): "each occasion of the respondent's failure to comply". -/
def s157_002c (m : Motion) : Bool := m.occasions.all Occasion.sufficient

/-- (d): need the movant plead enforceability by contempt "to obtain other
appropriate enforcement remedies"? -/
def s157_002d_mustPleadForOtherRemedies : Bool := false

/-- (e): "The movant may allege repeated past violations of the order". -/
def s157_002e_mayAllegeRepeatedPast : Bool := true

/-- (e): "future violations of a similar nature may occur before the date of the
hearing" may be alleged. -/
def s157_002e_mayAllegeFuture (similarNature : Bool) (expected hearing : Day) : Bool :=
  similarNature && decide (expected < hearing)

/-- Does the motion have what § 157.002(a)–(c) say it "must"? -/
def motionSufficient (m : Motion) : Bool :=
  s157_002a m
    && (!m.childSupport || (s157_002b1 m && s157_002b2 m))
    && (!m.possessionOrAccess || s157_002c m)

/-! ## Worked examples -/

-- § 6.709(a), (a)(2) and the former list
#guard s709a {}
#guard !s709a { necessaryForProperty := false }
#guard !s709a { noticeAndHearing := false }
#guard s709a { onPartyMotion := false, onCourtsMotion := true }
#guard s709a_listed (date 2017 9 1) .suspendDivision
#guard !s709a_listed (date 2017 8 31) .suspendDivision
#guard s709a_listed (date 2017 8 31) .receiver
#guard s709a2_items (date 2025 9 1) == [.attorneysFees, .courtCosts, .expenses]
#guard s709a2_items (date 2025 8 31) == [.attorneysFees, .expenses]
-- (b)
#guard s709b1_excused .enjoinDissipation && !s709b1_excused .receiver
#guard s709b2_excused .enjoinDissipation && !s709b2_excused .suspendDivision
#guard s709b3_mayForbid {}
#guard !s709b3_mayForbid { toSuspendEnforcement := true }
#guard !s709b3_mayForbid { awardedToOtherParty := false }
-- (c)–(f)
#guard s709_suspensionPermitted {}
#guard !s709_suspensionPermitted { reasonableSteps := false }
#guard !s709_suspensionPermitted { onlySecurityProtects := true }
#guard s709_suspensionPermitted
  { onlySecurityProtects := true, security := some 50_000_00, otherwiseRequired := 50_000_00 }
#guard !s709_suspensionPermitted
  { security := some 50_000_01, otherwiseRequired := 50_000_00 }
#guard (s709d_mustConsider true).length == 2 && s709d_mustConsider false == []
#guard s709f_mayCombineWithSecurity .receiver
#guard s709g_maySuspendByLaw true true
-- (h): on the due date is in time; the next day is not, for a party
#guard s709h_motionTimely true (date 2026 3 2) (date 2026 3 2)
#guard !s709h_motionTimely true (date 2026 3 3) (date 2026 3 2)
#guard s709h_motionTimely false (date 2026 3 3) (date 2026 3 2)
-- (i): notice filed Monday 2 March 2026; the 60th day is Friday 1 May
#guard s709i_lastDay noHolidays (date 2026 3 2) == date 2026 5 1
-- notice filed Tuesday 3 March: the 60th day is a Saturday, so Monday 4 May
#guard s709i_lastDay noHolidays (date 2026 3 3) == date 2026 5 4
#guard s709i_mayHearAndSign noHolidays [date 2026 3 2] (date 2026 5 1)
#guard !s709i_mayHearAndSign noHolidays [date 2026 3 2] (date 2026 5 2)
#guard s709i_mayHearAndSign noHolidays [] (date 2026 5 2)
#guard s709i_start [date 2026 3 20, date 2026 3 2] == some (date 2026 3 2)
-- the former 30 days: perfected 1 March 2017, so Friday 31 March
#guard s709_orderInTime noHolidays (date 2017 3 1) [date 2017 3 1] (date 2017 3 31)
#guard !s709_orderInTime noHolidays (date 2017 3 1) [date 2017 3 1] (date 2017 4 3)
-- (j)–(n)
#guard s709j_mayEnforce false && !s709j_mayEnforce true
#guard s709j_mayModify (date 2017 9 1) false && !s709j_mayModify (date 2017 9 1) true
#guard !s709j_mayModify (date 2017 8 31) false
#guard s709k_mayModify
  { previousRendered := date 2017 9 1, materialChange := true,
    necessaryForProperty := false, necessaryForParties := true }
#guard !s709k_mayModify
  { previousRendered := date 2017 8 31, materialChange := true,
    necessaryForProperty := false, necessaryForParties := true }
#guard !s709k_mayModify
  { previousRendered := date 2026 1 5, materialChange := false,
    necessaryForProperty := true, necessaryForParties := true }
#guard s709l_mayReviewBy .mandamus && !s709l_mayReviewBy .interlocutoryAppeal
#guard s709n_otherRemedyAvailable true true

-- § 81.001 and § 85.001(b)
#guard s81_001_mustRender (date 2023 9 1) { occurred := true }
#guard !s81_001_mustRender (date 2023 8 31) { occurred := true }
#guard s81_001_mustRender (date 2023 8 31) { occurred := true, likelyInFuture := true }
#guard !s81_001_mustRender (date 2026 1 5) { occurred := false, likelyInFuture := true }
#guard s85_001b1_mustBindUnder85022 true true && !s85_001b1_mustBindUnder85022 true false
#guard s85_001b2_mayRenderUnder85021 true true && !s85_001b2_mayRenderUnder85021 false true

-- § 107.021
#guard s107_021a_reaches {}
#guard !s107_021a_reaches { filedByGovernment := true, requestsTermination := true }
#guard !s107_021a_reaches { filedByGovernment := true, requestsEntityAsConservator := true }
#guard s107_021a_reaches { filedByGovernment := true }
#guard s107_021a1_mustAppoint { requestsTermination := true } []
#guard s107_021a1_mustAppoint { requestsTermination := true }
  [{ representsAdequately := true, interestsConflict := true }]
#guard !s107_021a1_mustAppoint { requestsTermination := true }
  [{ representsAdequately := true, interestsConflict := false }]
#guard !s107_021a1_mustAppoint { requestsTermination := true, filedByGovernment := true } []
#guard s107_021a1_satisfies .amicusAttorney && !s107_021a1_satisfies .guardianAdLitem
#guard s107_021_one [.amicusAttorney] && !s107_021_one [.amicusAttorney, .guardianAdLitem]
#guard !mayAppoint {} [] {} .guardianAdLitem
#guard mayAppoint {} [] { necessary := true } .guardianAdLitem
#guard mayAppoint { requestsTermination := true } [] {} .attorneyAdLitem
#guard !mayAppoint { requestsTermination := true } [] {} .guardianAdLitem
#guard !mayAppoint { requestsTermination := true } [] { balancedCost := false } .amicusAttorney
#guard !mayAppoint {} [] { necessary := true, reasonablyCompensated := false } .amicusAttorney

-- § 153.009: twelve is "12 years of age or older"
#guard s153_009a_must .nonjuryTrial [.party] .primaryResidence 12
#guard !s153_009a_must .nonjuryTrial [.party] .primaryResidence 11
#guard s153_009a_may .nonjuryTrial [.party] .primaryResidence 11
#guard !s153_009a_must .hearing [.court] .conservatorship 14
#guard s153_009a_may .hearing [.court] .conservatorship 14
#guard !s153_009a_must .hearing [.guardianAdLitem] .conservatorship 14
#guard !s153_009a_must .juryTrial [.party] .conservatorship 14
#guard !s153_009a_must .hearing [.party] .possession 14
#guard s153_009b_may .hearing [.party] .possession
#guard s153_009d_forbidden .juryTrial (s105_002c_juryIssue false .primaryResidence)
#guard !s153_009d_forbidden .juryTrial (s105_002c_juryIssue false .access)
#guard !s153_009_authorized .juryTrial [.party] .access 14
#guard s153_009e_mayPermit .guardianAdLitem && !s153_009e_mayPermit .partyInPerson
#guard s153_009f_recordRequired [.court] 12
#guard !s153_009f_recordRequired [.party] 11
#guard !s153_009f_recordRequired [] 15
#guard !s153_009f_recordRequired [.guardianAdLitem] 15
#guard s153_009f_partOfRecord true
#guard !s153_009c_boundByWishes true

-- § 154.066
private def now : SupportProceeding := { filed := date 2026 1 5 }
private def old : SupportProceeding := { filed := date 2019 1 7, concluded := some (date 2020 6 1) }
private def underemployed : Obligor :=
  { actualIncome := 1_200_00, earningPotential := 5_000_00, significantlyLess := true,
    intentionalApartFromIncarceration := true }
private def prisoner : Obligor :=
  { actualIncome := 0, earningPotential := 3_000_00, significantlyLess := true,
    intentionalApartFromIncarceration := false, incarcerated := true,
    incarcerationFoundIntentional := true }

#guard s154_066a_mayUsePotential now underemployed
#guard !s154_066a_mayUsePotential now { underemployed with significantlyLess := false }
#guard !s154_066a_mayUsePotential now { underemployed with earningPotential := 1_200_00 }
#guard !s154_066a_mayUsePotential now prisoner
#guard s154_066a_mayUsePotential old prisoner
-- filed before 1 September 2021 but still pending then: (c) applies
#guard !s154_066a_mayUsePotential { filed := date 2020 5 1 } prisoner
#guard !s154_066a_mayUsePotential { filed := date 2020 5 1, concluded := some (date 2021 9 1) }
  prisoner
#guard s154_066a_mayUsePotential { filed := date 2020 5 1, concluded := some (date 2021 8 31) }
  prisoner
#guard permittedIncomes now underemployed == [1_200_00, 5_000_00]
#guard s154_066b_names now true (some .nonServiceConnectedPension)
#guard !s154_066b_names now true none
#guard s154_0655c_mustConsider now true false false
#guard s154_0655c_mustConsider now false true false
#guard !s154_0655c_mustConsider now false false false
#guard !s154_0655c_mustConsider now true false true
#guard !s154_0655c_mustConsider old true true false

-- § 157.002
private def support : Motion :=
  { childSupport := true, amountOwedStated := true, amountPaidStated := true,
    arrearagesStated := true }

#guard motionSufficient {}
#guard !motionSufficient { signature := some .someoneElse }
#guard !motionSufficient { signature := none }
#guard !motionSufficient { statesRelief := false }
#guard motionSufficient support
#guard !motionSufficient { support with arrearagesStated := false }
#guard !motionSufficient { support with contemptRequested := true }
#guard motionSufficient
  { support with contemptRequested := true, portionStated := true,
                 contemptDates := [{ paid := 0, amountPaidStated := false }] }
#guard !motionSufficient
  { support with contemptRequested := true, portionStated := true,
                 contemptDates := [{ paid := 100_00, amountPaidStated := false }] }
#guard motionSufficient { possessionOrAccess := true, occasions := [{}] }
#guard !motionSufficient { possessionOrAccess := true, occasions := [{}, { placeStated := false }] }
#guard !motionSufficient { possessionOrAccess := true, occasions := [{ timeApplicable := true }] }
#guard !s157_002b3_attachmentRequired
#guard s157_002b4A_mayRequestPlan true
#guard s157_002b4B_mayRequestWork true true false && !s157_002b4B_mayRequestWork true true true
#guard !s157_002b4B_mayRequestWork true false false
#guard !s157_002d_mustPleadForOtherRemedies
#guard s157_002e_mayAllegeRepeatedPast
#guard s157_002e_mayAllegeFuture true (date 2026 4 1) (date 2026 4 2)
#guard !s157_002e_mayAllegeFuture true (date 2026 4 2) (date 2026 4 2)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "6.709"), (.FA, "81.001"), (.FA, "81.0015"), (.FA, "85.001"), (.FA, "85.002"),
   (.FA, "85.005"), (.FA, "71.004"), (.FA, "105.002"), (.FA, "107.001"), (.FA, "107.021"),
   (.FA, "107.022"), (.FA, "153.009"), (.FA, "154.0655"), (.FA, "154.066"), (.FA, "154.068"),
   (.FA, "157.002"),
   (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-- **A temporary order is reviewed, but never by interlocutory appeal.** -/
theorem s709_review (r : ReviewRoute) : s709l_mayReviewBy r = true ↔ r ≠ .interlocutoryAppeal := by
  cases r <;> simp [s709l_mayReviewBy]

/-- **An injunction never reaches a use made to suspend enforcement.** -/
theorem s709_supersedeas_use_free (u : PropertyUse) (h : u.toSuspendEnforcement = true) :
    s709b3_mayForbid u = false := by simp [s709b3_mayForbid, h]

/-- **No suspension without reasonable steps**, whatever security is posted. -/
theorem s709_no_suspension_without_steps (s : Suspension) (h : s.reasonableSteps = false) :
    s709_suspensionPermitted s = false := by simp [s709_suspensionPermitted, s709c, h]

/-- **A party may move before trial**: any day up to the notice-of-appeal date is in
time. -/
theorem s709h_early_is_timely (filed due : Day) (h : filed ≤ due) :
    s709h_motionTimely true filed due = true := by simp [s709h_motionTimely, h]

/-- **The trial court always has at least sixty days** after the notice it counts
from. -/
theorem s709i_at_least_sixty (holiday : Holidays) (n : Day) :
    n.plus 60 ≤ s709i_lastDay holiday n := Day.le_rollPast _ _ _

/-- **(i) can give two answers** when two parties file on different days: on
15 May 2026 the period has run from the first notice and not from the second.
See `CaseLaw.sixtyDaysFromWhichNotice`. -/
theorem s709i_two_notices :
    s709i_mayHearAndSign noHolidays [date 2026 3 2] (date 2026 5 15) = false ∧
    s709i_mayHearAndSign noHolidays [date 2026 3 20] (date 2026 5 15) = true := by decide

/-- **(a) is stricter than (k)(2)**: an order that only protects the parties may
not be rendered under the "and" reading, yet a previous order may be modified on
that ground. -/
theorem s709_and_or :
    s709a { necessaryForProperty := false } = false ∧
    s709k_mayModify
      { previousRendered := date 2026 1 5, materialChange := true,
        necessaryForProperty := false, necessaryForParties := true }
      = true := by decide

/-- **An order rendered before 1 September 2017 may not be modified** under (j) or
(k), though (j) still lets it be enforced. -/
theorem s709_old_order_not_modified (m : Modification) (s : Bool)
    (h : ¬ sb1237 ≤ m.previousRendered) :
    s709j_mayModify m.previousRendered s = false ∧ s709k_mayModify m = false
      ∧ s709j_mayEnforce false = true := by
  simp [s709j_mayModify, s709k_mayModify, s709j_mayEnforce, h]

/-- **From 1 September 2023 one finding is enough**, and it is necessary. -/
theorem s81_001_current (d : Day) (f : ViolenceFindings) (h : hb1432 ≤ d) :
    s81_001_mustRender d f = f.occurred := by simp [s81_001_mustRender, h]

/-- **The amendment only widens entitlement**: an order that had to be rendered
under the former text still must be. -/
theorem s81_001_widened (before after : Day) (h : hb1432 ≤ after) (f : ViolenceFindings)
    (old : s81_001_mustRender before f = true) : s81_001_mustRender after f = true := by
  rw [s81_001_current after f h]
  unfold s81_001_mustRender at old
  split at old
  · exact old
  · simp at old; exact old.1

/-- **A suit a governmental entity files to terminate gets no appointment under
this section.** -/
theorem s107_021_government_termination (s : ChildSuit) (p : List PartyRepresenting)
    (f : AppointmentFindings) (a : Appointee)
    (hg : s.filedByGovernment = true) (ht : s.requestsTermination = true) :
    mayAppoint s p f a = false := by
  simp [mayAppoint, s107_021a1_mustAppoint, s107_021a1_reaches, s107_021a_reaches, hg, ht]

/-- **Wherever (a-1) applies, (a) applies too**, if the child's best interest is at
issue: a court excused under (a-1) may still appoint under (a). -/
theorem s107_021_a1_within_a (s : ChildSuit) (hb : s.bestInterestAtIssue = true)
    (h : s107_021a1_reaches s = true) : s107_021a_reaches s = true := by
  simp only [s107_021a1_reaches, Bool.and_eq_true, Bool.not_eq_true'] at h
  simp [s107_021a_reaches, hb, h.2]

/-- **"Shall" and "may" in (a) never overlap.** -/
theorem s153_009a_disjoint (p : Proceeding) (ms : List Mover) (s : Subject) (age : Nat)
    (hc : ms.contains .court = false) :
    ¬ (s153_009a_must p ms s age = true ∧ s153_009a_may p ms s age = true) := by
  simp only [s153_009a_must, s153_009a_may, hc, Bool.and_eq_true, Bool.or_false,
    decide_eq_true_eq]
  intro ⟨⟨_, h1⟩, _, _, h2⟩
  omega

/-- **With the court's own motion they can**: a child of 12 whom a party and the
court both want heard must be interviewed, and also "may" be. The duty governs. -/
theorem s153_009a_both :
    s153_009a_must .hearing [.party, .court] .conservatorship 12 = true ∧
    s153_009a_may .hearing [.party, .court] .conservatorship 12 = true := by decide

/-- **Nothing (a) or (b) authorizes is something (d) forbids.** -/
theorem s153_009_consistent (p : Proceeding) (ms : List Mover) (s : Subject) (age : Nat)
    (entitled : Bool) (h : s153_009_authorized p ms s age = true) :
    s153_009d_forbidden p entitled = false := by
  cases p <;> simp_all [s153_009_authorized, s153_009a_must, s153_009a_may, s153_009b_may,
    s153_009_setting, s153_009d_forbidden]

/-- **No record is required for a child under 12**, whoever asks. -/
theorem s153_009f_under_twelve (ms : List Mover) (age : Nat) (h : age < 12) :
    s153_009f_recordRequired ms age = false := by
  have : ¬ 12 ≤ age := by omega
  simp [s153_009f_recordRequired, this]

/-- **Under (c), incarceration alone never opens earning potential.** -/
theorem s154_066c_incarceration_alone (p : SupportProceeding) (o : Obligor)
    (hp : p.reachedBy sb286 = true) (h : o.intentionalApartFromIncarceration = false) :
    s154_066a_mayUsePotential p o = false := by
  simp [s154_066a_mayUsePotential, s154_066c_intentional, hp, h]

/-- **Purpose is not an element** (*Iliff*). -/
theorem s154_066_purpose_irrelevant (p : SupportProceeding) (o : Obligor) (b : Bool) :
    s154_066a_mayUsePotential p { o with purposeToReduceSupport := b }
      = s154_066a_mayUsePotential p o := rfl

/-- **The actual income is always permitted**: (a) says "may". -/
theorem s154_066a_discretionary (p : SupportProceeding) (o : Obligor) :
    o.actualIncome ∈ permittedIncomes p o := by
  unfold permittedIncomes; split <;> simp

/-- **Dropping the request for contempt drops (b)(2).** -/
theorem s157_002_contempt_optional (m : Motion) (h : motionSufficient m = true) :
    motionSufficient { m with contemptRequested := false } = true := by
  simp only [motionSufficient, s157_002a, s157_002b1, s157_002b2, s157_002c,
    Bool.and_eq_true, Bool.or_eq_true] at h ⊢
  obtain ⟨⟨ha, hb⟩, hc⟩ := h
  exact ⟨⟨ha, hb.imp id fun x => ⟨x.1, Or.inl rfl⟩⟩, hc⟩

/-- **Pleading enforceability by contempt changes nothing** about sufficiency. -/
theorem s157_002d_not_required (m : Motion) (b : Bool) :
    motionSufficient { m with pleadsEnforceableByContempt := b } = motionSufficient m := rfl

namespace CaseLaw

/-- `s709a`. -/
def preservationAndProtection : OpenQuestion where
  sections := [(.FA, "6.709")]
  question := "Must a temporary order under § 6.709(a) be equitable and necessary both for the \
    preservation of the property and for the protection of the parties, or is either enough?"
  assumed := "Both: (a) says 'and', where (k)(2) says 'or'."

theorem preservationAndProtection_settled : Settled preservationAndProtection := sorry

/-- `s709_suspensionPermitted`. -/
def suspensionWithoutSecurity : OpenQuestion where
  sections := [(.FA, "6.709")]
  question := "May a temporary order suspend enforcement of the property division without \
    requiring any security, when the court has not determined under (e) that only security \
    protects the other party?"
  assumed := "Yes: security is required only on the (e) determination; reasonable steps under (c) \
    are always required."

theorem suspensionWithoutSecurity_settled : Settled suspensionWithoutSecurity := sorry

/-- `s709f_amountPermitted`. -/
def securityCeiling : OpenQuestion where
  sections := [(.FA, "6.709")]
  question := "May the security set under § 6.709(e)–(f) exceed the security the party would \
    otherwise have to provide by law?"
  assumed := "No: (f) allows 'all or only part' of it."

theorem securityCeiling_settled : Settled securityCeiling := sorry

/-- `s709j_mayModify`, `s709k_mayModify`. -/
def modifyingAnEarlierOrder : OpenQuestion where
  sections := [(.FA, "6.709")]
  question := "S.B. 1237 reaches 'an order that is rendered on or after' 1 September 2017. May \
    a temporary order rendered before that day be modified by an order rendered after it?"
  assumed := "No: the earlier order 'is governed by the law in effect immediately before that \
    date' (§ 14), which gave jurisdiction to enforce it only."

theorem modifyingAnEarlierOrder_settled : Settled modifyingAnEarlierOrder := sorry

/-- `s709i_start`. -/
def sixtyDaysFromWhichNotice : OpenQuestion where
  sections := [(.FA, "6.709")]
  question := "When eligible parties file notices of appeal on different days, from which does the \
    60 days of § 6.709(i) run ('the date any eligible party has filed a notice of appeal')?"
  assumed := "The first filed."

theorem sixtyDaysFromWhichNotice_settled : Settled sixtyDaysFromWhichNotice := sorry

/-- `s709i_lastDay`. -/
def sixtiethDay : OpenQuestion where
  sections := [(.FA, "6.709"), (.GV, "311.014")]
  question := "Does 'until the 60th day' include the 60th day, and does a 60th day on a weekend or \
    legal holiday extend to the next business day?"
  assumed := "Yes to both."

theorem sixtiethDay_settled : Settled sixtiethDay := sorry

/-- `mayAppoint`. -/
def requiredAppointmentNecessity : OpenQuestion where
  sections := [(.FA, "107.021")]
  question := "Must the court find necessity under § 107.021(b)(2) before an appointment that \
    (a-1) requires?"
  assumed := "No: (a-1) makes it 'otherwise required by this code'."

def requiredAppointmentNecessity_statute : StatuteAnswer requiredAppointmentNecessity where
  citation := "Tex. Fam. Code § 107.021(a-1), (b)(2)"
  code := .FA
  sect := "107.021"
  words := "may make an appointment only if the court finds that the appointment is necessary to \
    ensure the determination of the best interests of the child, unless the appointment is \
    otherwise required by this code"
  holding := "No necessity finding is needed. (a-1) says the court 'shall' appoint unless it finds the \
    child's interests adequately represented. That appointment is required by this code, and \
    the specific mandate controls over (b)(2)'s general limit on appointments the court 'may' \
    make."
  changed := false

/-- `s107_021_one`. -/
def onlyOneAppointee : OpenQuestion where
  sections := [(.FA, "107.021")]
  question := "Does 'appoint one of the following' forbid appointing two of them (an amicus \
    attorney and a guardian ad litem) in the same suit?"
  assumed := "Yes: one in the suit, counting (a) and (a-1) together (`s107_021_one`)."

theorem onlyOneAppointee_settled : Settled onlyOneAppointee := sorry

/-- `s153_009_authorized`. -/
def juryTrialNonVerdictIssue : OpenQuestion where
  sections := [(.FA, "153.009")]
  question := "In a jury trial, may the court interview the child in chambers on an issue on which \
    no party is entitled to a verdict, such as a specific term of possession?"
  assumed := "Not as part of the trial: (a) and (b) give the power 'in a nonjury trial or at a \
    hearing'."

theorem juryTrialNonVerdictIssue_settled : Settled juryTrialNonVerdictIssue := sorry

/-- `s154_066c_intentional`. -/
def conductBehindIncarceration : OpenQuestion where
  sections := [(.FA, "154.066")]
  question := "Does § 154.066(c) also bar treating the offense or other conduct that led to \
    incarceration as intentional unemployment or underemployment?"
  assumed := "Yes: the loss of earnings from confinement is not counted under either name."

theorem conductBehindIncarceration_settled : Settled conductBehindIncarceration := sorry

/-- `s154_066a_mayUsePotential`: whether "intentional" takes a purpose to reduce
child support. -/
def intentionalNeedsPurpose : OpenQuestion where
  sections := [(.FA, "154.066")]
  question := "Must the unemployment or underemployment be for the purpose of avoiding child \
    support before the guidelines may be applied to earning potential?"
  assumed := "No."

def intentionalNeedsPurpose_ruling : Ruling intentionalNeedsPurpose where
  citation := "Iliff v. Iliff, 339 S.W.3d 74 (Tex. 2011)"
  opinion := 895310
  court := .highest
  words := "we hold that intent to avoid child support need not be proven for the trial court to \
    apply the child support guidelines to earning potential instead of actual earnings."
  holding := "No. Purpose to avoid support is a factor the trial court may consider, not something \
    that must be proved."
  changed := false
  currency := "§ 154.066 was amended in 2013 (adding (b)) and 2021 (adding (c)); the words of (a) \
    that the court read are unchanged."

/-- `ContemptDate.sufficient`. -/
def paidIfAny : OpenQuestion where
  sections := [(.FA, "157.002")]
  question := "In § 157.002(b)(2), when nothing was paid for a date of alleged contempt, must the \
    motion say so?"
  assumed := "No: 'the amount paid, if any' asks for a paid amount only when there is one."

def paidIfAny_statute : StatuteAnswer paidIfAny where
  citation := "Tex. Fam. Code § 157.002(b)(2)"
  code := .FA
  sect := "157.002"
  words := "for each date of alleged contempt, the amount due and the amount paid, if any"
  holding := "No. 'If any' requires a paid amount to be stated only where something was paid. The amount \
    due for the date must still be stated, and (b)(1) separately requires the totals owed, \
    paid and in arrears."
  changed := false

end CaseLaw

end TxLaw.Rules.FA.ProtectiveOrdersTemporaryOrdersAndAdLitem
