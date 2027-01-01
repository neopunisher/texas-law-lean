import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code ch. 14: suits by inmates

§§ 14.001–14.005, from the official text, current through 2025.

**Modelled.** Scope (§ 14.002), the grounds to dismiss (§ 14.003(a), (b)), the
affidavit of previous filings (§ 14.004) and the grievance deadline and stay
(§ 14.005).

**Not modelled.** §§ 14.006–14.014 (fees, trust account, review); whether a
claim is in fact frivolous, and when a paper is "filed" when mailed. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.CP.InmateLitigation

/-! ## § 14.002: scope -/

inductive Court where
  | district | county | justice | smallClaims | courtOfAppeals | supreme | criminalAppeals | federal
  deriving DecidableEq, Repr

/-- (a) and (b). -/
def applies (byInmate : Bool) (court : Court) (povertyAffidavit familyCode : Bool) : Bool :=
  byInmate && court != .federal && povertyAffidavit && !familyCode

/-! ## § 14.003: dismissal -/

structure Findings where
  povertyAllegationFalse : Bool := false
  frivolousOrMalicious : Bool := false
  knowinglyFalseAffidavit : Bool := false
  deriving DecidableEq, Repr

/-- (a): the court "may dismiss" if it finds one of the three. -/
def mayDismiss (f : Findings) : Bool :=
  f.povertyAllegationFalse || f.frivolousOrMalicious || f.knowinglyFalseAffidavit

/-- (b): what the court "may consider" on frivolousness. -/
inductive Consideration where
  | slightChance | noArguableBasis | cannotProveFacts | repeatsPreviousClaim
  deriving DecidableEq, Repr

/-- (c)–(d): a filed motion for a hearing suspends discovery. -/
def discoverySuspended (motionFiled hearingHeld : Bool) : Bool := motionFiled && !hearingHeld

/-! ## § 14.004: previous filings -/

/-- One earlier suit the inmate brought without a lawyer. -/
structure Previous where
  familyCode : Bool := false
  represented : Bool := false
  factsStated : Bool := true
  nameNumberCourt : Bool := true
  partiesIdentified : Bool := true
  resultStated : Bool := true
  dismissedFrivolous : Bool := false
  affirmanceDateStated : Bool := false
  /-- An appellate order affirmed that dismissal. -/
  affirmed : Bool := false
  deriving DecidableEq, Repr

def mustList (p : Previous) : Bool := !p.familyCode && !p.represented

/-- (a)(2) and (b): the description is complete. -/
def described (p : Previous) : Bool :=
  p.factsStated && p.nameNumberCourt && p.partiesIdentified && p.resultStated &&
    (!p.dismissedFrivolous || p.affirmanceDateStated)

/-- (a)–(c): the affidavit complies. `listed` are those identified. -/
def affidavitComplies (brought listed : List Previous) (certifiedTrustStatement : Bool) : Bool :=
  (brought.filter mustList).all (listed.contains ·) && listed.all described &&
    certifiedTrustStatement

/-! ## § 14.005: grievances -/

/-- (b): filed "before the 31st day after the date the inmate receives the
written decision". -/
def timely (decisionReceived filed : Day) : Bool := filed < decisionReceived.plus 31

inductive Outcome where
  | proceed
  | mustDismiss
  /-- (c): stayed for not more than 180 days. -/
  | stay (through : Day)
  deriving DecidableEq, Repr

/-- § 14.005(b)–(c). `decisionReceived` is `none` while the procedure is not
complete. -/
def grievance (filed : Day) (decisionReceived : Option Day) : Outcome :=
  match decisionReceived with
  | none => .stay (filed.plus 180)
  | some r =>
    if filed < r then .stay (filed.plus 180)
    else if timely r filed then .proceed else .mustDismiss

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "14.001"), (.CP, "14.002"), (.CP, "14.003"), (.CP, "14.004"), (.CP, "14.005"),
   (.CP, "14.006"), (.GV, "501.008")]

#guard citesExist cites

/-- **No poverty affidavit, no chapter 14.** An inmate who pays costs is outside it. -/
theorem paying_inmate_outside (b : Bool) (c : Court) (fam : Bool) :
    applies b c false fam = false := by simp [applies]

/-- **Day 30 is timely and day 31 is not.** -/
theorem thirtieth_day (r : Day) :
    timely r (r.plus 30) = true ∧ timely r (r.plus 31) = false := by
  constructor <;> simp [timely, Day.lt_def, Day.plus]

/-- **Filing early is safer than filing late**: a claim filed before the
decision is stayed, never dismissed under (b). -/
theorem early_never_dismissed (filed r : Day) (h : filed < r) :
    grievance filed (some r) = .stay (filed.plus 180) := by simp [grievance, h]

/-- A Family Code suit need not be listed, and a represented one need not be. -/
example : affidavitComplies [{ familyCode := true }, { represented := true }] [] true = true := by
  decide
example : affidavitComplies [{}] [] true = false := by decide
example : affidavitComplies [{ dismissedFrivolous := true }] [{ dismissedFrivolous := true }] true
    = false := by decide
example : grievance (date 2026 3 31) (some (date 2026 3 1)) = .proceed := by decide
example : grievance (date 2026 4 1) (some (date 2026 3 1)) = .mustDismiss := by decide
example : applies true .district true true = false := by decide

namespace CaseLaw

/-- `grievance`, when the stay runs out. -/
def stayExpires : OpenQuestion where
  sections := [(.CP, "14.005")]
  question := "§ 14.005(c) stays a premature claim 'not to exceed 180 days to permit completion \
    of the grievance system procedure'. What happens if the procedure is still incomplete when \
    the stay ends? The section provides no dismissal for that."
  assumed := "Nothing follows from § 14.005 itself: the block gives only the end of the stay."

theorem stayExpires_settled : Settled stayExpires := sorry

/-- `affirmanceDateStated`. -/
def unappealedDismissal : OpenQuestion where
  sections := [(.CP, "14.004")]
  question := "§ 14.004(b) requires 'the date of the final order affirming the dismissal' for a \
    suit dismissed as frivolous. What must be stated when the dismissal was never appealed?"
  assumed := "The block asks for a date in every case of a frivolous dismissal."

theorem unappealedDismissal_settled : Settled unappealedDismissal := sorry

end CaseLaw

end TxLaw.Rules.CP.InmateLitigation
