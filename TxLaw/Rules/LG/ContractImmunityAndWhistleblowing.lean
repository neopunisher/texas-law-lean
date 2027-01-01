import TxLaw.Rules.Core

/-!
# Suing Texas government: contract claims and the Whistleblower Act

Local Government Code §§ 271.151–271.160 (the waiver of immunity for contract
claims against local governmental entities) and Government Code
§§ 554.001–554.010 (the ban on retaliation for reporting a violation of law),
from the official text as downloaded (current through the 89th Legislature,
2025). `Contracts` is chapter 271; `Whistleblower` is chapter 554.

**Modelled, chapter 271.** The three definitions (§ 271.151(1)–(3)), the waiver
(§ 271.152), what may and may not be awarded (§ 271.153(a)–(c)), contractual
procedures (§ 271.154), other defenses (§ 271.155), federal court and torts
(§§ 271.156, 271.157), no grant of immunity (§ 271.158) and joint enterprise
(§ 271.160).

**Modelled, chapter 554.** The definitions (§ 554.001(1)–(5)), the ban and the
"appropriate law enforcement authority" (§ 554.002), relief and the caps
(§ 554.003), the right to sue and the waiver (§ 554.0035), the 90-day
presumption and the employer's affirmative defense (§ 554.004), the deadlines and the grievance step
(§§ 554.005, 554.006), venue (§ 554.007), the supervisor's civil penalty
(§ 554.008), the posted sign (§ 554.009) and the state audit (§ 554.010).
Deadlines move past a weekend or legal holiday under Gov't Code § 311.014(b).

Among the courts' answers recorded as rulings in `CaseLaw`: the limits of
§ 271.153 are part of the waiver and delay damages need not be in the contract
(*Zachry*, Tex. 2014); "good faith" has a subjective and an objective part
(*City of Donna v. Ramirez*, applying *Wichita County v. Hart*); a public
employee whose retaliation claim is covered by Labor Code ch. 21 has no claim
under chapter 554 for it (*City of Waco v. Lopez*, Tex. 2008), which the words
of chapter 554 do not show; the employee must prove cause (*Zimlich*), and it
is but-for cause (*Hinds*); a rebutted presumption counts for nothing further
(*Levingston*); the grievance need not be finished before suit, but the
authority must have its 60 days (*Barrett*); and an element of § 554.002(a)
that the entity puts in issue with evidence on a plea to the jurisdiction must
raise a fact issue for the suit to go on (*Canutillo ISD v. Farran*, with
*Lueck*).

The courts are also followed, with no ruling recorded, on the authority
reported to: one that in fact has the power § 554.002(b) names qualifies,
whatever the employee believed about it (*Needham*, *Okoli*; the part about
belief is a choice).

