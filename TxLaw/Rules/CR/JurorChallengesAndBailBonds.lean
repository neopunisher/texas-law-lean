import TxLaw.Rules.Core
import TxLaw.Rules.CR.ContinuanceAndCourtTransfer

/-!
# Code of Criminal Procedure arts. 17.02, 20A.304, 35.03–35.05, 35.11, 35.17, 35.23: the bail bond, the jury list, voir dire, excuses, separation

Written from the official text as downloaded (current through the 89th
Legislature, 2025). Art. 20A.304 is a current article (added by Acts 2019, 86th
Leg., ch. 469, effective January 1, 2021).

**Modelled.**
* art. 17.02: what a bail bond is, cash in lieu of sureties, the receipt, and
  who is refunded how much; with the administrative fee of Local Gov't Code
  § 117.055(a), (a-1), (a-2) that art. 17.02 deducts, and the cash a court may
  require after a forfeiture or surrender (art. 23.05(a));
* art. 20A.304(a)–(b): the record entry of an indictment's presentment, and
  when it must wait;
* art. 35.03 §§ 1–3: excuses heard by the court or its designee, and the
  religious-day affidavit (art. 29.012(c), read with
  `TxLaw.Rules.CR.ContinuanceAndCourtTransfer`), with the bar of Gov't Code
  § 62.110(c) on excuses for an economic reason; art. 35.04 (claiming an
  exemption by filing); art. 35.05 (excusal from a special venire by consent);
* art. 35.11: the demand to shuffle, how the list is made and who gets it;
* art. 35.17 §§ 1–2: voir dire before the entire panel, and individual
  examination in a death case;
* art. 35.23: when a jury may separate, the order that it be kept together,
  the contempt, the overnight facilities and the instructions.

**Case law followed** (see `namespace CaseLaw`): the court may excuse under art.
35.03 until the juror is seated (*Butler*); an excuse for an economic reason
needs every party's presence and approval, Gov't Code § 62.110(c) (*Jasper*).
An Attorney General opinion (GA-0048) is noted on cash-only bail.

