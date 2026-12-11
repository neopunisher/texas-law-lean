import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Procurement Manual IV H and Attachment C: debriefings, protests, appeals

What the Procurement Manual (Order of 1-4-2022) says in IV H and in
Attachment C, "Harris County Protest Policy and Procedures": the general
statement, debriefings (policy, timing, content), protests (definitions,
policy, failure to follow, timing, content, determinations) and appeals to
Commissioners Court (definition, policy, failure to follow, timing, content,
appearances, determinations). Written from `data/derived/harris/text.jsonl`,
in three passes as in `TxLaw.Rules.Theft`.

Days are numbered; times of day are minutes after midnight; which days are
business days (weekends and legal holidays excluded) is a parameter
`bd : Nat → Bool`, since the text names no calendar.

Findings stated as theorems rather than settled silently:
* The Protest definition covers objections to cancellation of a solicitation
  and to termination of an award, but Timing of Protest gives deadlines only
  for solicitation content and for a recommendation of award
  (`cancellation_protest_has_no_deadline`).
* A debriefing request is due within three days of the award notice and the
  debriefing within 15 days of the request, while an award protest is due
  within 10 calendar days of the same notice: a debriefing held on time can
  come after the protest window has closed (`debriefing_can_follow_protest_deadline`).
  Whether the "three days" are calendar or business days is not said; this
  file counts calendar days.
* A solicitation-content protest must be decided "prior to opening of bids",
  and every protest "within 30 business days"; when bids open sooner the first
  limit binds (`solicitation_decision_two_limits`).
* An appeal is due five business days after the determination is *issued*,
  "not the date the Protestor receives" it, so a determination delivered late
  can leave no time at all (`appeal_clock_runs_before_receipt`).
* Timing of Protest says a protest after 5:00 p.m. on the tenth day is late;
  only for appeals does the text say a filing after 5:00 p.m. counts as
  received the next business day (`after_five_rules_differ`).
* Appeal Determinations lets the Court overturn a solicitation for ethical
  violations "regardless of the timing or the content of the Protest", which
  cuts across the "mandatory ... sole and exclusive remedy" clauses
  (`ethics_overturn_ignores_timing`).

