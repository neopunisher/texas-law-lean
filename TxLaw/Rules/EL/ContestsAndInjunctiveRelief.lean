import TxLaw.Rules.Core

/-!
# Election Code §§ 221.003, 253.131, 273.081: contest inquiry, campaign-finance liability, injunction

Written from the official text as downloaded (current through the 89th
Legislature, 2025). None of these sections carries a transition clause or
version note in that text: §§ 221.003 and 273.081 date from 1986, and § 253.131
was last amended effective 1 September 1987.

**What is modelled.**
* The scope of inquiry in an election contest (§ 221.003(a)–(c)), with the
  elections Title 14 does not reach (§ 221.001), compelling an illegal voter to
  say how the vote went and voiding without asking (§ 221.009), subtracting
  illegal votes (§ 221.011) and what the tribunal declares (§ 221.012).
* Civil liability for unlawful campaign contributions and expenditures: to
  candidates (§ 253.131(a)–(e)) and, for contrast, to political committees
  (§ 253.132(a)–(c)) and to the state (§ 253.133).
* The injunction for a person harmed by a violation of the code (§ 273.081).

**Two court answers** are followed: "knowingly" in § 253.131(a) reaches the act,
not its unlawfulness (*Osterberg v. Peca*, Tex. 2000), and an applicant for a
temporary injunction under § 273.081 need not prove the common-law injunction
elements (*Hughs v. Dikeman*, Tex. App.—Houston [14th Dist.] 2020). Applying
that to permanent relief is this block's own reading.

**Left as findings.** Whether a vote is legally countable; who is "officially
involved in the administration of the election"; whether the canvass outcome is
untrue because of the counted illegal votes, or because of a particular act;
how many votes are "necessary to change the outcome"; whether conduct violates
chapter 253 (or its Subchapter D); who is an "opposing candidate" or a committee
"of opposing interest"; the value of a contribution or expenditure; what
attorney's fees are reasonable; whether relief is "appropriate".

**Not modelled.** Who hears a contest, and its pleading, deadlines and
procedure (§§ 221.002, 221.004–221.008, chs. 231–243); secondary evidence for
lost ballots (§ 221.010); costs and the expenses of a new election
(§§ 221.013–221.014); the burden of proof courts apply to a contest, which is
not in these sections; grounds courts have made outside § 221.003, such as
misleading ballot wording (nothing here says such a complaint cannot be heard);
more than two candidates or sides in the vote arithmetic; what makes a
contribution or expenditure unlawful (the rest of ch. 253); criminal penalties
and civil penalties of the Ethics Commission (§ 253.134); temporary as against
permanent relief, how a court weighs the equities, mootness, and immunity of
officials; the conditions on a temporary restraining order in any action under
the code, one resting on § 273.081 included (§ 273.082, in force from September
1, 2025, S.B. 509): the court notifies the attorney general electronically,
holds the hearing no sooner than one hour later unless the attorney general
waives the hour, and lets the attorney general take part remotely, and an order
issued in violation of the section "is void and unenforceable". This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.ContestsAndInjunctiveRelief

def cites : List (Code × String) :=
  [(.EL, "221.001"), (.EL, "221.003"), (.EL, "221.009"), (.EL, "221.011"), (.EL, "221.012"),
   (.EL, "251.001"), (.EL, "253.003"), (.EL, "253.131"), (.EL, "253.132"), (.EL, "253.133"),
   (.EL, "273.081"), (.EL, "273.082"), (.EL, "1.005")]

#guard citesExist cites

/-! ## 1. Which elections (§ 221.001) -/

/-- The election contested, as far as § 221.001 asks. -/
inductive ElectionKind where
  /-- "a general or special election for the office of United States senator or
  United States representative". -/
  | congressGeneralOrSpecial
  /-- A primary for either of those offices: not a general or special election
  (§ 1.005(18)). -/
  | congressPrimary
  /-- "an election on a measure that is for advisory purposes only". -/
  | advisoryMeasure
  /-- An election on any other measure. -/
  | bindingMeasure
  /-- "a presidential primary election". -/
  | presidentialPrimary
  /-- Any other election. -/
  | other
  deriving DecidableEq, Repr

