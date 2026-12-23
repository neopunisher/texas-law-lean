import TxLaw.Rules.Core

/-!
# Transportation Code § 545.401: reckless driving

From the official text, current through 2025 (enacted by Acts 1995, 74th Leg.,
ch. 165).

**What turns on the words.** (c)(1) leaves a paid parking lot out of the
business parking areas, but (c)(2) reaches any "highway or other public place",
so a paid lot that is a public place is still covered
(`paid_public_lot_is_covered`).

**Modelled.** (a)–(c), and the doubled fine of § 542.404 in a work zone.

**Not modelled.** What is wilful or wanton, and what is a public place
(findings); (d), on people working on a highway. A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.TN.RecklessDriving

/-- Where the driving was. (c) -/
structure Place where
  /-- "a highway or other public place". (c)(2) -/
  highwayOrPublicPlace : Bool := false
  /-- "a private access way or parking area provided for a client or patron by a
  business". (c)(1) -/
  businessPatronArea : Bool := false
  /-- "private residential property". (c)(1) -/
  privateResidential : Bool := false
  /-- "a garage or parking lot for which a charge is made". (c)(1) -/
  paidParking : Bool := false
  deriving DecidableEq, Repr

/-- (c)(1)–(2). -/
def covered (p : Place) : Bool :=
  p.highwayOrPublicPlace ||
    (p.businessPatronArea && !p.privateResidential && !p.paidParking)

/-- (a): drives "in wilful or wanton disregard for the safety of persons or
property", where (c) applies the section. -/
def offense (drives wilfulOrWantonDisregard : Bool) (p : Place) : Bool :=
  drives && wilfulOrWantonDisregard && covered p

/-- § 542.404(a): committed "in a construction or maintenance work zone when
workers are present", and a written notice to appear "states on its face that
workers were present". -/
structure WorkZone where
  inZoneWithWorkers : Bool := false
  noticeStatesWorkers : Bool := false
  deriving DecidableEq, Repr

/-- (b)(1)–(3): the most the fine (in cents) and the jail term (in days) may be;
either or both. § 542.404(a)(2) doubles the fine. -/
def maxFineCents (z : WorkZone) : Cents :=
  if z.inZoneWithWorkers && z.noticeStatesWorkers then 400_00 else 200_00
def maxJailDays : Nat := 30

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "545.401"), (.TN, "542.001"), (.TN, "542.004"), (.TN, "542.404"), (.TN, "472.022")]

#guard citesExist cites

theorem paid_public_lot_is_covered :
    covered { highwayOrPublicPlace := true, businessPatronArea := true, paidParking := true }
      = true := by decide

/-- Away from public places, a home's driveway is outside the section. -/
theorem private_home_not_covered (p : Place) (hp : p.highwayOrPublicPlace = false)
    (hr : p.privateResidential = true) : covered p = false := by
  simp [covered, hp, hr]

example : offense true true { highwayOrPublicPlace := true } = true := by decide
example : offense true true { businessPatronArea := true } = true := by decide
example : offense true true { businessPatronArea := true, paidParking := true } = false := by
  decide
example : offense true false { highwayOrPublicPlace := true } = false := by decide
example : maxFineCents {} = 200_00 ∧
    maxFineCents { inZoneWithWorkers := true, noticeStatesWorkers := true } = 400_00 ∧
    maxFineCents { inZoneWithWorkers := true } = 200_00 := by decide

end TxLaw.Rules.TN.RecklessDriving
