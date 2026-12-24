import TxLaw.Rules.Core

/-!
# Transportation Code § 545.401: reckless driving

From the official text, current through 2025 (enacted by Acts 1995, 74th Leg.,
ch. 165).

**What turns on the words.** (c)(1) leaves a paid parking lot out of the
business parking areas, but (c)(2) reaches any "highway or other public place",
so a paid lot that is a public place is still covered
(`paid_public_lot_is_covered`).

**Modelled.** (a)–(c), and the doubled fine of § 542.404(a)–(b) in a
"construction or maintenance work zone" (§ 472.022(e)(2)) when workers are
present. § 542.404(a) speaks of "any written notice to appear issued", which may
or may not require that one was issued; read here as conditioning only a notice
that exists (`a404`, `CaseLaw.noNoticeIssued`).

**Not modelled.** What is wilful or wanton, and what is a public place
(findings); what the Texas Manual on Uniform Traffic Control Devices counts as
"mobile operations"; (d), on people working on a highway. A reading aid, not
legal advice.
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

/-- Where and when the offense was committed, as § 542.404(a) asks, with the
"construction or maintenance work zone" that § 542.404(b) takes from
§ 472.022(e)(2). The default is no work zone. -/
structure WorkZone where
  /-- § 472.022(e)(2)(A): a portion of a highway or street "where highway
  construction or maintenance is being undertaken, other than mobile operations" -/
  underWork : Bool := false
  /-- § 472.022(e)(2)(B)(i): marked by signs "indicating that it is a construction
  or maintenance work zone" -/
  signsZone : Bool := false
  /-- § 472.022(e)(2)(B)(ii): signs "indicating where the zone begins and ends" -/
  signsBounds : Bool := false
  /-- § 472.022(e)(2)(B)(iii): signs "stating: 'Fines double when workers present.'" -/
  signsDouble : Bool := false
  /-- § 542.404(a): "when workers are present" -/
  workersPresent : Bool := false
  /-- § 542.404(a): "any written notice to appear issued for the offense states on
  its face that workers were present". `none`: no notice was issued; `some b`: one
  was, and `b` says whether it states that. -/
  notice : Option Bool := none
  deriving DecidableEq, Repr

/-- § 472.022(e)(2): a "construction or maintenance work zone" is (A) under work
and (B) marked by all three signs. -/
def zone472 (z : WorkZone) : Bool := z.underWork && z.signsZone && z.signsBounds && z.signsDouble

/-- § 542.404(a): committed in such a zone "when workers are present and any written
notice to appear issued for the offense states on its face that workers were
present". **A choice:** "any written notice ... issued" conditions only a notice
that exists, so where none was issued (`notice = none`) the fine still doubles.
Recorded in `CaseLaw.noNoticeIssued`. No exception applies: § 545.401 is not among
those (a) leaves out, and (c) concerns speed limits. -/
def a404 (z : WorkZone) : Bool := zone472 z && z.workersPresent && z.notice != some false

/-- (b)(1)–(3): the most the fine (in cents) and the jail term (in days) may be;
either or both. § 542.404(a)(2) doubles the fine; (a)(1) doubles a minimum fine,
and (b) sets none. -/
def maxFineCents (z : WorkZone) : Cents := if a404 z then 400_00 else 200_00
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

/-- The fine is doubled only in a § 472.022 work zone with workers present. -/
theorem doubled_needs_zone_and_workers (z : WorkZone) (h : maxFineCents z = 400_00) :
    zone472 z = true ∧ z.workersPresent = true := by
  unfold maxFineCents at h
  split at h
  · next ha =>
      simp only [a404, Bool.and_eq_true] at ha
      exact ha.1
  · exact absurd h (by decide)

/-- A marked work zone with workers present; no notice to appear unless set. -/
def atWork : WorkZone :=
  { underWork := true, signsZone := true, signsBounds := true, signsDouble := true,
    workersPresent := true }

example : zone472 atWork = true ∧ zone472 {} = false := by decide
example : maxFineCents {} = 200_00 ∧ maxJailDays = 30 := by decide
-- Workers noted on the notice: doubled.
example : maxFineCents { atWork with notice := some true } = 400_00 := by decide
-- A notice issued without that statement: not doubled.
example : maxFineCents { atWork with notice := some false } = 200_00 := by decide
-- No notice issued at all: doubled, on the recorded reading (`CaseLaw.noNoticeIssued`).
example : maxFineCents atWork = 400_00 := by decide
-- No sign "Fines double when workers present": not a § 472.022 work zone.
example : maxFineCents { atWork with signsDouble := false } = 200_00 := by decide
-- A marked zone with no workers present.
example : maxFineCents { atWork with workersPresent := false } = 200_00 := by decide

namespace CaseLaw

/-- `a404`, and through it `maxFineCents`. -/
def noNoticeIssued : OpenQuestion where
  sections := [(.TN, "542.404"), (.TN, "545.401")]
  question := "Under § 542.404(a) ('and any written notice to appear issued for the offense \
    states on its face that workers were present'), does the fine for an offense under \
    § 545.401 double when no written notice to appear was issued, or only when a notice was \
    issued and says so?"
  assumed := "It doubles with no notice: the words condition any notice that is issued and \
    do not require one (`a404`)."

theorem noNoticeIssued_settled : Settled noNoticeIssued := sorry

end CaseLaw

end TxLaw.Rules.TN.RecklessDriving
