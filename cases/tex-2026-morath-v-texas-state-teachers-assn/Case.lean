import TxLaw.Cases.Harness
import TxLaw.Precedent.Standing
import TxLaw.Precedent.JurisdictionalPleading
import TxLaw.Rules.GV.ApaRuleChallenge
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV
open TxLaw.Precedent TxLaw.Precedent.Standing TxLaw.Precedent.JurisdictionalPleading

/-! The facts of `cases/tex-2026-morath-v-texas-state-teachers-assn/case.md`,
formalized. -/

namespace Cases.MorathVTsta

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-morath-v-texas-state-teachers-assn", kind := .decision
    cite := "Morath v. Tex. State Teachers Ass'n, No. 25-0527 (Tex. Dec. 4, 2026)"
    supplies := "An association that identifies no member facing an imminent or substantially risked assignment lacks standing to challenge the assignment rule; when the defect is first raised on appeal, the record does not negate jurisdiction and the plaintiff has had no chance to address it, the cause is remanded."
    source := "data/raw/scotx/2026-12-04/txt/250527.txt"
    words := "The Association therefore lacks standing to challenge this subsection on behalf of its members, and we vacate for lack of jurisdiction"
    restsOn := ["GV-2001.038", "852_SW2d_440", "647_SW3d_681", "622_SW3d_791", "418_SW3d_566",
      "715_SW3d_367__10603704", "547_SW3d_609"]
    alsoRelies := ["Heckman v. Williamson County, 369 S.W.3d 137 (Tex. 2012)",
      "Rusk State Hosp. v. Black, 392 S.W.3d 88 (Tex. 2012)"] }

#date "the decision (the opinion does not date the suit)" (date 2026 12 4)

/-- The one member the record identifies: the former general counsel, neither a
teacher nor at risk of assignment. -/
def formerCounsel : Member := { identified := true, showing := {} }

/-- "Members work as teachers ... in schools affected": no one named, and no
assignment alleged imminent or substantially risked. -/
def unnamedTeachers : Member :=
  { identified := false
    showing := { concreteParticularized := true, traceable := true, redressable := true } }

/-- The petition and summary-judgment affidavit, read for the Association. -/
def record : Association :=
  { members := [formerCounsel, unnamedTeachers]
    germane := true
    requiresMemberParticipation := false }

/-- The action as pleaded under § 2001.038. -/
def pleaded : ApaRuleChallenge.Action :=
  { allegesThreat := true, inTravisCounty := true, agencyIsParty := true }

/-- Standing was first raised by the Supreme Court; the Commissioner agrees the
record does not conclusively negate jurisdiction. -/
def defect : NewDefect :=
  { recordConclusivelyNegates := false, hadFullAndFairChance := false
    couldNotShowOnRemand := false }

#rules record

#claim "The Association shows no identified member with standing" : memberProng record = false

#claim "So it lacks associational standing to challenge Rule 97.1075(c)(1)(C)" :
  associational record = false

#claim "Alleging a threatened impairment under § 2001.038(a) does not by itself supply standing" :
  ApaRuleChallenge.s038a pleaded = true ∧ associational record = false

#claim "The cause is remanded, not dismissed" : onAppeal defect = .allowAmendment

#rejected "Judgments below (vacated in part): they invalidated subsection (c)(1)(C), which needed an associational standing the record does not show (neither court addressed it)" :
  associational record = true

end Cases.MorathVTsta
