import TxLaw.Rules.Core
import TxLaw.Rules.PE.ObstructionOfficialAndPublicOrder

/-!
# Government Code §§ 81.101, 82.065, 82.0651: the practice of law, contingent fee
contracts, and civil liability for barratry

From the official text as downloaded (current through the 89th Legislature, 2nd
Called Session, 2025). The acts of barratry are Penal Code § 38.12, taken from
`TxLaw.Rules.PE.ObstructionOfficialAndPublicOrder`, not restated here.

**Modelled.**
* § 81.101(a)–(c): the definition, the courts' power to go beyond it, and the
  exclusion of disclaimed forms, books and software; with §§ 83.001 and 83.006
  only as far as § 81.101(c) saves them (a Chapter 83 violation is a finding).
* § 82.065(a)–(c): the writing requirement, voidability, quantum meruit.
* § 82.0651(a)–(d), (f), (g): the two actions, what each recovers, the bar on
  double recovery, and the expedited-actions exclusion.

**Dates and older texts.**
* § 81.101(c) was added effective June 18, 1999. That Act's transition clause is
  not on disk; the day of the act decides here.
* S.B. 1716 (82nd Leg.), September 1, 2011: § 82.065 as amended applies to a
  contract entered into on or after that day (before it only a contingent fee
  contract was voidable, and there was no (c)); § 82.0651, then new, does not
  apply to prohibited conduct that occurred before it.
* H.B. 1711 (83rd Leg.), September 1, 2013: "Section 38.12(a) or (b), Penal
  Code, or Rule 7.03" replaced "the laws of this state or the Texas Disciplinary
  Rules" for conduct on or after that day; (b)(4)'s penalty and the second
  sentence of (a) were added; (g) was added.
* H.B. 4325 (89th Leg.), September 1, 2025: (d)(1) went from $10,000 to $50,000
  for an action **filed** on or after that day.

