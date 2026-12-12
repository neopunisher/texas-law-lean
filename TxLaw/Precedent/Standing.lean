import TxLaw.Authority

/-!
# Standing: the individual test and associational standing

* The three-part test (injury in fact, traceability, redressability), applied
  before any taxpayer doctrine: *Busse v. South Texas ISD*, 740 S.W.3d 463
  (Tex. 2026).
* Injury must be actual or imminent: *Texas Propane Gas Ass'n v. City of
  Houston*, 622 S.W.3d 791 (Tex. 2021).
* Associational standing, and review of standing first raised on appeal:
  *Texas Ass'n of Business v. Texas Air Control Board*, 852 S.W.2d 440 (Tex.
  1993); *Leibman v. Waldroup*, 715 S.W.3d 367 (Tex. 2025).
* An affected member must be identified unless all members are affected:
  *Abbott v. Mexican American Legislative Caucus*, 647 S.W.3d 681 (Tex. 2022).
* Gov't Code § 2001.038(a) sets no higher standard than constitutional
  standing: *Finance Commission v. Norwood*, 418 S.W.3d 566 (Tex. 2013).

"Substantial risk" of a penalty comes from *TAB* (at 447) as *Morath v. Texas
State Teachers Ass'n* (Tex. 2026) reads it, following a footnote of the
separate opinion in *Texas Propane*.

*Leibman* and *TAB* also say how to read a record when standing is raised for
the first time on appeal (for the plaintiff, searching the whole record). That
governs which findings a caller puts in; nothing here computes it.
-/

namespace TxLaw.Precedent.Standing

open TxLaw.Authority

def tab : Node :=
  { key := "852_SW2d_440", kind := .precedent
    cite := "Tex. Ass'n of Bus. v. Tex. Air Control Bd., 852 S.W.2d 440, 444-47 (Tex. 1993)"
    supplies := "An association may sue if its members would have standing, the interests are germane to its purpose, and neither claim nor relief needs members' participation; standing questioned first on appeal is read for the plaintiff on the whole record."
    source := "data/raw/scotx/precedents/852_SW2d_440.txt"
    words := "an association has standing to sue on behalf of its members when \"(a) its members would otherwise have standing to sue in their own right;"
    alsoRelies := ["Hunt v. Wash. State Apple Advert. Comm'n, 432 U.S. 333 (1977)"] }

def malc : Node :=
  { key := "647_SW3d_681", kind := .precedent
    cite := "Abbott v. Mexican Am. Legis. Caucus, 647 S.W.3d 681, 690-93 (Tex. 2022)"
    supplies := "An association must identify an affected member unless all its members are affected; the likelihood that some member has standing is not enough."
    source := "data/raw/scotx/precedents/647_SW3d_681.txt"
    words := "The mere likelihood that some member of an association would have individual standing has never been enough."
    restsOn := ["852_SW2d_440"]
    alsoRelies := ["Summers v. Earth Island Inst., 555 U.S. 488 (2009)"] }

def propane : Node :=
  { key := "622_SW3d_791", kind := .precedent
    cite := "Tex. Propane Gas Ass'n v. City of Houston, 622 S.W.3d 791, 799 (Tex. 2021)"
    supplies := "An injury must be actual or imminent, not conjectural or hypothetical."
    source := "data/raw/scotx/precedents/622_SW3d_791.txt"
    words := "which must be “actual or imminent, not conjectural or hypothetical”"
    alsoRelies := ["In re Abbott, 601 S.W.3d 802 (Tex. 2020)"] }

def busse : Node :=
  { key := "740_SW3d_463", kind := .precedent
    cite := "Busse v. S. Tex. Indep. Sch. Dist., 740 S.W.3d 463, 470-72 (Tex. 2026)"
    supplies := "Ask the three-part constitutional standing test first; a plaintiff who meets it needs no taxpayer standing doctrine."
    source := "data/raw/scotx/precedents/740_SW3d_463.txt"
    words := "plaintiff satisfies our three-part constitutional standing test, the taxpayer standing doctrine should play"
    alsoRelies := ["Heckman v. Williamson County, 369 S.W.3d 137 (Tex. 2012)"] }

