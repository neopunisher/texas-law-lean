import TxLaw.Rules.Core

/-!
# Family Code: who may sue over a child, and when an order may change

§§ 102.003, 102.004, 153.002, 153.131 and 156.101, from the official text,
current through 2025 (102.003, 102.004 and 153.002 were amended in 2025).

**Modelled.** Standing (§§ 102.003(a), (c), (d), 102.004(a)–(b-3)), the
parental presumption and its burden (§ 153.002(b), (c)), the managing
conservator presumption (§ 153.131), and the grounds to modify (§ 156.101).

**Not modelled.** § 153.004 (abuse), Chapter 160 limits on a man alleging
paternity (a finding here), § 156.102's one-year bar, and how § 102.003(b)
adds up broken periods (the two days given are the court's answer). A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ConservatorshipAndStanding

/-! ## § 102.003: general standing -/

/-- The persons § 102.003(a)(1)–(8), (10), (12)–(14) name without a time period. -/
inductive Status where
  | parent | childByRepresentative | foreignCustodian | guardian | governmentalEntity
  | dfps | childPlacingAgency | allegedFatherUnderCh160 | relinquishmentDesignee
  deriving DecidableEq, Repr

structure Standing where
  /-- (a)(1)–(8) and (10). -/
  status : List Status := []
  /-- A foster parent, relative or designated caregiver of a child DFPS placed. -/
  dfpsPlacedCaregiver : Bool := false
  /-- (a)(9): first day of "exclusive care, control, and possession". -/
  careSince : Option Day := none
  /-- (a)(9): last day of it. -/
  careUntil : Day := date 2000 1 1
  /-- (a)(11): first day of the DFPS placement in the person's home. -/
  placedSince : Option Day := none
  placedUntil : Day := date 2000 1 1
  /-- (a)(11)(A)–(B): returned under § 263.403, or placed with a parent and the suit dismissed. -/
  returnedOrDismissed : Bool := false
  /-- (a)(12). -/
  fourthDegreeRelative : Bool := false
  bothParentsDeceased : Bool := false
  /-- (a)(13): a verified written statement under § 102.0035 names them. -/
  namedProspectiveAdoptive : Bool := false
  /-- (a)(14) and (d). -/
  intendedParent : Bool := false
  withOrAgainstOtherIntendedParent : Bool := false
  /-- (c): a foster parent approved to adopt, suing to adopt an eligible child. -/
  approvedFosterAdoption : Bool := false
  deriving Repr

/-- "at least six months ending not more than 90 days preceding the date of the
filing". A choice: calendar months, and the period may run up to the filing. -/
def periodCounts (since : Option Day) (ended filed : Day) (months : Nat) : Bool :=
  match since with
  | none => false
  | some s => decide (plusMonths s months ≤ ended) && decide (ended ≤ filed) &&
      decide (filed ≤ ended.plus 90)

/-- (a)(9). -/
def a9 (f : Standing) (filed : Day) : Bool :=
  !f.dfpsPlacedCaregiver && periodCounts f.careSince f.careUntil filed 6

/-- (a)(11). -/
def a11 (f : Standing) (filed : Day) : Bool :=
  f.dfpsPlacedCaregiver && periodCounts f.placedSince f.placedUntil filed 12 &&
    !f.returnedOrDismissed

/-- § 102.003: may this person file an original suit? -/
def generalStanding (f : Standing) (filed : Day) : Bool :=
  !f.status.isEmpty || a9 f filed || a11 f filed ||
    (f.fourthDegreeRelative && f.bothParentsDeceased) || f.namedProspectiveAdoptive ||
    (f.intendedParent && f.withOrAgainstOtherIntendedParent) || f.approvedFosterAdoption

/-! ## § 102.004: relatives and others -/

inductive Relation where
  | grandparent | relativeWithinFourthDegree | other
  deriving DecidableEq, Repr

inductive Relief where
  | managingConservatorship | possessoryConservatorship
  deriving DecidableEq, Repr

/-- § 102.004(a) and (b): an original suit on the extra standing this section gives. -/
def relativeMayFile (who : Relation) (relief : Relief)
    (significantImpairmentNow parentsFiledOrConsented : Bool) : Bool :=
  who != .other && relief == .managingConservatorship &&
    (significantImpairmentNow || parentsFiledOrConsented)

/-- (b-1)–(b-3): leave to intervene in a pending suit. -/
def mayBeAllowedToIntervene (who : Relation) (impairmentIfParentsAppointed
    substantialPastContact eachParentConsents dfpsCaregiver hasA11Standing : Bool) : Bool :=
  impairmentIfParentsAppointed &&
    (who != .other ||
      (substantialPastContact && eachParentConsents && (!dfpsCaregiver || hasA11Standing)))

/-! ## §§ 153.002 and 153.131: the presumptions -/

/-- How strongly a fact has been proved. -/
inductive Proof where
  | none | preponderance | clearAndConvincing
  deriving DecidableEq, Repr

/-- § 153.002(c): in a suit between a parent and a nonparent, has the nonparent
overcome the presumption? The proof is of "significantly impair". -/
def nonparentOvercomes (impairment : Proof) : Bool := impairment == .clearAndConvincing

/-- § 153.002(c)(1)–(2): what an order for the nonparent must state. -/
def orderComplete (grantsNonparent statesFacts statesExtent : Bool) : Bool :=
  !grantsNonparent || (statesFacts && statesExtent)

inductive Appointment where
  | parentSole | parentsJoint | nonparent
  deriving DecidableEq, Repr

/-- § 153.131(a): a parent (or both) unless appointment would significantly
impair the child; "Subject to the prohibition in Section 153.004", a finding. -/
def appointmentPermitted (x : Appointment) (significantImpairment barred153004 : Bool) : Bool :=
  match x with
  | .nonparent => significantImpairment || barred153004
  | _ => !significantImpairment && !barred153004

/-- § 153.131(b): the joint-conservator presumption. -/
def jointPresumption (historyOfFamilyViolence : Bool) : Bool := !historyOfFamilyViolence

/-! ## § 156.101: modification -/

structure Modification where
  bestInterest : Bool
  /-- (a)(1): material and substantial change since the order or the settlement. -/
  materialChange : Bool := false
  /-- (a)(2): the child's age, if the child named a preference in chambers. -/
  preferringChildAge : Option Nat := none
  /-- (a)(3): since when the conservator with the residence right has voluntarily
  given up primary care. -/
  relinquishedSince : Option Day := none
  /-- (b): it was temporary, during deployment, mobilization or military duty. -/
  militaryDuty : Bool := false
  deriving Repr

/-- (a)(3), with (b). -/
def relinquishment (m : Modification) (today : Day) : Bool :=
  !m.militaryDuty && match m.relinquishedSince with
    | none => false
    | some s => decide (plusMonths s 6 ≤ today)

/-- § 156.101(a). -/
def mayModify (m : Modification) (today : Day) : Bool :=
  m.bestInterest && (m.materialChange || (m.preferringChildAge.any (12 ≤ ·)) ||
    relinquishment m today)

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "102.003"), (.FA, "102.004"), (.FA, "153.002"), (.FA, "153.131"), (.FA, "156.101"),
   (.FA, "153.004")]

