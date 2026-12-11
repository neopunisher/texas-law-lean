import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 48, Subchapter 48A: County Code of Conduct

The *Harris County Code of Conduct* (Order of 12-17-2019): who it binds
(Parts I, I.B), its objectives and the federal and state law it names (Part I.A,
"Federal And State Law Compliance"), its definitions (Part II), conflicts of
interest (Part III), gifts and offers of employment (Part IV), reporting fraud
and misconduct (Part V), anonymity (Part VI), whistleblower protection and the
flow-down notice (Part VII), the savings clause (Part VIII) and penalties
(Part IX). Written from the text in `data/derived/harris/text.jsonl`, in three
passes as in `TxLaw.Rules.Theft`:

1. **Types** – the persons the Code reaches, a gift, a report, an interest.
2. **The text, clause by clause.**
3. **Statements and proofs**, including where the text is open or disagrees
   with itself or with the law it cites.

Money is in cents; periods in days.

Chapter 1, Section 2 (general definitions) is cross-referenced for "County
Attorney"; it is not imported here. Part II's own definition ("the Harris
County Attorney or his or her designee") is what this file uses.

Findings stated as theorems rather than settled silently:
* Part I.A names "Title 41, Section 4712 of the U.S. Code of Federal
  Regulations"; Part VII.B and the closing Federal Law Reference cite the same
  rule as 41 U.S.C. § 4712, a statute, not a regulation
  (`s4712_cited_as_both_usc_and_cfr`). "Federal And State Law Compliance" cites
  "24 C.F.R. Section 200.318, General Procurement Standards"; the General
  Procurement Standards are 2 C.F.R. § 200.318 (Title 2, Part 200, which
  Part I.A itself names) – 24 C.F.R. Part 200 is a different HUD part
  (`procurement_standard_title_mismatch`).
* Part IV.A(1) says cash, gift cards, loans and negotiable instruments are
  "ALWAYS prohibited", while IV.A(6) admits "any other exceptions" of Penal
  Code §§ 36.08 and 36.10, some of which can be cash (a fee prescribed by law,
  a kinship gift, § 36.10(a)(1)-(2)). The two readings differ
  (`cash_always_vs_penal_exception`).
* The $50 exception of IV.A(1) is narrower than Penal Code § 36.10(a)(6), which
  excludes only cash and negotiable instruments; a $20 gift card is allowed by
  the state and barred by the county (`gift_card_county_stricter`).
* IV.A(5) puts no value cap on meals, travel and lodging as a guest when a
  representative is present (`guest_meal_uncapped`).
* IV.A reaches only officials and employees "who participate in the
  procurement process or exercise discretion over others"; other employees are
  not bound by it at all (`gift_rule_scope_gap`).
* IV.B says officials and employees "should" get written approval of an offer
  of employment; for employees it names no approver ("obtain written approval",
  after disclosing to the Department Head) (`employee_approver_unnamed`).
* Part II's "Misconduct" (3) makes retaliation "against anyone" misconduct,
  but Part VII.A promises protection only to "an official or employees"; an
  affiliated party's employee who reports in good faith is outside VII.A
  (`retaliation_protection_gap`).
* Part IX gives a penalty for employees and officials but none for affiliated
  parties, though the Code binds them (Part I.B) (`no_penalty_for_affiliated_parties`).
* Part V says a report "should" be made within 30 days of awareness; a later
  good-faith report is still protected by VII.A, which has no time limit
  (`late_report_still_protected`).
* Part VI's anonymity runs only to the Chief Assistant County Auditor and the
  County Attorney (`anonymity_scope`).

Not modelled: the hotline number and website (data), the Harris County
Personnel Policies & Procedures incorporated by Part I (not in the corpus), and
the content of Texas Ethics Commission opinions (IV.A(6)), which is a
parameter. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PersonnelConduct

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The three classes Part I.B makes subject to the Code: "all Harris County
officials, employees, and affiliated parties". -/
inductive Role where
  | official
  | employee
  /-- Part II: grant sub-recipients, vendors, contractors, applicants and all
  who conduct business with or on behalf of the County, and their
  subcontractors at every tier. -/
  | affiliatedParty
  /-- Anyone else (e.g. a member of the public). -/
  | other
  deriving DecidableEq, Repr