/-- § 221.001: "This title does not apply to" (1)–(3). -/
def s221001 : ElectionKind → Bool
  | .congressGeneralOrSpecial | .advisoryMeasure | .presidentialPrimary => false
  | .congressPrimary | .bindingMeasure | .other => true

#guard !s221001 .congressGeneralOrSpecial && s221001 .congressPrimary
#guard !s221001 .advisoryMeasure && s221001 .bindingMeasure && !s221001 .presidentialPrimary

/-! ## 2. Scope of inquiry (§ 221.003) -/

/-- The person whose conduct is complained of. § 221.003(a)(2): "an election
officer or other person officially involved in the administration of the
election". -/
inductive Actor where
  | electionOfficer
  | otherOfficiallyInvolved
  /-- A candidate, campaign worker, voter or anyone else with no official part. -/
  | notOfficiallyInvolved
  deriving DecidableEq, Repr

def Actor.official : Actor → Bool
  | .electionOfficer | .otherOfficiallyInvolved => true
  | .notOfficiallyInvolved => false

/-- What § 221.003(a)(2)(A)–(C) lists. -/
inductive Conduct where
  /-- (A): "prevented eligible voters from voting". -/
  | preventedEligibleVoters
  /-- (B): "failed to count legal votes". -/
  | failedToCountLegalVotes
  /-- (C): "engaged in other fraud". -/
  | otherFraud
  /-- (C): "or illegal conduct". -/
  | illegalConduct
  /-- (C): "or made a mistake". -/
  | mistake
  deriving DecidableEq, Repr

structure Irregularity where
  actor : Actor
  conduct : Conduct
  /-- The finding that the canvass outcome "is not the true outcome because" of
  this act, alone or together with other listed grounds.
  A choice: grounds that change the outcome only in combination each count
  (`CaseLaw.causesTakenTogether`). -/
  outcomeUntrueBecauseOfIt : Bool := false
  deriving DecidableEq, Repr

structure Contest where
  /-- The number of illegal votes that "were counted". -/
  illegalVotesCounted : Nat := 0
  /-- Conduct shown, and by whom. -/
  irregularities : List Irregularity := []
  /-- The finding that "the outcome of the contested election, as shown by the
  final canvass, is not the true outcome because" the illegal votes were
  counted, alone or together with other listed grounds. -/
  outcomeUntrueBecauseOfIllegalVotes : Bool := false
  /-- (c): "a provision of this code or another statute expanding the scope of
  inquiry" reaches the complaint. -/
  expandingProvision : Bool := false
  deriving DecidableEq, Repr

/-- § 221.003(b): "In this title, \"illegal vote\" means a vote that is not
legally countable." -/
def s221003b (legallyCountable : Bool) : Bool := !legallyCountable

/-- § 221.003(a)(1): "illegal votes were counted". Whether the ground is shown,
not yet whether it made the outcome untrue. -/
def s221003a1 (c : Contest) : Bool := 0 < c.illegalVotesCounted

/-- § 221.003(a)(2): conduct of one of the three kinds by a person with an
official part. The opening words govern (A), (B) and (C) alike. Whether the
ground is shown, as in (a)(1). -/
def s221003a2 (c : Contest) : Bool := c.irregularities.any fun i => i.actor.official

/-- § 221.003(a): "shall attempt to ascertain whether the outcome of the
contested election, as shown by the final canvass, is not the true outcome
because" (1) "or" (2). True when the inquiry's answer is yes: the outcome is
untrue because of a ground that is listed. "because" ties the finding to the
ground, so an untruth due to something else is not within (a), whatever listed
ground is also shown. -/
def s221003a (c : Contest) : Bool :=
  (s221003a1 c && c.outcomeUntrueBecauseOfIllegalVotes)
    || c.irregularities.any fun i => i.actor.official && i.outcomeUntrueBecauseOfIt

/-- § 221.003(c): "This section does not limit a provision of this code or
another statute expanding the scope of inquiry". Whether the complaint is within
the inquiry: on an (a) ground, or by such a provision. -/
def s221003c (c : Contest) : Bool := s221003a1 c || s221003a2 c || c.expandingProvision