**Not modelled.** What violates Rule 7.03 of the Disciplinary Rules, or when
those rules require a report (findings). Whether a service calls for legal skill
or knowledge, and whether a disclaimer is clear and conspicuous (findings).
§ 82.0651(e), a direction to construe liberally, which gives no rule of its own.
The measure of a quantum meruit award, of actual damages and of reasonable
attorney's fees (amounts found). Limitations: the sections state no period, and
*Pohl v. Cheatham* (Tex. 2025) left two years against four undecided. The rest of
chapters 81–83 (membership, the committee, retention of a client's money). Texts
before those listed. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.AttorneyPracticeAndFeeContracts

open TxLaw.Rules.PE.ObstructionOfficialAndPublicOrder (ActA ActB Outreach)

/-- § 81.101(c), added by Acts 1999, ch. 799. -/
def eff1999 : Day := date 1999 6 18
/-- S.B. 1716. -/
def eff2011 : Day := date 2011 9 1
/-- H.B. 1711. -/
def eff2013 : Day := date 2013 9 1
/-- H.B. 4325. -/
def eff2025 : Day := date 2025 9 1

/-! ## 1. § 81.101: "practice of law" -/

/-- (c): "design, creation, publication, distribution, display, or sale,
including publication, distribution, display, or sale by means of an Internet web
site". The web site is a means, not a seventh activity. -/
inductive ProductActivity where
  | design | creation | publication | distribution | display | sale
  /-- anything else done with the product, such as filling it in for a buyer -/
  | other
  deriving DecidableEq, Repr

/-- (c): "written materials, books, forms, computer software, or similar
products". -/
inductive ProductKind where
  | writtenMaterials | book | form | computerSoftware | similarProduct
  | other
  deriving DecidableEq, Repr

/-- One service or act, as the section sorts them. -/
inductive Service where
  /-- (a): "the preparation of a pleading or other document incident to an action
  or special proceeding" -/
  | courtDocument (incidentToActionOrProceeding : Bool)
  /-- (a): "the management of the action or proceeding on behalf of a client
  before a judge in court" -/
  | management (onBehalfOfClient beforeJudgeInCourt : Bool)
  /-- (a): "a service rendered out of court, including the giving of advice or
  the rendering of any service requiring the use of legal skill or knowledge,
  such as preparing a will, contract, or other instrument, the legal effect of
  which under the facts and conclusions involved must be carefully
  determined" -/
  | outOfCourt (requiresLegalSkillOrKnowledge : Bool)
  /-- (c)'s products; `disclaims`: they "clearly and conspicuously state that the
  products are not a substitute for the advice of an attorney" -/
  | product (activity : ProductActivity) (kind : ProductKind) (disclaims : Bool)
      (requiresLegalSkillOrKnowledge : Bool)
  deriving DecidableEq, Repr

/-- (a): "the 'practice of law' means ...".

**A choice:** "on behalf of a client before a judge in court" limits the
management of the action, not the preparation of its documents; and an
out-of-court service counts only if it calls for legal skill or knowledge, though
the words "a service rendered out of court, including ..." could be read to take
in every service (`CaseLaw.everyOutOfCourtService`). -/
def a81_101 : Service → Bool
  | .courtDocument incident => incident
  | .management client court => client && court
  | .outOfCourt skill => skill
  | .product _ _ _ skill => skill

/-- (c), first sentence: "the 'practice of law' does not include" these acts with
these products "if the products clearly and conspicuously state" the
disclaimer. -/
def c81_101 (actedOn : Day) : Service → Bool
  | .product activity kind disclaims _ =>
    eff1999 ≤ actedOn && activity != .other && kind != .other && disclaims
  | _ => false

/-- (a)–(c). `courtHolds` is (b): the definition "is not exclusive and does not
deprive the judicial branch of the power and authority under both this chapter and
the adjudicated cases to determine whether other services and acts not enumerated
may constitute the practice of law".

**A choice:** (c) controls over such a determination, its products being
enumerated (`CaseLaw.courtsAndDisclaimedProducts`). -/
def practiceOfLaw (actedOn : Day) (courtHolds : Bool) (s : Service) : Bool :=
  !c81_101 actedOn s && (a81_101 s || courtHolds)

/-- (c), second sentence: the exclusion "does not authorize the use of the
products or similar media in violation of Chapter 83 and does not affect the
applicability or enforceability of that chapter". § 83.006: "A violation of this
chapter constitutes the unauthorized practice of law". True if the act is the
practice of law under § 81.101 or is treated as unauthorized practice by
§ 83.006. -/
def practiceOrChapter83 (actedOn : Day) (courtHolds violatesChapter83 : Bool)
    (s : Service) : Bool :=
  violatesChapter83 || practiceOfLaw actedOn courtHolds s

#guard practiceOfLaw (date 2026 1 5) false (.courtDocument true)
#guard !practiceOfLaw (date 2026 1 5) false (.courtDocument false)
#guard practiceOfLaw (date 2026 1 5) false (.management true true)
#guard !practiceOfLaw (date 2026 1 5) false (.management false true)
#guard practiceOfLaw (date 2026 1 5) false (.outOfCourt true)
#guard !practiceOfLaw (date 2026 1 5) false (.outOfCourt false)
#guard practiceOfLaw (date 2026 1 5) true (.outOfCourt false)
-- A will-writing program with the disclaimer, and without it.
#guard !practiceOfLaw (date 2026 1 5) true (.product .sale .computerSoftware true true)
#guard practiceOfLaw (date 2026 1 5) false (.product .sale .computerSoftware false true)
-- Filling it in for the buyer is none of the six activities.
#guard practiceOfLaw (date 2026 1 5) false (.product .other .form true true)
#guard practiceOfLaw (date 1999 6 17) false (.product .sale .form true true)
#guard !practiceOfLaw (date 1999 6 18) false (.product .sale .form true true)
#guard practiceOrChapter83 (date 2026 1 5) false true (.product .sale .form true true)

/-- (b): a court's determination only ever adds to what (a) reaches. -/
theorem courts_only_add (d : Day) (s : Service) (h : practiceOfLaw d false s = true) :
    practiceOfLaw d true s = true := by
  simp only [practiceOfLaw, Bool.and_eq_true] at h ⊢
  exact ⟨h.1, by simp⟩

/-- (c): the disclaimer never answers a Chapter 83 violation. -/
theorem disclaimer_does_not_reach_chapter83 (d : Day) (court : Bool) (s : Service) :
    practiceOrChapter83 d court true s = true := by
  simp [practiceOrChapter83]

/-! ## 2. Conduct "regarding barratry" (§§ 82.065(b), 82.0651(a), (c)) -/

/-- One way conduct may break the law on barratry. -/
inductive Violation where
  /-- "Section 38.12(a) ..., Penal Code", with that section's exception for
  conduct the Disciplinary Rules or a court rule authorize -/
  | penalA (intentEconomicBenefit : Bool) (act : ActA) (authorized : Bool)
  /-- "... or (b), Penal Code" -/
  | penalB (act : ActB) (authorized : Bool)
  /-- "Rule 7.03 of the Texas Disciplinary Rules of Professional Conduct" -/
  | rule703 (violated : Bool)
  /-- Penal Code § 38.12(d): within "the laws of this state" before September 1,
  2013, and not named since. `Outreach` follows the present words of (d); a
  breach of a clause since removed is `otherLawOrRule` -/
  | penalD (x : Outreach)
  /-- another law of this state or Disciplinary Rule "regarding barratry", named
  only by the words used before September 1, 2013 -/
  | otherLawOrRule (violated : Bool)
  deriving DecidableEq, Repr

/-- Does this violation count, for conduct on `conductOn`? On and after
September 1, 2013: "Section 38.12(a) or (b), Penal Code, or Rule 7.03". Before:
"the laws of this state or the Texas Disciplinary Rules of Professional
Conduct". -/
def Violation.counts (conductOn : Day) : Violation → Bool
  | .penalA intent act authorized =>
    PE.ObstructionOfficialAndPublicOrder.s38_12a conductOn intent act authorized
  | .penalB act authorized => PE.ObstructionOfficialAndPublicOrder.s38_12b act authorized
  | .rule703 violated => violated
  | .penalD x => conductOn < eff2013 && PE.ObstructionOfficialAndPublicOrder.s38_12d x
  | .otherLawOrRule violated => conductOn < eff2013 && violated

structure Conduct where
  day : Day
  violations : List Violation
  deriving Repr

/-- "conduct violating ... regarding barratry by attorneys or other persons".
No conviction and no particular actor is asked. -/
def Conduct.prohibited (c : Conduct) : Bool := c.violations.any (·.counts c.day)

def capping (day : Day) : Conduct :=
  { day := day, violations := [.penalA true (.paysSolicitor true) false] }

#guard (capping (date 2026 1 5)).prohibited
#guard !({ day := date 2026 1 5, violations := [.otherLawOrRule true] } : Conduct).prohibited
#guard ({ day := date 2013 8 31, violations := [.otherLawOrRule true] } : Conduct).prohibited
#guard !({ day := date 2013 9 1, violations := [.otherLawOrRule true] } : Conduct).prohibited
#guard ({ day := date 2026 1 5, violations := [.rule703 true] } : Conduct).prohibited
-- § 38.12(c): authorized conduct violates nothing.
#guard !({ day := date 2026 1 5,
           violations := [.penalA true (.paysSolicitor true) true] } : Conduct).prohibited

