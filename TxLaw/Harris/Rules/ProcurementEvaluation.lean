import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Procurement Manual Attachment B: Evaluation Committee Guidelines

What Attachment B of the Procurement Manual (Order of 1-4-2022) says about the
committee that scores technical proposals and statements of qualifications:
its appointment (Guidelines), its make-up and who may vote (Composition), its
tasks and rules, documentation, the Scoring Methodology and its example scale,
the Competitive Range, the three cost scoring methods for RFPs (ratio, best
value, reward cost), confidentiality, the code of ethics, conflicts of
interest, and the members' Certification of Confidentiality and No Conflict
of Interest. Written from `data/derived/harris/text.jsonl`, in three passes
as in `TxLaw.Rules.Theft`.

Money is in whole dollars where the text's examples are (the methods are
scale-free); points in hundredths of a point where the text shows decimals.

Findings stated as theorems rather than settled silently:
* Composition: "a minimum of three persons (or a larger group having an odd
  number of designated voting members)", yet the Purchasing Office member is
  "non-voting". Counting heads, a three-person panel can have two voters
  (`three_heads_two_votes`).
* Composition: Commissioners Court staff may vote on a local procurement
  "directly related to their respective Precinct", but are non-voting on "a
  County wide initiative"; a county-wide initiative is related to every
  precinct, and the text does not say which line wins (`staff_vote_conflict`).
  For the Court Officials themselves on a locally funded procurement the text
  says nothing (`official_local_vote_unstated`).
* Tasks and Cost Scoring: the Committee "shall not evaluate costs", and the
  Purchasing Office does cost scoring; the Reward Cost Method gives points
  "depending on the formula selected by the Evaluation Committee"
  (`reward_formula_chooser_conflict`).
* Best Value: the prose says "dividing the total points awarded to each
  proposal by its proposed cost", the formula and example divide cost by
  points. Read literally with "lowest ... wins", the prose would award
  Proposal C, not B (`best_value_prose_inverts_formula`).
* Rules vs Conflicts of Interest: under Rules the Purchasing Office "will make
  a determination whether" a member with a personal or financial interest may
  serve; under Conflicts of Interest a member "found to have an association or
  affiliation with any offeror ... must be removed" (`conflict_rules_differ`).
* The examples check out: ratio method 150, 126, 143.18, 112.50 points
  (`ratio_example`); best value $1,562, $1,436, $1,612 per point and B wins
  (`best_value_example`); reward cost average $640,000 and 0, 20, 10, 20, 15
  points (`reward_example`), with the printed range ends matching
  (`reward_range_ends`).

Not modelled: the narrative standards of the example scale (only the scale's
numbers), how members take notes, and who supplies copies. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementEvaluation

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of member the Composition clause lists. -/
inductive Role where
  | userDepartment | purchasingOffice | adminOrTechOrAttorneyOrBudget | technicalExpert
  | courtOfficial | courtStaff | outsider
  deriving DecidableEq, Repr

/-- How a procurement is funded. -/
inductive Funding where
  | federal | local
  deriving DecidableEq, Repr

/-- The facts of the procurement that bear on voting. -/
structure Procurement where
  funding : Funding
  countyWide : Bool := false
  deriving DecidableEq, Repr

/-- A committee member. -/
structure Member where
  role : Role
  /-- Designated a voting member. -/
  designatedVoting : Bool := true
  /-- For Court staff: the procurement is "directly related to their respective Precinct". -/
  precinctRelated : Bool := false
  /-- For outsiders: "in a contractual relationship with Harris County which is
  related to the procurement". -/
  relatedContract : Bool := false
  /-- Has a personal or financial interest involving an offeror, or an
  association or affiliation with one. -/
  interestInOfferor : Bool := false
  /-- Attended every meeting held. -/
  attendedAllMeetings : Bool := true
  /-- Signed the Certification of Confidentiality and No Conflict of Interest. -/
  signedCertification : Bool := true
  deriving DecidableEq, Repr

/-- The three classes of the Competitive Range clause. -/
inductive Classification where
  | acceptable | potentiallyAcceptable | unacceptable
  deriving DecidableEq, Repr

