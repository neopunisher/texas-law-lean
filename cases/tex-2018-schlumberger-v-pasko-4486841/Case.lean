import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2018-schlumberger-v-pasko-4486841/case.md`, formalized. -/

namespace Cases.C4486841

#date "the claim accrued (the exposure)" (date 2013 5 6)

def injury : CP.CivilLimitations.Facts :=
  { claim := { action := .personalInjury }, start := ⟨2013, 5, 6⟩ }

def firstSuit : CP.CivilLimitations.Date := ⟨2015, 5, 5⟩
def schlumbergerJoined : CP.CivilLimitations.Date := ⟨2015, 8, 13⟩

#rules injury

#claim "Personal injury suits must be brought within two years (§ 16.003(a))" :
  CP.CivilLimitations.period injury.claim = some { years := 2, clock := .accrual }

#claim "The first suit, 5 May 2015, was less than two years after the injury" :
  (CP.CivilLimitations.lastDay injury).map (fun d => decide (firstSuit ≤ d)) = some true

#claim "Limitations bars the claims against Schlumberger, joined 13 August 2015" :
  (CP.CivilLimitations.lastDay injury).map (fun d => decide (d < schlumbergerJoined)) = some true

#rejected "REVERSED (court of appeals): the joinder of 13 August 2015 may have been in time" :
  (CP.CivilLimitations.lastDay injury).map (fun d => decide (schlumbergerJoined ≤ d)) = some true

end Cases.C4486841