/-- Part II, "Official": "an elected official, an appointed official, or a
person appointed by Commissioners Court to serve as the head of a department
created by Commissioners Court". -/
inductive OfficialKind where
  | elected | appointed | ccDepartmentHead
  deriving DecidableEq, Repr

/-- Facts for the Part II definition of "Affiliated Parties". -/
structure Entity where
  /-- State or federal grant sub-recipient. -/
  grantSubrecipient : Bool := false
  /-- Vendor or contractor. -/
  vendorOrContractor : Bool := false
  /-- Applies for or conducts business with or on behalf of Harris County. -/
  doesBusinessWithCounty : Bool := false
  /-- A subcontractor (at any tier) of an affiliated party. -/
  subcontractorOfAffiliated : Bool := false
  deriving DecidableEq, Repr

/-- Part II, "Affiliated Parties". The list is "including, but not limited to";
the named kinds are sufficient, not necessary. -/
def Entity.isAffiliated (e : Entity) : Bool :=
  e.grantSubrecipient || e.vendorOrContractor || e.doesBusinessWithCounty
    || e.subcontractorOfAffiliated

/-! ## 2. The text, clause by clause -/

/-! ### Scope (Parts I, I.B) -/

/-- Part I.B: "This Code of Conduct applies to all Harris County officials,
employees, and affiliated parties." Part I requires each of them to act in
accordance with the Code, the Personnel Policies & Procedures and all
applicable law. -/
def bound : Role → Bool
  | .official | .employee | .affiliatedParty => true
  | .other => false

/-! ### Objectives and cited law (Part I.A, "Federal And State Law Compliance") -/

/-- How a federal authority is cited. -/
inductive Source where
  | usc | cfr
  deriving DecidableEq, Repr

/-- A federal citation as printed: title, part or section, and whether the text
calls it the U.S. Code or the C.F.R. -/
structure FedCite where
  title : Nat
  number : Nat
  source : Source
  deriving DecidableEq, Repr

/-- Part I.A: the eight objectives, in order. -/
inductive Objective where
  | ethicalBehavior
  /-- "Title 2, Part 200 of the U.S. Code of Federal Regulations". -/
  | comply2CFR200
  /-- "Title 24, Part 84 and Part 85 (HUD)". -/
  | comply24CFR84and85
  /-- "Title 41, Section 4712 of the U.S. Code of Federal Regulations". -/
  | comply41s4712
  | preventDetectCorrect
  | encourageGoodFaithReports
  | recordAndResolveAllegations
  | protectReportingParties
  deriving DecidableEq, Repr

/-- Part I.A's list. -/
def objectives : List Objective :=
  [.ethicalBehavior, .comply2CFR200, .comply24CFR84and85, .comply41s4712,
   .preventDetectCorrect, .encourageGoodFaithReports, .recordAndResolveAllegations,
   .protectReportingParties]

/-- Part I.A's citation of the whistleblower rule: "Title 41, Section 4712 of
the U.S. Code of Federal Regulations". -/
def s4712InObjectives : FedCite := ⟨41, 4712, .cfr⟩
/-- Part VII.B and the Federal Law Reference: "41 U.S.C. Section 4712". -/
def s4712InPartVII : FedCite := ⟨41, 4712, .usc⟩

/-- Part I.A: the Uniform Guidance is "Title 2, Part 200". -/
def uniformGuidanceInObjectives : FedCite := ⟨2, 200, .cfr⟩
/-- "Federal And State Law Compliance": "24 C.F.R. Section 200.318, General
Procurement Standards" – title 24, part 200. -/
def procurementStandardCited : FedCite := ⟨24, 200, .cfr⟩

/-! ### Definitions (Part II) -/

/-- Part II, "Fraud": "wrongful or criminal deception intended to result in
financial or other personal gain". -/
def isFraud (deception wrongfulOrCriminal intendedGain : Bool) : Bool :=
  deception && wrongfulOrCriminal && intendedGain