#guard s221003b false && !s221003b true
#guard s221003a { illegalVotesCounted := 1, outcomeUntrueBecauseOfIllegalVotes := true }
#guard !s221003a { illegalVotesCounted := 40 }   -- shown, but the outcome stands
#guard s221003a { irregularities := [⟨.electionOfficer, .mistake, true⟩] }
-- An outsider's fraud is not a listed ground, even if it made the outcome untrue.
#guard !s221003a { irregularities := [⟨.notOfficiallyInvolved, .otherFraud, true⟩] }
-- Nor does a harmless illegal vote or a harmless official mistake supply the ground for it.
#guard !s221003a
  { illegalVotesCounted := 1,
    irregularities := [⟨.notOfficiallyInvolved, .otherFraud, true⟩, ⟨.electionOfficer, .mistake, false⟩] }
-- The finding about illegal votes needs an illegal vote that was counted.
#guard !s221003a { outcomeUntrueBecauseOfIllegalVotes := true }
#guard s221003c { expandingProvision := true } && !s221003c {}

/-- Each of (A), (B) and (C) is a ground when the actor has an official part. -/
theorem every_listed_conduct_counts (k : Conduct) (a : Actor) (h : a.official = true) :
    s221003a2 { irregularities := [{ actor := a, conduct := k }] } = true := by
  simp [s221003a2, h]

/-- With no illegal vote counted and no one officially involved at fault, (a) is
not met, whatever others did. -/
theorem outsiders_alone_not_within_a (c : Contest) (h0 : c.illegalVotesCounted = 0)
    (h : ∀ i ∈ c.irregularities, i.actor = .notOfficiallyInvolved) : s221003a c = false := by
  have : (c.irregularities.any fun i => i.actor.official && i.outcomeUntrueBecauseOfIt) = false := by
    simp only [List.any_eq_false]
    intro i hi; simp [h i hi, Actor.official]
  simp [s221003a, s221003a1, h0, this]

/-- A yes under (a) always rests on a ground that is shown. -/
theorem a_needs_a_shown_ground (c : Contest) (h : s221003a c = true) :
    s221003a1 c = true ∨ s221003a2 c = true := by
  simp only [s221003a, Bool.or_eq_true, Bool.and_eq_true, List.any_eq_true] at h
  rcases h with h | ⟨i, hi, ho, _⟩
  · exact .inl h.1
  · exact .inr (by simp only [s221003a2, List.any_eq_true]; exact ⟨i, hi, ho⟩)

/-- Shown grounds that did not make the outcome untrue do not count, however the
outcome was made untrue by others. -/
theorem harmless_grounds_not_enough (c : Contest) (h0 : c.outcomeUntrueBecauseOfIllegalVotes = false)
    (h : ∀ i ∈ c.irregularities, i.actor.official = true → i.outcomeUntrueBecauseOfIt = false) :
    s221003a c = false := by
  have : (c.irregularities.any fun i => i.actor.official && i.outcomeUntrueBecauseOfIt) = false := by
    simp only [List.any_eq_false, Bool.and_eq_true, not_and]
    intro i hi ho; simp [h i hi ho]
  simp [s221003a, h0, this]

/-! ## 3. Illegal votes and the result (§§ 221.009, 221.011, 221.012) -/

/-- § 221.009(a): "A voter who cast an illegal vote may be compelled, after the
illegality has been established to the satisfaction of the tribunal ..., to
disclose" the vote "if the issue is relevant to the election contest". -/
def s221009a (castIllegalVote illegalityEstablished relevant : Bool) : Bool :=
  castIllegalVote && illegalityEstablished && relevant

#guard s221009a true true true && !s221009a true false true && !s221009a false true true

/-- Two candidates, or the two sides of a measure, and the illegal votes. -/
structure Tally where
  /-- Official total of the side the canvass shows ahead. -/
  leader : Nat
  /-- Official total of the other side. -/
  trailer : Nat
  /-- Illegal votes the tribunal can ascertain were cast for the leader. -/
  forLeader : Nat := 0
  /-- Illegal votes the tribunal can ascertain were cast for the other side. -/
  forTrailer : Nat := 0
  /-- Illegal votes cast for a side the tribunal cannot ascertain. -/
  unascertained : Nat := 0
  deriving DecidableEq, Repr

