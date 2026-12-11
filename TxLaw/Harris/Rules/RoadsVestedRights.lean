import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42A §§ 15–20: vested rights

The vested rights sections of the *Regulations of Harris County, Texas for the
Approval and Acceptance of Infrastructure*: which earlier applications vest a
project (§ 15), dormant projects (§ 15), the petition to the County Engineer
and its clocks (§ 16), appeal to the Hearing Examiner (§§ 17–19), and review by
Commissioners Court (§ 20). Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – applications, progress events, petitions, parties.
2. **The text, clause by clause**.
3. **Statements and proofs**, with worked timelines.

**Units.** Days are whole calendar days counted from day 0 unless the text
says "working days" (§ 19), which are counted separately. Money in cents.

Findings stated as theorems or noted in comments:
* § 15 deems a project dormant "If no progress has been made towards
  completion" but never says over what period; the period is a parameter
  here (`dormant`), and any single progress event defeats dormancy
  (`one_progress_event_suffices`).
* The 5 % cost test of § 15 excludes land acquisition; costs of exactly 5 %
  count (`five_percent_edge`).
* § 15's last paragraph speaks of approval "under Chapter 19 Flood Plain
  Management, Section 4.09 Vested Rights" — a cross-reference to the
  floodplain regulations' vested rights section from inside the
  infrastructure regulations, whose own vested rights section is § 15. It is
  kept as written (`water_code_never_relieved`).
* §§ 16–17: the longest path from a complete petition to the Examiner's
  hearing is 75 days (`latest_hearing_day`); § 17 gives the Examiner 15 days
  but sets no time limit for filing the appeal itself — that is § 16's 30 days.
* § 20 lets only the County Engineer or the appellant object, within 10 days,
  and Commissioners Court may only "affirm or reverse"; the Engineer's own
  determination may grant or deny "in whole or in part"
  (`court_has_two_outcomes`). Nothing says what happens if no one objects;
  here the Examiner's decision then stands (a choice).
* § 20 sends mailed notice to the appellant only when the County Engineer
  objects; nothing provides notice to the Engineer when the appellant objects.

Not modelled: what counts as "Substantially Modified" or "Administratively
Complete" (undefined in these sections; they are facts), and the content of
Local Government Code ch. 245 beyond the sections cited. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsVestedRights

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Applications § 15 names. -/
inductive AppKind where
  | preliminaryPlat | generalPlan | developmentPermit | drainageReport
  deriving DecidableEq, Repr

/-- An earlier application a project relies on, § 15. -/
structure PriorApplication where
  kind : AppKind
  administrativelyComplete : Bool
  /-- For a preliminary plat: "completed or unexpired". -/
  completedOrUnexpired : Bool := true
  /-- Day submitted (to the County, or a municipality for a plat). -/
  filedDay : Nat
  deriving Repr

/-- Progress towards completion, § 15 (any one suffices). -/
inductive Progress where
  | finalPlatOrPlanApplication
  | goodFaithPermitFiling
  /-- Development costs, excluding land, and the latest appraised market
  value of the real property (cents). -/
  | costs (spent appraisedValue : Nat)
  | fiscalSecurityPosted
  | utilityOrImpactFeesPaid
  deriving DecidableEq, Repr

/-- A calendar date. -/
structure Date where
  y : Nat
  m : Nat
  d : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 15 Vested rights -/

/-- § 15: a project's rights accrue from (1) a completed or unexpired
administratively complete Preliminary Plat application ("does not include
General Plans"), (2) an administratively complete development permit
application, or (3) an administratively complete drainage report, each
"submitted ... on or before midnight of the effective date of the most
currently amended Regulations" and in each case only "provided the project is
not Substantially Modified". -/
def vests (a : PriorApplication) (effectiveDay : Nat) (substantiallyModified : Bool) : Bool :=
  let kindOk := match a.kind with
    | .preliminaryPlat => a.completedOrUnexpired
    | .developmentPermit | .drainageReport => true
    | .generalPlan => false
  kindOk && a.administrativelyComplete && a.filedDay ≤ effectiveDay && !substantiallyModified

/-- § 15: "It is the responsibility of the permit applicant to demonstrate a
project's entitlement"; the determination "is to be completed prior to the
filing of an administratively complete permit application, plat application,
or development plan application". -/
def determinationTimely (determinationDay newApplicationDay : Nat) : Bool :=
  determinationDay < newApplicationDay

/-- § 15: the cost progress test, "in the aggregate amount of five percent of
the most recent appraised market value", read as at least 5 %. -/
def costsCount (spent appraisedValue : Nat) : Bool := 100 * spent ≥ 5 * appraisedValue

/-- Does one event count as progress? -/
def Progress.counts : Progress → Bool
  | .costs s v => costsCount s v
  | _ => true

/-- § 15: "If no progress has been made towards completion of a project, the
project will be deemed a Dormant Project". The period over which progress is
looked for is not stated; `events` are those within whatever period applies. -/
def dormant (events : List Progress) : Bool := !events.any Progress.counts

/-- § 15: a dormant project's permit gets "an expiration date of two years from
the date the permit was issued". (A 29 February issue date has no
anniversary; the text does not say which day then applies.) -/
def dormantExpiration (issued : Date) : Date := { issued with y := issued.y + 2 }