/-- Facts about an act, for the Part II definition of "Misconduct". -/
structure Act where
  /-- Who acted. -/
  actor : Role
  /-- (1) The act or omission violates the Code, local, state or federal law or
  the Personnel Policies & Procedures, or is fraud, gross mismanagement, gross
  waste, abuse of authority, or a substantial and specific danger to public
  health and safety. -/
  wrongful : Bool := false
  /-- (1) "while working for or on behalf of Harris County". -/
  onCountyBusiness : Bool := false
  /-- (2) An allegation of misconduct made "maliciously, recklessly, with gross
  negligence, or with the knowledge that the allegations are false". -/
  badFaithAllegation : Bool := false
  /-- (3) Retaliation against anyone who made a good-faith report. -/
  retaliationAgainstGoodFaithReporter : Bool := false
  deriving DecidableEq, Repr

/-- Part II, "Misconduct", limbs (1)-(3). Limb (1) is limited to officials,
employees and affiliated parties on County business; limbs (2) and (3) name no
actor. -/
def isMisconduct (a : Act) : Bool :=
  (bound a.actor && a.wrongful && a.onCountyBusiness)
  || a.badFaithAllegation || a.retaliationAgainstGoodFaithReporter

/-- Part II, "Procurement": "actions related to the selection, award, and
administration of contracts for goods or services". -/
inductive ProcurementStage where
  | selection | award | administration
  deriving DecidableEq, Repr

/-! ### Conflicts of interest (Part III, "Federal And State Law Compliance") -/

/-- Who may hold the interest that creates a conflict under Part III: the
official or employee, "any members of his or her immediate family, his or her
partner, or an organization that employs or is about to employ any of the
parties identified herein". -/
inductive Holder where
  | self | immediateFamily | partner | employer | prospectiveEmployer
  deriving DecidableEq, Repr

/-- Facts for Part III. -/
structure ConflictFacts where
  /-- Who holds a financial or other interest in, or a tangible personal benefit
  from, the affiliated party; `none` if no one does. -/
  interestHolder : Option Holder := none
  /-- The affiliated party is "considered for a contract". -/
  partyConsideredForContract : Bool := true
  /-- The official or employee "is participating in any way in the procurement". -/
  participating : Bool := false
  /-- Only an appearance of a conflict ("real or apparent"). -/
  apparentOnly : Bool := false
  deriving DecidableEq, Repr

/-- Part III: "Conflicts of interest would arise when" one of the listed holders
has an interest in an affiliated party considered for a contract and the
official or employee is participating in any way in the procurement. -/
def conflictArises (f : ConflictFacts) : Bool :=
  f.interestHolder.isSome && f.partyConsideredForContract && f.participating

/-- Part III: officials and employees "shall avoid any activity that creates a
real or apparent conflict of interest"; an apparent conflict is treated the
same as a real one. -/
def violatesPartIII (r : Role) (f : ConflictFacts) : Bool :=
  (r == .official || r == .employee) && conflictArises f

/-- "Federal And State Law Compliance": "No official, employee, or affiliated
party shall participate in the selection, award, or administration of a
contract or subcontract supported by grant funds if a real or apparent conflict
of interest exists." -/
def mayParticipateGrantContract (r : Role) (grantFunded conflictExists : Bool) : Bool :=
  !(bound r && grantFunded && conflictExists)

/-- "Federal And State Law Compliance": the County and its affiliated parties
"shall comply with" Local Government Code ch. 171. One of its rules, § 171.004(a):
a local public official with a substantial interest files an affidavit before a
vote or decision and abstains when the action has a special economic effect.
Modelled as the abstention test. -/
def lg171Abstain (substantialInterest specialEffect : Bool) : Bool :=
  substantialInterest && specialEffect

/-! ### Gifts (Part IV.A) -/

/-- What is offered. -/
inductive GiftKind where
  | cash | giftCard | loan | negotiableInstrument
  /-- Any other item or favor. -/
  | item
  /-- "promotional or commemorative items of minimal value". -/
  | promotional
  /-- "unsolicited and perishable food items". -/
  | perishableFood
  /-- "promotions and discounts offered to other groups". -/
  | discount
  /-- "meals, travel, and lodging as a guest of the affiliated party". -/
  | mealTravelLodging
  deriving DecidableEq, Repr

