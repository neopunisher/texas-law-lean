import TxLaw.CourtRules.PetitionForReview

/-!
# The petition deadline in the cases: *Hartman* and *Locke*

*City of San Antonio v. Hartman*, 201 S.W.3d 667 (Tex. 2006): when the rules
gave no time for a motion for en banc reconsideration, one could be filed while
the court of appeals had plenary power, and so could move the petition
deadline. *Ellis v. Prince* (Tex. Dec. 4, 2026) holds that the 2021 amendment of
Rule 49.5 filled that gap, so the reasoning no longer applies.

*United States v. Locke*, 471 U.S. 84 (1985): a filing deadline must be
enforced.

Neither opinion is on disk; both are taken as *Ellis* states them.
-/

namespace TxLaw.Precedent.PetitionDeadline

open TxLaw.Authority TxLaw.Rules TxLaw.CourtRules.PetitionForReview

/-- Source: the Dec. 4 opinion's account of *Hartman*. -/
def hartman : Node :=
  { key := "201_SW3d_667", kind := .precedent
    cite := "City of San Antonio v. Hartman, 201 S.W.3d 667 (Tex. 2006)"
    supplies := "Under the rules before 2021, with no express time for en banc reconsideration, a motion filed while the court of appeals had plenary power extended the time to petition."
    source := "data/raw/scotx/2026-12-04/txt/250939pc.txt"
    words := "a motion for en banc reconsideration could be filed at any time during the same period"
    restsOn := ["TRAP-53.7"] }

/-- Source: the Dec. 4 opinion's quotation of *Locke*. -/
def locke : Node :=
  { key := "471_US_84", kind := .precedent
    cite := "United States v. Locke, 471 U.S. 84, 101 (1985)"
    supplies := "A filing deadline must be enforced if it is to mean anything."
    source := "data/raw/scotx/2026-12-04/txt/250939pc.txt"
    words := "[I]f the concept of a filing deadline is to have any content, the deadline must be enforced." }

/-- Which text of Rule 49 the question is asked under. -/
inductive EnBancRules where
  /-- No express deadline for a motion for en banc reconsideration (*Hartman*). -/
  | noExpressDeadline
  /-- Rule 49.5 as amended in 2021: within the time of Rule 49.1. -/
  | deadline49_5
  deriving DecidableEq, Repr

/-- Is the motion one that moves the petition deadline? `plenaryEnds` is the
last day of the court of appeals' plenary power; it matters only under the old
text, and there only for a motion that asks for en banc reconsideration. -/
def motionTimely (rules : EnBancRules) (plenaryEnds : Day) (a : Appeal) (m : Motion) : Bool :=
  match rules with
  | .deadline49_5 => TxLaw.CourtRules.PetitionForReview.motionTimely a m
  | .noExpressDeadline =>
      TxLaw.CourtRules.PetitionForReview.motionTimely a m ||
        (m.enBanc && decide (m.filed ≤ plenaryEnds))

/-- The last day to petition under the given text of Rule 49. -/
def petitionLastDay (rules : EnBancRules) (plenaryEnds : Day) (a : Appeal) : Option Day :=
  petitionLastDayWith (motionTimely rules plenaryEnds a) a

/-- Is the petition on time under the given text? -/
def petitionTimely (rules : EnBancRules) (plenaryEnds : Day) (a : Appeal) (filed : Day) : Bool :=
  match petitionLastDay rules plenaryEnds a with
  | some d => decide (filed ≤ d)
  | none => true

/-- Under the amended rule, plenary power makes no difference. -/
theorem plenary_power_irrelevant (p q : Day) (a : Appeal) :
    petitionLastDay .deadline49_5 p a = petitionLastDay .deadline49_5 q a := rfl

/-- And the amended rule is the rule as `CourtRules.PetitionForReview` has it. -/
theorem amended_is_current (p : Day) (a : Appeal) :
    petitionLastDay .deadline49_5 p a =
      TxLaw.CourtRules.PetitionForReview.petitionLastDay a := rfl

/-- What a late petitioner loses by enforcement of the deadline. -/
structure LostClaim where
  /-- The dismissal under review was without prejudice. -/
  dismissedWithoutPrejudice : Bool
  /-- The claim can still be brought: limitations has not run on it. -/
  claimSurvives : Bool
  deriving DecidableEq, Repr

/-- May lateness be excused because a claim would otherwise be lost? *Ellis*
answers no "at least under these circumstances" — dismissal without prejudice,
and a claimant whose disability keeps limitations from running. `some false`:
not excused. `none`: *Ellis* leaves the case open. -/
def excusedForLostClaim (c : LostClaim) : Option Bool :=
  if c.dismissedWithoutPrejudice && c.claimSurvives then some false else none

/-- `excusedForLostClaim` has no `some true`: by construction, no holding here
excuses a late filing. -/
theorem never_excused (c : LostClaim) : excusedForLostClaim c ≠ some true := by
  unfold excusedForLostClaim
  split <;> simp

end TxLaw.Precedent.PetitionDeadline