/-- Who does what in the cost-scoring clauses. -/
inductive Actor where
  | evaluationCommittee | purchasingOffice
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Guidelines -/

/-- Guidelines: "Harris County must appoint a committee to evaluate proposals or
statements of qualifications". Which procurements need one. -/
inductive Submission where
  | proposal | statementOfQualifications | sealedBid
  deriving DecidableEq, Repr

def committeeRequired : Submission → Bool
  | .proposal | .statementOfQualifications => true
  | .sealedBid => false

/-! ### Composition -/

/-- Composition: may this member vote? `none` where the text is silent.
* Purchasing Office: "non-voting member".
* Court Officials and staff, federally funded: "should not participate as a
  voting member".
* Court staff, locally funded: vote only if "directly related to their
  respective Precinct", non-voting on "a County wide initiative". Reading
  chosen: county-wide wins (see `staff_vote_conflict`).
* Court Officials, locally funded: the text is silent.
* Outsiders: "shall not participate as voting members ... on any federal or
  local funded procurement".
* Everyone else: as designated. -/
def votingRule (p : Procurement) (m : Member) : Option Bool :=
  match m.role, p.funding with
  | .purchasingOffice, _ => some false
  | .courtOfficial, .federal => some false
  | .courtStaff, .federal => some false
  | .courtOfficial, .local => none
  | .courtStaff, .local => some (m.precinctRelated && !p.countyWide)
  | .outsider, _ => some false
  | _, _ => some m.designatedVoting

/-- Composition, the precinct line read alone. -/
def staffMayVoteByPrecinct (m : Member) : Bool := m.precinctRelated

/-- Composition, the county-wide line read alone. -/
def staffMayVoteCountyWide (p : Procurement) : Bool := !p.countyWide

/-- Composition: outsiders "that are not in a contractual relationship with
Harris County which is related to the procurement, may participate as
non-voting members". Others may participate. -/
def mayParticipate (m : Member) : Bool :=
  match m.role with
  | .outsider => !m.relatedContract
  | _ => true

/-- A voter: may participate, and the voting rule says yes (silence counts as no). -/
def votes (p : Procurement) (m : Member) : Bool :=
  mayParticipate m && m.designatedVoting && (votingRule p m).getD false

def voterCount (p : Procurement) (ms : List Member) : Nat := (ms.filter (votes p)).length

/-- Composition, reading 1: "a minimum of three persons", counting heads. -/
def sizeOkHeads (ms : List Member) : Bool := 3 ≤ ms.length

/-- Composition, reading 2: at least three voters, and an odd number of them. -/
def sizeOkVoters (p : Procurement) (ms : List Member) : Bool :=
  3 ≤ voterCount p ms && voterCount p ms % 2 == 1

/-- Composition: "Each Evaluation Committee must have a member from the
Purchasing Office acting as Facilitator and sole point of contact" (Rules). -/
def hasFacilitator (ms : List Member) : Bool := ms.any (·.role == .purchasingOffice)

/-! ### Tasks and Rules -/

/-- Tasks: "The Evaluation Committee shall not evaluate costs or cost proposals";
Cost Scoring Overview: "the Purchasing Office shall be responsible for
completion of cost scoring". -/
def costScorer : Actor := .purchasingOffice

/-- Reward Cost Method: "depending on the formula selected by the Evaluation Committee". -/
def rewardFormulaSelector : Actor := .evaluationCommittee

/-- Tasks: "Prior to beginning evaluations, the Evaluation Committee shall agree on
the Scoring Methodology ... All members must use the same". -/
def sameMethodology (methodologies : List Nat) : Bool :=
  match methodologies with
  | [] => true
  | m :: rest => rest.all (· == m)

/-- Tasks and Rules: "shall not discuss the proposals ... until all of the
initial evaluations and scorings have been completed". -/
def mayDiscuss (initialEvaluationsDone total : Nat) : Bool := total ≤ initialEvaluationsDone

/-- Tasks: scoring "using only the evaluation factors that were published";
"There cannot be any deviations". `used ⊆ published`. -/
def factorsOk (published used : List String) : Bool := used.all (published.contains ·)