Not modelled: the mailing addresses (only that "No other location or
addressee shall be acceptable"), and courtroom decorum beyond its sanctions.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementProtests

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Protest Definitions: what a Protest may object to. -/
inductive Object where
  | solicitation | cancellationOfSolicitation | award
  /-- Termination or cancellation of an award, alleging award improprieties. -/
  | terminationOfAward
  deriving DecidableEq, Repr

/-- How the contract was procured (Debriefing Policy). -/
inductive Method where
  | invitationForBids | rfp | rfq | csp | soleSource
  deriving DecidableEq, Repr

/-- A moment: a day number and minutes after midnight. -/
structure Moment where
  day : Nat
  minute : Nat := 0
  deriving DecidableEq, Repr

/-- Content of Protest: the ten required elements. -/
structure ProtestContent where
  nameAndAddress : Bool
  interestedPartyRelationship : Bool
  proofOfTimelyFiling : Bool
  solicitationNumber : Bool
  actionProtested : Bool
  provisionsViolated : Bool
  actsDescribed : Bool
  factsStated : Bool
  supportingDocuments : Bool
  reliefRequested : Bool
  deriving DecidableEq, Repr

/-- Content of Appeals: grounds. -/
structure AppealGrounds where
  newFactsUnavailableAtProtest : Bool
  errorOfLawOrRegulation : Bool
  /-- "A Protestor is prohibited from stating new reasons for a Protest in its Appeal." -/
  statesNewReasons : Bool := false
  deriving DecidableEq, Repr

/-- Protest Determinations: the two outcomes. -/
inductive Determination where
  | noViolation | violationRemedial
  deriving DecidableEq, Repr

/-- Appeal Determinations: the Court's remedies when it overturns. -/
inductive Remedy where
  | declareVoid | reverseAward | readvertise
  deriving DecidableEq, Repr

/-- Filing channels for a protest (Content of Protest) and an appeal (Timing of Appeals). -/
inductive Channel where
  | emailToBuyer | emailToAgent | certifiedOrRegisteredMail | overnightCourier | handDelivery
  | regularMail | fax
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Calendar helpers -/

/-- The first business day on or after `d`, searching at most `fuel` days.
Choice: 30 days of search; a calendar with 30 non-business days in a row is
not modelled. -/
def nextBiz (bd : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | fuel + 1, d => if bd d then d else nextBiz bd fuel (d + 1)

/-- Business days in the interval (a, b]. -/
def bizDaysIn (bd : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter fun i => bd (a + 1 + i)).length

/-- 5:00 p.m., in minutes after midnight. -/
def fivePm : Nat := 17 * 60

/-! ### General Statement, Policies -/

/-- General Statement: "Harris County shall be responsible for evaluating and
resolving disputes, protests, and appeals"; Protest Policy: the Purchasing
Office "shall fully consider and promptly judge Protests"; Appeals Policy: any
Protest Determination "may be appealed to the Harris County Commissioners
Court". -/
inductive Stage where
  | protest | appeal
  deriving DecidableEq, Repr

def decidedBy : Stage → String
  | .protest => "Purchasing Office"
  | .appeal => "Commissioners Court"

/-- Protest Policy and Appeals Policy: the procedures "shall apply to all
procurement and contract actions, including sole source awards". -/
def proceduresApply (_ : Method) : Bool := true

/-- Protest Policy: "Bidders or offerors shall be advised of these procedures in
the solicitation documents." -/
def solicitationMustAdvise : Bool := true

/-! ### Debriefing -/

/-- Debriefing Overview: "A Debriefing is a procedural matter that does not
affect the validity of the award." -/
def awardValidAfterDebriefing (awardValid : Bool) (_debriefed : Bool) : Bool := awardValid

/-- Debriefing Policy: when a contract is awarded "on the basis of other than
price alone", unsuccessful offerors who ask in writing "shall be Debriefed";
not required for sealed bidding (IFB). -/
def debriefingRequired (m : Method) (priceAlone writtenRequest timely unsuccessful : Bool) : Bool :=
  m != .invitationForBids && !priceAlone && writtenRequest && timely && unsuccessful

/-- Timing of Debriefing: the written request must be received "within three
days after the date on which the Purchasing Office sends notification(s) ...
or posts the recommendation for award notice". Reading: calendar days. -/
def debriefRequestTimely (noticeDay receivedDay : Nat) : Bool := receivedDay ≤ noticeDay + 3

/-- Timing of Debriefing: "To the maximum extent practicable, the County shall
conduct the Debriefing within 15 days after receipt of the written request". -/
def debriefingOnTime (requestDay debriefDay : Nat) : Bool := debriefDay ≤ requestDay + 15

/-- Timing of Debriefing: an offeror wanting a later date "must acknowledge the
offered Debriefing date, and formally (in writing) request a later date". -/
def laterDateRequestValid (acknowledgedOffered writtenRequest : Bool) : Bool :=
  acknowledgedOffered && writtenRequest

/-- Content of Debriefings: what may be discussed. -/
inductive DebriefTopic where
  | ownWeaknesses | awardRationale | comparisonWithOthers | competitorConfidential
  | competitorPricing | tradeSecrets | confidentialProcesses | confidentialFinancial
  deriving DecidableEq, Repr

def mayDiscussAtDebriefing : DebriefTopic → Bool
  | .ownWeaknesses | .awardRationale => true
  | _ => false

/-! ### Protests -/

/-- Protest Definitions: "Interested Party" is "an actual or prospective bidder
or offeror whose direct economic interest would be affected". -/
def interestedParty (actualOrProspective directEconomicInterest : Bool) : Bool :=
  actualOrProspective && directEconomicInterest

/-- Protest Definitions: a termination protest is a Protest only "if the
written objection contains an allegation that the termination or
cancellation is based in whole or in part on improprieties concerning the
award". -/
def isProtest (o : Object) (written byInterestedParty allegesAwardImpropriety : Bool) : Bool :=
  written && byInterestedParty &&
    match o with
    | .terminationOfAward => allegesAwardImpropriety
    | _ => true

/-- Timing of Protest: the end of the ten-day window from `start` (the first
advertisement, or the award notice): 5:00 p.m. on the tenth calendar day, or
on the following business day if the tenth is a weekend or legal holiday.
`none` for objections the text gives no deadline for. -/
def protestDeadline (bd : Nat → Bool) (o : Object) (start : Nat) : Option Moment :=
  match o with
  | .solicitation | .award => some { day := nextBiz bd 30 (start + 10), minute := fivePm }
  | .cancellationOfSolicitation | .terminationOfAward => none

/-- Is a moment no later than another? -/
def Moment.le (a b : Moment) : Bool := a.day < b.day || (a.day == b.day && a.minute ≤ b.minute)

/-- Timing of Protest: "The date of filing must be the date of receipt by the
Purchasing Office". Timely if received by the deadline; with no deadline,
nothing in the text makes it late. -/
def protestTimely (bd : Nat → Bool) (o : Object) (start : Nat) (received : Moment) : Bool :=
  match protestDeadline bd o start with
  | some d => received.le d
  | none => true

/-- Timing of Protest: "The Purchasing Office will acknowledge only one Protest
on solicitation content." -/
def acknowledgedContentProtests (filed : Nat) : Nat := min filed 1

/-- Content of Protest: all ten elements present. -/
def contentComplete (c : ProtestContent) : Bool :=
  c.nameAndAddress && c.interestedPartyRelationship && c.proofOfTimelyFiling &&
    c.solicitationNumber && c.actionProtested && c.provisionsViolated && c.actsDescribed &&
    c.factsStated && c.supportingDocuments && c.reliefRequested

/-- Content of Protest: "a Protest may be filed by e-mail to the assigned Buyer
(with original copy by mail) or by certified or registered mail, overnight
courier, or hand delivered". -/
def protestChannelOk (c : Channel) (originalMailedToo : Bool) : Bool :=
  match c with
  | .emailToBuyer => originalMailedToo
  | .certifiedOrRegisteredMail | .overnightCourier | .handDelivery => true
  | _ => false

/-- IV H, Failure to Follow, Content of Protest: a protest that is untimely,
incomplete or misfiled "may" be rejected without review; one that is timely
and complies "shall" be reviewed. `true` = must be reviewed. -/
def mustReview (timely complete channelOk : Bool) : Bool := timely && complete && channelOk

/-- Protest Determinations: "within 30 business days from receipt of Protest". -/
def determinationTimely (bd : Nat → Bool) (receivedDay decidedDay : Nat) : Bool :=
  bizDaysIn bd receivedDay decidedDay ≤ 30

/-- Timing of Protest: a solicitation-content protest is decided "prior to
opening of bids or submission of proposals", and (Determinations) within 30
business days. -/
def solicitationDecisionTimely (bd : Nat → Bool) (receivedDay openingDay decidedDay : Nat) : Bool :=
  decidedDay < openingDay && determinationTimely bd receivedDay decidedDay

/-- Protest Determinations: the County "may elect to withhold from proceeding
... unless a determination is made that proceeding ... without delay is
necessary to protect substantial interests of the County". -/
def mayProceedDuringProtest (electedToWithhold substantialInterestsFinding : Bool) : Bool :=
  !electedToWithhold || substantialInterestsFinding

/-- Protest Determinations: if a violation is found after award, the Protestor
and other Interested Parties must be told in writing, with reasons; remedies
"may include canceling or voiding the contract". -/
def mustNotifyInterestedParties (d : Determination) (contractAwarded : Bool) : Bool :=
  d == .violationRemedial && contractAwarded

/-- Timing of Protest, IV H: missing the procedure is "a waiver of any right to
further pursue the Protest, including legal proceedings". -/
def rightsPreserved (followedProcedures timely : Bool) : Bool := followedProcedures && timely

/-! ### Appeals -/

/-- Timing of Appeals: received after 5:00 p.m., "it shall consider the Appeal
as received on the next business day". -/
def appealReceivedDay (bd : Nat → Bool) (m : Moment) : Nat :=
  if fivePm < m.minute then nextBiz bd 30 (m.day + 1) else m.day

/-- Timing of Appeals: "within five business days following the date of
issuance of the Protest Determination". -/
def appealTimely (bd : Nat → Bool) (issuedDay : Nat) (received : Moment) : Bool :=
  bizDaysIn bd issuedDay (appealReceivedDay bd received) ≤ 5

/-- Timing of Appeals: no timely appeal "renders the Protest Determination the
final administrative action of the County". -/
def determinationFinal (appealFiledTimely : Bool) : Bool := !appealFiledTimely

/-- Timing of Appeals: channels: e-mail to the Purchasing Agent, certified or
registered mail, overnight courier, or hand delivery. -/
def appealChannelOk : Channel → Bool
  | .emailToAgent | .certifiedOrRegisteredMail | .overnightCourier | .handDelivery => true
  | _ => false

/-- Content of Appeals: based on new facts or error of law, and no new reasons.
"Appeals filed for any other reason will not be considered." -/
def appealGroundsOk (g : AppealGrounds) : Bool :=
  (g.newFactsUnavailableAtProtest || g.errorOfLawOrRegulation) && !g.statesNewReasons

/-- Commissioners Court Appearances: only "timely and properly submitted
Appeals" go on the agenda; appearing "is not required". -/
def placedOnAgenda (timely grounds channel : Bool) : Bool := timely && grounds && channel

def appearanceRequired : Bool := false

/-- Commissioners Court Appearances: a disorderly speaker "will be ordered to
leave", recognition "may be refused at subsequent meetings", and refusal to
obey "may result in a Contempt of Court Citation". -/
def orderedToLeave (disorderly : Bool) : Bool := disorderly

/-- Appeal Determinations: "usually no later than the third Commissioners Court
session held after the Purchasing Office receives the Appeal". `sessions` is
the number of sessions held after receipt before the Court acts. -/
def appealActedUsually (sessions : Nat) : Bool := sessions ≤ 3

/-- Appeal Determinations: what the Court reviews: "only ... the written Appeal
and documents submitted by the Protestor and the materials and conclusions
reached by the Purchasing Office". -/
inductive Record where
  | writtenAppeal | protestorDocuments | purchasingMaterials | newTestimony | other
  deriving DecidableEq, Repr

def courtMayReview : Record → Bool
  | .writtenAppeal | .protestorDocuments | .purchasingMaterials => true
  | _ => false

/-- Appeal Determinations: the Court "may overturn the results of a solicitation
process ... for ethical violations ... regardless of the timing or the content
of the Protest"; otherwise only a timely, proper appeal is heard. -/
def courtMayOverturn (appealProper ethicalViolation : Bool) : Bool :=
  appealProper || ethicalViolation

/-- Appeal Determinations: the listed remedies. -/
def remedyAvailable (_ : Remedy) : Bool := true

/-- Appeal Determinations: "No further Appeal shall be permitted." -/
def furtherAppealPermitted : Bool := false

/-! ## 3. Statements and proofs -/

/-- No deadline is given for protesting cancellation or termination. -/
theorem cancellation_protest_has_no_deadline (bd : Nat → Bool) (s : Nat) :
    protestDeadline bd .cancellationOfSolicitation s = none ∧
      protestDeadline bd .terminationOfAward s = none := by
  simp [protestDeadline]

/-- `nextBiz` never moves backwards. -/
theorem nextBiz_ge (bd : Nat → Bool) (fuel d : Nat) : d ≤ nextBiz bd fuel d := by
  induction fuel generalizing d with
  | zero => simp [nextBiz]
  | succ n ih =>
    simp only [nextBiz]
    split
    · exact Nat.le_refl _
    · exact Nat.le_trans (Nat.le_succ d) (ih (d + 1))

/-- `nextBiz` returns `d` when `d` is a business day. -/
theorem nextBiz_biz (bd : Nat → Bool) (fuel d : Nat) (h : bd d = true) :
    nextBiz bd (fuel + 1) d = d := by
  simp [nextBiz, h]

/-- The protest window never closes before the tenth day. -/
theorem protest_window_at_least_ten (bd : Nat → Bool) (o : Object) (s : Nat) (m : Moment)
    (h : protestDeadline bd o s = some m) : s + 10 ≤ m.day := by
  cases o <;> simp [protestDeadline] at h <;> subst h <;> exact nextBiz_ge _ _ _

/-- When the tenth day is a business day, the window closes then at 5:00 p.m. -/
theorem tenth_day_business (bd : Nat → Bool) (s : Nat) (h : bd (s + 10) = true) :
    protestDeadline bd .award s = some { day := s + 10, minute := fivePm } := by
  simp [protestDeadline, nextBiz, h]

/-- Every weekday a business day: notice on day 0, debriefing requested on day 3
and held on day 18, both on time; the award protest window closed on day 10. -/
theorem debriefing_can_follow_protest_deadline :
    debriefRequestTimely 0 3 = true ∧ debriefingOnTime 3 18 = true ∧
      protestTimely (fun _ => true) .award 0 { day := 18 } = false := by
  decide

/-- Bids opening on day 5 cut the 30-business-day allowance short. -/
theorem solicitation_decision_two_limits :
    determinationTimely (fun _ => true) 0 20 = true ∧
      solicitationDecisionTimely (fun _ => true) 0 5 20 = false := by
  decide

/-- A five-business-day appeal clock counted from issuance: a determination
issued on day 0 and received on day 8 (all days business days) leaves no
appeal possible. -/
theorem appeal_clock_runs_before_receipt :
    ∀ d, 8 ≤ d → appealTimely (fun _ => true) 0 { day := d } = false := by
  intro d hd
  have hf : ∀ l : List Nat, List.filter (fun _ => true) l = l := fun l =>
    List.filter_eq_self.mpr fun _ _ => rfl
  simp [appealTimely, appealReceivedDay, fivePm, bizDaysIn, hf]
  omega

/-- After 5:00 p.m.: an appeal is moved to the next business day; a protest on
its last day is simply late. -/
theorem after_five_rules_differ :
    appealReceivedDay (fun _ => true) { day := 5, minute := 17 * 60 + 1 } = 6 ∧
      protestTimely (fun _ => true) .award 0 { day := 10, minute := 17 * 60 + 1 } = false ∧
      protestTimely (fun _ => true) .award 0 { day := 10, minute := 17 * 60 } = true := by
  decide

/-- The Court may overturn for ethics even on an improper, late appeal. -/
theorem ethics_overturn_ignores_timing : courtMayOverturn false true = true := by decide

/-- Without an ethics finding, an improper appeal changes nothing. -/
theorem improper_appeal_no_overturn : courtMayOverturn false false = false := by decide

/-- A complete, timely, properly filed protest must be reviewed; drop any one
element and it may be rejected. -/
theorem incomplete_may_be_rejected (c : ProtestContent) (h : c.reliefRequested = false) :
    mustReview true (contentComplete c) true = false := by
  simp [mustReview, contentComplete, h]

/-- An e-mailed protest needs the mailed original. -/
example : protestChannelOk .emailToBuyer false = false := by decide

/-- An appeal that only re-argues (no new facts, no error of law) is not considered. -/
example : appealGroundsOk { newFactsUnavailableAtProtest := false, errorOfLawOrRegulation := false } = false := by
  decide

/-- New reasons sink an appeal even with new facts. -/
example : appealGroundsOk
    { newFactsUnavailableAtProtest := true, errorOfLawOrRegulation := false,
      statesNewReasons := true } = false := by decide

/-- IFB awards get no debriefing. -/
example : debriefingRequired .invitationForBids false true true true = false := by decide

/-- Only one solicitation-content protest is acknowledged. -/
example : acknowledgedContentProtests 4 = 1 := by decide

/-- Notice on day 0 with day 10 a legal holiday: the window runs to 5:00 p.m. on day 11. -/
example : protestDeadline (fun d => d != 10) .award 0 = some { day := 11, minute := fivePm } := by
  decide

/-- Debriefings may not compare with competitors. -/
example : mayDiscussAtDebriefing .comparisonWithOthers = false := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [ (15, "IV_H_Protests"), (15, "General_Statement"), (15, "Debriefing"),
    (15, "Debriefing_Overview"), (15, "Debriefing_Policy"), (15, "Timing_Of_Debriefing"),
    (15, "Content_Of_Debriefings"), (15, "Protest_Definitions"), (15, "Protest_Policy"),
    (15, "Failure_To_Follow"), (15, "Timing_Of_Protest"), (15, "Content_Of_Protest"),
    (15, "Protest_Determinations"), (15, "Definition_Of_Appeal"), (15, "Appeals_Policy"),
    (15, "Failure_To_Follow_Procedure"), (15, "Timing_Of_Appeals"), (15, "Content_Of_Appeals"),
    (15, "Commissioners_Court_Appearances"), (15, "Appeal_Determinations") ]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.ProcurementProtests