/-- Since September 1, 2013 a breach of § 38.12(d) alone (the 31-day letter, say)
is not named: it must also break (a), (b) or Rule 7.03. -/
theorem d_alone_not_enough (day : Day) (x : Outreach) (h : eff2013 ≤ day) :
    ({ day := day, violations := [.penalD x] } : Conduct).prohibited = false := by
  have : ¬ day < eff2013 := Nat.not_lt.mpr h
  simp [Conduct.prohibited, Violation.counts, this]

/-! ## 3. § 82.065: contract for legal services -/

structure Contract where
  /-- the day it was entered into -/
  entered : Day
  contingentFee : Bool
  inWriting : Bool := true
  signedByAttorney : Bool := true
  signedByClient : Bool := true
  /-- "procured as a result of" the conduct in question -/
  procuredAsResult : Bool := false
  deriving DecidableEq, Repr

/-- (a): "A contingent fee contract for legal services must be in writing and
signed by the attorney and client." Nothing is asked of other contracts. -/
def a82_065 (k : Contract) : Bool :=
  !k.contingentFee || (k.inWriting && k.signedByAttorney && k.signedByClient)

/-- What (a) means for the fee. (a) says "must" and names no consequence.

**A choice:** an attorney cannot enforce against the client a contingent fee
contract that does not meet (a) (`CaseLaw.unsignedContingentFee`). -/
def contractFeeEnforceable (k : Contract) : Bool := a82_065 k

#guard a82_065 { entered := date 2026 1 5, contingentFee := true }
#guard !a82_065 { entered := date 2026 1 5, contingentFee := true, signedByClient := false }
#guard !a82_065 { entered := date 2026 1 5, contingentFee := true, signedByAttorney := false }
#guard !a82_065 { entered := date 2026 1 5, contingentFee := true, inWriting := false }
#guard a82_065 { entered := date 2026 1 5, contingentFee := false, inWriting := false }

