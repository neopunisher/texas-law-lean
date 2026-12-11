import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 24, Subchapter 24A: Harris County Law Library Rules

What the Law Library rules (Order of 7-24-2012, amended 12-19-2023) say:
who adopts and enforces them (Secs 1, 2, 6), who the library is for (Sec 3),
the patron rules of Secs 4 and 5, the sanctions (Sec 6), amendment, posting
and the effective date (Secs 8–10). Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`.

Findings stated as theorems rather than settled silently:
* The rules carry no fine or criminal grade. The only sanctions are being
  asked to leave, removal, restriction from the computers and, for theft,
  permanent exclusion (Sec 5.2); "arrest" depends on other law
  (`only_sanctions_are_exclusion`). LG § 323.024, the authority cited, gives
  none either.
* Several rules are worded as advice ("should"): 4.3's second sentence, 5.8
  (cell phones) and the first half of 5.10 (baggage). They are modelled as not
  binding (`ringing_phone_not_a_violation`).
* The bag search of Sec 5.2 needs "reasonable individualized suspicion" that
  the patron is leaving with materials not checked out, and reaches only items
  "of sufficient size to contain Law Library materials" (`search_needs_suspicion`).
* The rules were adopted in 2012 but Sec 10 makes them effective
  January 1, 2024 (the 2023 amendment's date); nothing says what governed
  between (`effective_after_adoption`).

The heading of Sec 5 is spelled "Enviornment" in the source; the anchor name
keeps the spelling. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.LibrariesLawLibrary

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who Secs 2 and 6 name. -/
inductive Enforcer where
  | libraryStaff
  | countyAttorneyInvestigator
  | sheriff
  | constablePct1
  | deputy
  | otherPeaceOfficer
  | other
  deriving DecidableEq, Repr

/-- Where in the library. -/
inductive Area where
  | general
  | computerArea
  | restroom
  deriving DecidableEq, Repr

/-- What the rules ask about a patron's conduct. -/
structure Conduct where
  /-- 4.1 / Sec 3: reading, studying or using Law Library materials. -/
  usingMaterials : Bool := true
  /-- 4.2: library computers used for games, pornography or other non-law use. -/
  nonLawComputerUse : Bool := false
  /-- 4.3: attempts to repair library computers or equipment. -/
  attemptedRepair : Bool := false
  /-- 4.4: harasses staff or behaves so as reasonably to be expected to
  disrupt library services. -/
  disruptsServices : Bool := false
  /-- 5.1: harasses or annoys patrons or reasonably disturbs others. -/
  disturbsOthers : Bool := false
  /-- 5.2: writes in, damages, removes pages from, or marks library property. -/
  damagesProperty : Bool := false
  /-- 5.2: theft of library materials. -/
  theft : Bool := false
  /-- 5.3: talking other than requesting reference help. -/
  talksNotToReference : Bool := false
  /-- 5.3: loud noise or profane language. -/
  loudOrProfane : Bool := false
  /-- 5.4 -/
  sellsOrSolicits : Bool := false
  /-- 5.5 -/
  sleeps : Bool := false
  /-- 5.6 -/
  eats : Bool := false
  /-- 5.6: a beverage, whether its container is covered and spill-proof, and
  where. -/
  beverage : Bool := false
  beverageCoveredSpillProof : Bool := true
  area : Area := .general
  /-- 5.7: a child brought in by this adult, and whether supervised. -/
  broughtChild : Bool := false
  supervisesChild : Bool := true
  /-- 5.8: phone not on vibrate or off; call taken inside. -/
  phoneRinging : Bool := false
  callInside : Bool := false
  /-- 5.9: laptop volume not muted. -/
  laptopUnmuted : Bool := false
  /-- 5.10: belongings not under the table; taking so much space as to deny
  another patron a seat; suitcases, bedrolls or blankets. -/
  belongingsNotUnderTable : Bool := false
  deniesSeat : Bool := false
  suitcaseBedrollBlanket : Bool := false
  /-- 5.11: an odor (including cologne or perfume) amounting to a nuisance. -/
  nuisanceOdor : Bool := false
  /-- 5.12 -/
  smokes : Bool := false
  /-- 5.13: an animal, and whether it assists a person with a disability. -/
  animal : Bool := false
  assistanceAnimal : Bool := false
  /-- 5.14: bathing, shaving or washing clothes in the restrooms; library
  materials taken into a restroom. -/
  restroomWashing : Bool := false
  materialsInRestroom : Bool := false
  /-- 5.15: shirt and shoes and otherwise appropriate clothing. -/
  appropriateClothing : Bool := true
  /-- 5.16: filming, recording or photography, and with permission or not. -/
  films : Bool := false
  filmingPermission : Bool := false
  deriving DecidableEq, Repr

/-- What follows a violation. -/
inductive Sanction where
  /-- Sec 6 (and 4.1, 4.2, 5.11): asked to leave until able and willing to comply. -/
  | askedToLeave
  /-- Sec 6: removed by an authorized enforcer. -/
  | removal
  /-- 4.2: restricted from using the computers. -/
  | computerRestriction
  /-- 5.2: permanent exclusion from all Law Library facilities, resources and
  services (theft). -/
  | permanentExclusion
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Sec 1: adopted by Commissioners Court, authorized by LG § 323.024
("shall adopt rules for the use of books in the county law library"). -/
def adoptedBy : String := "Commissioners Court of Harris County"

/-- Sec 2: designated to enforce: library staff, County Attorney investigators,
the Sheriff, Constable Precinct 1 and their deputies; other peace officers are
authorized "to assist". -/
def designatedEnforcer : Enforcer → Bool
  | .other | .otherPeaceOfficer => false
  | _ => true

def mayAssist : Enforcer → Bool
  | .other => false
  | _ => true

/-- Sec 6: the same people "and other peace officers" may remove a violator. -/
def mayRemove : Enforcer → Bool
  | .other => false
  | _ => true

/-- Sec 3 with 4.1: the library is "intended for use by persons engaged in
law-related research"; patrons not reading, studying or using its materials
"may be required to leave". -/
def s4_1 (c : Conduct) : Bool := !c.usingMaterials

/-- 4.2 – 4.4. -/
def s4_2 (c : Conduct) : Bool := c.nonLawComputerUse
def s4_3 (c : Conduct) : Bool := c.attemptedRepair
def s4_4 (c : Conduct) : Bool := c.disruptsServices

/-- 5.1 – 5.5. -/
def s5_1 (c : Conduct) : Bool := c.disturbsOthers
def s5_2 (c : Conduct) : Bool := c.damagesProperty || c.theft
def s5_3 (c : Conduct) : Bool := c.talksNotToReference || c.loudOrProfane
def s5_4 (c : Conduct) : Bool := c.sellsOrSolicits
def s5_5 (c : Conduct) : Bool := c.sleeps

/-- 5.6: no eating; beverages only in covered, spill-proof containers and
never in the computer area. -/
def s5_6 (c : Conduct) : Bool :=
  c.eats || (c.beverage && (!c.beverageCoveredSpillProof || c.area == .computerArea))

/-- 5.7: an adult who brings a child "must supervise and monitor the child's
behavior at all times". -/
def s5_7 (c : Conduct) : Bool := c.broughtChild && !c.supervisesChild

/-- 5.7: if a child is left unattended, staff "shall notify the Harris County
Sheriff's Office". -/
def mustNotifySheriff (childUnattended : Bool) : Bool := childUnattended

/-- 5.8 is advice ("should"): not a violation. -/
def s5_8 (_c : Conduct) : Bool := false

/-- 5.9: laptops may draw AC power; volume "must be set to mute". -/
def s5_9 (c : Conduct) : Bool := c.laptopUnmuted

/-- 5.10: belongings "should" fit under the table (advice) but "may not take up
so much space as to deny other patrons a seating opportunity"; suitcases,
bedrolls and blankets are not permitted. -/
def s5_10 (c : Conduct) : Bool := c.deniesSeat || c.suitcaseBedrollBlanket

/-- 5.11: a nuisance odor – the patron "may be asked to leave ... until the
situation can be corrected". -/
def s5_11 (c : Conduct) : Bool := c.nuisanceOdor

/-- 5.12 – 5.16. -/
def s5_12 (c : Conduct) : Bool := c.smokes
def s5_13 (c : Conduct) : Bool := c.animal && !c.assistanceAnimal
def s5_14 (c : Conduct) : Bool := c.restroomWashing || c.materialsInRestroom
def s5_15 (c : Conduct) : Bool := !c.appropriateClothing
def s5_16 (c : Conduct) : Bool := c.films && !c.filmingPermission

/-- Any rule broken. -/
def violates (c : Conduct) : Bool :=
  s4_1 c || s4_2 c || s4_3 c || s4_4 c || s5_1 c || s5_2 c || s5_3 c || s5_4 c ||
  s5_5 c || s5_6 c || s5_7 c || s5_8 c || s5_9 c || s5_10 c || s5_11 c || s5_12 c ||
  s5_13 c || s5_14 c || s5_15 c || s5_16 c

/-- 5.2: staff or security may question the patron and ask to open an item if
they have "reasonable individualized suspicion" the patron "is attempting to
exit ... with Law Library materials that have not been checked out", and the
item is "of sufficient size to contain Law Library materials". -/
def mayInspect (individualizedSuspicion attemptingExitUnchecked itemLargeEnough : Bool) : Bool :=
  individualizedSuspicion && attemptingExitUnchecked && itemLargeEnough

/-- What may follow from conduct (Secs 4.2, 5.2, 6). -/
def sanctions (c : Conduct) : List Sanction :=
  (if violates c then [.askedToLeave, .removal] else []) ++
  (if s4_2 c then [.computerRestriction] else []) ++
  (if c.theft then [.permanentExclusion] else [])

/-- Sec 6: a patron asked to leave may return once, "in the reasonable opinion
of Law Library staff", able and willing to comply. -/
def mayReturn (staffSatisfied : Bool) : Bool := staffSatisfied

/-- Sec 8: amendable "at any time at the discretion of Commissioners Court". -/
def mayAmend (byCommissionersCourt : Bool) : Bool := byCommissionersCourt

/-- Sec 9: posted "conspicuously ... at or near the entrance to the Law
Library, and on the Law Library's website" – both. -/
def postingComplies (atEntrance onWebsite : Bool) : Bool := atEntrance && onWebsite

/-- Sec 10: effective January 1, 2024 (`yyyymmdd`). -/
def effectiveDate : Nat := 20240101

/-- Order of adoption (Sec 1 history note): July 24, 2012. -/
def adoptedDate : Nat := 20120724

/-! ## 3. Statements and proofs -/

/-- **No fine and no criminal grade**: every sanction the rules name is a form
of exclusion. -/
theorem only_sanctions_are_exclusion (c : Conduct) (s : Sanction) (_h : s ∈ sanctions c) :
    s = .askedToLeave ∨ s = .removal ∨ s = .computerRestriction ∨ s = .permanentExclusion := by
  cases s <;> simp

/-- Theft brings permanent exclusion. -/
theorem theft_excludes (c : Conduct) (h : c.theft = true) :
    Sanction.permanentExclusion ∈ sanctions c := by
  simp [sanctions, h]

/-- **A ringing phone is not a violation**: 5.8 is only advice. -/
theorem ringing_phone_not_a_violation :
    violates { phoneRinging := true, callInside := true } = false := by decide

/-- Belongings spilling out from under the table are fine, unless they cost
someone a seat. -/
theorem baggage_seat_test :
    violates { belongingsNotUnderTable := true } = false ∧
    violates { belongingsNotUnderTable := true, deniesSeat := true } = true := by decide

/-- **The bag search needs individualized suspicion**, whatever else is true. -/
theorem search_needs_suspicion (x y : Bool) : mayInspect false x y = false := by
  simp [mayInspect]

/-- A covered coffee at a reading table is fine; the same coffee at a computer
is not; an open cup anywhere is not. -/
theorem coffee :
    violates { beverage := true } = false ∧
    violates { beverage := true, area := .computerArea } = true ∧
    violates { beverage := true, beverageCoveredSpillProof := false } = true := by decide

/-- A guide dog is allowed; a pet is not. -/
theorem animals :
    violates { animal := true, assistanceAnimal := true } = false ∧
    violates { animal := true } = true := by decide

/-- Other peace officers may assist and remove, but are not among the
designated enforcers. -/
theorem other_officers_assist_only :
    designatedEnforcer .otherPeaceOfficer = false ∧ mayAssist .otherPeaceOfficer = true ∧
    mayRemove .otherPeaceOfficer = true := by decide

/-- The designated enforcers may all remove a violator. -/
theorem designated_may_remove (e : Enforcer) (h : designatedEnforcer e = true) :
    mayRemove e = true := by
  cases e <;> simp_all [designatedEnforcer, mayRemove]

/-- **Effective long after adoption**: 2012 rules effective 2024. -/
theorem effective_after_adoption : adoptedDate < effectiveDate := by decide

/-- A patron doing law research quietly breaks no rule. -/
theorem default_patron_ok : violates {} = false := by decide

/-- Unsupervised children: the adult violates 5.7 and staff must call the Sheriff. -/
example : violates { broughtChild := true, supervisesChild := false } = true ∧
    mustNotifySheriff true = true := by decide
-- Photography with permission is allowed.
example : violates { films := true, filmingPermission := true } = false := by decide

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(24, "Sec_1_Authority,_Law_Library_Rules"),
   (24, "Sec_2_Administration"),
   (24, "Sec_3_Scope_And_Purpose"),
   (24, "Sec_4_Services"),
   (24, "Sec_5_Enviornment"),
   (24, "Sec_6_Application_And_Enforcement"),
   (24, "Sec_8_Amendments"),
   (24, "Sec_9_Posting"),
   (24, "Sec_10_Effective_Date")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.LG, "323.024")]

#guard citesExist cites

end TxLaw.Harris.Rules.LibrariesLawLibrary