/-- § 15: dormant projects "are subject to review under these Regulations" —
they lose the protection of the earlier rules. -/
def reviewedUnderCurrentRules (vested isDormant : Bool) : Bool := !vested || isDormant

/-- § 15: approval under the vested rights provisions "does not relieve an
applicant from the requirement to comply with Texas Water Code Section
11.086". -/
def waterCode11086Applies (_approvedUnderVestedRights : Bool) : Bool := true

/-! ### § 16 Determination -/

/-- The petition's required contents, § 16 (1)–(7). -/
structure Petition where
  nameAddressPhoneFax : Bool
  property : Bool
  applicationsForRelief : Bool
  /-- The "project" (LGC § 245.001(3)) and the application or report that gives rise to it. -/
  project : Bool
  /-- The first application in the series of permits and each later one, by type and dates. -/
  seriesOfPermits : Bool
  /-- The provisions in effect at the original application that control. -/
  controllingProvisions : Bool
  /-- The specific provisions said not to apply. -/
  provisionsNotApplicable : Bool
  /-- It explains the factual and legal bases. -/
  bases : Bool
  deriving Repr

def Petition.complete (p : Petition) : Bool :=
  p.nameAddressPhoneFax && p.property && p.applicationsForRelief && p.project &&
    p.seriesOfPermits && p.controllingProvisions && p.provisionsNotApplicable && p.bases

/-- § 16: the petition goes in "prior to the submission of an Administratively
Complete permit application, plat application or development plan
application". -/
def petitionTimely (petitionDay applicationDay : Nat) : Bool := petitionDay < applicationDay

/-- § 16: "Within 15 days of receipt of a petition, the County Engineer shall
make a determination as to whether the petition contains the information". -/
def completenessDeadline (receiptDay : Nat) : Nat := receiptDay + 15

/-- § 16: if incomplete, written notice of the deficiencies "within five days
of the determination". -/
def deficiencyNoticeDeadline (completenessDay : Nat) : Nat := completenessDay + 5

/-- § 16: "Within 30 days of the receipt of a petition that meets the minimum
requirements", the County Engineer renders a determination. -/
def determinationDeadline (completeReceiptDay : Nat) : Nat := completeReceiptDay + 30

/-- § 16 outcomes: grant or deny, "in whole or in part". -/
inductive Determination where
  | grantWhole | grantPart | denyWhole | denyPart
  deriving DecidableEq, Repr

/-- § 16: an appeal to the Hearing Examiner "must be filed within 30 days of the
County Engineer's determination". -/
def appealDeadline (determinationDay : Nat) : Nat := determinationDay + 30

/-! ### § 17 Appeals -/

/-- § 17: the hearing is "scheduled as soon as practicable but within 15 days
of the receipt of the written appeal". **A choice:** read as the hearing
being held within 15 days. -/
def hearingDeadline (appealReceiptDay : Nat) : Nat := appealReceiptDay + 15

/-- § 17: appeals are "initiated by the filing of an appeal with the Hearing
Examiner in writing". -/
def appealValid (written : Bool) (filedDay determinationDay : Nat) : Bool :=
  written && filedDay ≤ appealDeadline determinationDay

/-- Who receives the Notice of Hearing, § 17. -/
inductive NoticeCopy where
  /-- The original and the Certificate to Commissioners Court, filed with the Clerk. -/
  | clerkOriginalAndCertificate
  | examinerFile
  | appellant
  | countyEngineer
  deriving DecidableEq, Repr

def requiredNoticeCopies : List NoticeCopy :=
  [.clerkOriginalAndCertificate, .examinerFile, .appellant, .countyEngineer]

def noticeDistributionOk (sent : List NoticeCopy) : Bool := requiredNoticeCopies.all sent.contains