/-- (b): "Any contract for legal services is voidable by the client if it is
procured as a result of conduct violating ...". For a contract entered into
before September 1, 2011, only "A contingent fee contract" was. -/
def b82_065 (k : Contract) (c : Conduct) : Bool :=
  (eff2011 ≤ k.entered || k.contingentFee) && k.procuredAsResult && c.prohibited

inductive Party where
  | client | attorney | other
  deriving DecidableEq, Repr

/-- (b): "voidable by the client", and by no one else. -/
def mayVoid (who : Party) (k : Contract) (c : Conduct) : Bool := who == .client && b82_065 k c

def hourly : Contract := { entered := date 2026 1 5, contingentFee := false, procuredAsResult := true }

#guard mayVoid .client hourly (capping (date 2026 1 2))
#guard !mayVoid .attorney hourly (capping (date 2026 1 2))
#guard !b82_065 { hourly with procuredAsResult := false } (capping (date 2026 1 2))
#guard !b82_065 { hourly with entered := date 2011 8 31 } (capping (date 2011 8 1))
#guard b82_065 { hourly with entered := date 2011 9 1 } (capping (date 2011 8 1))
#guard b82_065 { hourly with entered := date 2011 8 31, contingentFee := true } (capping (date 2011 8 1))

/-- (c): "had actual knowledge, before undertaking the representation, that the
contract was procured as a result of barratry by another person": what the client
proves about it. -/
inductive Knowledge where
  | notProved
  | beforeUndertaking
  | onlyAfterUndertaking
  deriving DecidableEq, Repr

structure QuantumMeruit where
  /-- "was paid or owed fees or expenses under" the contract -/
  paidOrOwed : Bool := true
  /-- "a contract that is voided under this section" -/
  voided : Bool := true
  /-- the client proves "that the attorney committed barratry" -/
  clientProvesCommitted : Bool := false
  knowledge : Knowledge := .notProved
  /-- "reported the misconduct as required by the Texas Disciplinary Rules" -/
  reportedAsRequired : Bool := false
  /-- (1): "another person has already reported the misconduct" -/
  anotherHasReported : Bool := false
  /-- (2): "the attorney reasonably believed that reporting the misconduct would
  substantially prejudice the client's interests" -/
  reasonablyBelievedPrejudice : Bool := false
  deriving DecidableEq, Repr

/-- (c), second sentence: the report, "unless" (1) or (2). -/
def reportConditionMet (q : QuantumMeruit) : Bool :=
  q.reportedAsRequired || q.anotherHasReported || q.reasonablyBelievedPrejudice

/-- (c): may the attorney "recover fees and expenses based on a quantum meruit
theory" under this subsection? It applies to contracts entered into on or after
September 1, 2011.

**A choice:** a contract voided in an action under § 82.0651(a) is one "voided
under this section", as § 82.0651(b)(2) supposes
(`CaseLaw.voidedUnderWhichSection`). -/
def c82_065 (k : Contract) (q : QuantumMeruit) : Bool :=
  eff2011 ≤ k.entered && q.paidOrOwed && q.voided && !q.clientProvesCommitted &&
    q.knowledge != .beforeUndertaking && reportConditionMet q

#guard c82_065 hourly { reportedAsRequired := true }
#guard c82_065 hourly { anotherHasReported := true }
#guard c82_065 hourly { reasonablyBelievedPrejudice := true }
#guard !c82_065 hourly {}
#guard c82_065 hourly { reportedAsRequired := true, knowledge := .onlyAfterUndertaking }
#guard !c82_065 hourly { reportedAsRequired := true, knowledge := .beforeUndertaking }
#guard !c82_065 { hourly with entered := date 2011 8 31 } { reportedAsRequired := true }

/-- No report saves an attorney the client proves committed barratry. -/
theorem barrator_gets_no_quantum_meruit (k : Contract) (q : QuantumMeruit)
    (h : q.clientProvesCommitted = true) : c82_065 k q = false := by
  simp [c82_065, h]

/-! ## 4. § 82.0651: civil liability -/

/-- Where the matter happened. § 82.0651 says nothing of it; see `withinReach`. -/
structure Place where
  clientTexasResident : Bool := true
  contractProcuredInTexas : Bool := true
  solicitedInTexas : Bool := true
  deriving DecidableEq, Repr