**Not modelled.** Earlier versions of any of these articles, including art.
35.23 before 1 September 1989 (Acts 1989, ch. 825; opinions on that text turned
on the defendant's consent to separation), art. 35.11 before 1 September 1991
(Acts 1991, ch. 337), art. 35.17 § 2 before 1 September 1991 (Acts 1991, ch.
652; *Batten v. State*, 533 S.W.2d 788, applied an earlier § 2 to a capital
case from which death had been removed), art. 17.02 and Local Gov't Code
§ 117.055 before 2 December 2021, and the predecessor of art. 20A.304 in former
chapter 20; the transition clauses of the amending acts. The requisites and forms of bonds (arts. 17.04, 17.08), surety
qualifications and corporate sureties. Interest on a cash bond deposited in an
interest-bearing account (Local Gov't Code § 117.054) and the abandonment of
unclaimed deposits. Forfeiture (ch. 22). How the general panel is drawn (Gov't
Code ch. 62). Challenges (arts. 35.13–35.16, 35.18–35.22, 35.25, 35.261) and
the scope of proper questions. Absent jurors (arts. 35.01, 35.20). Separation
between a guilt verdict and the punishment charge of a two-stage trial:
`Stage` has one charge and one verdict. Alternate jurors (art. 33.011). Harm
on appeal from a violation of any of these. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CR.JurorChallengesAndBailBonds

open TxLaw.Rules.CR.ContinuanceAndCourtTransfer (HolyDayAffidavit affidavitComplete)

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "17.01"), (.CR, "17.02"), (.CR, "17.15"), (.CR, "23.05"), (.CR, "20A.304"), (.CR, "29.012"),
   (.CR, "34.01"), (.CR, "35.03"), (.CR, "35.04"), (.CR, "35.05"), (.CR, "35.11"),
   (.CR, "35.17"), (.CR, "35.23"), (.LG, "117.055"), (.GV, "62.110"), (.PE, "12.04")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 1. Art. 17.02: the bail bond -/

/-- What is handed over in place of sureties. -/
inductive Tender where
  /-- "current money of the United States" -/
  | usCurrency
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

structure CashDeposit where
  tender : Tender
  amount : Cents
  /-- Deposited "with the custodian of funds of the court in which the
  prosecution is pending". -/
  withCustodianOfPendingCourt : Bool
  deriving DecidableEq, Repr

structure BailBond where
  /-- "a written undertaking" -/
  written : Bool
  /-- "entered into by the defendant" -/
  signedByDefendant : Bool
  /-- How many sureties sign. -/
  suretiesSigning : Nat
  cash : Option CashDeposit
  /-- "the amount of the bond" -/
  amount : Cents
  /-- "for the appearance of the principal therein before a court or magistrate" -/
  forAppearance : Bool
  /-- "to answer a criminal accusation" -/
  toAnswerCriminalAccusation : Bool
  deriving DecidableEq, Repr

/-- Art. 17.02: "the defendant on execution of the bail bond may deposit with the
custodian of funds of the court in which the prosecution is pending current money
of the United States in the amount of the bond in lieu of having sureties signing
the same." Read to the letter: "the amount of the bond", no less and no more. -/
def s17_02_cashInLieu (b : BailBond) : Bool :=
  b.cash.any fun d =>
    d.tender == .usCurrency && d.amount == b.amount && d.withCustodianOfPendingCourt

/-- Art. 23.05(a), the exception to the defendant's option: "If a forfeiture of
bail is declared by a court or a surety surrenders a defendant under Article
17.19 ... when arrested, in its discretion, the court may require the defendant
... to deposit ... current money of the United States in the amount of the new
bond ... in lieu of a surety bond, unless a forfeiture is taken and set aside
under the third subdivision of Article 22.13". `arrested`: the defendant has been
arrested ("when arrested"); before that there is nothing to require. -/
def s23_05_a_mayRequireCash
    (forfeitureDeclared suretySurrendered arrested setAsideUnderThird : Bool) : Bool :=
  (forfeitureDeclared || suretySurrendered) && arrested && !setAsideUnderThird

/-- Is the bond secured: by a surety's signature, or by cash in lieu; cash only
where the court has required it under art. 23.05(a). A choice: outside art.
23.05(a) the election between sureties and cash is the defendant's, and a court
may not require cash (`CaseLaw.cashOnlyBail`). -/
def s17_02_secured (b : BailBond) (courtRequiresCash : Bool) : Bool :=
  if courtRequiresCash then s17_02_cashInLieu b
  else 0 < b.suretiesSigning || s17_02_cashInLieu b

/-- Art. 17.02: "A 'bail bond' is a written undertaking entered into by the
defendant and the defendant's sureties for the appearance of the principal
therein before a court or magistrate to answer a criminal accusation", with the
cash proviso. A personal bond, also "bail" under art. 17.01, is a different
instrument and is not what this defines. -/
def s17_02_isBailBond (b : BailBond) (courtRequiresCash : Bool := false) : Bool :=
  b.written && b.signedByDefendant && b.forAppearance && b.toAnswerCriminalAccusation &&
    s17_02_secured b courtRequiresCash

/-- Art. 17.02: "Any cash funds deposited under this article shall be receipted
for by the officer receiving the funds". -/
def s17_02_receipted (cashReceived receiptGivenByReceivingOfficer : Bool) : Bool :=
  !cashReceived || receiptGivenByReceivingOfficer

def suretyBond : BailBond :=
  { written := true, signedByDefendant := true, suretiesSigning := 1, cash := none,
    amount := 5_000_00, forAppearance := true, toAnswerCriminalAccusation := true }

def cashBond : BailBond :=
  { suretyBond with suretiesSigning := 0, cash := some ⟨.usCurrency, 5_000_00, true⟩ }

#guard s17_02_isBailBond suretyBond && s17_02_isBailBond cashBond
#guard !s17_02_isBailBond { suretyBond with suretiesSigning := 0 }
#guard !s17_02_isBailBond { cashBond with cash := some ⟨.usCurrency, 4_999_99, true⟩ }
#guard !s17_02_isBailBond { cashBond with cash := some ⟨.other, 5_000_00, true⟩ }
#guard !s17_02_isBailBond { cashBond with cash := some ⟨.usCurrency, 5_000_00, false⟩ }
#guard !s17_02_isBailBond { suretyBond with written := false }
#guard !s17_02_isBailBond { suretyBond with signedByDefendant := false }
#guard !s17_02_isBailBond { suretyBond with toAnswerCriminalAccusation := false }
-- After a forfeiture the court may insist on cash.
#guard s23_05_a_mayRequireCash true false true false && s23_05_a_mayRequireCash false true true false
#guard !s23_05_a_mayRequireCash true false true true && !s23_05_a_mayRequireCash false false true false
-- Forfeiture or surrender alone, before any arrest, is not enough.
#guard !s23_05_a_mayRequireCash true false false false && !s23_05_a_mayRequireCash false true false false
#guard !s17_02_isBailBond suretyBond true && s17_02_isBailBond cashBond true
#guard s17_02_receipted true true && !s17_02_receipted true false && s17_02_receipted false false

/-! ### The refund and its fee -/

/-- How the case for which the bond was taken ended, as far as Local Gov't Code
§ 117.055(a-1) asks. -/
inductive CaseEnd where
  /-- "(1) the defendant was found not guilty after a trial or appeal" -/
  | notGuilty
  /-- "(2) the complaint, information, or indictment was dismissed without a
  plea of guilty or nolo contendere being entered" -/
  | dismissedWithoutPlea
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- § 117.055(a-1): "A clerk may not deduct a fee under Subsection (a) from a
withdrawal of funds generated by the collection of a cash bond or cash bail
bond" in either case. -/
def s117_055_a1_barred (e : CaseEnd) : Bool := e == .notGuilty || e == .dismissedWithoutPlea

/-- The withdrawal of a cash bail bond from the court's registry. -/
structure Withdrawal where
  /-- The amount withdrawn: "the amount shown on the face of the receipt". -/
  face : Cents
  /-- The registry funds have earned interest: § 117.055(a) reaches only funds
  "that have not earned interest". -/
  earnedInterest : Bool
  /-- "funds generated from a case arising under the Family Code" -/
  familyCodeCase : Bool
  caseEnd : CaseEnd
  deriving DecidableEq, Repr

/-- § 117.055(a), (a-1): "a fee in an amount equal to five percent of the
withdrawal but that may not exceed $50", unless an exemption applies. In whole
cents: a fraction of a cent is dropped. -/
def s117_055_a_fee (w : Withdrawal) : Cents :=
  if w.earnedInterest || w.familyCodeCase || s117_055_a1_barred w.caseEnd then 0
  else min (w.face * 5 / 100) 50_00

/-- § 117.055(a-2): on request of a person to whom the funds were disbursed, the
clerk "shall refund ... the amount of the fee deducted" if a later order is one
that, made before the withdrawal, would have barred the deduction. -/
def s117_055_a2_feeReturned (requested : Bool) (deducted : Cents) (laterOrder : CaseEnd) : Cents :=
  if requested && s117_055_a1_barred laterOrder then deducted else 0

/-- Art. 17.02: the funds are, "on order of the court, ... refunded in the amount
shown on the face of the receipt less the administrative fee authorized by
Section 117.055, Local Government Code, if applicable, after the defendant
complies with the conditions of the defendant's bond". `none`: art. 17.02 calls
for no refund yet. -/
def s17_02_refund (orderOfCourt defendantComplied : Bool) (w : Withdrawal) : Option Cents :=
  if orderOfCourt && defendantComplied then some (w.face - s117_055_a_fee w) else none

/-- Art. 17.02(1): "any person in the name of whom a receipt was issued,
including the defendant if a receipt was issued to the defendant". -/
def s17_02_1 (receiptInName : Bool) : Bool := receiptInName

/-- Art. 17.02(2): "the defendant, if no other person is able to produce a
receipt for the funds." -/
def s17_02_2 (isDefendant otherCanProduceReceipt : Bool) : Bool :=
  isDefendant && !otherCanProduceReceipt

/-- Art. 17.02: refunded to (1) "or" (2). A choice: (1) asks only that a receipt
was issued in the person's name, not that the person can still produce it
(`CaseLaw.namedWithoutReceipt`). -/
def s17_02_mayReceive (isDefendant receiptInName otherCanProduceReceipt : Bool) : Bool :=
  s17_02_1 receiptInName || s17_02_2 isDefendant otherCanProduceReceipt

#guard s117_055_a_fee ⟨500_00, false, false, .other⟩ == 25_00
#guard s117_055_a_fee ⟨1_000_00, false, false, .other⟩ == 50_00
#guard s117_055_a_fee ⟨5_000_00, false, false, .other⟩ == 50_00
#guard s117_055_a_fee ⟨5_000_00, false, false, .notGuilty⟩ == 0
#guard s117_055_a_fee ⟨5_000_00, false, false, .dismissedWithoutPlea⟩ == 0
#guard s117_055_a_fee ⟨5_000_00, true, false, .other⟩ == 0
#guard s117_055_a_fee ⟨5_000_00, false, true, .other⟩ == 0
#guard s117_055_a2_feeReturned true 50_00 .notGuilty == 50_00
#guard s117_055_a2_feeReturned false 50_00 .notGuilty == 0
#guard s117_055_a2_feeReturned true 50_00 .other == 0
#guard s17_02_refund true true ⟨5_000_00, false, false, .other⟩ == some 4_950_00
#guard s17_02_refund false true ⟨5_000_00, false, false, .other⟩ == none
#guard s17_02_refund true false ⟨5_000_00, false, false, .other⟩ == none
-- The named payor; the defendant when no one else has a receipt; not otherwise.
#guard s17_02_mayReceive false true true
#guard s17_02_mayReceive true false false
#guard !s17_02_mayReceive true false true
#guard !s17_02_mayReceive false false false

/-- The refund is never more than the face of the receipt, nor more than $50
less. -/
theorem refund_bounds (o c : Bool) (w : Withdrawal) (r : Cents)
    (h : s17_02_refund o c w = some r) : r ≤ w.face ∧ w.face - 50_00 ≤ r := by
  have hf : s117_055_a_fee w ≤ 50_00 := by
    unfold s117_055_a_fee; split
    · exact Nat.zero_le _
    · exact Nat.min_le_right _ _
  unfold s17_02_refund at h
  split at h
  · injection h with h; subst h; exact ⟨Nat.sub_le _ _, Nat.sub_le_sub_left hf _⟩
  · exact absurd h (by simp)

/-- An acquitted or dismissed-without-plea defendant's deposit comes back whole. -/
theorem refund_whole_when_barred (w : Withdrawal) (h : s117_055_a1_barred w.caseEnd = true) :
    s17_02_refund true true w = some w.face := by
  simp [s17_02_refund, s117_055_a_fee, h]

/-- **(1) and (2) can both be met.** A person other than the defendant holds the
receipt's name but cannot produce it, and no one else can: (1) reaches that
person and (2) reaches the defendant. -/
theorem refund_two_takers :
    s17_02_mayReceive false true false = true ∧ s17_02_mayReceive true false false = true := by
  decide

/-! ## 2. Art. 20A.304: the presentment entered in the record -/

/-- Where the defendant stands. -/
inductive Status where
  /-- "in custody" -/
  | inCustody
  /-- "under bond" -/
  | underBond
  /-- neither -/
  | atLarge
  deriving DecidableEq, Repr

/-- "in custody or under bond" -/
def Status.held (s : Status) : Bool := s != .atLarge

/-- Art. 20A.304(a): "If the defendant is in custody or under bond at the time
the indictment is presented, the fact of the presentment shall be entered in the
court's record". -/
def s20A_304_a_enterNow (atPresentment : Status) : Bool := atPresentment.held

/-- (a): the entry notes "briefly the style of the criminal action, the file
number of the indictment, and the defendant's name." -/
def s20A_304_a_complete (style fileNumber defendantName : Bool) : Bool :=
  style && fileNumber && defendantName

/-- Art. 20A.304(b): for a defendant not in custody or under bond at presentment,
"the indictment may not be made public and the entry ... must be delayed until
the capias is served and the defendant is placed in custody or under bond." A
choice: both are needed, so a defendant who comes into custody or gives bond with
no capias served does not end the delay (`CaseLaw.heldWithoutCapias`). "Until"
is read to end both the secrecy and the delay, once and for all: what counts is
that the two things have happened, not where the defendant stands now.
`heldAfterPresentment`: since the presentment the defendant has been in custody
or under bond, whether or not he still is; where a capias has been served, what
counts is custody or bond at its service or later. The result `true`: this
article no longer bars publication or entry. -/
def s20A_304_b_released (atPresentment : Status) (capiasServed heldAfterPresentment : Bool) :
    Bool :=
  atPresentment.held || (capiasServed && heldAfterPresentment)

#guard s20A_304_a_enterNow .inCustody && s20A_304_a_enterNow .underBond
#guard !s20A_304_a_enterNow .atLarge
#guard s20A_304_a_complete true true true && !s20A_304_a_complete true false true
#guard !s20A_304_b_released .atLarge false false
-- Capias served, not yet in custody or under bond.
#guard !s20A_304_b_released .atLarge true false
-- In custody or on bond with no capias served.
#guard !s20A_304_b_released .atLarge false true
-- Served and jailed or bonded: released, and a later escape does not undo it.
#guard s20A_304_b_released .atLarge true true
#guard s20A_304_b_released .inCustody false false && s20A_304_b_released .underBond false false

/-- (a) and (b) leave no gap: at presentment the entry is made now, or the
indictment stays unreleased until a capias is served. -/
theorem enter_now_or_wait (s : Status) :
    s20A_304_a_enterNow s = true ∨ s20A_304_b_released s false false = false := by
  cases s <;> decide

/-! ## 3. Arts. 35.03–35.05: excuses and exemptions -/

/-- Who hears the excuse. -/
inductive Decider where
  | court
  | designee
  deriving DecidableEq, Repr

structure Excuse where
  /-- The decider "considers the excuse sufficient" (claims of exemption and of
  lack of qualification included). -/
  consideredSufficient : Bool
  /-- § 2: "a plan approved by the commissioners court of the county". -/
  designeePlanApproved : Bool := false
  /-- § 2: the case is "a capital felony case" (death sought or not). -/
  capitalFelonyCase : Bool := false
  /-- § 2(2): "the juror submits to the court's designee a statement of the
  ground". -/
  statementSubmitted : Bool := false
  /-- § 3: sought "on the basis of the juror's observation of a religious holy
  day or religious beliefs". -/
  religious : Bool := false
  /-- The affidavit "required by Article 29.012(c)". -/
  affidavit : Option HolyDayAffidavit := none
  /-- 29.012(c): filed "before the final selection of the jury". -/
  affidavitBeforeFinalSelection : Bool := false
  /-- The excuse is "for an economic reason" (Gov't Code § 62.110(c)); the text
  does not define it. -/
  economicReason : Bool := false
  /-- "each party of record is present and approves the release" (§ 62.110(c)). -/
  allPartiesPresentAndApprove : Bool := false
  deriving DecidableEq, Repr

/-- § 2: the court may always hear excuses; a designee only under an approved
plan and "in a case other than a capital felony case". -/
def s35_03_2_mayHear (d : Decider) (e : Excuse) : Bool :=
  match d with
  | .court => true
  | .designee => e.designeePlanApproved && !e.capitalFelonyCase

/-- § 3: "only if the juror provides an affidavit as required by Article
29.012(c)": the grounds, the statement of belief, and the time of filing. -/
def s35_03_3 (e : Excuse) : Bool :=
  !e.religious || (e.affidavit.any affidavitComplete && e.affidavitBeforeFinalSelection)

/-- Gov't Code § 62.110(c): "The court or the court's designee as provided by this
section may not excuse a prospective juror for an economic reason unless each
party of record is present and approves the release of the juror for that
reason." It limits excuses under art. 35.03 (*Jasper*,
`CaseLaw.economicExcuse_ruling`). "Release" is the word of § 62.110(a) for release
"entirely or until another day of the term", so a postponement is within it. -/
def s62_110_c_allows (e : Excuse) : Bool := !e.economicReason || e.allPartiesPresentAndApprove

/-- §§ 1–3, with Gov't Code § 62.110(c): may the prospective juror be discharged or
postponed. -/
def s35_03_mayExcuse (d : Decider) (e : Excuse) : Bool :=
  s35_03_2_mayHear d e && e.consideredSufficient &&
    (d != .designee || e.statementSubmitted) && s35_03_3 e && s62_110_c_allows e

/-- Art. 35.03 § 1 has the court "then hear and determine excuses"; the power
runs "from the first assemblage of the array until the juror is, at last,
seated" (*Butler*, `CaseLaw.excuseAfterVoirDire_ruling`). -/
def s35_03_1_timely (arrayAssembled seated : Bool) : Bool := arrayAssembled && !seated

#guard s35_03_mayExcuse .court { consideredSufficient := true }
#guard !s35_03_mayExcuse .court { consideredSufficient := false }
#guard s35_03_mayExcuse .designee
  { consideredSufficient := true, designeePlanApproved := true, statementSubmitted := true }
#guard !s35_03_mayExcuse .designee
  { consideredSufficient := true, designeePlanApproved := true }
#guard !s35_03_mayExcuse .designee
  { consideredSufficient := true, statementSubmitted := true }
#guard !s35_03_mayExcuse .designee
  { consideredSufficient := true, designeePlanApproved := true, statementSubmitted := true,
    capitalFelonyCase := true }
#guard s35_03_mayExcuse .court
  { consideredSufficient := true, religious := true, affidavit := some ⟨true, true⟩,
    affidavitBeforeFinalSelection := true }
#guard !s35_03_mayExcuse .court { consideredSufficient := true, religious := true }
#guard !s35_03_mayExcuse .court
  { consideredSufficient := true, religious := true, affidavit := some ⟨true, false⟩,
    affidavitBeforeFinalSelection := true }
#guard s35_03_1_timely true false && !s35_03_1_timely true true && !s35_03_1_timely false false
#guard !s62_110_c_allows { consideredSufficient := true, economicReason := true }
#guard s62_110_c_allows
  { consideredSufficient := true, economicReason := true, allPartiesPresentAndApprove := true }
#guard !s35_03_mayExcuse .court { consideredSufficient := true, economicReason := true }
#guard s35_03_mayExcuse .court
  { consideredSufficient := true, economicReason := true, allPartiesPresentAndApprove := true }
#guard !s35_03_mayExcuse .designee
  { consideredSufficient := true, designeePlanApproved := true, statementSubmitted := true,
    economicReason := true }

/-- In a capital felony case only the court excuses under art. 35.03. -/
theorem no_designee_in_capital_case (e : Excuse) (h : e.capitalFelonyCase = true) :
    s35_03_mayExcuse .designee e = false := by
  simp [s35_03_mayExcuse, s35_03_2_mayHear, h]

/-- However sufficient it is thought, neither the court nor its designee may grant
an excuse for an economic reason that not every party is present to approve. -/
theorem no_economic_excuse_without_parties (d : Decider) (e : Excuse)
    (he : e.economicReason = true) (ha : e.allPartiesPresentAndApprove = false) :
    s35_03_mayExcuse d e = false := by
  simp [s35_03_mayExcuse, s62_110_c_allows, he, ha]

/-- Art. 35.04: one "exempt by law from jury service may establish his exemption
without appearing in person by filing a signed statement of the ground of his
exemption with the clerk of the court at any time before the date upon which he
is summoned to appear." -/
def s35_04 (exemptByLaw signed statesGround : Bool) (filed summonedFor : Day) : Bool :=
  exemptByLaw && signed && statesGround && decide (filed < summonedFor)

#guard s35_04 true true true (date 2026 3 8) (date 2026 3 9)
-- On the day he is summoned to appear it is too late to file.
#guard !s35_04 true true true (date 2026 3 9) (date 2026 3 9)
#guard !s35_04 false true true (date 2026 3 8) (date 2026 3 9)
#guard !s35_04 true false true (date 2026 3 8) (date 2026 3 9)

/-- Art. 35.05: "One summoned upon a special venire may by consent of both
parties be excused from attendance by the court at any time before he is
impaneled." A special venire is the writ of art. 34.01, "issued in a capital
case". -/
def s35_05 (onSpecialVenire stateConsents defendantConsents impaneled : Bool) : Bool :=
  onSpecialVenire && stateConsents && defendantConsents && !impaneled

#guard s35_05 true true true false
#guard !s35_05 true true false false && !s35_05 true false true false
#guard !s35_05 true true true true && !s35_05 false true true false

/-! ## 4. Art. 35.11: preparation of the list (the jury shuffle) -/

/-- A demand that the list be randomly selected. The two numbers are positions in
the order of events, not dates: a smaller one happened first. -/
structure ShuffleDemand where
  /-- "on the demand of the defendant or his attorney" -/
  byDefense : Bool
  /-- "or of the State's counsel" -/
  byState : Bool
  demandedAt : Nat
  /-- When voir dire began; `none`: it has not. -/
  voirDireBegan : Option Nat := none
  /-- A shuffle on a party's demand has already been made in the case. -/
  alreadyShuffled : Bool := false
  deriving DecidableEq, Repr

/-- Art. 35.11: "The trial judge, on the demand of the defendant or his attorney,
or of the State's counsel, shall cause a sufficient number of jurors ... to be
randomly selected". Two things the words do not say. A choice: the demand must
come before voir dire begins (`CaseLaw.shuffleTiming`). And there is one shuffle
for the case, not one for each side, as *Jones v. State*, 833 S.W.2d 146, held
(`CaseLaw.secondShuffle`). -/
def s35_11_mustShuffle (d : ShuffleDemand) : Bool :=
  (d.byDefense || d.byState) && d.voirDireBegan.all (d.demandedAt < ·) && !d.alreadyShuffled

inductive SelectionMethod where
  /-- "by a computer" -/
  | computer
  /-- "or other process of random selection" -/
  | otherRandom
  /-- not random -/
  | notRandom
  deriving DecidableEq, Repr

/-- The list the clerk makes. Jurors are numbers. -/
structure JuryList where
  /-- "the members of the general panel drawn or assigned as jurors in the case" -/
  generalPanel : List Nat
  method : SelectionMethod
  /-- The jurors in the order the process selected them. -/
  selected : List Nat
  /-- The names as written or printed on the jury list. -/
  listed : List Nat
  /-- "a sufficient number of jurors from which a jury may be selected" -/
  sufficientNumber : Bool
  /-- "a copy of the list to the State's counsel" -/
  copyToState : Bool
  /-- "and to the defendant or his attorney" -/
  copyToDefense : Bool
  deriving DecidableEq, Repr

/-- Art. 35.11, second and third sentences: selected at random from the general
panel, written "in the order selected", a copy to each side. -/
def s35_11_listProper (l : JuryList) : Bool :=
  l.method != .notRandom && l.selected.all l.generalPanel.contains && l.sufficientNumber &&
    l.listed == l.selected && l.copyToState && l.copyToDefense

#guard s35_11_mustShuffle { byDefense := true, byState := false, demandedAt := 1 }
#guard s35_11_mustShuffle
  { byDefense := false, byState := true, demandedAt := 1, voirDireBegan := some 2 }
#guard !s35_11_mustShuffle { byDefense := false, byState := false, demandedAt := 1 }
#guard !s35_11_mustShuffle
  { byDefense := true, byState := false, demandedAt := 3, voirDireBegan := some 2 }
#guard !s35_11_mustShuffle
  { byDefense := true, byState := false, demandedAt := 1, alreadyShuffled := true }

def shuffled : JuryList :=
  { generalPanel := [1, 2, 3], method := .computer, selected := [3, 1, 2], listed := [3, 1, 2],
    sufficientNumber := true, copyToState := true, copyToDefense := true }

#guard s35_11_listProper shuffled && s35_11_listProper { shuffled with method := .otherRandom }
#guard !s35_11_listProper { shuffled with method := .notRandom }
#guard !s35_11_listProper { shuffled with listed := [1, 2, 3] }
#guard !s35_11_listProper { shuffled with selected := [3, 1, 4], listed := [3, 1, 4] }
#guard !s35_11_listProper { shuffled with copyToDefense := false }
#guard !s35_11_listProper { shuffled with copyToState := false }

/-- A first, timely demand by either side is enough. -/
theorem either_side_suffices (d : ShuffleDemand) (h : d.byDefense = true ∨ d.byState = true)
    (hv : d.voirDireBegan = none) (hs : d.alreadyShuffled = false) :
    s35_11_mustShuffle d = true := by
  rcases h with h | h <;> simp [s35_11_mustShuffle, h, hv, hs]

/-! ## 5. Art. 35.17: voir dire examination -/

structure VoirDire where
  /-- Grade of the offense tried (Penal Code § 12.04 for "capital felony"). -/
  grade : Grade
  /-- "the State seeks the death penalty" -/
  deathSought : Bool := false
  /-- § 1: "the court in its discretion so directs" an examination before the
  entire panel. -/
  courtDirectsPanel : Bool := false
  stateDemands : Bool := false
  defendantDemands : Bool := false
  deriving DecidableEq, Repr

/-- § 2's case: "a capital felony case in which the State seeks the death
penalty". -/
def s35_17_2_applies (v : VoirDire) : Bool := v.grade == .capital && v.deathSought

/-- § 2's "principles": "reasonable doubt, burden of proof, return of indictment
by grand jury, presumption of innocence, and opinion". -/
inductive Principle where
  | reasonableDoubt
  | burdenOfProof
  | returnOfIndictment
  | presumptionOfInnocence
  | opinion
  deriving DecidableEq, Repr

def Principle.all : List Principle :=
  [.reasonableDoubt, .burdenOfProof, .returnOfIndictment, .presumptionOfInnocence, .opinion]

/-- § 2: "the court shall propound to the entire panel of prospective jurors
questions concerning the principles, as applicable to the case on trial". -/
def s35_17_2_mustPropound (v : VoirDire) (applicable : Principle → Bool) : List Principle :=
  if s35_17_2_applies v then Principle.all.filter applicable else []

/-- § 2: "Then, on demand of the State or defendant, either is entitled to
examine each juror on voir dire individually and apart from the entire panel". -/
def s35_17_2_individual (v : VoirDire) : Bool :=
  s35_17_2_applies v && (v.stateDemands || v.defendantDemands)

/-- § 2, "Then": the individual examination follows the court's questions to the
panel. Positions in the order of events. -/
def s35_17_2_inOrder (propoundedAt individualAt : Nat) : Bool := propoundedAt < individualAt

/-- § 2: a party "may further question the juror on the principles propounded by
the court." About questions on other matters the sentence says nothing. -/
def s35_17_2_mayFurtherQuestion (v : VoirDire) (propounded : List Principle) (p : Principle) :
    Bool :=
  s35_17_2_individual v && propounded.contains p

/-- How the State and defendant examine. -/
inductive Manner where
  /-- "in the presence of the entire panel" -/
  | entirePanel
  /-- "individually and apart from the entire panel" -/
  | individual
  /-- the article directs neither -/
  | notDirected
  deriving DecidableEq, Repr

/-- § 1: "When the court in its discretion so directs, except as provided in
Section 2, the state and defendant shall conduct the voir dire examination of
prospective jurors in the presence of the entire panel." -/
def s35_17_1_manner (v : VoirDire) : Manner :=
  if s35_17_2_individual v then .individual
  else if v.courtDirectsPanel then .entirePanel
  else .notDirected

def deathCase : VoirDire :=
  { grade := .capital, deathSought := true, courtDirectsPanel := true, defendantDemands := true }

#guard s35_17_2_applies deathCase && !s35_17_2_applies { deathCase with deathSought := false }
#guard !s35_17_2_applies { deathCase with grade := .first }
#guard s35_17_2_mustPropound deathCase (fun _ => true) == Principle.all
#guard s35_17_2_mustPropound deathCase (· != .returnOfIndictment) ==
  [.reasonableDoubt, .burdenOfProof, .presumptionOfInnocence, .opinion]
#guard s35_17_2_mustPropound { deathCase with deathSought := false } (fun _ => true) == []
#guard s35_17_2_individual deathCase
#guard s35_17_2_individual { deathCase with defendantDemands := false, stateDemands := true }
#guard !s35_17_2_individual { deathCase with defendantDemands := false }
#guard s35_17_2_inOrder 1 2 && !s35_17_2_inOrder 2 1
#guard s35_17_2_mayFurtherQuestion deathCase [.opinion] .opinion
#guard !s35_17_2_mayFurtherQuestion deathCase [.opinion] .burdenOfProof
#guard s35_17_1_manner deathCase == .individual
#guard s35_17_1_manner { deathCase with deathSought := false } == .entirePanel
#guard s35_17_1_manner { grade := .classA } == .notDirected

/-- **The court's direction cannot take away § 2.** On a demand in a death case
examination is individual, whatever the court directs. -/
theorem individual_despite_direction (v : VoirDire) (h : s35_17_2_individual v = true) :
    s35_17_1_manner v = .individual := by
  simp [s35_17_1_manner, h]

/-- Only a death case gives a right to individual examination under art. 35.17. -/
theorem individual_only_death_case (v : VoirDire) (h : s35_17_1_manner v = .individual) :
    v.grade = .capital ∧ v.deathSought = true := by
  unfold s35_17_1_manner at h
  split at h
  · rename_i hi
    simp [s35_17_2_individual, s35_17_2_applies] at hi
    exact hi.1
  · split at h <;> exact absurd h (by simp)

/-! ## 6. Art. 35.23: adjournment and separation -/

/-- Where the trial stands. -/
inductive Stage where
  /-- "veniremen": not yet sworn as jurors -/
  | veniremen
  /-- "sworn", the charge not yet given -/
  | swornBeforeCharge
  /-- "after having given its charge to the jury", no verdict yet -/
  | afterCharge
  /-- "until a verdict has been rendered" -/
  | verdictRendered
  /-- "or the jury finally discharged" -/
  | discharged
  deriving DecidableEq, Repr

/-- The first sentence: "The court may adjourn veniremen to any day of the
term." -/
def s35_23_mayAdjournVeniremen (to termFirst termLast : Day) : Bool :=
  decide (termFirst ≤ to) && decide (to ≤ termLast)

structure Sequestration where
  grade : Grade
  stage : Stage
  /-- The court "on its own motion" orders no separation. -/
  courtOwnMotion : Bool := false
  /-- "the motion of either party" -/
  stateMoves : Bool := false
  defendantMoves : Bool := false
  deriving DecidableEq, Repr

inductive SeparationRule where
  /-- the court "may, at its discretion, permit the jurors to separate" -/
  | courtMayPermit
  /-- "the jury shall be kept together" -/
  | keptTogether
  /-- not a sworn jury still deliberating: the article sets no rule -/
  | noRule
  deriving DecidableEq, Repr

/-- In a felony case the court "may, at its discretion, permit the jurors to
separate until the court has given its charge to the jury"; after the charge it
"on its own motion may and on the motion of either party shall ... order that the
jury not be allowed to separate". In misdemeanor cases it "may, at its
discretion, permit the jurors to separate at any time before the verdict."

Two choices: after the charge in a felony case with no such order, the court may
still permit separation (`CaseLaw.separationAfterCharge`); and the order a party
can compel belongs to the felony rule, so a party's motion does not bind the
court in a misdemeanor (`CaseLaw.misdemeanorMotion`). -/
def s35_23_rule (s : Sequestration) : SeparationRule :=
  match s.stage with
  | .swornBeforeCharge => .courtMayPermit
  | .afterCharge =>
    if s.grade.isFelony && (s.courtOwnMotion || s.stateMoves || s.defendantMoves) then .keptTogether
    else .courtMayPermit
  | .veniremen | .verdictRendered | .discharged => .noRule

/-- Is a separation lawful. Kept together, the jury may be parted only "to the
extent of housing female jurors separate and apart from male jurors"; permitted
to separate, "the court shall first give the jurors proper instructions". `none`:
the article says nothing. -/
def s35_23_separationLawful (r : SeparationRule)
    (courtPermits instructedFirst onlyToHouseBySex : Bool) : Option Bool :=
  match r with
  | .courtMayPermit => some (courtPermits && instructedFirst)
  | .keptTogether => some onlyToHouseBySex
  | .noRule => none

/-- "If such jurors are kept overnight, facilities shall be provided for female
jurors separate and apart from the facilities provided for male jurors." -/
def s35_23_overnight (keptOvernight femaleJurors maleJurors separateFacilities : Bool) : Bool :=
  !(keptOvernight && femaleJurors && maleJurors) || separateFacilities

/-- "Any person who makes known to the jury which party made the motion not to
allow separation of the jury shall be punished for contempt of court." -/
def s35_23_contempt (partyMoved toldJuryWhichParty : Bool) : Bool :=
  partyMoved && toldJuryWhichParty

#guard s35_23_mayAdjournVeniremen (date 2026 3 31) (date 2026 1 1) (date 2026 3 31)
#guard !s35_23_mayAdjournVeniremen (date 2026 4 1) (date 2026 1 1) (date 2026 3 31)
#guard s35_23_rule { grade := .first, stage := .swornBeforeCharge, defendantMoves := true }
  == .courtMayPermit
#guard s35_23_rule { grade := .first, stage := .afterCharge, defendantMoves := true }
  == .keptTogether
#guard s35_23_rule { grade := .stateJail, stage := .afterCharge, stateMoves := true }
  == .keptTogether
#guard s35_23_rule { grade := .capital, stage := .afterCharge, courtOwnMotion := true }
  == .keptTogether
#guard s35_23_rule { grade := .first, stage := .afterCharge } == .courtMayPermit
#guard s35_23_rule { grade := .classA, stage := .afterCharge, defendantMoves := true }
  == .courtMayPermit
#guard s35_23_rule { grade := .first, stage := .verdictRendered, defendantMoves := true } == .noRule
#guard s35_23_separationLawful .courtMayPermit true true false == some true
#guard s35_23_separationLawful .courtMayPermit true false false == some false
#guard s35_23_separationLawful .keptTogether true true false == some false
#guard s35_23_separationLawful .keptTogether false false true == some true
#guard s35_23_separationLawful .noRule true true false == none
#guard !s35_23_overnight true true true false && s35_23_overnight true true true true
#guard s35_23_overnight true false true false && s35_23_overnight false true true false
#guard s35_23_contempt true true && !s35_23_contempt true false && !s35_23_contempt false true

/-- **After the charge in a felony case a party's motion binds the court.** -/
theorem motion_binds_in_felony (s : Sequestration) (hs : s.stage = .afterCharge)
    (hf : s.grade.isFelony = true) (hm : s.stateMoves = true ∨ s.defendantMoves = true) :
    s35_23_rule s = .keptTogether := by
  rcases hm with hm | hm <;> simp [s35_23_rule, hs, hf, hm]

/-- Before the charge no motion of anyone takes away the court's discretion. -/
theorem discretion_before_charge (s : Sequestration) (h : s.stage = .swornBeforeCharge) :
    s35_23_rule s = .courtMayPermit := by
  simp [s35_23_rule, h]

/-- The article keeps a jury together only after the charge, before a verdict, in
a felony case. -/
theorem kept_together_only (s : Sequestration) (h : s35_23_rule s = .keptTogether) :
    s.stage = .afterCharge ∧ s.grade.isFelony = true := by
  obtain ⟨g, st, c, p, d⟩ := s
  cases st <;> simp [s35_23_rule] at h ⊢
  exact h.1

/-! ### Questions for case law

Each choice above, written as a question the courts settle. The stubs are proved
by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s35_03_1_timely` depends on this. -/
def excuseAfterVoirDire : OpenQuestion where
  sections := [(.CR, "35.03")]
  question := "Art. 35.03 § 1 has the court 'then' hear excuses, after the roll call and oath. \
    May the court still excuse a prospective juror once voir dire has begun?"
  assumed := "Yes, until the juror is seated (`s35_03_1_timely`)."

def excuseAfterVoirDire_ruling : Ruling excuseAfterVoirDire where
  citation := "Butler v. State, 830 S.W.2d 125, 130-31 (Tex. Crim. App. 1992)"
  opinion := 1766632
  court := .highest
  words := "Thus, the power to grant an excusal from jury service (pursuant to Article 35.03) \
    inheres to the trial judge from the first assemblage of the array until the juror is, at \
    last, seated."
  holding := "The trial judge may excuse a venire member under art. 35.03 at any time from the \
    first assembling of the array until the juror is seated, including after questioning of the \
    panel."
  changed := false
  currency := "Art. 35.03 has been amended since (2005), but § 1 still reads that the court \
    'shall then hear and determine excuses', the words the opinion read."

/-- `s17_02_secured` depends on this. -/
def cashOnlyBail : OpenQuestion where
  sections := [(.CR, "17.02"), (.CR, "17.15"), (.CR, "23.05")]
  question := "Art. 17.02 says the defendant may deposit cash in lieu of having sureties. \
    Outside art. 23.05(a), may a court or magistrate require cash and refuse a surety bond?"
  assumed := "No: the election is the defendant's (`s17_02_secured`)."

def cashOnlyBail_ag : AgOpinion cashOnlyBail where
  citation := "Tex. Att'y Gen. Op. No. GA-0048 (2003)"
  opinion := 4129047
  words := "Article 17.15 of the Code of Criminal Procedure grants a court discretionary \
    authority to set the amount of bail, but not to require that bail be secured in a \
    particular manner, or to impose conditions not contemplated by chapter 17."
  holding := "A court sets the amount of bail but may not require that it be secured in a \
    particular manner. The opinion quotes Professional Bondsmen v. Carey (Tex. App.—Amarillo \
    1988) that a court has no discretion to require a cash bond or a surety bond to the \
    exclusion of the other, citing Ex parte Rodriguez and Ex parte Deaton (Tex. Crim. App. \
    1979), which were not read for this block. The opinion does not discuss art. 23.05(a)."
  agrees := true
  currency := "Arts. 17.02 and 17.15 have been amended since (17.15 in 2021). Art. 17.02 still \
    lets the defendant deposit cash 'in lieu of having sureties signing', and art. 17.15 as it \
    now reads speaks of the amount and conditions of bail and gives no power to require cash. \
    No court decision departing from it was found in the downloaded opinions."

/-- `s17_02_mayReceive` and `refund_two_takers` depend on this. -/
def namedWithoutReceipt : OpenQuestion where
  sections := [(.CR, "17.02")]
  question := "A person in whose name a receipt was issued cannot produce it, and no other \
    person can. Is the cash refunded to that person under art. 17.02(1), or to the defendant \
    under (2)?"
  assumed := "Either qualifies on the words: (1) does not ask that the receipt be produced \
    (`s17_02_mayReceive`)."

/-- `s20A_304_b_released` depends on this. -/
def heldWithoutCapias : OpenQuestion where
  sections := [(.CR, "20A.304")]
  question := "A defendant at large when the indictment was presented comes into custody or \
    gives bond without a capias being served. May the indictment be made public and entered?"
  assumed := "Not under the words: art. 20A.304(b) waits until the capias is served and the \
    defendant is placed in custody or under bond (`s20A_304_b_released`)."

/-- `s35_03_mayExcuse` and `no_economic_excuse_without_parties` depend on this. -/
def economicExcuse : OpenQuestion where
  sections := [(.CR, "35.03"), (.GV, "62.110")]
  question := "Does Gov't Code § 62.110(c), which bars excusing a prospective juror for an \
    economic reason unless every party is present and approves, limit excuses under art. 35.03?"
  assumed := "Yes: an excuse for an economic reason under art. 35.03 needs each party of \
    record present and approving (`s35_03_mayExcuse`)."

def economicExcuse_ruling : Ruling economicExcuse where
  citation := "Jasper v. State, 61 S.W.3d 413, 424 (Tex. Crim. App. 2001)"
  opinion := 1588935
  court := .highest
  words := "The only statutory restriction on excuses is that an excuse cannot be given for \
    “an economic reason” without the presence and approval of both parties."
  holding := "Gov't Code § 62.110(c) restricts excuses under art. 35.03. Weighing harm from \
    excuses given in the defendant's absence, the Court applied it and found that neither \
    excuse was for an economic reason."
  changed := true
  currency := "Art. 35.03 and Gov't Code § 62.110 were amended in 2005. Section 62.110(c) as it \
    now reads still bars the excuse unless each party of record is present and approves."

/-- `s35_11_mustShuffle` depends on this. Courts of appeals repeat that a request
is timely if made before voir dire begins (*Wamsley v. State* (Tex. App.—Fort
Worth 2008), citing *Latham*), as background and not as the point decided. -/
def shuffleTiming : OpenQuestion where
  sections := [(.CR, "35.11")]
  question := "Art. 35.11 sets no time. By when must a party demand a jury shuffle?"
  assumed := "Before voir dire begins (`s35_11_mustShuffle`)."

/-- `s35_11_mustShuffle` depends on this. The point is not open: *Jones v. State*,
833 S.W.2d 146, 149 (Tex. Crim. App. 1992), allows one shuffle, at the request of
either side. The Court of Criminal Appeals says so of *Jones* in footnote 24 of
the opinion at CourtListener 2451810, and *Ford v. State*, 73 S.W.3d 923 (2002),
cites *Jones* for it (in an opinion joined by four of the eight judges taking part;
a fifth concurred in the result). No `Ruling` is recorded, and the stub stays, only
because *Jones* itself is not on disk and those two passages report the holding
without deciding it. -/
def secondShuffle : OpenQuestion where
  sections := [(.CR, "35.11")]
  question := "After a shuffle on one side's demand, may the other side demand another?"
  assumed := "No: one shuffle in the case, as Jones v. State held (`s35_11_mustShuffle`)."

/-- `s35_23_rule` depends on this. -/
def separationAfterCharge : OpenQuestion where
  sections := [(.CR, "35.23")]
  question := "In a felony case art. 35.23 lets the court permit separation 'until' the charge \
    is given. After the charge, with no order that the jury not separate, may the court permit it?"
  assumed := "Yes (`s35_23_rule`): the article provides for an order forbidding separation \
    after the charge."

/-- `s35_23_rule` depends on this. -/
def misdemeanorMotion : OpenQuestion where
  sections := [(.CR, "35.23")]
  question := "Must the court, on a party's motion after the charge, keep a misdemeanor jury \
    together?"
  assumed := "No (`s35_23_rule`): in misdemeanor cases the court may permit separation at any \
    time before the verdict."

def cashOnlyBail_ruling : Ruling cashOnlyBail where
  citation := "Ex parte Deaton, 582 S.W.2d 151, 152-53 (Tex. Crim. App. 1979)"
  opinion := 1522556
  court := .highest
  words := "It does not grant to the court the authority to deny a defendant the right of posting a \
    surety bond in a bailable case"
  holding := "A court may not require a cash bond in place of a bond with sureties (Deaton, bond pending \
    appeal). Ex parte Rodriquez, 583 S.W.2d 792, says the same of pretrial bail."
  changed := false
  currency := "Art. 17.02 was amended in 2011, 2015 and 2021; the proviso letting the defendant deposit \
    cash 'in lieu of having sureties' still gives the choice to the defendant. Art. 23.05(a) \
    is a separate statutory exception."

theorem namedWithoutReceipt_settled : Settled namedWithoutReceipt := sorry
theorem heldWithoutCapias_settled : Settled heldWithoutCapias := sorry

def shuffleTiming_ruling : Ruling shuffleTiming where
  citation := "Williams v. State, 719 S.W.2d 573, 575 (Tex. Crim. App. 1986)"
  opinion := 2409793
  court := .highest
  words := "To be timely the motion to shuffle must be presented or urged prior to the commencement of \
    the voir dire examination of the jury panel assigned to the case"
  holding := "A shuffle must be urged before voir dire of the assigned panel begins. In a non-capital \
    case voir dire begins when the State is recognized and starts its examination (Williams). \
    In a capital case, with the venire seated and the defendant given a chance to ask, it \
    begins when the trial judge starts the art. 35.17 examination of the panel; a party also \
    has no right to wait until juror questionnaires are reviewed (Davis v. State, 782 S.W.2d \
    211, 214-15 (Tex. Crim. App. 1989))."
  changed := false
  currency := "Art. 35.11 was amended in 1991 (method of random selection). The amendment sets no \
    different time for the motion."

theorem secondShuffle_settled : Settled secondShuffle := sorry
theorem separationAfterCharge_settled : Settled separationAfterCharge := sorry
theorem misdemeanorMotion_settled : Settled misdemeanorMotion := sorry

end CaseLaw

end TxLaw.Rules.CR.JurorChallengesAndBailBonds
