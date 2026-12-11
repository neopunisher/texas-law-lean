import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 30: the rest of the noise chapter

Written from the printed code (Supplement No. 92; Chapter 30 as amended by
Ord. No. 2022-399). `TxLaw.Rules.Houston.Noise` already writes out §§ 30-1,
30-2, 30-5, 30-8, 30-9, 30-16 and 30-17; this file writes out the others with
rules in them, in three passes:

1. **Types** – calendar days, seconds of the day, the facts of a permit and of
   a revocation case.
2. **The text** – the nuisance sections that stand apart from the decibel
   limits (§§ 30-3, 30-4); the meter (§ 30-6); amplified sound in vehicles and
   its mobile-stage defense (§ 30-7); denial and appeal (§ 30-10); suspension,
   revocation and the sound impact plan (§ 30-11); the one-year wait (§ 30-12);
   transfer, display and changes (§§ 30-13 to 30-15).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **No notice period, but a ten-day plan deadline.** § 30-11(a) requires
  written notice of the hearing's "date, time and place" but sets no time
  before the hearing; § 30-11(e) lets an annual or commercial permittee offer a
  sound impact plan "Not later than the tenth calendar day before" the
  hearing. Notice that arrives nine days ahead leaves no day on which the plan
  is timely (`late_notice_forecloses_plan`). Nothing closes the gap: § 1-9,
  which § 30-10(c) invokes for denials, governs only actions on criminal
  convictions and also sets no period between notice and hearing; § 1-2's
  computation of time only says how a stated period is counted.
* **The plan is for two kinds of permit, the consequence for one.** § 30-11(e)
  opens the plan to "the holder of an annual or commercial establishment
  permit", but (g) says failure to follow it "may result in the immediate
  suspension or revocation of the commercial establishment's sound
  amplification permit"; for an annual permit the text names no consequence
  (`annual_plan_failure_unnamed`).
* **Suspension only for one ground.** § 30-11(h) bars suspension on grounds
  (1), (2) or (4), so a permit issued in error, or obtained with false
  information, or after two convictions, can only be revoked or left alone
  (`suspension_only_for_noncompliance`); and revocation for an erroneous
  issue carries no § 30-12 wait (`error_revocation_no_wait`).