/-- A gift, gratuity or favor from an affiliated party. -/
structure Gift where
  kind : GiftKind
  /-- Value in cents. -/
  valueCents : Nat
  /-- Solicited by the recipient (IV.A bars soliciting as well as accepting). -/
  solicited : Bool := false
  /-- For promotional items: "of minimal value" (the text gives no figure; the
  examples are caps, mugs and mouse pads). -/
  minimalValue : Bool := false
  /-- For food: "delivered infrequently and in small amounts". -/
  infrequentSmall : Bool := false
  /-- For discounts: "offered to other groups". -/
  offeredToOtherGroups : Bool := false
  /-- For meals, travel, lodging: "a representative of the affiliated party is
  actually present". -/
  representativePresent : Bool := false
  /-- IV.A(6): falls within an exception of Penal Code § 36.08 or § 36.10 or a
  Texas Ethics Commission opinion. Those opinions are not in the corpus, so
  this is a fact supplied by the user. -/
  penalCodeException : Bool := false
  deriving DecidableEq, Repr

/-- IV.A(1): "gifts valued at less than $50". -/
def giftThresholdCents : Nat := 50_00

/-- IV.A(1)'s parenthesis: "cash, gift cards, loans or negotiable instruments,
which are ALWAYS prohibited". -/
def alwaysProhibited : GiftKind → Bool
  | .cash | .giftCard | .loan | .negotiableInstrument => true
  | _ => false

/-- IV.A(1)-(5): the county's own exceptions. -/
def countyException (g : Gift) : Bool :=
  (!alwaysProhibited g.kind && g.valueCents < giftThresholdCents)
  || (g.kind == .promotional && g.minimalValue)
  || (g.kind == .perishableFood && !g.solicited && g.infrequentSmall)
  || (g.kind == .discount && g.offeredToOtherGroups)
  || (g.kind == .mealTravelLodging && g.representativePresent)

/-- Reading 1 of IV.A: "ALWAYS prohibited" controls; the IV.A(6) penal-code
exceptions never reach cash, gift cards, loans or negotiable instruments. -/
def excepted (g : Gift) : Bool :=
  countyException g || (!alwaysProhibited g.kind && g.penalCodeException)

/-- Reading 2 of IV.A: IV.A(6) is a separate exception that admits whatever the
Penal Code admits, cash included. -/
def exceptedReading2 (g : Gift) : Bool :=
  countyException g || g.penalCodeException

/-- Who IV.A binds: "Harris County officials and employees who participate in
the procurement process or exercise discretion over others". -/
def giftRuleApplies (r : Role) (participatesInProcurement exercisesDiscretion : Bool) : Bool :=
  (r == .official || r == .employee) && (participatesInProcurement || exercisesDiscretion)

/-- IV.A: such a person "must not solicit or accept gratuities, favors, or
anything of monetary value from affiliated parties even if it is not in
exchange for an exercise of ... discretion", except as listed. -/
def mayAccept (r : Role) (procurement discretion fromAffiliated : Bool) (g : Gift) : Bool :=
  !(giftRuleApplies r procurement discretion && fromAffiliated) || excepted g

/-- Penal Code § 36.10(a)(6): § 36.08 does not apply to "an item with a value of
less than $50, excluding cash or a negotiable instrument". -/
def penal3610a6 (g : Gift) : Bool :=
  !(g.kind == .cash || g.kind == .negotiableInstrument) && g.valueCents < 50_00

/-! ### Offers of employment (Part IV.B) -/

/-- Who must approve, in writing, before an offer from an affiliated party is
accepted. For an official: Commissioners Court. For an employee the text says
only "disclose the offer to his or her Department Head and obtain written
approval"; the approver is not named (`none`). -/
def offerApprover : Role → Option String
  | .official => some "Commissioners Court"
  | _ => none

/-- To whom the offer must be disclosed. -/
def offerDiscloseTo : Role → Option String
  | .official => some "Commissioners Court"
  | .employee => some "Department Head"
  | _ => none

/-- IV.B: before accepting an offer of employment from an affiliated party, an
official or employee "should" disclose it and obtain written approval. -/
def offerAcceptanceProper (r : Role) (disclosed writtenApproval : Bool) : Bool :=
  !(r == .official || r == .employee) || (disclosed && writtenApproval)

/-! ### Reporting (Part V) -/