/-- § 221.011(a): an ascertained illegal vote is subtracted "from the official
total for the candidate or side of the measure". The others stay in the totals;
under (b) the tribunal "shall consider those votes in making its judgment". -/
def s221011a (t : Tally) : Nat × Nat := (t.leader - t.forLeader, t.trailer - t.forTrailer)

#guard s221011a { leader := 100, trailer := 95, forLeader := 7, forTrailer := 1 } == (93, 94)

/-- Arithmetic, not a rule of the section: when the unascertained illegal votes
are fewer than the lead left after subtraction, the leader stays ahead however
many of them (`k`) were in fact the leader's. -/
theorem lead_survives (t : Tally) (k : Nat) (hk : k ≤ t.unascertained)
    (h : (s221011a t).2 + t.unascertained < (s221011a t).1) :
    (s221011a t).2 < (s221011a t).1 - k := by
  omega

/-- What the tribunal declares. -/
inductive Judgment where
  /-- § 221.012(a): "shall declare the outcome". -/
  | declareOutcome
  /-- §§ 221.009(b), 221.012(b): "declare the election void". -/
  | declareVoid
  deriving DecidableEq, Repr

structure Determination where
  /-- The tribunal "can ascertain the true outcome of the election". -/
  canAscertain : Bool
  illegalVotes : Nat
  /-- "the number of votes necessary to change the outcome of an election". The
  text does not say whether a tie is a changed outcome, so the number is found. -/
  votesToChange : Nat
  deriving DecidableEq, Repr

/-- § 221.009(b): "If the number of illegal votes is equal to or greater than
the number of votes necessary to change the outcome of an election, the tribunal
may declare the election void without attempting to determine how individual
voters voted." -/
def s221009b (d : Determination) : Bool := d.votesToChange ≤ d.illegalVotes

/-- Whether a judgment is open to the tribunal under §§ 221.009(b) and 221.012.
A choice: the permission of § 221.009(b) is read to hold even where an attempt
would have ascertained the outcome (`voidWithoutInquiry`). -/
def allowed (d : Determination) : Judgment → Bool
  | .declareOutcome => d.canAscertain
  | .declareVoid => !d.canAscertain || s221009b d

-- "equal to or greater than": at the number, voiding is open; one short, it is not.
#guard s221009b ⟨true, 5, 5⟩ && !s221009b ⟨true, 4, 5⟩
#guard allowed ⟨true, 4, 5⟩ .declareOutcome && !allowed ⟨true, 4, 5⟩ .declareVoid
#guard allowed ⟨false, 0, 5⟩ .declareVoid && !allowed ⟨false, 0, 5⟩ .declareOutcome

/-- Some judgment is always open. -/
theorem some_judgment (d : Determination) : ∃ j, allowed d j = true := by
  cases h : d.canAscertain
  · exact ⟨.declareVoid, by simp [allowed, h]⟩
  · exact ⟨.declareOutcome, by simp [allowed, h]⟩

/-- Both judgments are open exactly when the outcome can be ascertained and the
illegal votes reach the number needed to change it. -/
theorem two_answers (d : Determination) :
    (allowed d .declareOutcome = true ∧ allowed d .declareVoid = true) ↔
      d.canAscertain = true ∧ d.votesToChange ≤ d.illegalVotes := by
  cases h : d.canAscertain <;> simp [allowed, s221009b, h]

/-! ## 4. Civil liability under chapter 253 -/

/-- What was done. § 253.131(a) names making or accepting a contribution and
making an expenditure. -/
inductive Deed where
  | makesContribution
  | acceptsContribution
  | makesExpenditure
  deriving DecidableEq, Repr

/-- Campaign or officeholder (§ 251.001(3)–(5), (7), (9)–(10)). "Political"
covers both; § 253.131 speaks only of "campaign". -/
inductive Purpose where
  | campaign
  | officeholder
  deriving DecidableEq, Repr

structure Transaction where
  deed : Deed
  purpose : Purpose
  /-- "the value of the unlawful contribution or expenditure". -/
  value : Cents
  /-- The person knew of the act: that the contribution or expenditure was being
  made or accepted. -/
  knowingly : Bool
  /-- It is "in violation of this chapter". -/
  violatesChapter : Bool
  /-- The person knew it broke the law. § 253.131(a) does not ask. -/
  knewUnlawful : Bool := false
  deriving DecidableEq, Repr