/-- Rules: "If a Committee member is not able to attend, and the meeting is
still held, that Committee member will be ineligible to score submittals but
may remain as a Reviewer"; and each member must have signed the
Certification ("Each Committee Member will be required to sign"). -/
def mayScore (m : Member) : Bool := m.attendedAllMeetings && m.signedCertification

/-- Rules: "If a meeting is held without a member of the Purchasing Office, the
complete solicitation process may be canceled." -/
def mayCancelSolicitation (purchasingPresentAtEveryMeeting : Bool) : Bool :=
  !purchasingPresentAtEveryMeeting

/-- Rules: responses not meeting requirements are reviewed by the Purchasing
Office, which "will provide an opinion", and "the Committee will make the
determining decision". -/
def responsivenessDecider : Actor := .evaluationCommittee

/-- Rules: a member with a personal/financial interest serves only if the
Purchasing Office so determines. -/
def mayServeUnderRules (m : Member) (purchasingAllows : Bool) : Bool :=
  !m.interestInOfferor || purchasingAllows

/-- Conflicts of Interest: "If an Evaluation Committee member is found to have
an association or affiliation with any offeror ... that person must be
removed". -/
def mayServeUnderConflicts (m : Member) : Bool := !m.interestInOfferor

/-- Rules: "Committee members must not participate in individual meetings,
lunch, entertainment or any other direct contact with offerors once
appointed"; "Offeror contact MUST be strictly through the Purchasing Office". -/
def contactPermitted (throughPurchasingOffice : Bool) : Bool := throughPurchasingOffice

/-- Rules and Confidentiality: who may learn "the identity and number of
proposals" during evaluation: only those whose duties require it; and
Confidentiality: response information stays confidential "until an award is
approved by Commissioners Court". -/
def mayDisclose (needToKnowForEvaluation awardApprovedByCourt : Bool) : Bool :=
  needToKnowForEvaluation || awardApprovedByCourt

/-- Confidentiality: "Offeror documents may not be reproduced for any reason and
must be returned to Purchasing after the evaluation is complete." -/
def mayReproduceOfferorDocuments : Bool := false

/-- Documentation Requirements: an evaluation is supported when every aspect of
a proposal has a narrative statement of its strengths and weaknesses. -/
def evaluationSupported (aspects : List Bool) : Bool := aspects.all id

/-! ### Scoring Methodology -/

/-- Scoring Methodology: the three components of "a well-structured scoring
methodology": factors with relative weights, a rating system, and standards
defining each rating. -/
structure Methodology where
  factorsWithWeights : Bool
  ratingSystem : Bool
  standards : Bool
  /-- Standards "must not introduce unstated evaluation criterion". -/
  introducesUnstatedCriterion : Bool := false
  deriving DecidableEq, Repr

def wellStructured (m : Methodology) : Bool :=
  m.factorsWithWeights && m.ratingSystem && m.standards && !m.introducesUnstatedCriterion

/-- Scoring Methodology, the example scale: "1, 3, 5, 8, or 10 out of 10". -/
def exampleScale : List Nat := [1, 3, 5, 8, 10]

/-- The example scale's labels. -/
def exampleLabel : Nat → Option String
  | 10 => some "Excellent" | 8 => some "Good" | 5 => some "Satisfactory"
  | 3 => some "Marginal" | 1 => some "Unsatisfactory" | _ => none

/-- Scoring Methodology: "the Scoring Methodology is not something which needs to
be provided to offerors", unlike the criteria and weights. -/
def disclosedToOfferors (isMethodology : Bool) : Bool := !isMethodology

/-! ### Competitive Range -/

/-- Competitive Range: "Technically unacceptable proposals should never be
included"; borderline (potentially acceptable) ones "need not automatically be
excluded". -/
def inCompetitiveRange : Classification → Bool
  | .unacceptable => false
  | _ => true

/-- Competitive Range: "Once additional information is obtained via initial
negotiations, this type of proposal must become either acceptable or
unacceptable." -/
def afterInitialNegotiations (c : Classification) (madeAcceptable : Bool) : Classification :=
  match c with
  | .potentiallyAcceptable => if madeAcceptable then .acceptable else .unacceptable
  | other => other