/-- Part V: a report "should be made ... as promptly as possible, but no later
than 30 days after the reporting party becomes aware". -/
def reportDays : Nat := 30

/-- Part V: the report is timely if made within 30 days of awareness (days). -/
def reportTimely (awareDay reportDay : Nat) : Bool := reportDay ≤ awareDay + reportDays

/-- Part V: the channels named, "the Fraud, Waste, and Abuse Hotline" or the
website; both reach the Reporting Service (Part II, "Reporting Service": the
third-party reporting service provider). -/
inductive Channel where
  | hotline | website | other
  deriving DecidableEq, Repr

/-- Part V: the named channels. -/
def namedChannel : Channel → Bool
  | .hotline | .website => true
  | .other => false

/-- Part II, "Reporting Party": "anyone who makes an allegation of fraud or
misconduct involving Harris County officials, employees, or an affiliated
party". -/
def isReportingParty (allegesFraudOrMisconduct involvesBoundPerson : Bool) : Bool :=
  allegesFraudOrMisconduct && involvesBoundPerson

/-! ### Anonymity (Part VI) -/

/-- Recipients of a report from the Reporting Service named in Part VI. -/
inductive Recipient where
  | chiefAssistantAuditor | countyAttorney | other
  deriving DecidableEq, Repr

/-- Part VI: "The reporting service shall not provide the identity of the
reporting party when reporting allegations ... to the Chief Assistant County
Auditor or County Attorney, if requested not to do so." -/
def mayServiceDiscloseIdentity (to : Recipient) (anonymityRequested : Bool) : Bool :=
  !(anonymityRequested && (to == .chiefAssistantAuditor || to == .countyAttorney))

/-- Part VI, second paragraph: if the reporting party "voluntarily discloses his
or her identity to any Harris County official or employee", the County "has no
responsibility to limit further dissemination". -/
def countyMustLimitDissemination (anonymityRequested voluntarilyDisclosed : Bool) : Bool :=
  anonymityRequested && !voluntarilyDisclosed

/-! ### Whistleblower protection (Part VII) -/

/-- Adverse actions named by VII.A. -/
inductive Adverse where
  | discharge | demote | otherDiscrimination
  deriving DecidableEq, Repr

/-- VII.A: "Harris County will not discharge, demote, or otherwise discriminate
against an official or employees who makes a good faith report of a violation
of this Code of Conduct." -/
def protectedByVIIA (r : Role) (goodFaithReport : Bool) : Bool :=
  (r == .official || r == .employee) && goodFaithReport

/-- VII.B: an affiliated party (and each of its third-party contractors at every
tier) must inform its employees in writing of the rights under 41 U.S.C. § 4712,
in the predominant native language of its workforce. -/
structure WhistleNotice where
  inWriting : Bool
  /-- Describes the rights and remedies under 41 U.S.C. § 4712 (as described in
  FAR § 3.908). -/
  describes4712 : Bool
  /-- "in the predominant native language of the affiliated party's workforce". -/
  predominantLanguage : Bool
  deriving DecidableEq, Repr

/-- VII.B: the notice complies. -/
def WhistleNotice.complies (n : WhistleNotice) : Bool :=
  n.inWriting && n.describes4712 && n.predominantLanguage

/-- VII.B: the duty reaches an affiliated party and, through it, "all
third-party contractors of affiliated parties and their contractors at every
tier": any tier `≥ 0` below an affiliated party. -/
def mustGiveWhistleNotice (e : Entity) (tierBelowAffiliated : Option Nat) : Bool :=
  e.isAffiliated || tierBelowAffiliated.isSome

/-! ### Savings clause and penalties (Parts VIII, IX) -/

/-- Part VIII: the Code "does not relieve" anyone of any duty under other law to
report legal misconduct; a duty under other law survives whatever the Code
says. -/
def otherLawDutyStands (dutyUnderOtherLaw : Bool) (_codeSays : Bool) : Bool := dutyUnderOtherLaw

/-- Part IX: the consequences a violator may face. -/
inductive Penalty where
  /-- "disciplinary action up to and including termination of employment". -/
  | discipline
  /-- "appropriate remedial action authorized under state law". -/
  | stateLawRemedial
  deriving DecidableEq, Repr