/-- § 253.131(a): "A person who knowingly makes or accepts a campaign
contribution or makes a campaign expenditure in violation of this chapter is
liable for damages". "knowingly" reaches the act alone (`knowinglyActOnly`). -/
def s253131a (t : Transaction) : Bool :=
  t.knowingly && t.purpose == .campaign && t.violatesChapter

/-- A candidate who sues, and how the contribution or expenditure bears on that
candidate. -/
structure Claimant where
  /-- The claimant is an "opposing candidate" of one the contribution or
  expenditure supports. -/
  opposesSupported : Bool := false
  /-- The claimant's "name appears on the ballot". -/
  onBallot : Bool := true
  /-- The contribution or expenditure "is in opposition to" the claimant. -/
  opposedByIt : Bool := false
  deriving DecidableEq, Repr

/-- § 253.131(b): "If the contribution or expenditure is in support of a
candidate, each opposing candidate whose name appears on the ballot is entitled
to recover damages". -/
def s253131b (t : Transaction) (c : Claimant) : Bool :=
  s253131a t && c.opposesSupported && c.onBallot

/-- § 253.131(c): "If the contribution or expenditure is in opposition to a
candidate, the candidate is entitled to recover damages". No ballot condition. -/
def s253131c (t : Transaction) (c : Claimant) : Bool := s253131a t && c.opposedByIt

def entitledToDamages (t : Transaction) (c : Claimant) : Bool := s253131b t c || s253131c t c

/-- § 253.131(d): "damages" means "(1) twice the value of the unlawful
contribution or expenditure; and (2) reasonable attorney's fees incurred in the
suit". A choice: the value is that of the whole contribution or expenditure, not
only of a part over some limit (`wholeValueNotExcess`). -/
def s253131d (value reasonableFees : Cents) : Cents := 2 * value + reasonableFees

/-- What one candidate recovers. -/
def recovery (t : Transaction) (c : Claimant) (reasonableFees : Cents) : Cents :=
  if entitledToDamages t c then s253131d t.value reasonableFees else 0

/-- § 253.131(e): "Reasonable attorney's fees incurred in the suit may be
awarded to the defendant if judgment is rendered in the defendant's favor."
Whether an award of `award` is within the court's power; none is required. -/
def s253131e (judgmentForDefendant : Bool) (award reasonableFees : Cents) : Bool :=
  award == 0 || (judgmentForDefendant && award ≤ reasonableFees)

/-- An expenditure of $28,695 left unreported, as in *Osterberg*, where the
judgment was $57,390: twice the sum. -/
def unreportedAd : Transaction :=
  { deed := .makesExpenditure, purpose := .campaign, value := 28_695_00,
    knowingly := true, violatesChapter := true }

#guard recovery unreportedAd { opposedByIt := true } 0 == 57_390_00
#guard recovery unreportedAd { opposedByIt := true, onBallot := false } 1_000_00 == 58_390_00
#guard recovery unreportedAd { opposesSupported := true } 0 == 57_390_00
#guard recovery unreportedAd { opposesSupported := true, onBallot := false } 1_000_00 == 0
#guard recovery unreportedAd {} 1_000_00 == 0
#guard !s253131a { unreportedAd with purpose := .officeholder }
#guard !s253131a { unreportedAd with knowingly := false }
#guard s253131e true 500_00 500_00 && !s253131e false 500_00 500_00 && s253131e true 0 500_00

/-- Knowledge that the act was unlawful makes no difference. -/
theorem knowledge_of_law_immaterial (t : Transaction) (b : Bool) :
    s253131a { t with knewUnlawful := b } = s253131a t := rfl

/-- Each candidate entitled recovers twice the whole value: nothing is divided
among them. -/
theorem no_apportionment (t : Transaction) (c : Claimant) (fees : Cents)
    (h : entitledToDamages t c = true) : 2 * t.value ≤ recovery t c fees := by
  have e : recovery t c fees = 2 * t.value + fees := by simp [recovery, s253131d, h]
  rw [e]; exact Nat.le_add_right _ _

/-- Subsection (e) permits an award and never requires one: awarding the defendant
nothing is always within the court's power. -/
theorem defendant_fees_never_required (j : Bool) (r : Cents) : s253131e j 0 r = true := by
  simp [s253131e]