#guard citesExist cites

/-- **No grandparent or relative files for possessory conservatorship** on § 102.004. -/
theorem no_original_possessory (w : Relation) (i c : Bool) :
    relativeMayFile w .possessoryConservatorship i c = false := by
  cases w <;> cases i <;> cases c <;> rfl

/-- **Preponderance is not enough** against a parent. -/
theorem preponderance_insufficient : nonparentOvercomes .preponderance = false := rfl

/-- **Without best interest nothing modifies**, whatever ground is shown. -/
theorem best_interest_necessary (m : Modification) (t : Day) (h : m.bestInterest = false) :
    mayModify m t = false := by simp [mayModify, h]

/-- **A child's preference needs no changed circumstances.** -/
theorem preference_alone (n : Nat) (h : 12 ≤ n) (t : Day) :
    mayModify { bestInterest := true, preferringChildAge := some n } t = true := by
  simp [mayModify, h]

/-- The two presumptions of § 153.131 part ways on family violence: the
joint-conservator presumption goes, and (a) still permits a parent. -/
theorem violence_leaves_parent_presumption :
    jointPresumption true = false ∧ appointmentPermitted .parentSole false false = true := by
  decide

/-- A foster parent with eleven months has no standing under (a)(11), and (a)(9)
does not help: it excludes DFPS caregivers. -/
example : generalStanding
    { dfpsPlacedCaregiver := true, careSince := some (date 2025 1 1), careUntil := date 2025 12 1,
      placedSince := some (date 2025 1 1), placedUntil := date 2025 12 1 }
    (date 2025 12 1) = false := by decide
example : generalStanding
    { dfpsPlacedCaregiver := true, placedSince := some (date 2024 12 1),
      placedUntil := date 2025 12 1 } (date 2025 12 1) = true := by decide
/-- Six months of care that ended 91 days before filing is too old. -/
example : generalStanding
    { careSince := some (date 2025 1 1), careUntil := date 2025 7 1 } (date 2025 9 30) = false := by
  decide
example : generalStanding
    { careSince := some (date 2025 1 1), careUntil := date 2025 7 1 } (date 2025 9 29) = true := by
  decide
example : relativeMayFile .grandparent .managingConservatorship false true = true := by decide
example : mayBeAllowedToIntervene .other true true false false false = false := by decide
def deployed : Modification :=
  { bestInterest := true, relinquishedSince := some (date 2026 1 1), militaryDuty := true }

example : mayModify deployed (date 2026 12 1) = false := by decide

namespace CaseLaw

/-- `periodCounts`. -/
def sixMonthsStillRunning : OpenQuestion where
  sections := [(.FA, "102.003")]
  question := "§ 102.003(a)(9) asks for care 'for at least six months ending not more than 90 \
    days preceding' the filing. Does care still continuing on the day of filing qualify?"
  assumed := "Yes: a period ending on the day of filing is not more than 90 days before it."

def sixMonthsStillRunning_ruling : Ruling sixMonthsStillRunning where
  citation := "In re H.S., 550 S.W.3d 151 (Tex. 2018)"
  opinion := 4285230
  court := .highest
  words := "from at least March 30 to October 6, 2014 ... Accordingly, Grandparents “had actual care, \
    control, and possession” of Heather “for at least six months ending not more than 90 days \
    preceding the date of the filing of the petition” and therefore had standing to file their \
    petition"
  holding := "Care still continuing on the day of filing (October 6) qualifies. The grandparents' period \
    ran up to the filing date and they had standing under § 102.003(a)(9)."
  changed := false
  currency := "§ 102.003(a)(9) was amended after the opinion, including in 2025 (added 'exclusive' care \
    and excluded certain relatives and caregivers of children placed by DFPS). The 'ending not \
    more than 90 days preceding the date of the filing' clause is unchanged, and that clause \
    is the point here."

end CaseLaw

end TxLaw.Rules.FA.ConservatorshipAndStanding