/-- Part IX, by role; the text names no penalty for affiliated parties. -/
def penaltyFor : Role → Option Penalty
  | .employee => some .discipline
  | .official => some .stateLawRemedial
  | _ => none

/-- Part IX: termination is the most severe discipline. -/
inductive Discipline where
  | warning | suspension | demotion | termination
  deriving DecidableEq, Repr

/-- Part IX: every level of discipline "up to and including termination" is available. -/
def disciplineAvailable (_d : Discipline) : Bool := true

/-! ## 3. Statements and proofs -/

/-- Part I.B: the Code binds exactly the three named classes. -/
theorem bound_iff (r : Role) : bound r = true ↔ r ≠ .other := by
  cases r <;> simp [bound]

/-- Part I.A lists eight objectives. -/
theorem eight_objectives : objectives.length = 8 := rfl

/-- **41 U.S.C. § 4712 cited two ways.** Part I.A calls it a section of the Code
of Federal Regulations; Part VII.B calls it a section of the U.S. Code. Same
title and number, different source. -/
theorem s4712_cited_as_both_usc_and_cfr :
    s4712InObjectives.title = s4712InPartVII.title
    ∧ s4712InObjectives.number = s4712InPartVII.number
    ∧ s4712InObjectives.source ≠ s4712InPartVII.source := by decide

/-- **Wrong title for the procurement standards.** Part I.A puts the Uniform
Guidance in title 2, part 200; "Federal And State Law Compliance" cites
§ 200.318 of title 24. -/
theorem procurement_standard_title_mismatch :
    uniformGuidanceInObjectives.number = procurementStandardCited.number
    ∧ uniformGuidanceInObjectives.title ≠ procurementStandardCited.title := by decide

/-- Part II, Affiliated Parties: a subcontractor three tiers down is an
affiliated party. -/
theorem subcontractor_is_affiliated : ({ subcontractorOfAffiliated := true } : Entity).isAffiliated = true :=
  rfl

/-- Part II, Misconduct (2): a knowingly false allegation is misconduct by
anyone, bound or not. -/
theorem false_allegation_is_misconduct (r : Role) :
    isMisconduct { actor := r, badFaithAllegation := true } = true := by
  simp [isMisconduct]

/-- Limb (1) does not reach a member of the public. -/
theorem public_wrong_not_limb1 :
    isMisconduct { actor := .other, wrongful := true, onCountyBusiness := true } = false := by decide

/-- Limb (1) does not reach an employee acting off County business. -/
theorem off_duty_not_limb1 :
    isMisconduct { actor := .employee, wrongful := true, onCountyBusiness := false } = false := by decide

/-- Part III: no participation, no conflict – whoever holds an interest. -/
theorem no_participation_no_conflict (f : ConflictFacts) (h : f.participating = false) :
    conflictArises f = false := by
  simp [conflictArises, h]

/-- Part III: the interest of a prospective employer of the employee's partner's
... – any listed holder – triggers the conflict once the employee participates. -/
theorem any_holder_conflicts (h : Holder) :
    conflictArises { interestHolder := some h, participating := true } = true := by
  cases h <;> decide

/-- Part III binds only officials and employees; the grant-funds clause also
binds affiliated parties. An affiliated party with a conflict on a
grant-funded contract may not participate, though Part III alone says nothing. -/
theorem grant_clause_reaches_affiliated :
    violatesPartIII .affiliatedParty { interestHolder := some .self, participating := true } = false
    ∧ mayParticipateGrantContract .affiliatedParty true true = false := by decide

/-- On a contract not funded by grants, the participation bar of "Federal And
State Law Compliance" does not apply (Part III's duty to avoid still does). -/
theorem non_grant_no_bar (r : Role) (c : Bool) : mayParticipateGrantContract r false c = true := by
  simp [mayParticipateGrantContract]

/-- IV.A(1): $49.99 in merchandise is allowed, $50.00 is not. -/
theorem fifty_dollar_line :
    excepted { kind := .item, valueCents := 49_99 } = true
    ∧ excepted { kind := .item, valueCents := 50_00 } = false := by decide

/-- IV.A(1): a $5 gift card is barred, however small. -/
theorem small_gift_card_barred :
    mayAccept .employee true false true { kind := .giftCard, valueCents := 5_00 } = false := by decide