**Not modelled.** Counties' separate contract waiver (Local Gov't Code
§ 262.007) and the State's contract claims (Gov't Code ch. 2260); how the 2005
act that added §§ 271.151–271.160 applies to contracts executed before
September 1, 2005 (it reaches them only where immunity had not already been
waived), which is session law and not in the code; the older texts of
§ 271.151 (amended 2013) and § 271.153 (amended 2009, 2011 and 2013); whether a
claim is a breach, whether the contract states its "essential terms", what are
"goods or services", and who may sue on a contract (findings, or not asked by
the text); immunity lost apart from the subchapter (for example for a
proprietary function); interest rates (Gov't Code ch. 2251); that statutory
prerequisites to suit are jurisdictional (Gov't Code § 311.034), which makes a
missed step in §§ 554.005–554.006 fatal to jurisdiction but changes no date
here; how a court weighs the evidence on a plea to the jurisdiction (whether it
raises a fact issue is a finding, `Challenge.raisesFactIssue`); whether the
report was a but-for cause (a finding, `employeeProved`); and the contents of
the attorney general's sign. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LG.ContractImmunityAndWhistleblowing

/-- The day a deadline falls on after Gov't Code § 311.014(b): "If the last day
of any period is a Saturday, Sunday, or legal holiday, the period is extended
to include the next day that is not a Saturday, Sunday, or legal holiday."
Which days are legal holidays is the caller's. -/
def rolled (holiday : Holidays) (d : Day) : Day := d.rollPast (fun x => isWeekend x || holiday x)

theorem le_rolled (holiday : Holidays) (d : Day) : d ≤ rolled holiday d := Day.le_rollPast _ _ _

namespace Contracts

/-! ## 1. § 271.151: definitions -/

/-- Where a claim is brought. -/
inductive Forum where
  /-- "county or state court" -/
  | countyOrStateCourt
  /-- "an authorized arbitration proceeding" -/
  | authorizedArbitration
  | unauthorizedArbitration
  | federalCourt
  | administrativeAgency
  deriving DecidableEq, Repr

/-- § 271.151(1): "'Adjudication' of a claim means the bringing of a civil suit
and prosecution to final judgment in county or state court and includes the
bringing of an authorized arbitration proceeding and prosecution to final
resolution in accordance with any mandatory procedures established in the
contract". The forums that count. -/
def def151_1 : Forum → Bool
  | .countyOrStateCourt | .authorizedArbitration => true
  | _ => false

/-- A body said to be a "local governmental entity". -/
inductive EntityKind where
  | county
  | municipality
  | publicSchoolDistrict
  | juniorCollegeDistrict
  /-- "special-purpose district or authority", river authorities included. -/
  | specialPurposeDistrict
  | otherPoliticalSubdivision
  /-- A "unit of state government", Gov't Code § 2260.001(4). -/
  | unitOfStateGovernment
  | privateBody
  deriving DecidableEq, Repr

/-- § 271.151(3): "a political subdivision of this state, other than a county or
a unit of state government, as that term is defined by Section 2260.001,
Government Code". The list after "including a" is examples. -/
def def151_3 : EntityKind → Bool
  | .municipality | .publicSchoolDistrict | .juniorCollegeDistrict
  | .specialPurposeDistrict | .otherPoliticalSubdivision => true
  | .county | .unitOfStateGovernment | .privateBody => false

/-- What § 271.151(2) asks of a contract. -/
structure Contract where
  written : Bool := true
  /-- (A): "stating the essential terms of the agreement" -/
  statesEssentialTerms : Bool := false
  /-- (A): "for providing goods or services to the local governmental entity" -/
  goodsOrServicesToEntity : Bool := false
  /-- (A): "properly executed on behalf of the local governmental entity" -/
  properlyExecuted : Bool := false
  /-- (B): acre-feet of reclaimed water whose "sale or delivery" the contract is
  about, a right of first refusal included; `none` if it is about none. -/
  reclaimedWaterAcreFeet : Option Nat := none
  /-- (B): the sale or delivery is "by a local governmental entity" -/
  waterByLocalEntity : Bool := false
  /-- (B): "intended for industrial use" -/
  industrialUse : Bool := false
  deriving DecidableEq, Repr

/-- § 271.151(2)(A). -/
def def151_2A (c : Contract) : Bool :=
  c.written && c.statesEssentialTerms && c.goodsOrServicesToEntity && c.properlyExecuted

/-- § 271.151(2)(B): "a written contract, including a right of first refusal,
regarding the sale or delivery of not less than 1,000 acre-feet of reclaimed
water by a local governmental entity intended for industrial use." -/
def def151_2B (c : Contract) : Bool :=
  c.written && c.reclaimedWaterAcreFeet.any (1000 ≤ ·) && c.waterByLocalEntity && c.industrialUse

/-- § 271.151(2): "Contract subject to this subchapter" means (A) or (B). -/
def def151_2 (c : Contract) : Bool := def151_2A c || def151_2B c

/-! ## 2. § 271.153: what may be awarded -/

/-- What a claimant asks for. -/
inductive ItemKind where
  /-- (a)(1): "the balance due and owed by the local governmental entity under
  the contract as it may have been amended". Direct damages for breach are part
  of it whether or not the contract states them (`CaseLaw.delayNotInContract_ruling`
  and *Zachry* at 111). -/
  | balanceDue
  /-- (a)(1): "compensation for the increased cost to perform the work as a
  direct result of owner-caused delays or acceleration". `ownerCaused` is both
  that the delay or acceleration was the owner's and that the cost directly
  results. -/
  | delayOrAccelerationCost (ownerCaused : Bool)
  /-- (a)(2): "change orders or additional work the contractor is directed to
  perform by a local governmental entity in connection with the contract". -/
  | changeOrderOrAddedWork (directedByEntity inConnection : Bool)
  /-- (a)(3): "reasonable and necessary attorney's fees that are equitable and just" -/
  | attorneysFees (reasonableAndNecessary equitableAndJust : Bool)
  /-- (a)(4): "interest as allowed by law, including interest as calculated
  under Chapter 2251, Government Code" -/
  | interest (allowedByLaw : Bool)
  /-- (b)(1): other consequential damages, such as lost profits on work never done. -/
  | consequential
  /-- (b)(2) -/
  | exemplary
  /-- (b)(3): "unabsorbed home office overhead" -/
  | homeOfficeOverhead
  /-- Other actual damages that none of (a)(1)–(4) names. -/
  | otherActual
  /-- (c) -/
  | specificPerformance
  /-- (c) -/
  | injunctiveRelief
  deriving DecidableEq, Repr

structure Item where
  kind : ItemKind
  /-- The money asked for; `0` for relief that is not money. -/
  amount : Cents := 0
  deriving DecidableEq, Repr

/-- § 271.153(a): the total "is limited to the following" (1)–(4). -/
def s153a : ItemKind → Bool
  | .balanceDue => true
  | .delayOrAccelerationCost ownerCaused => ownerCaused
  | .changeOrderOrAddedWork directed inConnection => directed && inConnection
  | .attorneysFees reasonable just => reasonable && just
  | .interest allowed => allowed
  | _ => false

/-- § 271.153(b): what damages "may not include": "(1) consequential damages,
except as expressly allowed under Subsection (a)(1); (2) exemplary damages; or
(3) damages for unabsorbed home office overhead." Delay cost that is not
owner-caused is consequential and not within the exception. -/
def s153b : ItemKind → Bool
  | .consequential | .exemplary | .homeOfficeOverhead => true
  | .delayOrAccelerationCost ownerCaused => !ownerCaused
  | _ => false

/-- § 271.153(c): "Actual damages, specific performance, or injunctive relief
may be granted in an adjudication ... for breach of a contract described by
Section 271.151(2)(B)." -/
def s153c (c : Contract) : ItemKind → Bool
  | .otherActual | .specificPerformance | .injunctiveRelief => def151_2B c
  | _ => false

/-- May this item be awarded for breach of contract `c`: (a) "Except as
provided by Subsection (c)", and never what (b) excludes.

**A choice:** (b) also governs a reclaimed-water contract, so (c)'s "actual
damages" do not bring consequential damages back
(`CaseLaw.waterExclusions`).

**A choice:** (c) names specific performance and injunctive relief only for
reclaimed water, so no other contract gets them
(`CaseLaw.nonMoneyReliefForGoods`). -/
def recoverable (c : Contract) (k : ItemKind) : Bool := (s153a k || s153c c k) && !s153b k

/-- The other reading of (c): "actual damages" for reclaimed water are whatever
the common law calls actual, consequential damages included. -/
def recoverableActualRead (c : Contract) (k : ItemKind) : Bool :=
  recoverable c k || (def151_2B c && k == .consequential)

/-- § 271.153(a): "the total amount of money awarded". -/
def award (c : Contract) (items : List Item) : Cents :=
  ((items.filter fun i => recoverable c i.kind).map (·.amount)).sum

/-! ## 3. § 271.152 and §§ 271.154–271.160 -/

/-- The cause of action pleaded. -/
inductive CauseKind where
  | breachOfThisContract
  | negligentTort
  | intentionalTort
  | other
  deriving DecidableEq, Repr

structure Claim where
  entity : EntityKind
  /-- "authorized by statute or the constitution to enter into a contract" -/
  authorizedToContract : Bool := true
  /-- The entity "enters into" the contract. -/
  entityEnteredIt : Bool := true
  contract : Contract
  cause : CauseKind := .breachOfThisContract
  forum : Forum := .countyOrStateCourt
  items : List Item
  deriving DecidableEq, Repr

/-- § 271.157: "This subchapter does not waive sovereign immunity to suit for a
cause of action for a negligent or intentional tort." -/
def s157 (k : CauseKind) : Bool := k == .negligentTort || k == .intentionalTort

/-- § 271.156: "This subchapter does not waive sovereign immunity to suit in
federal court." -/
def s156 (f : Forum) : Bool := f == .federalCourt

/-- § 271.152: "A local governmental entity that is authorized by statute or the
constitution to enter into a contract and that enters into a contract subject
to this subchapter waives sovereign immunity to suit for the purpose of
adjudicating a claim for breach of the contract, subject to the terms and
conditions of this subchapter."

The last words make § 271.153 part of the waiver: in the court's words, it does
not waive immunity "from suit on a claim for damages not recoverable under
Section 271.153" (`CaseLaw.limitsAreJurisdictional_ruling`). The waiver is
therefore asked item by item: is immunity from suit waived as to this thing
asked for on this claim? Whether the claimant will win is not asked. -/
def s152Item (c : Claim) (i : Item) : Bool :=
  def151_3 c.entity && c.authorizedToContract && c.entityEnteredIt && def151_2 c.contract &&
    c.cause == .breachOfThisContract && !s157 c.cause && def151_1 c.forum && !s156 c.forum &&
    recoverable c.contract i.kind

/-- § 271.152 for the pleading as a whole: is immunity waived as to *some* part
of it? `true` does not say that every item is within the waiver; for that, ask
`s152Item`. -/
def s152 (c : Claim) : Bool := c.items.any (s152Item c)

/-- Where a procedure comes from. -/
inductive ProcedureSource where
  /-- "stated in the contract" -/
  | statedInContract
  /-- "established by the local governmental entity and expressly incorporated
  into the contract" -/
  | entityExpresslyIncorporated
  /-- the same, "or incorporated by reference" -/
  | entityByReference
  /-- Established by the entity but not brought into the contract either way. -/
  | notIncorporated
  deriving DecidableEq, Repr

structure Procedure where
  source : ProcedureSource
  /-- It conflicts "with the terms of this subchapter". -/
  conflicts : Bool := false
  deriving DecidableEq, Repr

/-- § 271.154: "Adjudication procedures, including requirements for serving
notices or engaging in alternative dispute resolution proceedings before
bringing a suit or an arbitration proceeding ... are enforceable except to the
extent those procedures conflict with the terms of this subchapter." -/
def s154 (p : Procedure) : Bool := p.source != .notIncorporated && !p.conflicts

/-- A defense or limitation a party might raise. -/
inductive Defense where
  /-- "a bar against suit based on sovereign immunity" -/
  | immunityFromSuit
  | otherDefenseOrDamagesLimitation
  deriving DecidableEq, Repr

/-- § 271.155: "This subchapter does not waive a defense or a limitation on
damages available to a party to a contract, other than a bar against suit based
on sovereign immunity." Is the defense still there? -/
def s155 (d : Defense) : Bool := d != .immunityFromSuit

/-- § 271.158: "Nothing in this subchapter shall constitute a grant of immunity
to suit to a local governmental entity." So an entity is immune as to an item of
this claim only if it would be without the subchapter and § 271.152 does not
waive it. -/
def s158 (immuneWithoutSubchapter : Bool) (c : Claim) (i : Item) : Bool :=
  immuneWithoutSubchapter && !s152Item c i

/-- § 271.160: "A contract entered into by a local government entity is not a
joint enterprise for liability purposes." -/
def s160 (_ : Contract) : Bool := false

/-! ## 4. Worked examples -/

/-- A signed paving contract. -/
def paving : Contract :=
  { statesEssentialTerms := true, goodsOrServicesToEntity := true, properlyExecuted := true }

/-- A contract to deliver reclaimed water to a plant. -/
def water : Contract :=
  { reclaimedWaterAcreFeet := some 1000, waterByLocalEntity := true, industrialUse := true }

#guard def151_1 .countyOrStateCourt && def151_1 .authorizedArbitration && !def151_1 .federalCourt
#guard def151_3 .municipality && def151_3 .juniorCollegeDistrict && !def151_3 .county &&
  !def151_3 .unitOfStateGovernment
#guard def151_2A paving && !def151_2A { paving with properlyExecuted := false }
#guard def151_2B water && !def151_2B { water with reclaimedWaterAcreFeet := some 999 } &&
  !def151_2B { water with industrialUse := false }
#guard def151_2 paving && def151_2 water && !def151_2 {}
#guard s153a .balanceDue && s153a (.attorneysFees true true) && !s153a (.attorneysFees true false) &&
  !s153a (.changeOrderOrAddedWork false true) && !s153a .otherActual
#guard s153b .exemplary && s153b (.delayOrAccelerationCost false) &&
  !s153b (.delayOrAccelerationCost true)
#guard s153c water .specificPerformance && !s153c paving .specificPerformance &&
  !s153c water .exemplary
#guard recoverable paving (.delayOrAccelerationCost true) && !recoverable water .consequential &&
  recoverableActualRead water .consequential
/-- $10,000 unpaid, $2,000 owner-caused delay, $50,000 lost profits: $12,000. -/
def pavingItems : List Item :=
  [⟨.balanceDue, 10_000_00⟩, ⟨.delayOrAccelerationCost true, 2_000_00⟩, ⟨.consequential, 50_000_00⟩]

#guard award paving pavingItems == 12_000_00

def cityClaim : Claim := { entity := .municipality, contract := paving, items := pavingItems }

#guard s152 cityClaim
/-- The same pleading: the balance due is within the waiver, the lost profits
are not. -/
example : s152Item cityClaim ⟨.balanceDue, 10_000_00⟩ = true ∧
    s152Item cityClaim ⟨.consequential, 50_000_00⟩ = false := by decide
#guard !s152 { cityClaim with entity := .county }
#guard !s152 { cityClaim with forum := .federalCourt }
/-- *Tooke v. City of Mexia*: only lost profits claimed, so no waiver. -/
def lostProfitsOnly : Claim := { cityClaim with items := [⟨.consequential, 50_000_00⟩] }

#guard !s152 lostProfitsOnly
#guard s154 ⟨.statedInContract, false⟩ && !s154 ⟨.notIncorporated, false⟩ &&
  !s154 ⟨.entityByReference, true⟩
#guard !s155 .immunityFromSuit && s155 .otherDefenseOrDamagesLimitation
#guard !s156 .countyOrStateCourt && s156 .federalCourt && s157 .negligentTort &&
  !s157 .breachOfThisContract
#guard !s158 true cityClaim ⟨.balanceDue, 10_000_00⟩ &&
  s158 true cityClaim ⟨.consequential, 50_000_00⟩ &&
  !s158 false cityClaim ⟨.consequential, 50_000_00⟩
#guard !s160 paving

/-! ## 5. Statements and proofs -/

/-- **A county is never within this waiver.** -/
theorem county_outside (c : Claim) (h : c.entity = .county) : s152 c = false := by
  simp [s152, s152Item, def151_3, h]

/-- **No tort claim comes in.** -/
theorem no_tort (c : Claim) (h : s157 c.cause = true) : s152 c = false := by
  simp [s152, s152Item, h]

/-- **No waiver in federal court**, by § 271.156 and by § 271.151(1). -/
theorem no_federal (c : Claim) (h : c.forum = .federalCourt) : s152 c = false := by
  simp [s152, s152Item, s156, h]

/-- **A claim made only of things § 271.153 does not allow is not waived.** -/
theorem nothing_recoverable_no_waiver (c : Claim)
    (h : ∀ i ∈ c.items, recoverable c.contract i.kind = false) : s152 c = false := by
  unfold s152
  rw [List.any_eq_false]
  intro i hi
  simp [s152Item, h i hi]

/-- **Nothing § 271.153 excludes is within the waiver**, whatever else the same
pleading asks for. -/
theorem unrecoverable_item_not_waived (c : Claim) (i : Item)
    (h : recoverable c.contract i.kind = false) : s152Item c i = false := by
  simp [s152Item, h]

/-- **Exemplary damages and home office overhead are never awarded**, on either
kind of contract; nor, as computed, consequential damages. -/
theorem excluded_never (c : Contract) :
    recoverable c .exemplary = false ∧ recoverable c .homeOfficeOverhead = false ∧
      recoverable c .consequential = false := by
  simp [recoverable, s153b]

/-- **The award never exceeds what was asked.** -/
theorem award_le_claimed (c : Contract) (items : List Item) :
    award c items ≤ (items.map (·.amount)).sum := by
  unfold award
  induction items with
  | nil => exact Nat.le_refl _
  | cons i is ih =>
    simp only [List.filter_cons, List.map_cons, List.sum_cons]
    split
    · simp only [List.map_cons, List.sum_cons]
      exact Nat.add_le_add_left ih _
    · exact Nat.le_trans ih (Nat.le_add_left _ _)

/-- **(A) asks for essential terms and proper execution; (B), as written, asks
for neither.** -/
theorem water_needs_no_execution :
    def151_2 water = true ∧ water.statesEssentialTerms = false ∧ water.properlyExecuted = false := by
  decide

/-- **Two answers for consequential damages on a reclaimed-water contract**: (b)
bars them in a suit "arising under a contract subject to this subchapter", and
(c) allows "actual damages". -/
theorem water_two_answers :
    recoverable water .consequential ≠ recoverableActualRead water .consequential := by decide

/-- **The subchapter never creates immunity.** -/
theorem never_grants (c : Claim) (i : Item) : s158 false c i = false := rfl

end Contracts

namespace Whistleblower

/-! ## 6. § 554.001: definitions -/

/-- What the reported conduct is said to break. -/
inductive LawSource where
  /-- (1)(A): "a state or federal statute" -/
  | stateStatute
  | federalStatute
  /-- (1)(B): "an ordinance of a local governmental entity" -/
  | localOrdinance
  /-- (1)(C): "a rule adopted under a statute or ordinance" -/
  | ruleUnderStatuteOrOrdinance
  | constitution
  /-- An internal policy not adopted under a statute or ordinance. -/
  | internalPolicy
  | commonLaw
  deriving DecidableEq, Repr

/-- § 554.001(1): "'Law' means:" (A)–(C). "Means", so the list is complete. -/
def def001_1 : LawSource → Bool
  | .stateStatute | .federalStatute | .localOrdinance | .ruleUnderStatuteOrOrdinance => true
  | .constitution | .internalPolicy | .commonLaw => false

inductive Employer where
  | county
  | municipality
  | publicSchoolDistrict
  | specialPurposeDistrict
  | otherPoliticalSubdivision
  /-- (5)(A): an agency in the executive branch "created under the
  constitution or a statute of the state, including an institution of higher
  education" -/
  | executiveBranchAgency
  /-- (5)(B): "the legislature or a legislative agency" -/
  | legislativeBody
  /-- (5)(C): the Supreme Court, the Court of Criminal Appeals, a court of
  appeals, a state judicial agency or the State Bar. -/
  | listedCourtJudicialAgencyOrBar
  | federalBody
  | privateEmployer
  deriving DecidableEq, Repr

/-- § 554.001(2): "a political subdivision of the state, including a: (A)
county; (B) municipality; (C) public school district; or (D) special-purpose
district or authority." -/
def def001_2 : Employer → Bool
  | .county | .municipality | .publicSchoolDistrict | .specialPurposeDistrict
  | .otherPoliticalSubdivision => true
  | _ => false

/-- § 554.001(5): "State governmental entity". -/
def def001_5 : Employer → Bool
  | .executiveBranchAgency | .legislativeBody | .listedCourtJudicialAgencyOrBar => true
  | _ => false

/-- "A state or local governmental entity". -/
def governmental (e : Employer) : Bool := def001_2 e || def001_5 e

/-- What an action affects, as § 554.001(3) lists it. -/
inductive Affects where
  | compensation | promotion | demotion | transfer | workAssignment | performanceEvaluation
  | somethingElse
  deriving DecidableEq, Repr

/-- § 554.001(3): "'Personnel action' means an action that affects a public
employee's compensation, promotion, demotion, transfer, work assignment, or
performance evaluation." -/
def def001_3 (a : Affects) : Bool := a != .somethingElse

inductive Role where
  | employee
  | appointedOfficer
  | electedOfficer
  | independentContractor
  deriving DecidableEq, Repr

structure Worker where
  role : Role := .employee
  /-- "who is paid to perform services" -/
  paid : Bool := true
  employer : Employer
  deriving DecidableEq, Repr

/-- § 554.001(4): "an employee or appointed officer other than an independent
contractor who is paid to perform services for a state or local governmental
entity." -/
def def001_4 (w : Worker) : Bool :=
  (w.role == .employee || w.role == .appointedOfficer) && w.paid && governmental w.employer

/-! ## 7. § 554.002: the ban -/

/-- Whose violation was reported. -/
inductive Violator where
  /-- "by the employing governmental entity" -/
  | employingEntity
  /-- "or another public employee" -/
  | anotherPublicEmployee
  | onlyTheReporter
  | otherPersonOrBody
  deriving DecidableEq, Repr

/-- What the authority reported to is "a part of". -/
inductive PartOf where
  /-- "a state or local governmental entity" -/
  | stateOrLocalEntity
  /-- "or of the federal government" -/
  | federalGovernment
  | neither
  deriving DecidableEq, Repr

structure Authority where
  partOf : PartOf
  /-- (b)(1): the employee believes it is authorized to "regulate under or
  enforce the law alleged to be violated in the report". -/
  believedToRegulateOrEnforce : Bool := false
  /-- (b)(2): the employee believes it is authorized to "investigate or
  prosecute a violation of criminal law". -/
  believedToInvestigateCrime : Bool := false
  /-- The employee holds that belief "in good faith" (a finding): the employee
  in fact believed it, and the belief was reasonable in light of the employee's
  training and experience (*Needham* at 320–21). -/
  beliefInGoodFaith : Bool := true
  /-- The authority in fact has the power of (b)(1), as to the law reported, or
  of (b)(2) (a finding). Power only to see that the entity itself complies, or to
  pass the report on to someone who has the power, is not it (*Okoli*,
  *Farran*). -/
  authorizedInFact : Bool := false
  deriving DecidableEq, Repr

/-- § 554.002(b): "a report is made to an appropriate law enforcement authority
if the authority is a part of a state or local governmental entity or of the
federal government that the employee in good faith believes is authorized to:
(1) regulate under or enforce the law alleged to be violated in the report; or
(2) investigate or prosecute a violation of criminal law."

The quoted words ask what the employee believes. The courts give two routes: the
plaintiff "must prove that the report was made to an appropriate law-enforcement
authority, or that the employee had a good-faith belief that it was" (*Tex.
Dep't of Human Servs. v. Okoli*, 440 S.W.3d 611, 617, following *Tex. Dep't of
Transp. v. Needham*, 82 S.W.3d 314, 320, which asked first whether the recipient
had the power and then whether the employee in good faith believed it did). So
an authority that has the power qualifies, and one that lacks it qualifies on a
good-faith belief. Either way it is "a part of" government.

**A choice:** actual authority needs no belief, and a report that meets neither
route does not qualify (`CaseLaw.otherAppropriateAuthority`). -/
def s002b (a : Authority) : Bool :=
  a.partOf != .neither &&
    (a.authorizedInFact ||
      (a.beliefInGoodFaith && (a.believedToRegulateOrEnforce || a.believedToInvestigateCrime)))

structure Report where
  /-- The employee believed the conduct reported was a violation of law. -/
  believedViolation : Bool := true
  /-- That belief was reasonable in light of the employee's training and
  experience (the court's test, not the statute's words). -/
  beliefReasonable : Bool := true
  /-- The law that prohibits the conduct reported. No actual violation need be
  shown, but **a choice:** some "law" must prohibit what was reported
  (`CaseLaw.policyTakenForLaw`). -/
  law : LawSource
  violator : Violator
  to_ : Authority
  deriving DecidableEq, Repr

/-- "in good faith": (1) the employee believed it and (2) the belief was
reasonable for someone with that training and experience
(`CaseLaw.goodFaithMeaning_ruling`). -/
def goodFaith (r : Report) : Bool := r.believedViolation && r.beliefReasonable

/-- A report § 554.002(a) protects: "in good faith reports a violation of law by
the employing governmental entity or another public employee to an appropriate
law enforcement authority." -/
def protectedReport (r : Report) : Bool :=
  goodFaith r && def001_1 r.law &&
    (r.violator == .employingEntity || r.violator == .anotherPublicEmployee) && s002b r.to_

/-- What the employer did. -/
inductive Action where
  | suspension
  | termination
  /-- "other adverse personnel action": what it affects, and whether it is
  adverse (a finding). -/
  | other (affects : Affects) (adverse : Bool)
  deriving DecidableEq, Repr

/-- "suspend or terminate the employment of, or take other adverse personnel
action against". -/
def reached : Action → Bool
  | .suspension | .termination => true
  | .other affects adverse => def001_3 affects && adverse

/-- § 554.002(a): the ban, apart from why the action was taken: "A state or
local governmental entity may not suspend or terminate the employment of, or
take other adverse personnel action against, a public employee who in good
faith reports ..." -/
def s002a (w : Worker) (r : Report) (a : Action) : Bool :=
  def001_4 w && protectedReport r && reached a

/-! ## 8. § 554.004: cause, presumption and defense -/

/-- § 554.004(a): the action "occurs not later than the 90th day after the date
on which the employee reports a violation of law".

**A choice:** § 311.014(b) moves a 90th day on a weekend or holiday to the next
working day (`CaseLaw.presumptionWindowRolls`).

**A choice:** an action taken before the report is not presumed to be because
of it, though it is also "not later than the 90th day after" it
(`CaseLaw.actionBeforeReport`). -/
def presumed (holiday : Holidays) (reported acted : Day) : Bool :=
  decide (reported ≤ acted) && decide (acted ≤ rolled holiday (reported.plus 90))

/-- The evidence on why the action was taken. -/
structure Cause where
  reported : Day
  acted : Day
  /-- The employer has rebutted the presumption. -/
  rebutted : Bool := false
  /-- The employee has proved the action was "because the employee made the
  report" (the burden of § 554.004(a)); the courts ask for but-for cause
  (`CaseLaw.causationStandard`). -/
  employeeProved : Bool := false
  /-- § 554.004(b): the employer proves it "would have taken the action ...
  based solely on information, observation, or evidence that is not related to
  the fact that the employee made a report". -/
  sameActionAnyway : Bool := false
  deriving DecidableEq, Repr

/-- § 554.004(a): is the action taken to be because of the report? The employee
"has the burden of proof", except that within the 90 days it is "presumed,
subject to rebuttal". **A choice:** once rebutted, the ordinary burden applies
(`employeeProved`; `CaseLaw.burdenAfterRebuttal`). The standard of "because" is
not in the text (`CaseLaw.causationStandard`). -/
def s004a (holiday : Holidays) (c : Cause) : Bool :=
  (presumed holiday c.reported c.acted && !c.rebutted) || c.employeeProved

/-- § 554.004(b): "It is an affirmative defense". -/
def s004b (c : Cause) : Bool := c.sameActionAnyway

/-- The elements of § 554.002(a) that a court may examine as jurisdictional facts
"when it is necessary to resolve whether a plaintiff has alleged a violation"
(*State v. Lueck*, 290 S.W.3d 876, 881, as quoted in *City of Donna v.
Ramirez*). -/
inductive Element where
  | goodFaithReportOfViolation
  | appropriateAuthority
  | adverseAction
  | cause
  deriving DecidableEq, Repr

/-- An element that the entity has put in issue with evidence on a plea to the
jurisdiction. -/
structure Challenge where
  element : Element
  /-- The evidence, the employee's included, raises a fact issue on the element
  (a finding, made much as on summary judgment). -/
  raisesFactIssue : Bool
  deriving DecidableEq, Repr

structure Case where
  worker : Worker
  report : Report
  action : Action
  cause : Cause
  /-- The retaliation is for activity protected under Labor Code ch. 21
  (§ 21.055: opposing a discriminatory practice, a charge, a complaint, an
  investigation), so that chapter gives a remedy. -/
  coveredByCHRA : Bool := false
  /-- What the entity has challenged with evidence on a plea to the
  jurisdiction; `[]` when the allegation stands unchallenged. -/
  plea : List Challenge := []
  deriving DecidableEq, Repr

/-- A violation the employee can sue on: the ban, because of the report
(**a choice:** § 554.002(a) says "who ... reports", and § 554.004(a) shows that
the reason matters; `CaseLaw.violationNeedsCause`), without the defense, and
not a claim Labor Code ch. 21 takes (`CaseLaw.chraExclusive_ruling`). -/
def violation (holiday : Holidays) (c : Case) : Bool :=
  s002a c.worker c.report c.action && s004a holiday c.cause && !s004b c.cause && !c.coveredByCHRA

/-! ## 9. §§ 554.003 and 554.0035: relief and waiver -/

inductive Relief where
  | injunction
  | actualDamages
  | courtCosts
  | attorneyFees
  | reinstatement
  | lostWages
  | benefitsAndSeniority
  /-- Named nowhere in chapter 554. -/
  | exemplaryDamages
  deriving DecidableEq, Repr

/-- § 554.003(a): "(1) injunctive relief; (2) actual damages; (3) court costs;
and (4) reasonable attorney fees." -/
def s003a : Relief → Bool
  | .injunction | .actualDamages | .courtCosts | .attorneyFees => true
  | _ => false

/-- § 554.003(b): added for an employee "whose employment is suspended or
terminated": reinstatement, wages lost during the suspension or termination,
and fringe benefits and seniority rights. -/
def s003b (a : Action) (r : Relief) : Bool :=
  (a == .suspension || a == .termination) &&
    (r == .reinstatement || r == .lostWages || r == .benefitsAndSeniority)

/-- What a court may give in this case. -/
def available (holiday : Holidays) (c : Case) (r : Relief) : Bool :=
  violation holiday c && (s003a r || s003b c.action r)

/-- Does every element the entity has challenged with evidence raise a fact
issue? `true` when nothing is challenged. -/
def survivesPlea (c : Case) : Bool := c.plea.all (·.raisesFactIssue)

/-- § 554.0035, first sentence: "A public employee who alleges a violation of
this chapter may sue the employing state or local governmental entity for the
relief provided by this chapter." An unchallenged allegation is enough, and proof
of the violation is not asked. But when the entity puts an element of
§ 554.002(a) in issue with evidence on a plea to the jurisdiction, the suit goes
on only if the evidence raises a fact issue on it (`survivesPlea`; *Canutillo
ISD v. Farran*, 409 S.W.3d 653, on the appropriate authority and on cause).
**A choice:** the entity's proof of the § 554.004(b) defense does not enter
(`CaseLaw.allegationSuffices`). `againstEmployer`: the defendant is the
employing entity. A claim Labor Code ch. 21 takes is not brought under this
chapter (`CaseLaw.chraExclusive_ruling`). -/
def s0035Suit (c : Case) (allegesViolation againstEmployer : Bool) (r : Relief) : Bool :=
  def001_4 c.worker && allegesViolation && againstEmployer && !c.coveredByCHRA &&
    survivesPlea c && (s003a r || s003b c.action r)

/-- § 554.0035, second sentence: "Sovereign immunity is waived and abolished to
the extent of liability for the relief allowed under this chapter for a violation
of this chapter." This answers immunity from liability: it is waived for relief
`r` exactly when there is liability for it. Who may bring the suit is
`s0035Suit`. -/
def s0035 (holiday : Holidays) (c : Case) (r : Relief) : Bool := available holiday c r

/-- The employer's headcount in each calendar week of the two years § 554.003(c)
looks at. -/
structure Headcounts where
  /-- "the calendar year in which the suit is filed" -/
  filingYear : List Nat := []
  /-- "or in the preceding year" -/
  precedingYear : List Nat := []
  deriving Repr

/-- "in each of 20 or more calendar weeks in the calendar year in which the suit
is filed or in the preceding year". **A choice:** the 20 weeks are counted
within one year, not added across the two (`CaseLaw.weeksAcrossYears`). -/
def twentyWeeks (size : Nat → Bool) (h : Headcounts) : Bool :=
  20 ≤ h.filingYear.countP size || 20 ≤ h.precedingYear.countP size

/-- (c)(1): "fewer than 101 employees" -/
def size1 (n : Nat) : Bool := n < 101
/-- (c)(2): "more than 100 and fewer than 201" -/
def size2 (n : Nat) : Bool := 100 < n && n < 201
/-- (c)(3): "more than 200 and fewer than 501" -/
def size3 (n : Nat) : Bool := 200 < n && n < 501
/-- (c)(4): "more than 500" -/
def size4 (n : Nat) : Bool := 500 < n

/-- (c)(1): $50,000, if the subdivision applies. -/
def s003c1 (h : Headcounts) : Option Cents := if twentyWeeks size1 h then some 50_000_00 else none
/-- (c)(2): $100,000. -/
def s003c2 (h : Headcounts) : Option Cents := if twentyWeeks size2 h then some 100_000_00 else none
/-- (c)(3): $200,000. -/
def s003c3 (h : Headcounts) : Option Cents := if twentyWeeks size3 h then some 200_000_00 else none
/-- (c)(4): $250,000. -/
def s003c4 (h : Headcounts) : Option Cents := if twentyWeeks size4 h then some 250_000_00 else none

/-- § 554.003(d): "If more than one subdivision of Subsection (c) applies ...
the applicable provision that provides the highest damage award." `none` when
no subdivision applies: the text then states no limit
(`CaseLaw.noSizeApplies`). -/
def s003d (h : Headcounts) : Option Cents :=
  if twentyWeeks size4 h then some 250_000_00
  else if twentyWeeks size3 h then some 200_000_00
  else if twentyWeeks size2 h then some 100_000_00
  else if twentyWeeks size1 h then some 50_000_00
  else none

/-- Compensatory damages, split as § 554.003(c) needs them. -/
structure Damages where
  /-- Losses already suffered in money, which (c) does not name. -/
  pastPecuniary : Cents := 0
  /-- "future pecuniary losses" -/
  futurePecuniary : Cents := 0
  /-- "emotional pain, suffering, inconvenience, mental anguish, loss of
  enjoyment of life, and other nonpecuniary losses" -/
  nonpecuniary : Cents := 0
  deriving DecidableEq, Repr

/-- The compensatory damages recoverable from the employing entity: the named
losses "in an amount that exceeds" the cap may not be recovered. -/
def recoverableDamages (h : Headcounts) (d : Damages) : Cents :=
  let named := d.futurePecuniary + d.nonpecuniary
  d.pastPecuniary + (match s003d h with | some cap => min named cap | none => named)

/-! ## 10. §§ 554.005 and 554.006: deadlines -/

/-- (2): the date the violation "was discovered by the employee through
reasonable diligence", from the day the employee in fact learned of it and the
day reasonable diligence would have disclosed it. **A choice:** the earlier of
the two, so a discovery delayed by want of diligence postpones nothing
(`CaseLaw.lateDiscovery`). -/
def discoveredThroughDiligence (learned diligenceWouldDisclose : Day) : Day :=
  if diligenceWouldDisclose < learned then diligenceWouldDisclose else learned

/-- "the date on which the alleged violation of this chapter: (1) occurred; or
(2) was discovered by the employee through reasonable diligence." `discovered`
is the date in (2) (`discoveredThroughDiligence`), not merely the day the
employee happened to learn of the violation. **A choice:** the later of (1) and
(2), discovery never coming before the act (`CaseLaw.accrualDate`). -/
def accrual (occurred : Day) (discovered : Option Day) : Day :=
  occurred.later (discovered.getD occurred)

/-- § 554.005: "must sue not later than the 90th day after" that date, "Except
as provided by Section 554.006". -/
def s005 (holiday : Holidays) (accrued : Day) : Day := rolled holiday (accrued.plus 90)

/-- § 554.006(a): "must initiate action under the grievance or appeal procedures
... before suing". `initiated = none` if the employee never did.

**A choice:** an employer with no such procedure leaves nothing to initiate
(`CaseLaw.noGrievanceProcedure`). Days are the unit, so the same day counts. -/
def s006a (procedureExists : Bool) (initiated : Option Day) (suit : Day) : Bool :=
  !procedureExists || initiated.any (· ≤ suit)

/-- § 554.006(b): the procedures must be invoked "not later than the 90th day
after" the same date. -/
def s006b (holiday : Holidays) (accrued initiated : Day) : Bool :=
  decide (initiated ≤ rolled holiday (accrued.plus 90))

/-- How the grievance stands. -/
inductive Outcome where
  /-- A final decision, which exhausts the procedures, rendered on this day. -/
  | decided (day : Day)
  /-- The employee ended the procedures on this day. -/
  | terminated (day : Day)
  | pending
  deriving DecidableEq, Repr

/-- "a final decision is not rendered before the 61st day after the date
procedures are initiated": the first day of (d) is that 61st day. -/
def late (initiated decided : Day) : Bool := decide (initiated.plus 61 ≤ decided)

/-- § 554.006(c): "Time used by the employee in acting under the grievance or
appeal procedures is excluded ... from the period established by Section
554.005." -/
def s006c (holiday : Holidays) (accrued initiated ended : Day) : Day :=
  rolled holiday (accrued.plus (90 + daysBetween initiated ended))

/-- § 554.006(d)(1): having exhausted the procedures after no decision before
the 61st day, sue "not later than the 30th day after the date those procedures
are exhausted". -/
def s006d1 (holiday : Holidays) (exhausted : Day) : Day := rolled holiday (exhausted.plus 30)

/-- § 554.006(d)(2): having terminated the procedures, sue "within the time
remaining under Section 554.005".

**A choice:** the time spent in the procedures is still excluded, so what
remains is what remained when they began (`CaseLaw.timeRemaining`). -/
def s006d2 (holiday : Holidays) (accrued initiated ended : Day) : Day :=
  s006c holiday accrued initiated ended

/-- The other reading of (d)(2): (c)'s "except as provided by Subsection (d)"
takes the exclusion away, and only the original 90 days can remain. -/
def s006d2NoExclusion (holiday : Holidays) (accrued : Day) : Day := s005 holiday accrued

/-- The last day to sue; `none` while the procedures are pending, when no date
has yet been fixed. A termination before the 61st day is counted by (c), which
under the reading taken for (d)(2) is the same count. -/
def lastDay (holiday : Holidays) (accrued initiated : Day) : Outcome → Option Day
  | .decided d =>
    some (if late initiated d then s006d1 holiday d else s006c holiday accrued initiated d)
  | .terminated d => some (s006d2 holiday accrued initiated d)
  | .pending => none

/-- Has the authority had, or can it still have, what *Barrett* says the section
requires: "60 days in which to render a final decision"? Not when the employee
ended the procedures before the 61st day. -/
def sixtyDaysAllowed (initiated : Day) : Outcome → Bool
  | .terminated d => late initiated d
  | .decided _ | .pending => true

/-- Is a suit on `suit` in time and not barred by § 554.006, the employer having
a procedure that was initiated on `initiated`?

**A choice:** a suit filed while the procedures are pending is not late, whether
before the 61st day or after it with neither election under (d) made: the text
bars a suit filed before they are initiated, and (c) excludes the time spent in
them (`CaseLaw.suitWhilePending`). Such a suit filed early is abated, which is
not computed. An employee who ends the procedures before the 61st day has not
given the authority its 60 days, and the suit fails (`sixtyDaysAllowed`). -/
def timely (holiday : Holidays) (accrued initiated : Day) (o : Outcome) (suit : Day) : Bool :=
  s006a true (some initiated) suit && s006b holiday accrued initiated &&
    sixtyDaysAllowed initiated o && (lastDay holiday accrued initiated o).all (suit ≤ ·)

/-! ## 11. §§ 554.007–554.010 -/

/-- § 554.007(a): a state employee may sue in "a district court of the county in
which the cause of action arises or in a district court of Travis County." -/
def s007a (arises county : String) : Bool := county == arises || county == "Travis"

/-- § 554.007(b): a local employee, in the county where it arises or "any county
in the same geographic area that has established with" that county a council of
governments or other regional commission. `sameCouncil` lists those counties. -/
def s007b (arises : String) (sameCouncil : List String) (county : String) : Bool :=
  county == arises || sameCouncil.contains county

/-- § 554.008(a): a supervisor who violates the chapter "is liable for a civil
penalty not to exceed $15,000." Is `p` a penalty a court may assess? -/
def s008a (supervisorViolated : Bool) (p : Cents) : Bool := supervisorViolated && p ≤ 15_000_00

inductive Collector where
  | attorneyGeneral
  | appropriateProsecutingAttorney
  | employee
  | other
  deriving DecidableEq, Repr

/-- § 554.008(b): "The attorney general or appropriate prosecuting attorney may
sue to collect". -/
def s008b (c : Collector) : Bool := c == .attorneyGeneral || c == .appropriateProsecutingAttorney

inductive Fund where
  | stateTreasury
  | employee
  | localTreasury
  deriving DecidableEq, Repr

/-- § 554.008(c): "shall be deposited in the state treasury." -/
def s008c (f : Fund) : Bool := f == .stateTreasury

inductive Payer where
  | supervisor
  | employingEntity
  deriving DecidableEq, Repr

/-- § 554.008(d): "shall be paid by the supervisor and may not be paid by the
employing governmental entity." -/
def s008d (p : Payer) : Bool := p == .supervisor

/-- Someone sued or pursued personally. -/
inductive Individual where
  | supervisor
  /-- (e)'s "other individual": a co-worker, say. -/
  | otherIndividual
  deriving DecidableEq, Repr

/-- § 554.008(e): "The personal liability of a supervisor or other individual
under this chapter is limited to the civil penalty that may be assessed under
this section." The most this individual can be made to pay, whatever is claimed.
A penalty may be assessed only on "A supervisor who in violation of this chapter"
suspends, terminates or takes an adverse personnel action (a), so for anyone else
the limit is nothing. `actedInViolation`: this individual took such an action in
violation of the chapter. -/
def s008e (who : Individual) (actedInViolation : Bool) (claimed : Cents) : Cents :=
  if who == .supervisor && actedInViolation then min claimed 15_000_00 else 0

/-- § 554.009(a)–(b): the entity informs employees "by posting a sign in a
prominent location in the workplace", of the design and content the attorney
general prescribes. -/
def s009 (signPosted prominent asPrescribed : Bool) : Bool := signPosted && prominent && asPrescribed

structure ConcludedSuit where
  againstStateEntity : Bool
  /-- "subject to audit under Section 321.013" -/
  entityAuditable : Bool
  /-- Required to be paid "under the terms of a settlement agreement or final
  judgment". -/
  requiredToPay : Cents
  deriving DecidableEq, Repr

/-- § 554.010(a): the attorney general "shall provide to the state auditor's
office a brief memorandum" when the entity must pay "$10,000 or more". -/
def s010a (s : ConcludedSuit) : Bool :=
  s.againstStateEntity && s.entityAuditable && 10_000_00 ≤ s.requiredToPay

/-- § 554.010(b): "Not later than the 90th day after the date on which the state
auditor's office receives the memorandum ..., the auditor may audit or
investigate". The last day. -/
def s010b (holiday : Holidays) (received : Day) : Day := rolled holiday (received.plus 90)

/-! ## 12. Worked examples -/

def clerk : Worker := { employer := .municipality }

def police : Authority := { partOf := .stateOrLocalEntity, believedToInvestigateCrime := true }

def bribery : Report := { law := .stateStatute, violator := .anotherPublicEmployee, to_ := police }

/-- Reported Monday, January 5, 2026, and fired on February 2. -/
def fired : Case :=
  { worker := clerk, report := bribery, action := .termination,
    cause := { reported := date 2026 1 5, acted := date 2026 2 2 } }

#guard def001_1 .federalStatute && !def001_1 .constitution && !def001_1 .internalPolicy
#guard def001_2 .county && !def001_2 .federalBody && def001_5 .legislativeBody && !def001_5 .county
#guard def001_3 .transfer && !def001_3 .somethingElse
#guard def001_4 clerk && !def001_4 { clerk with role := .independentContractor } &&
  !def001_4 { clerk with paid := false } && !def001_4 { clerk with employer := .privateEmployer }
#guard s002b police && !s002b { police with partOf := .neither } &&
  !s002b { police with believedToInvestigateCrime := false } &&
  !s002b { police with beliefInGoodFaith := false }
/-- A recipient that has the power qualifies though no good-faith belief is
shown; it must still be part of government. A supervisor who can only pass the
report on, and whom the employee could not in good faith think more, does not. -/
example :
    s002b { partOf := .stateOrLocalEntity, authorizedInFact := true } = true ∧
    s002b { partOf := .neither, authorizedInFact := true } = false ∧
    s002b { partOf := .stateOrLocalEntity, believedToInvestigateCrime := true,
            beliefInGoodFaith := false } = false := by decide
#guard goodFaith bribery && !goodFaith { bribery with beliefReasonable := false }
#guard protectedReport bribery && !protectedReport { bribery with violator := .onlyTheReporter }
#guard reached .suspension && reached (.other .workAssignment true) &&
  !reached (.other .workAssignment false) && !reached (.other .somethingElse true)
#guard s002a clerk bribery .termination
/-- April 5, 2026, the 90th day, is a Sunday: the window runs to Monday. -/
example : presumed noHolidays (date 2026 1 5) (date 2026 4 6) = true ∧
    presumed noHolidays (date 2026 1 5) (date 2026 4 7) = false ∧
    presumed noHolidays (date 2026 1 5) (date 2026 1 4) = false := by decide
#guard s004a noHolidays fired.cause && !s004a noHolidays { fired.cause with rebutted := true }
#guard !s004b fired.cause
#guard violation noHolidays fired
#guard !violation noHolidays { fired with cause := { fired.cause with sameActionAnyway := true } }
#guard !violation noHolidays { fired with coveredByCHRA := true }
#guard s003a .actualDamages && !s003a .reinstatement
#guard s003b .termination .reinstatement && !s003b (.other .transfer true) .reinstatement
#guard available noHolidays fired .lostWages && !available noHolidays fired .exemplaryDamages
#guard s0035 noHolidays fired .actualDamages
/-- The employer proves the defense: no liability, but the employee who alleges a
violation could still sue. -/
example :
    let c : Case := { fired with cause := { fired.cause with sameActionAnyway := true } }
    s0035Suit c true true .actualDamages = true ∧
    s0035 noHolidays c .actualDamages = false ∧
    s0035Suit c false true .actualDamages = false ∧
    s0035Suit c true false .actualDamages = false := by decide
/-- As in *Farran*: the allegation alone would open the court, but not once the
evidence raises no fact issue on the authority reported to, or on cause. -/
example :
    s0035Suit fired true true .actualDamages = true ∧
    s0035Suit { fired with plea := [⟨.appropriateAuthority, false⟩] } true true
      .actualDamages = false ∧
    s0035Suit { fired with plea := [⟨.cause, false⟩] } true true .actualDamages = false ∧
    s0035Suit { fired with plea := [⟨.cause, true⟩] } true true .actualDamages = true := by decide
#guard s003c1 { filingYear := List.replicate 20 100 } == some 50_000_00 &&
  s003c1 { filingYear := List.replicate 19 100 } == none
#guard s003c2 { filingYear := List.replicate 20 101 } == some 100_000_00 &&
  s003c3 { filingYear := List.replicate 20 500 } == some 200_000_00 &&
  s003c4 { precedingYear := List.replicate 20 501 } == some 250_000_00 &&
  s003c4 { precedingYear := List.replicate 20 500 } == none
/-- 20 weeks at 90 and 20 weeks at 600: (d) takes the higher cap. -/
def twoSizes : Headcounts := { filingYear := List.replicate 20 90 ++ List.replicate 20 600 }

#guard s003d twoSizes == some 250_000_00
#guard recoverableDamages { filingYear := List.replicate 52 90 }
  { pastPecuniary := 80_000_00, futurePecuniary := 30_000_00, nonpecuniary := 40_000_00 }
  == 130_000_00
#guard accrual (date 2026 1 5) none == date 2026 1 5 &&
  accrual (date 2026 1 5) (some (date 2026 2 1)) == date 2026 2 1
/-- Diligence would have disclosed on January 10 what the employee learned on
June 1. -/
example : accrual (date 2026 1 5)
    (some (discoveredThroughDiligence (date 2026 6 1) (date 2026 1 10))) = date 2026 1 10 ∧
    discoveredThroughDiligence (date 2026 2 1) (date 2026 3 1) = date 2026 2 1 := by decide
#guard s005 noHolidays (date 2026 1 5) == date 2026 4 6
#guard s006a true (some (date 2026 1 10)) (date 2026 2 1) && !s006a true none (date 2026 2 1) &&
  s006a false none (date 2026 2 1)
#guard s006b noHolidays (date 2026 1 5) (date 2026 4 6) &&
  !s006b noHolidays (date 2026 1 5) (date 2026 4 7)
#guard !late (date 2026 1 12) (date 2026 3 13) && late (date 2026 1 12) (date 2026 3 14)
/-- 20 days in the grievance push the deadline 20 days, to Saturday April 25,
and so to Monday April 27. -/
example : s006c noHolidays (date 2026 1 5) (date 2026 1 12) (date 2026 2 1) = date 2026 4 27 := by
  decide
#guard s006d1 noHolidays (date 2026 5 1) == date 2026 6 1
#guard lastDay noHolidays (date 2026 1 5) (date 2026 1 12) .pending == none
#guard timely noHolidays (date 2026 1 5) (date 2026 1 12) (.decided (date 2026 5 1)) (date 2026 6 1)
#guard !timely noHolidays (date 2026 1 5) (date 2026 1 12) (.decided (date 2026 5 1)) (date 2026 6 2)
#guard timely noHolidays (date 2026 1 5) (date 2026 1 12) .pending (date 2026 2 1) &&
  timely noHolidays (date 2026 1 5) (date 2026 1 12) .pending (date 2031 1 1)
/-- Procedures ended the day after they began: no suit. Ended on the 61st day:
sue within the time remaining. -/
example :
    timely noHolidays (date 2026 1 5) (date 2026 1 12) (.terminated (date 2026 1 13))
      (date 2026 1 14) = false ∧
    timely noHolidays (date 2026 1 5) (date 2026 1 12) (.terminated (date 2026 3 14))
      (date 2026 6 5) = true := by decide
#guard s007a "Harris" "Travis" && !s007a "Harris" "Bexar"
#guard s007b "Harris" ["Fort Bend"] "Fort Bend" && !s007b "Harris" ["Fort Bend"] "Travis"
#guard s008a true 15_000_00 && !s008a true 15_000_01 && !s008a false 1
#guard s008b .attorneyGeneral && !s008b .employee && s008c .stateTreasury && !s008c .employee
#guard s008d .supervisor && !s008d .employingEntity
#guard s008e .supervisor true 1_000_000_00 == 15_000_00 && s008e .supervisor true 10_000_00 == 10_000_00
#guard s008e .supervisor false 10_000_00 == 0 && s008e .otherIndividual true 10_000_00 == 0
#guard s009 true true true && !s009 true false true
#guard s010a ⟨true, true, 10_000_00⟩ && !s010a ⟨true, true, 999_999⟩ &&
  !s010a ⟨false, true, 10_000_00⟩
#guard s010b noHolidays (date 2026 1 5) == date 2026 4 6

/-! ## 13. Statements and proofs -/

/-- **A report of a constitutional violation alone is not a report of a
violation of "law"** as § 554.001(1) defines it. -/
theorem constitution_not_law (r : Report) (h : r.law = .constitution) : protectedReport r = false := by
  simp [protectedReport, def001_1, h]

/-- **No liability means no waiver**, and exemplary damages are never within it. -/
theorem waiver_follows_liability (holiday : Holidays) (c : Case) (r : Relief)
    (h : violation holiday c = false) : s0035 holiday c r = false := by
  simp [s0035, available, h]

theorem no_exemplary (holiday : Holidays) (c : Case) :
    s0035 holiday c .exemplaryDamages = false := by
  simp [s0035, available, s003a, s003b]

/-- **Every headcount falls in exactly one size**: the four boundaries leave no
gap and no overlap. -/
theorem sizes_partition (n : Nat) :
    (size1 n).toNat + (size2 n).toNat + (size3 n).toNat + (size4 n).toNat = 1 := by
  have h : n < 101 ∨ (100 < n ∧ n < 201) ∨ (200 < n ∧ n < 501) ∨ 500 < n := by omega
  rcases h with h | ⟨h, h'⟩ | ⟨h, h'⟩ | h
  · simp [size1, size2, size3, size4, h, show ¬ 100 < n by omega, show ¬ 200 < n by omega,
      show ¬ 500 < n by omega]
  · simp [size1, size2, size3, size4, h, h', show ¬ n < 101 by omega, show ¬ 200 < n by omega,
      show ¬ 500 < n by omega]
  · simp [size1, size2, size3, size4, h, h', show ¬ n < 101 by omega, show ¬ n < 201 by omega,
      show ¬ 500 < n by omega]
  · simp [size1, size2, size3, size4, h, show ¬ n < 101 by omega, show ¬ n < 201 by omega,
      show ¬ n < 501 by omega]

/-- **But a year need not fall in any subdivision**: 13 weeks in each of the
four sizes gives no 20 weeks in any, and (c) then states no cap. -/
theorem no_size_can_apply :
    s003d { filingYear := List.replicate 13 90 ++ List.replicate 13 150 ++
      List.replicate 13 300 ++ List.replicate 13 600 } = none := by decide

/-- **Nor, as read here, does (c) count across the two years**: 19 weeks in each
is not 20. -/
theorem nineteen_twice :
    s003d { filingYear := List.replicate 19 90, precedingYear := List.replicate 19 90 } = none := by
  decide

/-- **Past money losses are never capped.** -/
theorem past_uncapped (h : Headcounts) (d : Damages) :
    d.pastPecuniary ≤ recoverableDamages h d := Nat.le_add_right _ _

/-- **Within the window and not rebutted, cause is taken as shown** without the
employee proving it. -/
theorem presumption_suffices (holiday : Holidays) (c : Cause)
    (h : presumed holiday c.reported c.acted = true) (r : c.rebutted = false) :
    s004a holiday c = true := by simp [s004a, h, r]

/-- **The 90th day itself is always inside the window.** -/
theorem ninetieth_day_presumed (holiday : Holidays) (d : Day) :
    presumed holiday d (d.plus 90) = true := by
  have h : d ≤ d.plus 90 := Nat.le_add_right _ _
  simp [presumed, h, le_rolled]

/-- **The deadline is never earlier than the 90th day.** -/
theorem at_least_ninety (holiday : Holidays) (d : Day) : d.plus 90 ≤ s005 holiday d :=
  le_rolled _ _

/-- **Day 60 and day 61 run different clocks**: a decision on the 60th day after
initiation keeps (c); one on the 61st gives 30 days from the decision. -/
theorem sixtieth_and_sixty_first :
    lastDay noHolidays (date 2026 1 5) (date 2026 1 12) (.decided (date 2026 3 13))
        = some (date 2026 6 4) ∧
      lastDay noHolidays (date 2026 1 5) (date 2026 1 12) (.decided (date 2026 3 14))
        = some (date 2026 4 13) := by decide

/-- **Two answers for a violation discovered late**: from discovery the 90 days
end on August 31, 2026; from occurrence they ended on April 6. -/
theorem accrual_two_answers :
    s005 noHolidays (accrual (date 2026 1 5) (some (date 2026 6 1))) = date 2026 8 31 ∧
      s005 noHolidays (date 2026 1 5) = date 2026 4 6 := by decide

/-- **Two answers under (d)(2)**: terminating on the 100th day of the grievance,
one reading leaves until July and the other ran out in April. -/
theorem time_remaining_two_answers :
    s006d2 noHolidays (date 2026 1 5) (date 2026 1 12) (date 2026 4 22) = date 2026 7 14 ∧
      s006d2NoExclusion noHolidays (date 2026 1 5) = date 2026 4 6 := by decide

/-- **No individual ever owes more than $15,000.** -/
theorem supervisor_limit (who : Individual) (v : Bool) (claimed : Cents) :
    s008e who v claimed ≤ 15_000_00 := by
  unfold s008e
  split
  · exact Nat.min_le_right _ _
  · exact Nat.zero_le _

/-- **Only a supervisor who acted in violation owes anything personally.** -/
theorem only_violating_supervisor_owes (who : Individual) (v : Bool) (claimed : Cents)
    (h : who = .otherIndividual ∨ v = false) : s008e who v claimed = 0 := by
  rcases h with h | h <;> simp [s008e, h]

/-- **The employer's § 554.004(b) defense does not take away the right to sue**,
as read here, though it does defeat liability. -/
theorem defense_leaves_suit (c : Case) (proved al ag : Bool) (r : Relief) :
    s0035Suit { c with cause := { c.cause with sameActionAnyway := proved } } al ag r
      = s0035Suit c al ag r := rfl

/-- **A challenged element on which there is no fact issue ends the suit**,
whatever is alleged. -/
theorem no_fact_issue_no_suit (c : Case) (ch : Challenge) (hm : ch ∈ c.plea)
    (hf : ch.raisesFactIssue = false) (al ag : Bool) (r : Relief) :
    s0035Suit c al ag r = false := by
  have h : survivesPlea c = false := by
    unfold survivesPlea
    rw [List.all_eq_false]
    exact ⟨ch, hm, by simp [hf]⟩
  simp [s0035Suit, h]

end Whistleblower

def cites : List (Code × String) :=
  [(.LG, "271.151"), (.LG, "271.152"), (.LG, "271.153"), (.LG, "271.154"), (.LG, "271.155"),
   (.LG, "271.156"), (.LG, "271.157"), (.LG, "271.158"), (.LG, "271.160"), (.LG, "262.007"),
   (.GV, "554.001"), (.GV, "554.002"), (.GV, "554.003"), (.GV, "554.0035"), (.GV, "554.004"),
   (.GV, "554.005"), (.GV, "554.006"), (.GV, "554.007"), (.GV, "554.008"), (.GV, "554.009"),
   (.GV, "554.010"), (.GV, "2260.001"), (.GV, "321.013"), (.GV, "311.014"), (.GV, "311.034"),
   (.LA, "21.055")]

#guard citesExist cites

namespace CaseLaw

/-- `Contracts.s152Item`. -/
def limitsAreJurisdictional : OpenQuestion where
  sections := [(.LG, "271.152"), (.LG, "271.153")]
  question := "Are § 271.153's limits on recovery part of the waiver, so that immunity stands \
    against a claim only for damages the section does not allow, or do they only limit the award?"
  assumed := "Part of the waiver: immunity stands as to each thing asked for that § 271.153 does \
    not allow."

def limitsAreJurisdictional_ruling : Ruling limitsAreJurisdictional where
  citation := "Zachry Constr. Corp. v. Port of Houston Auth. of Harris Cnty., 449 S.W.3d 98, 110 \
    (Tex. 2014)"
  opinion := 9810999
  court := .highest
  words := "We conclude that the Act does not waive immunity from suit on a claim for damages not \
    recoverable under Section 271.153."
  holding := "The limits of § 271.153 are conditions on the waiver of § 271.152."
  changed := false
  currency := "§ 271.152 is as enacted in 2005; § 271.153 was last amended in 2013, before the opinion."

/-- `Contracts.ItemKind.delayOrAccelerationCost`. -/
def delayNotInContract : OpenQuestion where
  sections := [(.LG, "271.153")]
  question := "Must an amount be provided for in the contract to be part of the 'balance due and \
    owed', or does the waiver reach delay damages the contract does not mention?"
  assumed := "It reaches owner-caused delay costs whether or not the contract mentions them."

def delayNotInContract_ruling : Ruling delayNotInContract where
  citation := "Zachry Constr. Corp. v. Port of Houston Auth. of Harris Cnty., 449 S.W.3d 98, 114 \
    (Tex. 2014)"
  opinion := 9810999
  court := .highest
  words := "We conclude that the Local Government Contract Claims Act waives immunity for a \
    contract claim for delay damages not expressly provided for in the contract."
  holding := "Delay damages are recoverable, and immunity waived for them, though the contract \
    does not provide for them. Four justices dissented."
  changed := false
  currency := "§ 271.153(a)(1) has not been amended since 2013, before the opinion."

/-- `Whistleblower.goodFaith`. -/
def goodFaithMeaning : OpenQuestion where
  sections := [(.GV, "554.002")]
  question := "What makes a report one made 'in good faith'? The chapter does not define it."
  assumed := "The employee believed the conduct was a violation of law, and the belief was \
    reasonable in light of the employee's training and experience."

def goodFaithMeaning_ruling : Ruling goodFaithMeaning where
  citation := "City of Donna v. Ramirez, 548 S.W.3d 26, 37 (Tex. App.—Corpus Christi–Edinburg \
    2017) (quoting Wichita Cnty. v. Hart, 917 S.W.2d 779, 784 (Tex. 1996))"
  opinion := 6108764
  court := .appeals
  words := "means that (1) the employee believed that the conduct reported was a violation of law \
    and (2) the employee's belief was reasonable in light of the employee's training and experience."
  holding := "Good faith has a subjective and an objective part."
  changed := false
  currency := "§ 554.002 is as amended in 1995, before the opinion."

/-- `Whistleblower.violation`, the field `coveredByCHRA`. -/
def chraExclusive : OpenQuestion where
  sections := [(.GV, "554.002"), (.LA, "21.055")]
  question := "May a public employee sue under chapter 554 for retaliation arising from activity \
    that Labor Code chapter 21 protects?"
  assumed := "No: chapter 21 is the exclusive state statutory remedy for it."

def chraExclusive_ruling : Ruling chraExclusive where
  citation := "City of Waco v. Lopez, 259 S.W.3d 147, 155 (Tex. 2008)"
  opinion := 895021
  court := .highest
  words := "But the CHRA provides the exclusive state statutory remedy for public employees \
    alleging retaliation arising from activities protected under the CHRA."
  holding := "A retaliation claim within Labor Code ch. 21 cannot be brought under the \
    Whistleblower Act, although chapter 554's words do not except it."
  changed := true
  currency := "Labor Code § 21.055 is as enacted in 1993 and chapter 554 was last amended in 1995, \
    both before the opinion."

/-- `Contracts.recoverable`, `Contracts.water_two_answers`. -/
def waterExclusions : OpenQuestion where
  sections := [(.LG, "271.153")]
  question := "For a reclaimed-water contract, does § 271.153(c)'s 'actual damages' include the \
    consequential damages that (b)(1) excludes?"
  assumed := "No: (b) governs every contract subject to the subchapter."

theorem waterExclusions_settled : Settled waterExclusions := sorry

/-- `Contracts.recoverable`. -/
def nonMoneyReliefForGoods : OpenQuestion where
  sections := [(.LG, "271.152"), (.LG, "271.153")]
  question := "Does the waiver reach specific performance or an injunction on a contract for goods \
    or services, which § 271.153 does not mention?"
  assumed := "No: § 271.153(c) gives them only for reclaimed-water contracts."

theorem nonMoneyReliefForGoods_settled : Settled nonMoneyReliefForGoods := sorry

/-- `Contracts.s152`. -/
def feesAloneWaive : OpenQuestion where
  sections := [(.LG, "271.152"), (.LG, "271.153")]
  question := "Is immunity waived for a contract claim that seeks only attorney's fees or interest?"
  assumed := "Yes: both are listed in § 271.153(a)."

theorem feesAloneWaive_settled : Settled feesAloneWaive := sorry

/-- `Whistleblower.s002b`. -/
def otherAppropriateAuthority : OpenQuestion where
  sections := [(.GV, "554.002")]
  question := "§ 554.002(b) speaks only of what the employee in good faith believes the authority \
    may do, while the courts also let a report qualify when the authority in fact has that power. \
    Does an authority that has the power qualify when the employee did not in good faith believe \
    that it did?"
  assumed := "Yes: actual authority is enough without the belief, as Okoli states the test with 'or' \
    and Needham applied it. A report to an authority that neither has the power nor was in good faith \
    believed to have it does not qualify."

theorem otherAppropriateAuthority_settled : Settled otherAppropriateAuthority := sorry

/-- `Whistleblower.Report.law`. City of Donna, above, recites that 'some law' must prohibit the
conduct. -/
def policyTakenForLaw : OpenQuestion where
  sections := [(.GV, "554.001"), (.GV, "554.002")]
  question := "Is a report protected when no 'law' prohibits the conduct, but the employee \
    reasonably believes one does?"
  assumed := "No: some law within § 554.001(1) must prohibit what was reported."

theorem policyTakenForLaw_settled : Settled policyTakenForLaw := sorry

/-- `Whistleblower.s004a`, `Whistleblower.Cause.employeeProved`. Answered by Hinds: but-for
cause. -/
def causationStandard : OpenQuestion where
  sections := [(.GV, "554.002"), (.GV, "554.004")]
  question := "How much must the report have mattered for the action to be 'because' of it?"
  assumed := "But-for: the action would not have occurred when it did had the report not been \
    made. `employeeProved` is a finding that this was proved; no standard is computed."

def causationStandard_ruling : Ruling causationStandard where
  citation := "Tex. Dep't of Human Servs. v. Hinds, 904 S.W.2d 629, 636 (Tex. 1995)"
  opinion := 1523266
  court := .highest
  words := "the standard of causation in whistleblower and similar cases should be that the employee’s \
    protected conduct must be such that, without it, the employer’s prohibited conduct would \
    not have occurred when it did."
  holding := "But-for causation: the adverse action would not have occurred when it did had the employee \
    not made the report."
  changed := false
  currency := "GV 554.002 and 554.004 were last amended in 1995, after the facts in Hinds. That act added \
    the affirmative defense in 554.004(b) and did not change the test for cause. The Supreme \
    Court repeated the test in City of Fort Worth v. Zimlich, 29 S.W.3d 62, 67 (Tex. 2000), \
    and in Canutillo ISD v. Farran, 409 S.W.3d 653 (Tex. 2013)."

/-- `Whistleblower.presumed`. -/
def presumptionWindowRolls : OpenQuestion where
  sections := [(.GV, "554.004"), (.GV, "311.014")]
  question := "When the 90th day after a report is a weekend or holiday, does the presumption reach \
    an action taken on the next working day?"
  assumed := "Yes: § 311.014(b) extends 'any period'."

theorem presumptionWindowRolls_settled : Settled presumptionWindowRolls := sorry

/-- `Whistleblower.twentyWeeks`, `Whistleblower.nineteen_twice`. -/
def weeksAcrossYears : OpenQuestion where
  sections := [(.GV, "554.003")]
  question := "May the 20 weeks of § 554.003(c) be added across the filing year and the year before?"
  assumed := "No: 20 weeks within one of the two years."

def weeksAcrossYears_statute : StatuteAnswer weeksAcrossYears where
  citation := "Tex. Gov't Code § 554.003(c)"
  code := .GV
  sect := "554.003"
  words := "in each of 20 or more calendar weeks in the calendar year in which the suit is filed or in \
    the preceding year"
  holding := "The 20 weeks must fall in one of the two years. The repeated preposition ('in the calendar \
    year in which the suit is filed or in the preceding year') names two alternative years, \
    not one combined two-year span. Nothing says the weeks may be added together."
  changed := false

/-- `Whistleblower.no_size_can_apply`. -/
def noSizeApplies : OpenQuestion where
  sections := [(.GV, "554.003")]
  question := "What limit applies when the entity has no 20 weeks at any one of the sizes in \
    § 554.003(c)?"
  assumed := "No subdivision applies, so no limit is computed."

theorem noSizeApplies_settled : Settled noSizeApplies := sorry

/-- `Whistleblower.s006a`. -/
def noGrievanceProcedure : OpenQuestion where
  sections := [(.GV, "554.006")]
  question := "What must an employee initiate when the employer has no grievance or appeal procedure?"
  assumed := "Nothing: the requirement does not apply."

theorem noGrievanceProcedure_settled : Settled noGrievanceProcedure := sorry

/-- `Whistleblower.s006d2`, `Whistleblower.time_remaining_two_answers`. A diagram in Fort Worth
ISD v. Palazzolo (Tex. App.—Fort Worth 2019) shows 30 days remaining after 60, the other
reading, but the appeal did not turn on (d)(2). -/
def timeRemaining : OpenQuestion where
  sections := [(.GV, "554.005"), (.GV, "554.006")]
  question := "After terminating the procedures under § 554.006(d)(2), is the time spent in them \
    still excluded from the 90 days?"
  assumed := "Yes."

theorem timeRemaining_settled : Settled timeRemaining := sorry

/-- `Whistleblower.timely`. -/
def suitWhilePending : OpenQuestion where
  sections := [(.GV, "554.006")]
  question := "May an employee who has initiated the procedures sue while they are still pending, \
    whether before the 61st day or on or after it without having elected to exhaust or to \
    terminate them under § 554.006(d)?"
  assumed := "Yes, if the authority has its 60 days: such a suit is not late, but `timely` rejects \
    one by an employee who ended the procedures before the 61st day; first written to accept \
    that suit too."

def suitWhilePending_ruling : Ruling suitWhilePending where
  citation := "Univ. of Tex. Med. Branch at Galveston v. Barrett, 159 S.W.3d 631, 632-33 (Tex. 2005) (per \
    curiam)"
  opinion := 2340812
  court := .highest
  words := "Section 554.006 does not require that grievance or appeal procedures be exhausted before \
    suit can be filed; rather, it requires that such procedures be timely initiated and that \
    the grievance or appeal authority have 60 days in which to render a final decision ... the \
    purpose is adequately protected by abating a prematurely filed action until the end of the \
    60-day period, provided that the procedures have been timely initiated and can continue for \
    the required 60 days or until a final decision is rendered, whichever occurs first."
  holding := "Exhaustion is not required before suit: the procedures must be timely initiated and the \
    authority given 60 days to decide. A suit filed sooner is not dismissed but abated until \
    the 60 days end or a final decision is made, provided the procedures were timely initiated \
    and can continue that long. An employee who ends them before then has not given the \
    authority its 60 days."
  changed := true
  currency := "GV 554.006 has not been amended since 1995. Fort Bend ISD v. Gayle, 371 S.W.3d 391 (Tex. \
    App.—Houston [1st Dist.] 2012, pet. denied), held that the 2005 amendment of GV 311.034 \
    did not overrule Barrett. Harris County v. Lawson, 122 S.W.3d 276 (Tex. App.—Houston [1st \
    Dist.] 2003, pet. denied) (en banc), allowed participation to continue after a suit filed \
    once 60 days had passed."

/-- `Whistleblower.presumed`. -/
def actionBeforeReport : OpenQuestion where
  sections := [(.GV, "554.004")]
  question := "An action taken before the report is also 'not later than the 90th day after' it. \
    Is it presumed to be because of the report?"
  assumed := "No: the presumption reaches only actions on or after the day of the report."

def actionBeforeReport_statute : StatuteAnswer actionBeforeReport where
  citation := "Tex. Gov't Code § 554.004(a)"
  code := .GV
  sect := "554.004"
  words := "is presumed, subject to rebuttal, to be because the employee made the report."
  holding := "An action taken before the employee reported cannot be presumed to be because the employee \
    'made the report'. The presumption therefore reaches only actions on or after the report, \
    although an earlier date is literally 'not later than the 90th day after' it."
  changed := false

/-- `Whistleblower.s004a`. -/
def burdenAfterRebuttal : OpenQuestion where
  sections := [(.GV, "554.004")]
  question := "Once the employer rebuts the presumption, who must prove what about cause?"
  assumed := "The employee has the ordinary burden of § 554.004(a); the presumption counts for \
    nothing further."

def burdenAfterRebuttal_ruling : Ruling burdenAfterRebuttal where
  citation := "City of Houston v. Levingston, 221 S.W.3d 204, 226 (Tex. App.—Houston [1st Dist.] 2006) \
    (op. on reh'g)"
  opinion := 1508332
  court := .appeals
  words := "the presumption does not shift the burden of proof and stands only in the absence of \
    contrary evidence ... Once sufficient evidence is produced to support a finding of the \
    nonexistence of the causal connection between the termination or suspension and the \
    reported violation of law, the case proceeds as if no presumption had ever existed."
  holding := "The presumption does not shift the burden of proof. Once the employer produces evidence \
    enough to support a finding that the report did not cause the action, the case proceeds as \
    if there had been no presumption, and the employee must prove but-for cause, which \
    circumstantial evidence (timing included) may show."
  changed := false
  currency := "GV 554.004 has not been amended since 1995, before this opinion (no petition history: \
    cited by later courts as 'no pet.')."

/-- `Whistleblower.violation`. -/
def violationNeedsCause : OpenQuestion where
  sections := [(.GV, "554.002"), (.GV, "554.004")]
  question := "§ 554.002(a) bars action against an employee 'who in good faith reports' and does \
    not say 'because'. Must the action have been taken because of the report?"
  assumed := "Yes, as § 554.004(a) implies."

def violationNeedsCause_ruling : Ruling violationNeedsCause where
  citation := "City of Fort Worth v. Zimlich, 29 S.W.3d 62, 67 (Tex. 2000)"
  opinion := 1473451
  court := .highest
  words := "While the statute does not explicitly require an employee to prove a causal link between \
    the report and the subsequent discrimination, we held in Department of Human Servs. v. \
    Hinds, 904 S.W.2d 629, 633 (Tex.1995), that the employee must demonstrate all elements of \
    the action, including causation, by a preponderance of the evidence."
  holding := "Although the ban does not say 'because', the employee must prove that the adverse action \
    would not have occurred when it did had the report not been made, subject to the \
    rebuttable presumption of § 554.004(a)."
  changed := false
  currency := "GV 554.002 was amended in 1995; the words 'who in good faith reports' remain, and 554.004 \
    still speaks of action taken because the employee made the report. Canutillo ISD v. Farran \
    (Tex. 2013) applied the same causation element under the current text."

/-- `Whistleblower.accrual`, `Whistleblower.accrual_two_answers`. -/
def accrualDate : OpenQuestion where
  sections := [(.GV, "554.005"), (.GV, "554.006")]
  question := "The 90 days run from the date the violation '(1) occurred; or (2) was discovered by \
    the employee through reasonable diligence'. Which date governs when they differ?"
  assumed := "The later one."

theorem accrualDate_settled : Settled accrualDate := sorry

/-- `Whistleblower.discoveredThroughDiligence`. -/
def lateDiscovery : OpenQuestion where
  sections := [(.GV, "554.005"), (.GV, "554.006")]
  question := "When reasonable diligence would have disclosed the violation before the employee in \
    fact learned of it, what date, if any, does clause (2) give?"
  assumed := "The date diligence would have disclosed it. (The other possibility is that clause \
    (2) then gives none and only the date of occurrence counts.)"

theorem lateDiscovery_settled : Settled lateDiscovery := sorry

/-- `Whistleblower.s0035Suit`, `Whistleblower.survivesPlea`. State v. Lueck, 290 S.W.3d 876, 881
(Tex. 2009), as quoted in City of Donna, above, lets the elements of § 554.002(a) be considered as
jurisdictional facts when it must be decided whether a violation has been alleged. Canutillo Indep.
Sch. Dist. v. Farran, 409 S.W.3d 653 (Tex. 2013) (per curiam), dismissed a claim on a plea to the
jurisdiction where the evidence supported no objective good-faith belief that internal officials
were a law-enforcement authority and was legally insufficient on cause; `Case.plea` records such
challenges. The § 554.004(b) defense was not at issue there. -/
def allegationSuffices : OpenQuestion where
  sections := [(.GV, "554.0035"), (.GV, "554.002")]
  question := "What must an employee who 'alleges a violation of this chapter' put before the \
    court to be allowed to sue the entity?"
  assumed := "An unchallenged allegation suffices; where the entity puts an element of § 554.002(a) in \
    issue with evidence, the suit goes on only on a fact issue (`s0035Suit`); first written as \
    the allegation alone."

def allegationSuffices_ruling : Ruling allegationSuffices where
  citation := "Canutillo Indep. Sch. Dist. v. Farran, 409 S.W.3d 653 (Tex. 2013) (per curiam)"
  opinion := 2831326
  court := .highest
  words := "Thus, the plea to the jurisdiction was well-taken, because “lodging an internal \
    complaint to an authority whom one understands to be only charged with internal compliance, \
    even including investigating and punishing noncompliance, is jurisdictionally insufficient \
    under the Whistleblower Act.” ... there was legally insufficient evidence that the report to \
    the FBI caused Farran’s termination ... In sum, the trial court properly granted the plea to \
    the jurisdiction."
  holding := "The employee must plead a violation, not merely refer to the Act (State v. Lueck, 290 \
    S.W.3d at 882, as stated in City of Donna v. Ramirez). When the entity puts an element of \
    § 554.002(a) in issue with evidence on a plea to the jurisdiction, the suit goes on only if \
    the evidence raises a fact issue on it: Farran dismissed for want of one on law-enforcement \
    authority (the internal reports) and on cause (the FBI report). Whether the § 554.004(b) \
    defense can be raised that way was not decided."
  changed := true
  currency := "GV 554.002, 554.0035 and 554.004 have not been amended since 1995, so Farran read the \
    current text."

end CaseLaw

end TxLaw.Rules.LG.ContractImmunityAndWhistleblowing