def leibman : Node :=
  { key := "715_SW3d_367__10603704", kind := .precedent
    cite := "Leibman v. Waldroup, 715 S.W.3d 367, 371 (Tex. 2025)"
    supplies := "A court reviewing standing on its own motion on appeal construes the petition for the party and, if necessary, reviews the entire record."
    source := "data/raw/scotx/precedents/715_SW3d_367__10603704.txt"
    words := "must construe the petition in favor of the party, and if necessary, review the"
    restsOn := ["852_SW2d_440"] }

def norwood : Node :=
  { key := "418_SW3d_566", kind := .precedent
    cite := "Fin. Comm'n of Tex. v. Norwood, 418 S.W.3d 566, 582 n.83 (Tex. 2013)"
    supplies := "Government Code § 2001.038 sets no higher standard than general standing doctrine, and cannot set a lower one."
    source := "data/raw/scotx/precedents/418_SW3d_566.txt"
    words := "The Act does not purport to set a higher standard than that set by the general doctrine of standing, and it cannot be lower" }

/-- What one person alleges or shows about the challenged conduct. -/
structure Showing where
  /-- Is personally made to pay a tax assessed or collected illegally (*Busse*:
  "a quintessential form of injury-in-fact"). -/
  paysIllegalTax : Bool := false
  /-- A legally protected interest is invaded in a concrete and particular way. -/
  concreteParticularized : Bool := false
  /-- The harm has happened. -/
  actual : Bool := false
  /-- The harm is imminent. -/
  imminent : Bool := false
  /-- There is a substantial risk of it. -/
  substantialRisk : Bool := false
  /-- Fairly traceable to the defendant's challenged action. -/
  traceable : Bool := false
  /-- Likely to be redressed by a favorable decision. -/
  redressable : Bool := false
  deriving DecidableEq, Repr

/-- Injury in fact: personal, concrete, and actual, imminent or substantially
risked. -/
def injuryInFact (s : Showing) : Bool :=
  s.paysIllegalTax || (s.concreteParticularized && (s.actual || s.imminent || s.substantialRisk))

/-- Standing in one's own right: all three parts. -/
def individual (s : Showing) : Bool := injuryInFact s && s.traceable && s.redressable

/-- A member of a suing association. -/
structure Member where
  /-- The pleadings or evidence say who the member is (a pseudonym can do). -/
  identified : Bool
  showing : Showing
  deriving DecidableEq, Repr

structure Association where
  members : List Member
  /-- A showing true of every member alike, if all are affected. -/
  everyMember : Option Showing := none
  germane : Bool
  requiresMemberParticipation : Bool
  deriving Repr

/-- The first prong: an identified member who could sue, or all members
affected. -/
def memberProng (a : Association) : Bool :=
  a.members.any (fun m => m.identified && individual m.showing)
    || (a.everyMember.map individual).getD false

/-- *TAB*'s three prongs, as *MALC* reads the first. -/
def associational (a : Association) : Bool :=
  memberProng a && a.germane && !a.requiresMemberParticipation

/-- **No injury, no standing**, however traceable and redressable. -/
theorem no_injury_no_standing (s : Showing) (h : injuryInFact s = false) : individual s = false := by
  simp [individual, h]

/-- **Unidentified members never carry the first prong**, however strong their
claims would be. -/
theorem unidentified_do_not_count (a : Association) (hall : a.everyMember = none)
    (h : ∀ m ∈ a.members, m.identified = false) : associational a = false := by
  have : a.members.any (fun m => m.identified && individual m.showing) = false := by
    simp only [List.any_eq_false, Bool.and_eq_true, not_and]
    intro m hm hi
    simp [h m hm] at hi
  simp [associational, memberProng, this, hall]

end TxLaw.Precedent.Standing