/-- **Cash and the penal-code exception.** A $100 cash fee prescribed by law
(Penal Code § 36.10(a)(1)) is barred under reading 1 ("ALWAYS prohibited"
controls) and allowed under reading 2 (IV.A(6) is a separate exception). -/
theorem cash_always_vs_penal_exception :
    let g : Gift := { kind := .cash, valueCents := 100_00, penalCodeException := true }
    excepted g = false ∧ exceptedReading2 g = true := by decide

/-- Outside the always-prohibited kinds the two readings agree. -/
theorem readings_agree_off_cash (g : Gift) (h : alwaysProhibited g.kind = false) :
    excepted g = exceptedReading2 g := by
  simp [excepted, exceptedReading2, h]

/-- **County stricter than the Penal Code.** A $20 gift card falls within
Penal Code § 36.10(a)(6) but not within IV.A(1). -/
theorem gift_card_county_stricter :
    let g : Gift := { kind := .giftCard, valueCents := 20_00 }
    penal3610a6 g = true ∧ countyException g = false := by decide

/-- Whatever IV.A(1)'s $50 clause allows, § 36.10(a)(6) allows too. -/
theorem county_fifty_within_state (g : Gift) (h : alwaysProhibited g.kind = false)
    (hv : g.valueCents < giftThresholdCents) : penal3610a6 g = true := by
  cases hk : g.kind <;> simp_all [alwaysProhibited, penal3610a6, giftThresholdCents]

/-- **Uncapped hospitality.** A $5,000 dinner, flight and hotel as a guest is
allowed if a representative of the affiliated party is actually present. -/
theorem guest_meal_uncapped (v : Nat) :
    excepted { kind := .mealTravelLodging, valueCents := v, representativePresent := true } = true := by
  simp [excepted, countyException]

/-- Solicited perishable food is not within IV.A(3). -/
theorem solicited_donuts_barred :
    excepted { kind := .perishableFood, valueCents := 60_00, solicited := true,
               infrequentSmall := true } = false := by decide

/-- **Scope gap.** An employee who neither participates in procurement nor
exercises discretion over others is not bound by IV.A at all, even for cash
from an affiliated party. -/
theorem gift_rule_scope_gap :
    mayAccept .employee false false true { kind := .cash, valueCents := 1000_00 } = true := by decide

/-- IV.A applies only to gifts from affiliated parties. -/
theorem gifts_from_others_outside (r : Role) (p d : Bool) (g : Gift) :
    mayAccept r p d false g = true := by
  simp [mayAccept]

/-- **IV.B: approver unnamed for employees.** -/
theorem employee_approver_unnamed :
    offerApprover .employee = none ∧ offerApprover .official = some "Commissioners Court"
    ∧ offerDiscloseTo .employee = some "Department Head" := by decide

/-- IV.B: accepting without written approval is improper for an official. -/
theorem official_needs_approval : offerAcceptanceProper .official true false = false := rfl

/-- Part V: the 30-day window, counted from awareness. -/
theorem report_window (a : Nat) : reportTimely a (a + 30) = true ∧ reportTimely a (a + 31) = false := by
  simp [reportTimely, reportDays]

/-- **Late reports stay protected.** A good-faith report made on day 45 misses
Part V's 30 days but is still protected by VII.A, which has no time limit. -/
theorem late_report_still_protected :
    reportTimely 0 45 = false ∧ protectedByVIIA .employee true = true := by decide

/-- **Anonymity scope.** Part VI binds the reporting service only toward the
Chief Assistant County Auditor and the County Attorney. -/
theorem anonymity_scope :
    mayServiceDiscloseIdentity .countyAttorney true = false
    ∧ mayServiceDiscloseIdentity .chiefAssistantAuditor true = false
    ∧ mayServiceDiscloseIdentity .other true = true := by decide

/-- Part VI: once the reporting party discloses voluntarily, the County owes no
confidentiality, requested or not. -/
theorem voluntary_disclosure_ends_duty (r : Bool) : countyMustLimitDissemination r true = false := by
  simp [countyMustLimitDissemination]