/-! ### Political committees and the state (§§ 253.132, 253.133) -/

/-- § 253.132(a): what "A corporation or labor organization" did. -/
inductive CorporateOutlay where
  /-- "a campaign contribution to a political committee". -/
  | contributionToCommittee
  /-- "a direct campaign expenditure". -/
  | directExpenditure
  /-- Anything else, such as a contribution to a candidate. -/
  | other
  deriving DecidableEq, Repr

/-- § 253.132(a): "A corporation or labor organization that knowingly makes" one
of the two "in violation of Subchapter D is liable ... to each political
committee of opposing interest in the election". -/
def s253132a (corporationOrUnion knowingly violatesSubchapterD opposingInterest : Bool) :
    CorporateOutlay → Bool
  | .other => false
  | _ => corporationOrUnion && knowingly && violatesSubchapterD && opposingInterest

/-- § 253.132(b): the same measure as § 253.131(d). -/
def s253132b (value reasonableFees : Cents) : Cents := 2 * value + reasonableFees

/-- § 253.132(c): fees "may be awarded to the defendant if judgment is rendered
in the defendant's favor". -/
def s253132c (judgmentForDefendant : Bool) (award reasonableFees : Cents) : Bool :=
  s253131e judgmentForDefendant award reasonableFees

/-- § 253.133: "A person who knowingly makes or accepts a political contribution
or makes a political expenditure in violation of this chapter is liable for
damages to the state in the amount of triple the value". Campaign and
officeholder alike; no attorney's fees are named. "knowingly" is read as in
§ 253.131(a) (`knowinglySiblingSections`). -/
def s253133 (t : Transaction) : Cents :=
  if t.knowingly && t.violatesChapter then 3 * t.value else 0

#guard s253132a true true true true .directExpenditure && !s253132a true true true true .other
#guard !s253132a false true true true .contributionToCommittee
#guard s253132b 1_000_00 100_00 == 2_100_00 && s253132c true 100_00 100_00
#guard s253133 unreportedAd == 86_085_00
#guard s253133 { unreportedAd with purpose := .officeholder } == 86_085_00

/-- Every act that § 253.131 reaches also makes the person liable to the state. -/
theorem state_liability_covers (t : Transaction) (h : s253131a t = true) :
    s253133 t = 3 * t.value := by
  simp [s253131a] at h
  simp [s253133, h.1.1, h.2]

/-! ## 5. Injunction (§ 273.081) -/

/-- "A person who is being harmed or is in danger of being harmed". -/
inductive Harm where
  | beingHarmed
  | inDanger
  | none
  deriving DecidableEq, Repr

/-- "a violation or threatened violation of this code", and whether anything is
left "to prevent ... from continuing or occurring". -/
inductive Violation where
  /-- The violation itself is still going on: it can be kept from "continuing". -/
  | ongoing
  /-- "threatened": it can be kept from "occurring". -/
  | threatened
  /-- The violating conduct is complete and none is threatened, but its effects
  last. -/
  | completedEffectsLinger
  /-- Over: nothing left to continue or to occur. -/
  | over
  | none
  deriving DecidableEq, Repr

structure Applicant where
  harm : Harm
  violation : Violation
  /-- The harm or danger is "by" that violation. -/
  byTheViolation : Bool := true
  /-- The harm is only what every voter or member of the public shares. -/
  sharedWithPublicOnly : Bool := false
  /-- The relief asked is "appropriate injunctive relief". -/
  reliefAppropriate : Bool := true
  /-- Imminent, irreparable injury is shown (a common-law element). -/
  irreparableInjury : Bool := false
  /-- There is an adequate remedy at law. -/
  adequateRemedyAtLaw : Bool := false
  deriving DecidableEq, Repr

/-- What the injunction is to do. -/
inductive Aim where
  | preventContinuing
  | preventOccurring
  deriving DecidableEq, Repr

/-- "to prevent the violation from continuing or occurring".
A choice: what is kept from "continuing" is "the violation", so the lasting
effects of a completed one are not a continuing violation
(`CaseLaw.lingeringEffects`). -/
def aim : Violation → Option Aim
  | .ongoing => some .preventContinuing
  | .threatened => some .preventOccurring
  | .completedEffectsLinger | .over | .none => Option.none