/-- Whether the remedy reaches the matter. *Pohl v. Cheatham* (Tex. May 9,
2025) (No. 23-0045) holds that § 82.0651(a) does not reach a client who is not a
Texas resident, on a contract procured outside Texas by solicitation outside
Texas, even if the solicitation was paid for from Texas
(`CaseLaw.nonresidentOutOfState`).

**A choice:** it reaches every other combination, and (c) is read the same way
(`CaseLaw.otherForeignContacts`). -/
def withinReach (p : Place) : Bool :=
  p.clientTexasResident || p.contractProcuredInTexas || p.solicitedInTexas

#guard !withinReach ⟨false, false, false⟩
#guard withinReach ⟨true, false, false⟩ && withinReach ⟨false, false, true⟩

/-! ### (a): the client's action -/

/-- (a), first sentence: "A client may bring an action to void a contract for
legal services that was procured as a result of conduct violating ...". The
section "does not apply to prohibited conduct that occurred before" September 1,
2011. -/
def actionToVoid (k : Contract) (c : Conduct) (p : Place) : Bool :=
  eff2011 ≤ c.day && k.procuredAsResult && c.prohibited && withinReach p

/-- (a), both sentences: may the client sue for the amounts of (b)? The second
sentence, from September 1, 2013: "even if the contract is voided voluntarily".

**A choice:** for conduct before that day, a client who had already voided the
contract had no action left to carry the amounts
(`CaseLaw.voluntaryVoidBefore2013`). -/
def actionForAmounts (k : Contract) (c : Conduct) (p : Place)
    (voidedVoluntarily : Bool) : Bool :=
  actionToVoid k c p && (!voidedVoluntarily || eff2013 ≤ c.day)

#guard actionToVoid hourly (capping (date 2026 1 2)) {}
#guard !actionToVoid hourly (capping (date 2011 8 31)) {}
#guard actionToVoid hourly (capping (date 2011 9 1)) {}
#guard !actionToVoid hourly (capping (date 2026 1 2)) ⟨false, false, false⟩
#guard actionForAmounts hourly (capping (date 2026 1 2)) {} true
#guard actionForAmounts hourly (capping (date 2013 9 1)) {} true
#guard !actionForAmounts hourly (capping (date 2013 8 31)) {} true
#guard actionForAmounts hourly (capping (date 2013 8 31)) {} false

/-! ### (b): what a prevailing client recovers -/

/-- The sums found for one defendant. -/
structure ClientAmounts where
  /-- (1): "all fees and expenses paid to that person under the contract" -/
  paidToDefendant : Cents := 0
  /-- (2): "fees and expenses paid to any other person under the contract" -/
  paidToOthers : Cents := 0
  /-- (2): "fees and expenses awarded based on a quantum meruit theory as
  provided by Section 82.065(c)" -/
  quantumMeruitAwarded : Cents := 0
  /-- (3): "actual damages caused by the prohibited conduct" -/
  actualDamages : Cents := 0
  /-- (5): "reasonable and necessary attorney's fees" -/
  attorneysFees : Cents := 0
  deriving DecidableEq, Repr

/-- (b)(2): "the balance of any fees and expenses paid to any other person ...
after deducting" the quantum meruit award.

**A choice:** an award larger than what was paid to others leaves a balance of
nothing; the excess (for fees owed and not paid) is not taken from the other
items (`CaseLaw.quantumMeruitExcess`). -/
def otherBalance (x : ClientAmounts) : Cents := x.paidToOthers - x.quantumMeruitAwarded

/-- (b)(4): "a penalty in the amount of $10,000", added for conduct on or after
September 1, 2013. -/
def bPenalty (conductOn : Day) : Cents := if eff2013 ≤ conductOn then 10_000_00 else 0

/-- (b): what a client who prevails "shall recover from any person who committed
barratry", items (1) to (5) added together. Nothing is had on conduct before
September 1, 2011. -/
def bRecovery (conductOn : Day) (prevails defendantCommittedBarratry : Bool)
    (x : ClientAmounts) : Cents :=
  if eff2011 ≤ conductOn && prevails && defendantCommittedBarratry then
    x.paidToDefendant + otherBalance x + x.actualDamages + bPenalty conductOn + x.attorneysFees
  else 0

/-- (b)(4) against several who committed barratry.

**A choice:** one $10,000 for the client, collectible from any of them: (b) says
"from any person", where (d) says "from each person"
(`CaseLaw.clientPenaltyPerPerson`). -/
def bPenaltyTotal (conductOn : Day) (persons : Nat) : Cents :=
  if persons = 0 then 0 else bPenalty conductOn