/-- **Retaliation protection gap.** Retaliating against an affiliated party's
employee who reported in good faith is misconduct (Part II (3)), but VII.A
does not promise that person protection. -/
theorem retaliation_protection_gap :
    isMisconduct { actor := .official, retaliationAgainstGoodFaithReporter := true } = true
    ∧ protectedByVIIA .affiliatedParty true = false := by decide

/-- A bad-faith reporter is not protected by VII.A and has committed misconduct
under Part II (2). -/
theorem bad_faith_unprotected (r : Role) :
    protectedByVIIA r false = false
    ∧ isMisconduct { actor := r, badFaithAllegation := true } = true := by
  simp [protectedByVIIA, isMisconduct]

/-- VII.B: a notice in English to a workforce whose predominant language is
Spanish does not comply. -/
theorem notice_language :
    ({ inWriting := true, describes4712 := true, predominantLanguage := false } : WhistleNotice).complies
      = false := rfl

/-- VII.B flows down: a fourth-tier contractor, not itself an affiliated party
on the facts, must still give the notice. -/
theorem notice_flows_down : mustGiveWhistleNotice {} (some 4) = true := rfl

/-- Part VIII: a duty to report under other law is never removed by the Code. -/
theorem savings_clause (c : Bool) : otherLawDutyStands true c = true := rfl

/-- **No penalty for affiliated parties.** Part IX names consequences for
employees and officials only, though Part I.B binds affiliated parties. -/
theorem no_penalty_for_affiliated_parties :
    bound .affiliatedParty = true ∧ penaltyFor .affiliatedParty = none := by decide

/-- Part IX: every bound employee or official faces some named consequence. -/
theorem penalty_for_staff (r : Role) (h : r = .official ∨ r = .employee) :
    (penaltyFor r).isSome = true := by
  rcases h with h | h <;> subst h <;> rfl

/-- Part IX: termination is available. -/
theorem termination_available : disciplineAvailable .termination = true := rfl

/-- LG § 171.004(a): no special economic effect, no abstention. -/
theorem no_special_effect_no_abstention (s : Bool) : lg171Abstain s false = false := by
  simp [lg171Abstain]

/-! ### Worked cases -/

-- A purchasing agent offered Astros tickets worth $45 by a vendor: allowed.
example : mayAccept .employee true false true { kind := .item, valueCents := 45_00 } = true := by decide
-- The same agent offered $45 in cash: barred.
example : mayAccept .employee true false true { kind := .cash, valueCents := 45_00 } = false := by decide
-- A mouse pad of minimal value: allowed.
example : mayAccept .employee true false true
    { kind := .promotional, valueCents := 3_00, minimalValue := true } = true := by decide
-- A vendor-hosted lunch where no vendor representative attends, $30: allowed by
-- IV.A(1) as a non-cash item under $50; $80 would not be.
example : mayAccept .official true true true { kind := .mealTravelLodging, valueCents := 30_00 } = true := by decide
example : mayAccept .official true true true { kind := .mealTravelLodging, valueCents := 80_00 } = false := by decide
-- A director whose spouse owns a bidder and who scores the bids: a conflict.
example : violatesPartIII .official { interestHolder := some .immediateFamily, participating := true } = true := by decide
-- Aware on day 10, reported on day 40: timely; on day 41: late.
example : reportTimely 10 40 = true ∧ reportTimely 10 41 = false := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(48, "I_Policy_Statement"),
   (48, "IA_Objectives"),
   (48, "IB_Target_Audience"),
   (48, "II_Definitions"),
   (48, "III_Conflicts_Of_Interest"),
   (48, "Federal_And_State_Law_Compliance"),
   (48, "IV_Acceptance_Of_Gifts"),
   (48, "V_Reporting_And_Investigation_Of_Alleged_Fraud_Or_Misconduct"),
   (48, "VI_Anonymity"),
   (48, "VII_Whistleblower_Notice_And_Protection"),
   (48, "VIII_Conflict_With_Laws"),
   (48, "IX_Penalties_For_Violation")]

#guard countyCitesExist countyCites

/-- State sections the Code rests on or cites. -/
def cites : List (Code × String) :=
  [(.LG, "171.001"), (.LG, "171.004"), (.PE, "36.08"), (.PE, "36.10")]

#guard citesExist cites

end TxLaw.Harris.Rules.PersonnelConduct