/-! ### § 18 Hearing -/

/-- § 18: the Examiner hears the County Engineer and witnesses, the appellant
and witnesses, reviews all submitted documents and exhibits, and keeps "an
accurate record of the evidence"; the Examiner "will not be bound by formal
rules of evidence" and may exclude what is not relevant. -/
structure Hearing where
  heardEngineerAndWitnesses : Bool
  heardAppellantAndWitnesses : Bool
  reviewedAllSubmissions : Bool
  recordKept : Bool
  deriving Repr

def Hearing.ok (h : Hearing) : Bool :=
  h.heardEngineerAndWitnesses && h.heardAppellantAndWitnesses && h.reviewedAllSubmissions && h.recordKept

/-- § 18: may an exhibit be excluded? Only for relevance; formal rules of
evidence do not bind. -/
def mayExclude (examinerConsidersRelevant : Bool) : Bool := !examinerConsidersRelevant

/-! ### § 19 Decision -/

/-- § 19: "a written decision within three working days of the Vested Rights
Appeal Hearing". Working days after the hearing. -/
def decisionTimely (workingDaysAfterHearing : Nat) : Bool := workingDaysAfterHearing ≤ 3

/-- Who gets the decision, § 19. -/
inductive DecisionCopy where
  | clerk | courtMembers | countyEngineer | appellantOriginal
  deriving DecidableEq, Repr

def decisionDistributionOk (sent : List DecisionCopy) : Bool :=
  [DecisionCopy.clerk, .courtMembers, .countyEngineer, .appellantOriginal].all sent.contains

/-! ### § 20 Commissioners Court review -/

/-- Who may object to the Examiner's decision, § 20. -/
inductive Party where
  | countyEngineer | appellant | other
  deriving DecidableEq, Repr

/-- § 20: "a written objection must be filed with the Clerk of Commissioners'
Court within 10 days of the date the Examiner's decision on vested rights is
filed". -/
def objectionValid (p : Party) (written : Bool) (decisionFiledDay objectionDay : Nat) : Bool :=
  p != .other && written && objectionDay ≤ decisionFiledDay + 10

/-- § 20: "If the objection is filed by the County Engineer, notice that the
matter is on the agenda will be sent to the appellant by mail". -/
def mailedNoticeToAppellant (p : Party) : Bool := p == .countyEngineer

/-- § 20: the matter goes on "the Agenda of Commissioners Court for review at
the next meeting". Meeting days; the first meeting after the objection. -/
def reviewMeeting (meetings : List Nat) (objectionDay : Nat) : Option Nat :=
  meetings.find? (· > objectionDay)

/-- § 20: "The Commissioners Court may either affirm or reverse the decision". -/
inductive CourtOutcome where
  | affirm | reverse
  deriving DecidableEq, Repr

/-- The final answer on an appeal: the Court's ruling if a valid objection was
filed, otherwise the Examiner's decision (a choice; § 20 is silent). -/
def finalDecision (examinerGrants : Bool) (court : Option CourtOutcome) : Bool :=
  match court with
  | some .affirm => examinerGrants
  | some .reverse => !examinerGrants
  | none => examinerGrants

/-! ## 3. Statements and proofs -/

/-- § 15: a general plan never vests. -/
theorem general_plan_never_vests (a : PriorApplication) (h : a.kind = .generalPlan) (e : Nat) (m : Bool) :
    vests a e m = false := by
  simp [vests, h]

/-- § 15: substantial modification always defeats vesting. -/
theorem modification_defeats (a : PriorApplication) (e : Nat) : vests a e true = false := by
  simp [vests]

/-- § 15: filed on the effective day still vests; a day late does not. -/
example : vests ⟨.drainageReport, true, true, 10⟩ 10 false = true ∧
    vests ⟨.drainageReport, true, true, 11⟩ 10 false = false := by decide

/-- § 15: any one counting progress event defeats dormancy. -/
theorem one_progress_event_suffices (p : Progress) (rest : List Progress) (h : p.counts = true) :
    dormant (p :: rest) = false := by
  simp [dormant, List.any_cons, h]

/-- § 15: nothing at all means dormant. -/
theorem nothing_is_dormant : dormant [] = true := rfl

/-- § 15: costs of exactly 5 % of a $1,000,000 appraisal count; a cent less does not. -/
theorem five_percent_edge :
    (Progress.costs 50_000_00 1_000_000_00).counts = true ∧
      (Progress.costs 49_999_99 1_000_000_00).counts = false := by decide