/-- § 273.081: entitled "to appropriate injunctive relief". A choice: a grievance
shared with the public at large is not harm to "A person" (`publicHarmNotEnough`).
The common-law elements are not asked (`noCommonLawElements`). The court answer
there is about temporary injunctions; applying the rule to permanent relief is
the block's own reading (*Risner v. Harris County Republican Party*, Tex.
App.—Houston [1st Dist.] 2014, recites common-law elements for a permanent
injunction under this section).
The answer is about entitlement only: a temporary restraining order must also be
issued as § 273.082 requires, which is not modelled. -/
def s273081 (a : Applicant) : Bool :=
  a.harm != .none && !a.sharedWithPublicOnly && a.byTheViolation && (aim a.violation).isSome &&
    a.reliefAppropriate

#guard s273081 { harm := .beingHarmed, violation := .ongoing }
#guard s273081 { harm := .inDanger, violation := .threatened }
#guard s273081 { harm := .beingHarmed, violation := .threatened }
#guard s273081 { harm := .inDanger, violation := .ongoing, adequateRemedyAtLaw := true }
#guard !s273081 { harm := .beingHarmed, violation := .over }
#guard !s273081 { harm := .beingHarmed, violation := .completedEffectsLinger }
#guard !s273081 { harm := .none, violation := .ongoing }
#guard !s273081 { harm := .beingHarmed, violation := .ongoing, byTheViolation := false }
#guard !s273081 { harm := .beingHarmed, violation := .ongoing, sharedWithPublicOnly := true }
#guard !s273081 { harm := .beingHarmed, violation := .ongoing, reliefAppropriate := false }

/-- Irreparable injury and an adequate remedy at law change nothing. -/
theorem common_law_elements_immaterial (a : Applicant) (i r : Bool) :
    s273081 { a with irreparableInjury := i, adequateRemedyAtLaw := r } = s273081 a := rfl

/-- An entitled applicant always has something to prevent. -/
theorem relief_has_an_aim (a : Applicant) (h : s273081 a = true) : ∃ x, aim a.violation = some x := by
  simp [s273081] at h
  exact Option.isSome_iff_exists.mp h.1.2

/-! ## 6. Questions the text leaves to the courts -/

namespace CaseLaw

/-- `s253131a`. -/
def knowinglyActOnly : OpenQuestion where
  sections := [(.EL, "253.131"), (.EL, "253.003")]
  question := "Does 'knowingly' in § 253.131(a) require that the person knew the \
    contribution or expenditure violated chapter 253?"
  assumed := "No: it reaches only the act of making or accepting the contribution or \
    making the expenditure."

/-- `s253132a`, `s253133`. -/
def knowinglySiblingSections : OpenQuestion where
  sections := [(.EL, "253.132"), (.EL, "253.133")]
  question := "Does 'knowingly' in §§ 253.132 and 253.133 likewise reach only the act, \
    not its unlawfulness?"
  assumed := "Yes, as in § 253.131(a)."

/-- `s253131d`. -/
def wholeValueNotExcess : OpenQuestion where
  sections := [(.EL, "253.131"), (.EL, "253.132"), (.EL, "253.133")]
  question := "Where a contribution is unlawful only because it passes a limit, is 'the \
    value of the unlawful contribution or expenditure' the whole amount or the excess?"
  assumed := "The whole amount of the contribution or expenditure that violates the chapter."

/-- `allowed`. -/
def voidWithoutInquiry : OpenQuestion where
  sections := [(.EL, "221.009"), (.EL, "221.012")]
  question := "When the illegal votes reach the number needed to change the outcome, may \
    the tribunal void the election although it could have ascertained the true outcome, \
    which § 221.012(a) says it 'shall declare'?"
  assumed := "Yes: § 221.009(b) lets it void without attempting to determine how voters voted."

/-- `s273081`, `Applicant.sharedWithPublicOnly`. -/
def publicHarmNotEnough : OpenQuestion where
  sections := [(.EL, "273.081")]
  question := "Is a voter or citizen whose only harm is shared with the public at large a \
    'person who is being harmed or is in danger of being harmed'?"
  assumed := "No: the harm must be the applicant's own, beyond the public's."

