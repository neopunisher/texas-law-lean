import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 48, Subchapter 48C: Fair Chance Hiring Policy

The *Harris County Fair Chance Policy* (Order of 1-4-2022): whom it binds
(Scope; § 2.03), the four rules of § 1 (no criminal-history question on the
application, checks only after a conditional offer, records that may not be
considered, denial only for a relevant conviction after an individualized
assessment), existing law and sensitive positions (§ 3), and the procedure of
§ 4: the posting statement (4.01), applications (4.02), the conditional offer
packet (4.03), the excluded history (4.04), relevance (4.05), the
pre-disqualification notice (4.06), the 10-business-day response window
(4.07), mitigation evidence (4.08), final notice (4.09), the 7-day appeal and
20-day decision (4.10), confidentiality (4.11), outreach (4.12), data
collection (4.13) and the 60-day effective date. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`.
The Findings (whereas clauses) and Purpose are recorded as narrative in
`data/harris/coverage/C48.csv`.

Chapter 1, Section 2.1 ("County") is cross-referenced by § 2.02; it is not
imported. § 2.02's own text ("Harris County, Texas") is used.

Days are counted from day 0, a Monday, so that `d % 7 < 5` is a weekday
(holidays ignored); dates as `yyyymmdd` where the text names one.

Findings stated as theorems rather than settled silently:
* § 4.07 gives "10 business days after issuance" to respond and then forbids a
  decision "until the expiration of the 10-day period". Read as calendar days
  the second sentence lets HR decide four days before the business-day window
  closes (`ten_day_readings_differ`).
* § 4.10 says "within seven days" and "20 days" without saying calendar or
  business days, though § 4.07 two sections earlier says business days
  (`appeal_days_unspecified`); and it gives no outcome if the Department misses
  its 20 days (`no_default_on_missed_decision`).
* § 1 lets a law enforcement department ask about criminal history on the
  application for every position, but lets it run the check before a
  conditional offer only where law or a database agreement requires one: a
  records clerk in such a department may be asked but not checked
  (`asked_but_not_checked`).
* The § 4.01 posting statement says "Only relevant convictions will be
  considered", while § 4.05 also lets HR consider "the conduct underlying
  relevant criminal charges pending" (`posting_omits_pending_charges`).
* § 4.05's five relevance factors are stated for "a conviction"; for pending
  charges, which it also allows HR to consider, no test is given
  (`pendingChargeRelevance` is a parameter).
* § 3's sensitive positions (children, the elderly or disabled, hazardous
  substances) "will continue to require criminal history checks", but unless
  law or an agreement requires the check, § 1 still puts it after the
  conditional offer (`sensitive_position_check_after_offer`).
* § 2.03 numbers its second limb "(2)" with no "(1)"; read as Scope's
  departments plus adopting elected officials, it agrees with Scope
  (`department_def_matches_scope`).
* The effective-date clause is numbered "4." after § 4.13. Sixty days from
  January 4, 2022 is March 5, 2022 (`effective_march_5_2022`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PersonnelFairChance

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A County department, for Scope and § 2.03. -/
structure Dept where
  /-- The department head is elected. -/
  electedHead : Bool := false
  /-- The head reports to Commissioners Court. -/
  reportsToCC : Bool := true
  /-- For a department of an elected official: the official has adopted the policy. -/
  adoptedPolicy : Bool := false
  /-- A law enforcement department (§ 1, first rule). -/
  lawEnforcement : Bool := false
  deriving DecidableEq, Repr

/-- A position and the law that governs checks for it. -/
structure Position where
  /-- State or federal law, or a County agreement governing database access
  (e.g. CJIS), requires a criminal history check (§ 1, second rule). -/
  checkRequiredByLaw : Bool := false
  /-- Such law makes certain convictions automatic bars (§§ 1, 4.05, 4.07). -/
  automaticBarByLaw : Bool := false
  /-- § 3(1): unsupervised contact with children under 18. -/
  childrenContact : Bool := false
  /-- § 3(2): unsupervised contact with the elderly or disabled. -/
  elderlyDisabledContact : Bool := false
  /-- § 3(3): unsupervised handling of hazardous substances. -/
  hazardousSubstances : Bool := false
  deriving DecidableEq, Repr

/-- An item of criminal history. -/
inductive Record where
  /-- An arrest not followed by a conviction, charges no longer pending. -/
  | arrestNoConviction
  /-- An arrest with charges pending and unresolved at the time of the check. -/
  | pendingCharge
  /-- A sealed, dismissed or expunged conviction. -/
  | sealedDismissedExpunged
  /-- A misdemeanor conviction for which no jail sentence can be imposed. -/
  | finOnlyMisdemeanor
  /-- Any other conviction. -/
  | conviction
  deriving DecidableEq, Repr

/-- The § 4.05 factors for whether a conviction is relevant. -/
structure Factors where
  /-- "The nature and gravity of the conduct at issue" weighs toward relevance. -/
  graveConduct : Bool
  /-- "directly related to the duties and responsibilities of that employment position". -/
  directlyRelated : Bool
  /-- "the position offers the opportunity for the same or similar conduct to occur". -/
  opportunityToRecur : Bool
  /-- "circumstances leading to the conduct ... will recur in the position". -/
  circumstancesRecur : Bool
  /-- "The length of time since the conduct at issue occurred", in years. -/
  yearsSince : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Scope and definitions (Scope; § 2) -/

/-- Scope: "all departments with unelected department heads that report to
Commissioners Court". -/
def inScope (d : Dept) : Bool := !d.electedHead && d.reportsToCC

/-- Scope, second sentence: elected officials are "urged" to adopt the policy;
whether they do is their choice. -/
def electedMayAdopt (_d : Dept) : Bool := true

/-- § 2.03, "Department": "any department with an unelected department head
that reports to Harris County Commissioners Court, and (2) any department of an
elected official who has adopted this policy". -/
def isDepartment (d : Dept) : Bool :=
  (!d.electedHead && d.reportsToCC) || (d.electedHead && d.adoptedPolicy)

/-- § 2.01, "Applicant": "a person who has filed an employment application for
a position with the County". -/
def isApplicant (filedApplication : Bool) : Bool := filedApplication

/-- § 2.04, "Disqualification": determined unsuitable for hire, or a conditional
offer revoked. -/
def isDisqualification (foundUnsuitable offerRevoked : Bool) : Bool :=
  foundUnsuitable || offerRevoked

/-! ### § 1: the four rules -/

/-- § 1, first rule (and § 4.02): the job application may ask about criminal
history only if "the position is in a law enforcement department". -/
def mayAskOnApplication (d : Dept) : Bool := d.lawEnforcement

/-- § 1, second rule: a check only "if and after the Department has extended a
conditional offer", except earlier where law or a database agreement requires
a check. -/
def mayRunCheck (p : Position) (conditionalOfferMade : Bool) : Bool :=
  conditionalOfferMade || p.checkRequiredByLaw

/-- § 1, third rule and § 4.04: records that "shall not" be considered. Pending
charges may be considered (§ 4.04's last sentence, § 4.05). -/
def mayConsider : Record → Bool
  | .arrestNoConviction | .sealedDismissedExpunged | .finOnlyMisdemeanor => false
  | .pendingCharge | .conviction => true

/-- § 4.05: a conviction is relevant – "warrants Disqualification" – as HR
weighs the five factors. The weighing is HR's; it is a parameter, here a
predicate the caller supplies. -/
abbrev RelevanceTest := Factors → Bool

/-- § 4.05 says nothing about how relevance of pending charges is judged; a
parameter. -/
abbrev PendingTest := Factors → Bool

/-- The facts of one hiring decision. -/
structure Case where
  dept : Dept := {}
  position : Position := {}
  record : Record
  factors : Factors := ⟨false, false, false, false, 0⟩
  /-- § 4.07: the Applicant showed satisfactory evidence of mitigation or
  rehabilitation demonstrating fitness. -/
  satisfactoryMitigation : Bool := false
  /-- §§ 4.06, 1: a pre-disqualification notice went out and an individualized
  assessment was done. -/
  assessed : Bool := false
  deriving Repr

/-- § 1, fourth rule, with §§ 4.05 and 4.07: may the Department disqualify?
* where law makes the record an automatic bar, yes;
* otherwise only for a record that may be considered, that is relevant, after an
  individualized assessment, and not where the Applicant has shown
  satisfactory mitigation or rehabilitation. -/
def mayDisqualify (rel : RelevanceTest) (pend : PendingTest) (c : Case) : Bool :=
  (c.position.automaticBarByLaw && c.record == .conviction)
  || (mayConsider c.record
      && (if c.record == .pendingCharge then pend c.factors else rel c.factors)
      && c.assessed && !c.satisfactoryMitigation)

/-! ### § 3: existing law and sensitive positions -/

/-- § 3: positions that "will continue to require criminal history checks". -/
def sensitive (p : Position) : Bool :=
  p.childrenContact || p.elderlyDisabledContact || p.hazardousSubstances

/-- § 3: a check is required for the position. -/
def checkRequired (p : Position) : Bool := p.checkRequiredByLaw || sensitive p

/-! ### § 4.01–4.03: posting, applications, the offer packet -/

/-- § 4.01: the statement every announcement must carry when the position
requires a check. -/
def postingStatement : String :=
  "This position is subject to a criminal history check. Only relevant convictions will be considered and, even when considered, may not automatically disqualify the candidate."

/-- § 4.01: must the announcement carry the statement? "unless otherwise
required by state or federal law, or County agreements". -/
def mustPostStatement (p : Position) (otherwiseRequired : Bool) : Bool :=
  checkRequired p && !otherwiseRequired

/-- What the § 4.01 statement says may be considered: convictions only. -/
def statementMentionsPending : Bool := false

/-- § 4.03: what HR sends the selected individual. -/
structure OfferPacket where
  conditionalOfferLetter : Bool
  noticeOfPolicy : Bool
  /-- "a request for authorization to conduct a criminal history check, if so required". -/
  checkAuthorizationRequest : Bool
  deriving DecidableEq, Repr

/-- § 4.03: the packet is complete. -/
def OfferPacket.complete (p : OfferPacket) (checkNeeded : Bool) : Bool :=
  p.conditionalOfferLetter && p.noticeOfPolicy && (!checkNeeded || p.checkAuthorizationRequest)

/-! ### § 4.06: pre-disqualification notice -/

/-- § 4.06: what the notice must do. -/
structure PreNotice where
  /-- "Identify for the Applicant the conviction(s) that are the basis". -/
  identifiesConvictions : Bool
  /-- Notify the opportunity to respond, "and provide examples of relevant information". -/
  notifiesOpportunityWithExamples : Bool
  /-- "Provide the Applicant with an individualized assessment". -/
  providesAssessment : Bool
  deriving DecidableEq, Repr

def PreNotice.complies (n : PreNotice) : Bool :=
  n.identifiesConvictions && n.notifiesOpportunityWithExamples && n.providesAssessment

/-! ### § 4.07: the response window -/

/-- Weekday test, day 0 a Monday; holidays not modelled. -/
def isBusinessDay (d : Nat) : Bool := d % 7 < 5

/-- The day on which `n` business days after `start` have run. -/
def addBusinessDays (start : Nat) : Nat → Nat
  | 0 => start
  | n + 1 =>
    let e := addBusinessDays start n
    if isBusinessDay (e + 1) then e + 1
    else if isBusinessDay (e + 2) then e + 2
    else e + 3

/-- § 4.07: "10 business days after issuance". -/
def responseBusinessDays : Nat := 10

/-- § 4.07, first reading: no final decision until the 10 business days have
run – the first day HR may decide. -/
def earliestDecisionBusiness (issued : Nat) : Nat := addBusinessDays issued responseBusinessDays + 1

/-- § 4.07, second reading: "the 10-day period" as calendar days. -/
def earliestDecisionCalendar (issued : Nat) : Nat := issued + 10 + 1

/-- § 4.07: "An Applicant's failure to respond may result in withdrawal" – a
permission, not a requirement. -/
def mayWithdrawForNoResponse (responded : Bool) : Bool := !responded

/-! ### § 4.08: mitigation and rehabilitation evidence -/

/-- § 4.08: the kinds of evidence that "may be considered", a non-exhaustive list. -/
inductive Evidence where
  | circumstances | numberOfOffenses | sameWorkPostConviction | employmentHistory
  /-- "at least one year has elapsed since release ... without subsequent conviction". -/
  | yearSinceRelease
  | probationCompliance | rehabilitationEfforts | references | bonded | otherIndicators
  deriving DecidableEq, Repr

/-- § 4.08: the year-since-release item, months since release. -/
def yearSinceReleaseShown (monthsSinceRelease : Nat) (subsequentConviction : Bool) : Bool :=
  12 ≤ monthsSinceRelease && !subsequentConviction

/-! ### §§ 4.09, 4.10: final notice and appeal -/

/-- § 4.09: the final notice must state the decision, the appeal process, and
that the Applicant may be eligible for other County positions. -/
structure FinalNotice where
  decision : Bool
  appealProcess : Bool
  otherPositions : Bool
  deriving DecidableEq, Repr

def FinalNotice.complies (n : FinalNotice) : Bool := n.decision && n.appealProcess && n.otherPositions

/-- § 4.10: the appeal must be sent "within seven days of receipt of the Final
Notice". The kind of day is not said. -/
def appealDays : Nat := 7
/-- § 4.10: "The Department then has 20 days to make a final decision." -/
def decisionDays : Nat := 20

/-- Whether a period counts calendar or business days. -/
inductive DayKind where
  | calendar | business | unspecified
  deriving DecidableEq, Repr

/-- The kind of day each period of § 4 uses, as printed. -/
def kindOf : String → DayKind
  | "4.07" => .business
  | "4.10 appeal" => .unspecified
  | "4.10 decision" => .unspecified
  | _ => .unspecified

/-- § 4.10: an appeal letter complies when addressed to the head of the
Department, copied to the HR contact, with an explanation and supporting
documentation, and sent within seven days (calendar reading). -/
structure Appeal where
  toDepartmentHead : Bool
  copiesHR : Bool
  explains : Bool
  /-- Days from receipt of the Final Notice to sending. -/
  daysAfterReceipt : Nat
  deriving DecidableEq, Repr

def Appeal.timelyAndProper (a : Appeal) : Bool :=
  a.toDepartmentHead && a.copiesHR && a.explains && a.daysAfterReceipt ≤ appealDays

/-- § 4.10: what happens if the Department has not decided by day 20. The text
says nothing; `none`. -/
def outcomeIfDepartmentLate : Option Bool := none

/-! ### §§ 4.11–4.13 -/

/-- § 4.11: criminal history information from the hiring process "shall not be
used, distributed, or disseminated ... to any other entity, except as required
by law". -/
def mayShareHistory (requiredByLaw : Bool) : Bool := requiredByLaw

/-- § 4.12: the County "will partner with local programs" – three aims. -/
inductive OutreachAim where
  | conveyPolicy | findApplicants | assistWithIssues
  deriving DecidableEq, Repr

def outreachAims : List OutreachAim := [.conveyPolicy, .findApplicants, .assistWithIssues]

/-- § 4.13: data collection is the duty of the County Administrator's Office,
with HR, reported to Commissioners Court "during the budget process". -/
structure DataDuty where
  responsible : String := "Harris County Administrator's Office, with HR"
  reportTo : String := "Commissioners Court"
  when : String := "during the budget process"
  deriving Repr

/-! ### Effective date -/

/-- Adoption: the meeting of January 4, 2022 ("Adopted January 4, 2022"). -/
def adoptedDayOfYear2022 : Nat := 4
/-- "60 days from the date of the Commissioners Court meeting". -/
def effectiveAfterDays : Nat := 60

/-- Day of 2022 (non-leap) to (month, day). -/
def monthDay2022 (doy : Nat) : Nat × Nat :=
  let lens := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  let rec go (m d : Nat) : List Nat → Nat × Nat
    | [] => (m, d)
    | l :: ls => if d ≤ l then (m, d) else go (m + 1) (d - l) ls
  go 1 doy lens

/-! ## 3. Statements and proofs -/

/-- § 2.03 agrees with Scope for departments without elected heads, and adds
elected officials' departments exactly when they adopt the policy. -/
theorem department_def_matches_scope (d : Dept) :
    isDepartment d = (inScope d || (d.electedHead && d.adoptedPolicy)) := by
  simp [isDepartment, inScope]

/-- An elected official's office that has not adopted the policy is outside it. -/
theorem elected_not_adopted_outside :
    isDepartment { electedHead := true, adoptedPolicy := false } = false := rfl

/-- **Asked but not checked.** A position in a law enforcement department for
which no law requires a check: the application may ask, but the check must
wait for a conditional offer. -/
theorem asked_but_not_checked :
    mayAskOnApplication { lawEnforcement := true } = true
    ∧ mayRunCheck {} false = false := ⟨rfl, rfl⟩

/-- Outside law enforcement departments, the application never asks. -/
theorem no_box (d : Dept) (h : d.lawEnforcement = false) : mayAskOnApplication d = false := by
  simp [mayAskOnApplication, h]

/-- **Sensitive positions.** A position with unsupervised contact with children
requires a check under § 3, yet absent a legal requirement § 1 still places it
after the conditional offer. -/
theorem sensitive_position_check_after_offer :
    checkRequired { childrenContact := true } = true
    ∧ mayRunCheck { childrenContact := true } false = false := ⟨rfl, rfl⟩

/-- Never considered: arrests without conviction, sealed/dismissed/expunged
convictions, fine-only misdemeanors. -/
theorem three_exclusions :
    mayConsider .arrestNoConviction = false ∧ mayConsider .sealedDismissedExpunged = false
    ∧ mayConsider .finOnlyMisdemeanor = false := ⟨rfl, rfl, rfl⟩

/-- An excluded record never supports Disqualification, whatever the relevance
tests say and even after an assessment. -/
theorem excluded_never_disqualifies (rel : RelevanceTest) (pend : PendingTest) (c : Case)
    (h : mayConsider c.record = false) : mayDisqualify rel pend c = false := by
  cases hr : c.record <;> simp_all [mayDisqualify, mayConsider]

/-- No Disqualification without an individualized assessment unless law makes
the conviction an automatic bar. -/
theorem assessment_required (rel : RelevanceTest) (pend : PendingTest) (c : Case)
    (ha : c.assessed = false) (hb : c.position.automaticBarByLaw = false) :
    mayDisqualify rel pend c = false := by
  simp [mayDisqualify, ha, hb]

/-- § 4.07: satisfactory mitigation defeats Disqualification unless law makes
the conviction an automatic bar. -/
theorem mitigation_defeats (rel : RelevanceTest) (pend : PendingTest) (c : Case)
    (hm : c.satisfactoryMitigation = true) (hb : c.position.automaticBarByLaw = false) :
    mayDisqualify rel pend c = false := by
  simp [mayDisqualify, hm, hb]

/-- Where law makes a conviction an automatic bar, Disqualification needs no
relevance finding, assessment or response window. -/
theorem automatic_bar (rel : RelevanceTest) (pend : PendingTest) (c : Case)
    (hb : c.position.automaticBarByLaw = true) (hr : c.record = .conviction) :
    mayDisqualify rel pend c = true := by
  simp [mayDisqualify, hb, hr]

/-- An irrelevant conviction never disqualifies (absent an automatic bar). -/
theorem irrelevant_conviction (rel : RelevanceTest) (pend : PendingTest) (c : Case)
    (hr : c.record = .conviction) (hn : rel c.factors = false)
    (hb : c.position.automaticBarByLaw = false) : mayDisqualify rel pend c = false := by
  simp [mayDisqualify, hr, hn, hb]

/-- **Posting statement and pending charges.** § 4.05 lets HR consider pending
charges; the § 4.01 statement mentions only convictions. -/
theorem posting_omits_pending_charges :
    mayConsider .pendingCharge = true ∧ statementMentionsPending = false := ⟨rfl, rfl⟩

/-- § 4.07: from a Monday notice, 10 business days run on the second Monday after. -/
theorem ten_business_days_from_monday : addBusinessDays 0 10 = 14 := by decide

/-- **Business or calendar days.** From a Monday notice, the business-day
reading forbids a decision until day 15, the calendar reading only until day
11: four days apart. -/
theorem ten_day_readings_differ :
    earliestDecisionBusiness 0 = 15 ∧ earliestDecisionCalendar 0 = 11 := by decide

/-- The business-day window is never shorter than ten calendar days. -/
theorem business_at_least_calendar (s n : Nat) : s + n ≤ addBusinessDays s n := by
  induction n with
  | zero => simp [addBusinessDays]
  | succ n ih =>
    simp only [addBusinessDays]
    split
    · omega
    · split <;> omega

/-- **§ 4.10 day kinds.** § 4.07 says business days; § 4.10's seven and twenty
do not say. -/
theorem appeal_days_unspecified :
    kindOf "4.07" = .business ∧ kindOf "4.10 appeal" = .unspecified
    ∧ kindOf "4.10 decision" = .unspecified := ⟨rfl, rfl, rfl⟩

/-- **No default.** If the Department does not decide an appeal within 20 days,
the text gives no result. -/
theorem no_default_on_missed_decision : outcomeIfDepartmentLate = none := rfl

/-- From Final Notice to the last day of the Department's decision: at most
27 days (calendar reading). -/
theorem appeal_horizon : appealDays + decisionDays = 27 := rfl

/-- § 4.10: an appeal sent on day 8 is late. -/
theorem day_eight_late :
    ({ toDepartmentHead := true, copiesHR := true, explains := true, daysAfterReceipt := 8 } : Appeal).timelyAndProper
      = false := rfl

/-- § 4.07: no response permits but does not require withdrawal. -/
theorem withdrawal_permitted : mayWithdrawForNoResponse false = true := rfl

/-- § 4.08: exactly one year since release counts. -/
theorem one_year_counts : yearSinceReleaseShown 12 false = true ∧ yearSinceReleaseShown 11 false = false :=
  ⟨rfl, rfl⟩

/-- § 4.11: nothing is shared unless the law requires it. -/
theorem confidential_by_default : mayShareHistory false = false := rfl

/-- § 4.03: a packet without the authorization request is incomplete when a
check is needed, complete when none is. -/
theorem packet_authorization :
    ({ conditionalOfferLetter := true, noticeOfPolicy := true, checkAuthorizationRequest := false } : OfferPacket).complete true = false
    ∧ ({ conditionalOfferLetter := true, noticeOfPolicy := true, checkAuthorizationRequest := false } : OfferPacket).complete false = true :=
  ⟨rfl, rfl⟩

/-- **Effective date.** Sixty days from January 4, 2022 is March 5, 2022. -/
theorem effective_march_5_2022 : monthDay2022 (adoptedDayOfYear2022 + effectiveAfterDays) = (3, 5) := by
  decide

/-- § 4.12: three outreach aims. -/
theorem three_aims : outreachAims.length = 3 := rfl

/-! ### Worked cases -/

/-- A relevance test that treats a directly related conviction within seven
years as relevant (one possible HR weighing, not the text's). -/
def sampleRel : RelevanceTest := fun f => f.directlyRelated && f.yearsSince < 7

-- A cashier applicant with a 3-year-old theft conviction, assessed, no
-- satisfactory mitigation: may be disqualified under the sample test.
example : mayDisqualify sampleRel sampleRel
    { record := .conviction, factors := ⟨true, true, true, false, 3⟩, assessed := true } = true := by decide
-- The same with satisfactory rehabilitation evidence: may not.
example : mayDisqualify sampleRel sampleRel
    { record := .conviction, factors := ⟨true, true, true, false, 3⟩, assessed := true,
      satisfactoryMitigation := true } = false := by decide
-- A Class C misdemeanor (fine only): never considered.
example : mayDisqualify sampleRel sampleRel { record := .finOnlyMisdemeanor, assessed := true } = false := by decide
-- A nursing-home position where Health & Safety Code § 250.006 bars the conviction: automatic.
example : mayDisqualify sampleRel sampleRel
    { position := { checkRequiredByLaw := true, automaticBarByLaw := true }, record := .conviction } = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(48, "Scope:"),
   (48, "Section_1_Policy"),
   (48, "Section_2_Definitions,_Fair_Chance_Hiring"),
   (48, "Section_3_Existing_Law"),
   (48, "Section_4_Considering_Conviction_History_In_Employment_Decisions")]

#guard countyCitesExist countyCites

/-- State sections § 1's footnote 1 names as examples. -/
def cites : List (Code × String) :=
  [(.OC, "1701.312"), (.HS, "250.006")]

#guard citesExist cites

end TxLaw.Harris.Rules.PersonnelFairChance
