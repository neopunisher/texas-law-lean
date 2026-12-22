import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/invented-assault-grading/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedAssaultGrading

#date "the assaults happen (invented)" (date 2026 3 10)

def tess : Facts :=
  { injury := { impairment := true, pain := true }, injuryMens := some .knowing }

def vic : Facts :=
  { injury := { pain := true, impededBreathing := true }, injuryMens := some .knowing,
    victim := { tie := some .dating } }

def xan : Facts :=
  { threatened := true, threatMens := some .intentional, threatPerceived := true }

def zed : Facts :=
  { injury := { impairment := true, pain := true }, injuryMens := some .knowing,
    victim := { roles := [.peaceOfficer], actorKnewRole := true, uniformOrBadge := true,
                performingDuty := true, dutyLawful := true } }

def abe : Facts :=
  { threatened := true, threatMens := some .intentional,
    weapon := { usedOrExhibited := true, firearm := true } }

def cal : Facts :=
  { injury := { pain := true, impairment := true, substantialRiskOfDeath := true },
    injuryMens := some .reckless }

#rules tess vic xan zed abe cal

#claim "Tess: a Class A misdemeanor" : simpleGrade tess = Outcome.offense Grade.classA
#claim "Vic: third degree felony by impeded breathing against a dating partner" :
  simpleGrade vic = Outcome.offense Grade.third
#claim "Xan: a Class C misdemeanor" : simpleGrade xan = Outcome.offense Grade.classC
#claim "Zed: second degree felony for assaulting an on-duty peace officer (§ 22.01(b-2), since 2017)" :
  simpleGrade zed = Outcome.offense Grade.second
#claim "Abe: aggravated assault, second degree" : aggravatedGrade abe = Outcome.offense Grade.second
#claim "Cal: aggravated assault on serious bodily injury, second degree" :
  aggravatedGrade cal = Outcome.offense Grade.second
#claim "Tess's punch is not aggravated assault" : aggravatedGrade tess = Outcome.noOffense

end Cases.InventedAssaultGrading