/-- Competitive Range: a proposal that becomes unacceptable gets no Best and
Final offer request and is removed. -/
def askBestAndFinal (c : Classification) : Bool := inCompetitiveRange c

/-! ### Cost scoring, RFPs only -/

/-- Cost Scoring Overview: "Cost must be one of the evaluation factors in a
Request for Proposals". -/
def costIsFactor (isRFP : Bool) : Bool := isRFP

/-- Ratio Method: "Lowest Cost ÷ Cost of Proposal Being Evaluated × Maximum Points
Available", in hundredths of a point, rounded to the nearest hundredth (the
example prints 143.18 for 143.1818…). -/
def ratioPoints (lowest cost maxPoints : Nat) : Nat :=
  (lowest * maxPoints * 1000 / cost + 5) / 10

/-- Best Value Method: "Total Proposal Amount ÷ Total Points Awarded for Factors
Other Than Cost = Cost Per Point", in whole dollars, truncated as the example
prints ($1,562 for $1,562.50). -/
def costPerPoint (amount points : Nat) : Nat := amount / points

/-- Best Value: "establish a minimum acceptable score"; proposals below it "would
not advance". The minimum is set per solicitation. -/
def advances (minScore points : Nat) : Bool := minScore ≤ points

/-- Best Value: does proposal `a` (amount, points) have a lower cost per point
than `b`? Compared exactly by cross-multiplication. -/
def betterValue (a b : Nat × Nat) : Bool := a.1 * b.2 < b.1 * a.2

/-- The prose reading: points ÷ cost, lowest wins. `a` beats `b` when
a.points/a.cost < b.points/b.cost. -/
def betterValueProse (a b : Nat × Nat) : Bool := a.2 * b.1 < b.2 * a.1

/-- Is `x` the winner among `ps` by a comparison `better`? -/
def winsBy (better : Nat × Nat → Nat × Nat → Bool) (x : Nat × Nat) (ps : List (Nat × Nat)) : Bool :=
  ps.all fun y => y == x || better x y

/-- Reward Cost Method, step A: the average proposal amount, rounded down. -/
def average (amounts : List Nat) : Nat := amounts.foldl (· + ·) 0 / amounts.length