def sums : ClientAmounts :=
  { paidToDefendant := 30_000_00, paidToOthers := 20_000_00, quantumMeruitAwarded := 5_000_00,
    actualDamages := 1_000_00, attorneysFees := 7_000_00 }

#guard bRecovery (date 2026 1 2) true true sums = 63_000_00
#guard bRecovery (date 2013 8 31) true true sums = 53_000_00
#guard bRecovery (date 2011 8 31) true true sums = 0
#guard bRecovery (date 2026 1 2) true false sums = 0
#guard bRecovery (date 2026 1 2) false true sums = 0
#guard otherBalance { paidToOthers := 5, quantumMeruitAwarded := 9 } = 0
#guard bPenaltyTotal (date 2026 1 2) 3 = 10_000_00 && bPenaltyTotal (date 2026 1 2) 0 = 0

/-- A client who prevails against a barrator on conduct since September 1, 2013
recovers at least the $10,000 penalty, whatever was paid. -/
theorem client_gets_at_least_penalty (d : Day) (x : ClientAmounts) (h : eff2013 ≤ d) :
    10_000_00 ≤ bRecovery d true true x := by
  have h' : eff2011 ≤ d := Nat.le_trans (by decide : eff2011.n ≤ eff2013.n) h
  simp only [bRecovery, bPenalty, h, h', decide_true, Bool.and_self, ite_true]
  exact Nat.le_trans (Nat.le_add_left _ _) (Nat.le_add_right _ _)

/-! ### (c) and (d): one solicited who signed nothing as a result -/

structure Solicited where
  /-- "was solicited by" the conduct -/
  solicitedByIt : Bool := true
  /-- did the person enter into a contract for legal services? -/
  enteredContract : Bool := false
  /-- and "as a result of that conduct"? -/
  asResult : Bool := false
  deriving DecidableEq, Repr

/-- (c): "A person who was solicited by conduct violating ... but who did not
enter into a contract as a result of that conduct, may file a civil action against
any person who committed barratry." A contract signed for other reasons does not
bar it.

**A choice:** the words of the standard follow the day of the conduct; the 2013
transition clause speaks only of actions "concerning a contract"
(`CaseLaw.solicitationBefore2013`). -/
def solicitationAction (s : Solicited) (c : Conduct) (p : Place)
    (defendantCommittedBarratry : Bool) : Bool :=
  eff2011 ≤ c.day && s.solicitedByIt && c.prohibited && !(s.enteredContract && s.asResult) &&
    defendantCommittedBarratry && withinReach p

#guard solicitationAction {} (capping (date 2026 1 2)) {} true
#guard solicitationAction { enteredContract := true } (capping (date 2026 1 2)) {} true
#guard !solicitationAction { enteredContract := true, asResult := true } (capping (date 2026 1 2)) {} true
#guard !solicitationAction {} (capping (date 2011 8 31)) {} true
#guard !solicitationAction {} (capping (date 2026 1 2)) {} false

/-- (d)(1): "a penalty in the amount of $50,000" for an action filed on or after
September 1, 2025; $10,000 for one filed before. The day of filing decides, not
the day of the conduct. -/
def dPenalty (filed : Day) : Cents := if eff2025 ≤ filed then 50_000_00 else 10_000_00

/-- (d): what a person who prevails under (c) recovers from one who engaged in
barratry: (1) the penalty, (2) actual damages, (3) reasonable and necessary
attorney's fees. -/
def dRecovery (filed : Day) (prevails engaged : Bool) (actualDamages attorneysFees : Cents) :
    Cents :=
  if prevails && engaged then dPenalty filed + actualDamages + attorneysFees else 0

/-- (d): "from each person who engaged in barratry", so a penalty for each. -/
def dPenaltyTotal (filed : Day) (persons : Nat) : Cents := persons * dPenalty filed

#guard dPenalty (date 2025 8 31) = 10_000_00 && dPenalty (date 2025 9 1) = 50_000_00
#guard dRecovery (date 2026 1 2) true true 100_00 200_00 = 50_300_00
#guard dRecovery (date 2026 1 2) true false 100_00 200_00 = 0
#guard dPenaltyTotal (date 2026 1 2) 2 = 100_000_00

/-- One solicited by prohibited conduct since September 1, 2011, within the
statute's reach, has one of two routes: the action to void if a contract came of
the conduct and, if none did, (c) against a person who committed barratry (the
`true` argument). It gives no (c) action against anyone else. -/
theorem solicited_has_a_route (k : Contract) (s : Solicited) (c : Conduct) (p : Place)
    (hd : eff2011 ≤ c.day) (hc : c.prohibited = true) (hp : withinReach p = true)
    (hs : s.solicitedByIt = true)
    (hk : k.procuredAsResult = (s.enteredContract && s.asResult)) :
    actionToVoid k c p = true ∨ solicitationAction s c p true = true := by
  cases h : (s.enteredContract && s.asResult)
  · right; simp [solicitationAction, hd, hc, hp, hs, h]
  · left; simp [actionToVoid, hd, hc, hp, hk, h]

/-- And never both on the same contract. -/
theorem not_both_routes (k : Contract) (s : Solicited) (c : Conduct) (p : Place) (b : Bool)
    (hk : k.procuredAsResult = (s.enteredContract && s.asResult)) :
    ¬(actionToVoid k c p = true ∧ solicitationAction s c p b = true) := by
  rintro ⟨h1, h2⟩
  cases h : (s.enteredContract && s.asResult)
  · simp [actionToVoid, hk, h] at h1
  · simp [solicitationAction, h] at h2

/-! ### (f): other law -/

/-- What is recovered under one body of law. Attorney's fees are not named in
(f)'s exception. -/
structure Remedy where
  damages : Bool := false
  penalties : Bool := false
  deriving DecidableEq, Repr

def Remedy.any (r : Remedy) : Bool := r.damages || r.penalties

/-- (f): "The remedies provided in this subchapter are in addition to any other
procedures or remedies provided by any other law, except that a person may not
recover damages and penalties under both this subchapter and another law for the
same act or practice." `true` if the two recoveries may both be had.

**A choice:** damages or penalties here bar damages or penalties there for the
same act, not only a second recovery of the same kind
(`CaseLaw.crossKindRecovery`). -/
def f82_0651 (here elsewhere : Remedy) (sameActOrPractice : Bool) : Bool :=
  !(sameActOrPractice && here.any && elsewhere.any)

#guard !f82_0651 { damages := true } { damages := true } true
#guard !f82_0651 { penalties := true } { damages := true } true
#guard f82_0651 { damages := true } { damages := true } false
#guard f82_0651 { damages := true } {} true

/-! ### (g): expedited actions -/

/-- (g): "The expedited actions process created by Rule 169, Texas Rules of Civil
Procedure, does not apply to an action under this section." It applies to an
action commenced on or after September 1, 2013, or then pending "in which the
trial, or any new trial or retrial ... begins on or after" that day. `true` if (g)
takes the action out of Rule 169. -/
def g82_0651 (commenced : Day) (trialBegins : Option Day) : Bool :=
  eff2013 ≤ commenced || trialBegins.any (eff2013 ≤ ·)

#guard g82_0651 (date 2013 9 1) none
#guard !g82_0651 (date 2013 8 31) none
#guard g82_0651 (date 2012 5 1) (some (date 2013 9 1))
#guard !g82_0651 (date 2012 5 1) (some (date 2013 8 31))

/-! ## Sections read -/

def cites : List (Code × String) :=
  [(.GV, "81.101"), (.GV, "82.065"), (.GV, "82.0651"), (.GV, "83.001"), (.GV, "83.006"),
   (.PE, "38.12")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `a81_101`. -/
def everyOutOfCourtService : OpenQuestion where
  sections := [(.GV, "81.101")]
  question := "Is 'a service rendered out of court' the practice of law under § 81.101(a) only when \
    it requires the use of legal skill or knowledge?"
  assumed := "Yes (`a81_101`)."

theorem everyOutOfCourtService_settled : Settled everyOutOfCourtService := sorry

/-- `practiceOfLaw`. -/
def courtsAndDisclaimedProducts : OpenQuestion where
  sections := [(.GV, "81.101")]
  question := "May a court, under the power § 81.101(b) keeps, hold that selling or publishing a \
    product that carries the disclaimer of (c) is the practice of law?"
  assumed := "No: (c) controls (`practiceOfLaw`)."

theorem courtsAndDisclaimedProducts_settled : Settled courtsAndDisclaimedProducts := sorry

/-- `contractFeeEnforceable`. -/
def unsignedContingentFee : OpenQuestion where
  sections := [(.GV, "82.065")]
  question := "§ 82.065(a) says a contingent fee contract 'must' be written and signed by attorney \
    and client, but not what follows if it is not. May the attorney enforce it against the client?"
  assumed := "No (`contractFeeEnforceable`)."

theorem unsignedContingentFee_settled : Settled unsignedContingentFee := sorry

/-- `c82_065`. -/
def voidedUnderWhichSection : OpenQuestion where
  sections := [(.GV, "82.065"), (.GV, "82.0651")]
  question := "Is a contract voided in an action under § 82.0651(a), or voided voluntarily, one \
    'voided under this section' for the quantum meruit recovery of § 82.065(c)?"
  assumed := "Yes, as § 82.0651(b)(2) supposes (`c82_065`)."

theorem voidedUnderWhichSection_settled : Settled voidedUnderWhichSection := sorry

/-- `otherBalance`. -/
def quantumMeruitExcess : OpenQuestion where
  sections := [(.GV, "82.0651"), (.GV, "82.065")]
  question := "When the quantum meruit award exceeds the fees and expenses paid to others under the \
    contract, is the excess deducted from the client's other recovery under § 82.0651(b)?"
  assumed := "No: the balance of (b)(2) is then nothing (`otherBalance`)."

theorem quantumMeruitExcess_settled : Settled quantumMeruitExcess := sorry

/-- `bPenaltyTotal`. -/
def clientPenaltyPerPerson : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "Where several persons committed barratry, does a prevailing client recover the \
    $10,000 penalty of § 82.0651(b)(4) from each of them?"
  assumed := "No: one penalty, from any of them (`bPenaltyTotal`)."

theorem clientPenaltyPerPerson_settled : Settled clientPenaltyPerPerson := sorry

/-- `withinReach`. Answered by the Supreme Court of Texas, *Pohl v. Cheatham*
(No. 23-0045, May 9, 2025); the opinion (CourtListener 10603730) is not yet among
the candidate opinions, so the stub stands. -/
def nonresidentOutOfState : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "Does § 82.0651(a) reach a nonresident client's contract procured outside Texas by \
    solicitation outside Texas?"
  assumed := "No (`withinReach`)."

def nonresidentOutOfState_ruling : Ruling nonresidentOutOfState where
  citation := "Pohl v. Cheatham, No. 23-0045 (Tex. May 9, 2025)"
  opinion := 11070318
  court := .highest
  words := "we conclude that Section 82.0651(a) does not extend to the nonresident clients’ claims \
    because the conduct that is the statute’s focus—the solicitation of a legal-services \
    contract through illegal barratry—occurred outside Texas."
  holding := "§ 82.0651(a) does not reach nonresident clients solicited and contracted outside Texas."
  changed := false
  currency := "H.B. 4325, effective September 1, 2025, after the opinion, changed only the penalty in § \
    82.0651(d)(1). Subsection (a) is unchanged and no clause extends it outside Texas."

/-- `withinReach`. -/
def otherForeignContacts : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "Does § 82.0651 reach a Texas resident solicited outside Texas, or a contract signed in \
    Texas after solicitation outside it; and is a claim under (c) tested as one under (a) is?"
  assumed := "Only a nonresident with contract and solicitation both outside Texas is outside it, \
    under (a) and (c) alike (`withinReach`)."

theorem otherForeignContacts_settled : Settled otherForeignContacts := sorry

/-- `actionForAmounts`. -/
def voluntaryVoidBefore2013 : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "For conduct before September 1, 2013, could a client who had voided the contract \
    voluntarily still sue for the amounts of § 82.0651(b)?"
  assumed := "No (`actionForAmounts`)."

theorem voluntaryVoidBefore2013_settled : Settled voluntaryVoidBefore2013 := sorry

/-- `solicitationAction`, `Violation.counts`. -/
def solicitationBefore2013 : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "For a claim under § 82.0651(c), with no contract, on conduct before September 1, 2013: \
    is the conduct measured by 'the laws of this state' as the section then read?"
  assumed := "Yes: the day of the conduct picks the words (`Violation.counts`)."

theorem solicitationBefore2013_settled : Settled solicitationBefore2013 := sorry

/-- `f82_0651`. -/
def crossKindRecovery : OpenQuestion where
  sections := [(.GV, "82.0651")]
  question := "Does § 82.0651(f) bar recovering a penalty under the subchapter and damages under \
    another law for the same act, or only damages twice or penalties twice?"
  assumed := "It bars both (`f82_0651`)."

theorem crossKindRecovery_settled : Settled crossKindRecovery := sorry

end CaseLaw

end TxLaw.Rules.GV.AttorneyPracticeAndFeeContracts