* **Within the levels is no defense** to the animal and vehicle nuisances
  (§§ 30-3, 30-4: "regardless of whether the sound ... is within the
  permissible levels specified in section 30-5") (`levels_no_defense`).

Choices, each marked "**A choice:**" where made.

Not modelled: whether a sound "unreasonably disturbs" (§ 30-3), is "loud and
unreasonable" (§ 30-4), "disturbs the peace" or is "plainly audible" (§ 30-7) —
Bool inputs; hearing procedure (§ 30-11(c)–(d), (f), (j)); the regulations
(§ 30-18). The penalty is § 30-17, written out in `Noise.lean`. A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch30NoiseMore

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state section § 30-2(c) defers to, and the state authority for
enforcing municipal ordinances. -/
def cites : List (Code × String) := [(.HS, "437.029"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["30-3", "30-4", "30-6", "30-7", "30-10", "30-11", "30-12", "30-13", "30-14", "30-15"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Seconds since midnight are Common's `hms`; `k` days after `d` is Common's `d.plus k`. -/

/-- Same day next year. -/
def yearAfter (d : Day) : Day := anniversary d 1

/-- § 30-1 "Daytime hours means the hours between 8 a.m. on one day and
10 p.m. the same day" (as in `Noise.Daytime`; both ends included). -/
def daytime (s : Nat) : Bool := inWindow (hms 8 0 0) (hms 22 0 0) s

/-! ## 2. The text -/

/-! ### Nuisances apart from the limits: §§ 30-3, 30-4 -/

/-- § 30-3: keeping an animal or bird whose "frequent or long and continued
sound ... unreasonably disturbs" ordinary neighbors, "regardless of whether
the sound ... is within the permissible levels". `withinLevels` is accepted
and ignored. -/
def animalOffense (frequentOrContinued unreasonablyDisturbs _withinLevels : Bool) : Bool :=
  frequentOrContinued && unreasonablyDisturbs

/-- § 30-4: a vehicle "so out of repair or so loaded" that it makes "loud and
unreasonable grating, grinding, rattling, or squeaking", likewise regardless of
the levels. -/
def vehicleOffense (disrepairOrLoad loudUnreasonable _withinLevels : Bool) : Bool :=
  disrepairOrLoad && loudUnreasonable

/-! ### The meter: § 30-6 -/

/-- § 30-6: "a Type 1 or Type 2 calibrated sound level meter utilizing the
A-weighting scale and the slow meter response", with a windscreen. -/
structure Meter where
  type : Nat
  calibrated : Bool
  aWeighting : Bool
  slowResponse : Bool
  windscreen : Bool

def measurementValid (m : Meter) : Bool :=
  (m.type == 1 || m.type == 2) && m.calibrated && m.aWeighting && m.slowResponse && m.windscreen

/-! ### Amplified sound in vehicles: § 30-7 -/

/-- § 30-7(a): sound from a vehicle's amplifier that "disturbs the peace,
quiet, and comfort of the neighboring inhabitants, or is plainly audible at a
distance of 50 feet". Feet at which it is plainly audible (0: nowhere). -/
def vehicleSoundOffense (disturbsPeace : Bool) (audibleAtFeet : Nat) : Bool :=
  disturbsPeace || 50 ≤ audibleAtFeet

/-- § 30-7(b): the affirmative defense: a mobile sound stage "used on a
stationary basis at a location not situated upon any street ... during
daytime hours for an event", and in compliance with the rest of the chapter. -/
def mobileStageDefense (stationary offStreet event compliant : Bool) (s : Nat) : Bool :=
  stationary && offStreet && event && compliant && daytime s

def vehicleSoundGuilty (disturbsPeace : Bool) (audibleAtFeet : Nat)
    (stationary offStreet event compliant : Bool) (s : Nat) : Bool :=
  vehicleSoundOffense disturbsPeace audibleAtFeet &&
    !mobileStageDefense stationary offStreet event compliant s

/-! ### Denial and appeal: § 30-10 -/

/-- § 30-10(b)–(c): an appeal "not later than 15 days following the date of the
director's decision" (on the first or the amended application). -/
def appealTimely (decision filed : Day) : Bool := withinDaysStrict decision filed 15

/-- § 30-10(d): the hearing officer "shall render a decision within 30 days from
the date of the filing of the appeal". -/
def appealDecisionDue (filed : Day) : Day := periodEndStrict filed 30

/-- § 30-10(c): a curable defect may be cured by an amended application in
lieu of appeal; the clock restarts with the decision on it. The last day to
appeal, from the decision that ended the matter. -/
def lastAppealDay (firstDecision : Day) (amendedDecision : Option Day) : Day :=
  periodEndStrict (amendedDecision.getD firstDecision) 15

/-! ### Suspension and revocation: §§ 30-11, 30-12 -/

/-- § 30-11(b): the grounds. -/
inductive Ground where
  /-- (1) "The permit was issued in error" -/
  | issuedInError
  /-- (2) "materially false or incomplete information" -/
  | falseInformation
  /-- (3) "failed to comply with any applicable provisions" -/
  | noncompliance
  /-- (4) two or more convictions or deferred pleas "within a 36 month period" -/
  | twoConvictions
  deriving DecidableEq, Repr

/-- § 30-11(b)(4): two or more convictions or pleas for deferred disposition
"within a 36 month period". Months before now of each. Any 36-month period
counts, not only the one ending now: two that fall less than 36 months apart.
**A choice:** two exactly 36 months apart are not "within" one period. -/
def twoWithin36 : List Nat → Bool
  | [] => false
  | a :: rest => rest.any (fun b => (if a ≤ b then b - a else a - b) < 36) || twoWithin36 rest

/-- The permit held. -/
inductive Permit where
  | daily | extendedDaily | annual | commercialEstablishment
  deriving DecidableEq, Repr

/-- § 30-11(e): who may offer a sound impact plan. -/
def mayOfferPlan : Permit → Bool
  | .annual | .commercialEstablishment => true
  | _ => false

/-- § 30-11(e): a plan "Not later than the tenth calendar day before a
suspension or revocation hearing". -/
def planTimely (submitted hearing : Day) : Bool := daysBefore 10 submitted hearing

/-- § 30-11(a): notice gives the "date, time and place of the hearing"; no time
is set between notice and hearing. Is there any day, from notice on, on which a
plan is still timely? -/
def planPossible (noticeReceived hearing : Day) : Bool := daysBefore 10 noticeReceived hearing

/-- § 30-11(g): a curing plan replaces suspension or revocation with "a period
of time not to exceed 90 days". -/
def planPeriodOk (days : Nat) : Bool := days ≤ 90

/-- § 30-11(g): what the text names as the consequence of failing an approved
plan, by permit. -/
def planFailureConsequenceNamed : Permit → Bool
  | .commercialEstablishment => true
  | _ => false

/-- What the hearing officer may order. -/
inductive Outcome where
  | none
  | suspend (days : Nat)
  | revoke
  | plan (days : Nat)
  deriving DecidableEq, Repr

/-- § 30-11(g)–(h): an order is allowed if a plan is ordered only when offered
and for at most 90 days, and a suspension is for at most 180 days and "may not
be ordered if the grounds are based upon items (1), (2), or (4)". -/
def orderAllowed (g : Ground) (p : Permit) (planOffered : Bool) : Outcome → Bool
  | .none | .revoke => true
  | .suspend d => d ≤ 180 && g == .noncompliance
  | .plan d => planOffered && mayOfferPlan p && planPeriodOk d

/-- § 30-12: after revocation on grounds (2), (3) or (4), "a period of one year
from the date the revocation became final". The first day to reapply. -/
def reapplyFrom (g : Ground) (final : Day) : Day :=
  match g with
  | .issuedInError => final
  | _ => yearAfter final

/-- § 30-11(i): no refund of any part of any fee. -/
def refund (_fee : Cents) : Cents := 0

/-! ### Transfer, display, changes: §§ 30-13 to 30-15 -/

/-- § 30-13(b): a permit is "null and void" if the permittee changes its name,
moves its location or route, or changes its business structure, ownership or
operator. -/
def permitVoid (nameChanged moved structureChanged : Bool) : Bool :=
  nameChanged || moved || structureChanged

/-- § 30-14: "Any failure to display a permit shall create the presumption
that no permit ... has been issued." -/
def presumedUnpermitted (displayed : Bool) : Bool := !displayed

/-- § 30-15: changes reported "within ten calendar days". -/
def changeReportTimely (changed reported : Day) : Bool := withinDaysStrict changed reported 10

/-! ## 3. Statements and proofs -/

/-- §§ 30-3, 30-4: being within the § 30-5 levels changes nothing. -/
theorem levels_no_defense (a b : Bool) :
    animalOffense a b true = animalOffense a b false ∧
    vehicleOffense a b true = vehicleOffense a b false := ⟨rfl, rfl⟩

/-- A Type 3 meter, or fast response, does not give a valid measurement. -/
example : measurementValid ⟨2, true, true, true, true⟩ = true ∧
    measurementValid ⟨3, true, true, true, true⟩ = false ∧
    measurementValid ⟨1, true, true, false, true⟩ = false := by decide

/-- A car stereo plainly audible at 50 feet is an offense; at 49 feet, only if
it disturbs the peace. -/
example : vehicleSoundOffense false 50 = true ∧ vehicleSoundOffense false 49 = false := by decide

/-- A stationary off-street sound stage at an afternoon event has the defense;
at 10:30 p.m. it does not. -/
example : vehicleSoundGuilty false 200 true true true true (hms 15 0 0) = false ∧
    vehicleSoundGuilty false 200 true true true true (hms 22 30 0) = true := by decide

/-- The defense never covers a vehicle parked on a street. -/
theorem stage_on_street_no_defense (d : Bool) (f : Nat) (st ev c : Bool) (s : Nat)
    (h : vehicleSoundOffense d f = true) :
    vehicleSoundGuilty d f st false ev c s = true := by
  simp [vehicleSoundGuilty, mobileStageDefense, h]

/-- A denial on May 1 may be appealed through May 16; the hearing officer then
decides by June 15. -/
example : appealTimely (date 2026 5 1) (date 2026 5 16) = true ∧
    appealTimely (date 2026 5 1) (date 2026 5 17) = false ∧
    appealDecisionDue (date 2026 5 16) = date 2026 6 15 := by decide

/-- Curing first moves the appeal deadline to 15 days after the second decision. -/
example : lastAppealDay (date 2026 5 1) (some (date 2026 6 1)) = date 2026 6 16 := by decide

/-- Notice received nine days before the hearing leaves no timely day for a
sound impact plan; ten days leaves exactly one. -/
theorem late_notice_forecloses_plan :
    planPossible (date 2026 6 1) (date 2026 6 10) = false ∧
    planPossible (date 2026 6 1) (date 2026 6 11) = true ∧
    planTimely (date 2026 6 1) (date 2026 6 11) = true ∧
    planTimely (date 2026 6 2) (date 2026 6 11) = false := by decide

/-- Whenever notice comes fewer than ten days ahead, no submission from notice
on is timely. -/
theorem no_timely_plan_after_late_notice (notice hearing submitted : Day)
    (h : planPossible notice hearing = false) (hs : notice.n ≤ submitted.n) :
    planTimely submitted hearing = false := by
  simp [planPossible, planTimely, daysBefore] at *; omega

/-- An annual permit holder may offer a plan, but the text names the
consequence of failing one only for commercial establishment permits. -/
theorem annual_plan_failure_unnamed :
    mayOfferPlan .annual = true ∧ planFailureConsequenceNamed .annual = false ∧
    planFailureConsequenceNamed .commercialEstablishment = true := by decide

/-- A suspension is allowed only on the noncompliance ground. -/
theorem suspension_only_for_noncompliance (g : Ground) (p : Permit) (o : Bool) (d : Nat)
    (h : orderAllowed g p o (.suspend d) = true) : g = .noncompliance := by
  simp [orderAllowed] at h; exact h.2

/-- A daily permit holder cannot be given a plan. -/
example : orderAllowed .noncompliance .daily true (.plan 30) = false := by decide

/-- 181 days of suspension is too long; 91 days of plan is too long. -/
example : orderAllowed .noncompliance .annual true (.suspend 181) = false ∧
    orderAllowed .noncompliance .annual true (.plan 91) = false ∧
    orderAllowed .noncompliance .annual true (.plan 90) = true := by decide

/-- Two convictions 50 and 15 months ago (35 apart) count, even though the
first is outside the last 36 months; 51 and 15 (36 apart) do not; one alone
never does. -/
example : twoWithin36 [50, 15] = true ∧ twoWithin36 [51, 15] = false ∧
    twoWithin36 [60, 3, 51] = true ∧ twoWithin36 [5] = false := by decide

/-- A revocation final on March 1, 2026 for noncompliance: reapply from March 1,
2027; for an erroneous issue, at once. -/
theorem error_revocation_no_wait :
    reapplyFrom .noncompliance (date 2026 3 1) = date 2027 3 1 ∧
    reapplyFrom .issuedInError (date 2026 3 1) = date 2026 3 1 := by decide

/-- Moving the business voids the permit. -/
example : permitVoid false true false = true := by decide

/-- A change on June 1 is reported in time through June 11. -/
example : changeReportTimely (date 2026 6 1) (date 2026 6 11) = true ∧
    changeReportTimely (date 2026 6 1) (date 2026 6 12) = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def noticeBeforeHearing : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 30-11(a), (e): how long before a suspension or revocation \
    hearing must notice be given, when the permittee's right to offer a sound impact plan \
    ends on the tenth calendar day before the hearing?"
  assumed := "No period is modelled; `late_notice_forecloses_plan` shows the consequence."

theorem noticeBeforeHearing_settled : Settled noticeBeforeHearing := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch30NoiseMore