/-- Reward Cost Method, step B (the example's ranges): share of maximum points, in
percent, by distance from the average. "Within 10 %" (inclusive) earns 100,
10–20 % earns 75, 20–30 % earns 50, more than 30 % earns 0. The text calls the
ranges examples ("depending on the formula selected"), so they are parameters
in `rewardShareWith`; this is the example's choice. -/
def rewardShareWith (bands : List (Nat × Nat)) (avg cost : Nat) : Nat :=
  let dev := if cost ≤ avg then avg - cost else cost - avg
  match bands.find? (fun (pct, _) => dev * 100 ≤ avg * pct) with
  | some (_, share) => share
  | none => 0

def exampleBands : List (Nat × Nat) := [(10, 100), (20, 75), (30, 50)]

def rewardPoints (avg cost maxPoints : Nat) : Nat :=
  maxPoints * rewardShareWith exampleBands avg cost / 100

/-! ### Ethics and conflicts -/

/-- Code of Ethics: what purchasing personnel "may not" do. -/
structure EthicsFacts where
  participatesKnowingFinancialInterest : Bool := false
  acceptsGiftsFromVendor : Bool := false
  acceptsVendorEmployment : Bool := false
  disclosesConfidentialForGain : Bool := false
  deriving DecidableEq, Repr

def ethicsViolation (e : EthicsFacts) : Bool :=
  e.participatesKnowingFinancialInterest || e.acceptsGiftsFromVendor ||
    e.acceptsVendorEmployment || e.disclosesConfidentialForGain

/-- Conflicts of Interest, federal rule: no interest or benefit "during their
tenure or for one year thereafter". `yearsAfterTenure` is `none` while in
office. Reading: "one year thereafter" includes the anniversary day, counted
here in days (365). -/
def federalInterestBarred (inFederalRole : Bool) (daysAfterTenure : Option Nat) : Bool :=
  inFederalRole &&
    match daysAfterTenure with
    | none => true
    | some d => d ≤ 365

/-- Conflicts of Interest: who counts for "a real or apparent conflict of
interest": the employee, immediate family, partner, or an organization that
employs or is about to employ any of them, having an interest in a firm. -/
structure ConflictFacts where
  selfInterest : Bool := false
  familyInterest : Bool := false
  partnerInterest : Bool := false
  employerOrProspectiveEmployerInterest : Bool := false
  deriving DecidableEq, Repr

def conflictExists (c : ConflictFacts) : Bool :=
  c.selfInterest || c.familyInterest || c.partnerInterest || c.employerOrProspectiveEmployerInterest

/-- Conflicts of Interest: may participate in "selection, award, or administration". -/
def mayParticipateInContract (c : ConflictFacts) : Bool := !conflictExists c

/-- Conflicts of Interest: "shall not act as surety for a business entity that has
work, business, or a contract with" the County, or on an official bond. -/
def mayActAsSurety (entityDoesBusinessWithCounty onOfficialBond : Bool) : Bool :=
  !entityDoesBusinessWithCounty && !onOfficialBond

/-- Conflicts of Interest: Harris County "may set standards for situations in
which the financial interest is not substantial, or the gift is an unsolicited
item of nominal value". The nominal-value threshold is not given; it is a
parameter, in cents. -/
def giftAllowed (nominalLimit value : Nat) (unsolicited : Bool) : Bool :=
  unsolicited && value ≤ nominalLimit

/-- Potential Conflicts: "the bids or proposals from that consultant or
contractor shall be disqualified" if it was "a previous contributor" to the
project "other than an open forum". -/
def disqualifiedPreviousContributor (previousContributor viaOpenForum : Bool) : Bool :=
  previousContributor && !viaOpenForum

/-- Potential Conflicts: ownership in, or income or personal benefit from, the
vendor "should" be disclosed; reciprocity counts. -/
def shouldDisclose (ownership incomeOrBenefit reciprocity : Bool) : Bool :=
  ownership || incomeOrBenefit || reciprocity

/-- Certification: the representations a member signs. -/
structure Certification where
  noFinancialInterest : Bool
  conflictsDisclosed : Bool
  noParticipationInProposals : Bool
  refersOfferorQuestionsToBuyer : Bool
  noDisclosureWithoutWrittenConsent : Bool
  willNotifyChanges : Bool
  deriving DecidableEq, Repr

def certificationHolds (c : Certification) : Bool :=
  c.noFinancialInterest && c.conflictsDisclosed && c.noParticipationInProposals &&
    c.refersOfferorQuestionsToBuyer && c.noDisclosureWithoutWrittenConsent && c.willNotifyChanges

/-- Certification: "if any information regarding the evaluation process or
offeror proposals ... is compromised, it may be cause for rejection of all
responses or cancellation of the solicitation". -/
def mayRejectAllOrCancel (informationCompromised : Bool) : Bool := informationCompromised

/-! ## 3. Statements and proofs -/

/-- Two user-department voters and the non-voting Purchasing member: three heads,
two votes. -/
theorem three_heads_two_votes :
    let p : Procurement := { funding := .local }
    let ms : List Member := [{ role := .userDepartment }, { role := .userDepartment },
                             { role := .purchasingOffice }]
    sizeOkHeads ms = true ∧ sizeOkVoters p ms = false ∧ hasFacilitator ms = true := by
  decide

/-- The Purchasing Office never votes. -/
theorem purchasing_never_votes (p : Procurement) (m : Member) (h : m.role = .purchasingOffice) :
    votes p m = false := by
  simp [votes, votingRule, h]

/-- No one votes on a federally funded procurement from the Court. -/
theorem court_never_votes_federal (p : Procurement) (m : Member) (hf : p.funding = .federal)
    (h : m.role = .courtOfficial ∨ m.role = .courtStaff) : votes p m = false := by
  rcases h with h | h <;> simp [votes, votingRule, h, hf, mayParticipate]

/-- Outsiders never vote. -/
theorem outsider_never_votes (p : Procurement) (m : Member) (h : m.role = .outsider) :
    votes p m = false := by
  cases hp : p.funding <;> simp [votes, votingRule, h, hp]

/-- Staff on a county-wide local procurement that is precinct-related: the
precinct line says vote, the county-wide line says not. -/
theorem staff_vote_conflict :
    let p : Procurement := { funding := .local, countyWide := true }
    let m : Member := { role := .courtStaff, precinctRelated := true }
    staffMayVoteByPrecinct m = true ∧ staffMayVoteCountyWide p = false := by
  decide

/-- The text is silent on Court Officials voting on a locally funded procurement. -/
theorem official_local_vote_unstated (m : Member) (h : m.role = .courtOfficial) :
    votingRule { funding := .local } m = none := by
  simp [votingRule, h]

/-- The Committee picks the reward-cost formula but does not score cost. -/
theorem reward_formula_chooser_conflict : costScorer ≠ rewardFormulaSelector := by decide

/-- Rules lets the Purchasing Office keep an interested member; Conflicts of
Interest does not. -/
theorem conflict_rules_differ :
    let m : Member := { role := .userDepartment, interestInOfferor := true }
    mayServeUnderRules m true = true ∧ mayServeUnderConflicts m = false := by
  decide

/-- Whatever Conflicts of Interest allows, Rules allows. -/
theorem conflicts_stricter (m : Member) (b : Bool) (h : mayServeUnderConflicts m = true) :
    mayServeUnderRules m b = true := by
  simp [mayServeUnderConflicts, mayServeUnderRules] at *; simp [h]

/-- Unacceptable proposals never get a Best and Final request; a potentially
acceptable one that is not fixed is dropped. -/
theorem unacceptable_no_bafo : askBestAndFinal (afterInitialNegotiations .potentiallyAcceptable false) = false := by
  decide

/-- After initial negotiations nothing stays potentially acceptable. -/
theorem no_lingering_borderline (c : Classification) (b : Bool) :
    afterInitialNegotiations c b ≠ .potentiallyAcceptable := by
  cases c <;> cases b <;> decide

/-- The ratio example: 150, 126, 143.18, 112.50 points. -/
theorem ratio_example :
    ratioPoints 105_000 105_000 150 = 15000 ∧ ratioPoints 105_000 125_000 150 = 12600 ∧
    ratioPoints 105_000 110_000 150 = 14318 ∧ ratioPoints 105_000 140_000 150 = 11250 := by
  decide

/-- The lowest cost always gets the maximum. -/
theorem ratio_lowest_gets_max (c m : Nat) (hc : 0 < c) : ratioPoints c c m = m * 100 := by
  simp only [ratioPoints]
  have : c * m * 1000 / c = m * 1000 := by
    rw [Nat.mul_assoc, Nat.mul_div_cancel_left _ hc]
  rw [this]
  apply Nat.div_eq_of_lt_le
  · rw [Nat.mul_comm (m * 100) 10]; omega
  · rw [Nat.mul_comm (m * 100 + 1) 10]; omega

/-- The best value example: $1,562, $1,436, $1,612 per point; B wins. -/
theorem best_value_example :
    costPerPoint 100_000 64 = 1562 ∧ costPerPoint 125_000 87 = 1436 ∧
    costPerPoint 150_000 93 = 1612 ∧
    winsBy betterValue (125_000, 87) [(100_000, 64), (125_000, 87), (150_000, 93)] = true := by
  decide

/-- The example's point table adds up: 40 + 24, 59 + 28, 70 + 23. -/
theorem best_value_table : 40 + 24 = 64 ∧ 59 + 28 = 87 ∧ 70 + 23 = 93 := by decide

/-- Read as the prose says (points ÷ cost, lowest wins), C would win, not B. -/
theorem best_value_prose_inverts_formula :
    winsBy betterValueProse (150_000, 93) [(100_000, 64), (125_000, 87), (150_000, 93)] = true ∧
    winsBy betterValueProse (125_000, 87) [(100_000, 64), (125_000, 87), (150_000, 93)] = false := by
  decide

/-- The reward cost example: average $640,000, points 0, 20, 10, 20, 15. -/
theorem reward_example :
    average [400_000, 600_000, 800_000, 650_000, 750_000] = 640_000 ∧
    rewardPoints 640_000 400_000 20 = 0 ∧ rewardPoints 640_000 600_000 20 = 20 ∧
    rewardPoints 640_000 800_000 20 = 10 ∧ rewardPoints 640_000 650_000 20 = 20 ∧
    rewardPoints 640_000 750_000 20 = 15 := by
  decide

/-- The printed range ends ($576,000–$704,000; $704,001–$768,000;
$768,001–$832,000; $448,000–$511,999) agree with inclusive bands. -/
theorem reward_range_ends :
    rewardPoints 640_000 576_000 20 = 20 ∧ rewardPoints 640_000 704_000 20 = 20 ∧
    rewardPoints 640_000 704_001 20 = 15 ∧ rewardPoints 640_000 768_000 20 = 15 ∧
    rewardPoints 640_000 768_001 20 = 10 ∧ rewardPoints 640_000 832_000 20 = 10 ∧
    rewardPoints 640_000 832_001 20 = 0 ∧ rewardPoints 640_000 448_000 20 = 10 ∧
    rewardPoints 640_000 447_999 20 = 0 := by
  decide

/-- Reward points never exceed the maximum, whatever the bands' percentages,
so long as no band's share exceeds 100. -/
theorem reward_le_max (bands : List (Nat × Nat)) (h : ∀ b ∈ bands, b.2 ≤ 100) (avg c m : Nat) :
    m * rewardShareWith bands avg c / 100 ≤ m := by
  have hs : rewardShareWith bands avg c ≤ 100 := by
    simp only [rewardShareWith]
    split
    · next b hb => exact h _ (List.mem_of_find?_eq_some hb)
    · omega
  have : m * rewardShareWith bands avg c ≤ m * 100 := Nat.mul_le_mul_left _ hs
  have := Nat.div_le_div_right (c := 100) this
  simpa using this

/-- Every label of the example scale is one of its five scores. -/
theorem scale_labels (n : Nat) (h : (exampleLabel n).isSome = true) : n ∈ exampleScale := by
  unfold exampleLabel at h
  split at h <;> simp_all [exampleScale]

/-- An absent member cannot score. -/
theorem absent_cannot_score (m : Member) (h : m.attendedAllMeetings = false) : mayScore m = false := by
  simp [mayScore, h]

/-- An unsigned certification means no scoring. -/
theorem unsigned_cannot_score (m : Member) (h : m.signedCertification = false) : mayScore m = false := by
  simp [mayScore, h]

/-- One year after tenure, the federal bar still holds; the day after, not. -/
example : federalInterestBarred true (some 365) = true ∧ federalInterestBarred true (some 366) = false := by
  decide

example : disqualifiedPreviousContributor true true = false := by decide
example : mayDiscuss 4 5 = false ∧ mayDiscuss 5 5 = true := by decide
example : factorsOk ["price", "experience"] ["experience", "location"] = false := by decide
example : ethicsViolation { acceptsVendorEmployment := true } = true := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [ (15, "Evaluation_Committee_Guidelines"), (15, "Evaluation_Committee_Composition"),
    (15, "Evaluation_Committee_Tasks"), (15, "Evaluation_Committee_Rules"),
    (15, "Evaluation_Committee_Documentation_Requirements"), (15, "Scoring_Methodology"),
    (15, "Competitive_Range"), (15, "Cost_Scoring_Methods_Overview"), (15, "1_Ratio_Method"),
    (15, "2_Best_Value_(Or_\"Tradeoff\")_Method"), (15, "3_Reward_Cost_Method"),
    (15, "Confidentiality"), (15, "Code_Of_Ethics"), (15, "Conflicts_Of_Interest"),
    (15, "Potential_Conflicts_Of_Interest"),
    (15, "Evaluation_Committee_Certification_Of_Confidentiality") ]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.ProcurementEvaluation