/-- `s221003a`, `Irregularity.outcomeUntrueBecauseOfIt`. -/
def causesTakenTogether : OpenQuestion where
  sections := [(.EL, "221.003")]
  question := "Is the outcome untrue 'because' of § 221.003(a)(1) or (2) when illegal votes and \
    officials' acts change it only taken together, none of them alone?"
  assumed := "Yes: each that contributes to that result counts."

/-- `aim`, `Violation.completedEffectsLinger`. -/
def lingeringEffects : OpenQuestion where
  sections := [(.EL, "273.081")]
  question := "May an injunction under § 273.081 reach the lasting effects of a violation that \
    is complete, as preventing it 'from continuing'?"
  assumed := "No: the violation itself must be continuing or threatened."

/-- `s273081`, `common_law_elements_immaterial`. -/
def noCommonLawElements : OpenQuestion where
  sections := [(.EL, "273.081")]
  question := "Must an applicant under § 273.081 also prove the common-law elements of an \
    injunction, such as imminent, irreparable injury?"
  assumed := "No: the statute states what entitles a person to relief."

def knowinglyActOnly_ruling : Ruling knowinglyActOnly where
  citation := "Osterberg v. Peca, 12 S.W.3d 31, 38 (Tex. 2000)"
  opinion := 1580987
  court := .highest
  words := "demonstrate the Legislature's intent that \"knowingly\" refer only to the act \
    of making or accepting a contribution or expenditure and not to whether the \
    contribution or expenditure violated the Election Code."
  holding := "A plaintiff under § 253.131 need not prove that the defendant knew the \
    contribution or expenditure violated the Election Code."
  changed := false
  currency := "§ 253.131 was last amended effective 1 September 1987, before the events \
    decided; the opinion reads the current text."

def noCommonLawElements_ruling : Ruling noCommonLawElements where
  citation := "Hughs v. Dikeman, Nos. 14-19-00969-CV, 14-20-00078-CV, slip op. at 28 \
    (Tex. App.—Houston [14th Dist.] Oct. 27, 2020) (substitute op.)"
  opinion := 4582737
  court := .appeals
  words := "where injunctive relief is provided for by a specific statute, this court has \
    held that the applicant need not prove these common law elements."
  holding := "An applicant for a temporary injunction under § 273.081 need not prove the \
    common-law elements, including imminent, irreparable injury (it quotes *Cook v. Tom \
    Brown Ministries* (El Paso 2012) that an adequate remedy at law need not be negated)."
  changed := false
  currency := "§ 273.081 has not been amended since it took effect in 1986. The opinion \
    binds its own district; later history was not checked. It decides temporary injunctions only. \
    Risner v. Harris County Republican Party, 444 S.W.3d 327 (Tex. App.—Houston [1st Dist.] 2014), \
    recites imminent harm, irreparable injury and no adequate remedy at law as elements of a \
    permanent injunction in a § 273.081 case, without considering whether the statute displaces \
    them."

theorem knowinglySiblingSections_settled : Settled knowinglySiblingSections := sorry
theorem wholeValueNotExcess_settled : Settled wholeValueNotExcess := sorry
theorem voidWithoutInquiry_settled : Settled voidWithoutInquiry := sorry

def publicHarmNotEnough_ruling : Ruling publicHarmNotEnough where
  citation := "Andrade v. NAACP of Austin, 345 S.W.3d 1 (Tex. 2011)"
  opinion := 895342
  court := .highest
  words := "That provision, however, does not create standing ... still require that the plaintiff \
    show how he has been injured or damaged other than as a member of the general public ... \
    Here, the voters have made no showing that the Secretary’s certification harmed them other \
    than as members of the general public. Accordingly, for much the same reason their article \
    VI claims are barred, the voters lack standing to pursue their Election Code complaints"
  holding := "Voters whose only harm is shared with the general public have no standing under Election \
    Code § 273.081. The harm must be their own."
  changed := false
  currency := "§ 273.081 has not been amended since its 1985 enactment (effective 1986), so the Court \
    read the current text."

theorem causesTakenTogether_settled : Settled causesTakenTogether := sorry
theorem lingeringEffects_settled : Settled lingeringEffects := sorry

end CaseLaw

end TxLaw.Rules.EL.ContestsAndInjunctiveRelief