/-- § 15: a dormant permit issued 3 March 2024 expires 3 March 2026. -/
example : dormantExpiration ⟨2024, 3, 3⟩ = ⟨2026, 3, 3⟩ := rfl

/-- § 15: Water Code § 11.086 applies whatever the vested rights outcome. -/
theorem water_code_never_relieved (b : Bool) : waterCode11086Applies b = true := rfl

/-- § 15: a dormant project is reviewed under the current rules even if vested. -/
theorem dormant_loses_vesting (v : Bool) : reviewedUnderCurrentRules v true = true := by
  cases v <;> rfl

/-- §§ 16–17: if every deadline is met to the day, a complete petition received
on day `r` reaches the Examiner's hearing by day `r + 75`. -/
theorem latest_hearing_day (r det appeal hearing : Nat)
    (h1 : det ≤ determinationDeadline r) (h2 : appeal ≤ appealDeadline det)
    (h3 : hearing ≤ hearingDeadline appeal) : hearing ≤ r + 75 := by
  simp [determinationDeadline, appealDeadline, hearingDeadline] at *; omega

/-- § 16: an incomplete petition is told of its deficiencies by day 20 at latest. -/
theorem deficiency_notice_by_20 (r c n : Nat) (h1 : c ≤ completenessDeadline r)
    (h2 : n ≤ deficiencyNoticeDeadline c) : n ≤ r + 20 := by
  simp [completenessDeadline, deficiencyNoticeDeadline] at *; omega

/-- § 16: a petition filed the same day as the application is too late. -/
example : petitionTimely 5 5 = false ∧ petitionTimely 4 5 = true := by decide

/-- § 16: an appeal on day 30 after the determination is in time; day 31 is not. -/
example : appealValid true 30 0 = true ∧ appealValid true 31 0 = false := by decide

/-- § 17: all four copies of the Notice of Hearing must go out. -/
example : noticeDistributionOk [.appellant, .countyEngineer, .examinerFile] = false := by decide

/-- § 18: a hearing with no record fails. -/
example : Hearing.ok ⟨true, true, true, false⟩ = false := by decide

/-- § 19: four working days is late. -/
example : decisionTimely 3 = true ∧ decisionTimely 4 = false := by decide

/-- § 20: a third party can never object; day 10 is the last day. -/
theorem third_party_cannot_object (w : Bool) (f o : Nat) : objectionValid .other w f o = false := by
  simp [objectionValid]

example : objectionValid .appellant true 0 10 = true ∧ objectionValid .appellant true 0 11 = false := by
  decide

/-- § 20: only the County Engineer's objection triggers mailed notice. -/
theorem notice_only_when_engineer_objects :
    mailedNoticeToAppellant .countyEngineer = true ∧ mailedNoticeToAppellant .appellant = false := by
  decide

/-- § 20: the next meeting after the objection, not one on the same day. -/
example : reviewMeeting [5, 12, 19] 12 = some 19 := rfl

/-- § 20 vs § 16: the Engineer has four outcomes, the Court two. -/
theorem court_has_two_outcomes :
    [CourtOutcome.affirm, .reverse].length = 2 ∧
      [Determination.grantWhole, .grantPart, .denyWhole, .denyPart].length = 4 := by decide

/-- § 20: reversing twice is not possible; affirming keeps the Examiner's answer. -/
theorem affirm_keeps (g : Bool) : finalDecision g (some .affirm) = g := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(42, "Sec_15_Vested_Rights"),
   (42, "Sec_16_Vested_Rights_Determination"),
   (42, "Sec_17_Vested_Rights_Appeals"),
   (42, "Sec_18_Vested_Rights_Hearing_Before_The_Examiner"),
   (42, "Sec_19_Filing_Of_Examiner's_Decision_On_Vested_Rights_Appeals"),
   (42, "Sec_20_Review_Of_Vested_Rights_Appeal_By_Commissioners_Court")]

#guard countyCitesExist countyCites

/-- State sections §§ 15–16 cite: Local Government Code §§ 245.001 (definitions
of "permit" and "project"), 245.002 (rights vested on the first application),
245.004(9) (the exemption § 15 is "Subject to"), 245.005 (dormant projects),
and Water Code § 11.086. -/
def cites : List (Code × String) :=
  [(.LG, "245.001"), (.LG, "245.002"), (.LG, "245.004"), (.LG, "245.005"), (.WA, "11.086")]

#guard citesExist cites

end TxLaw.Harris.Rules.RoadsVestedRights
