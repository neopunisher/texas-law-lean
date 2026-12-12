import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/texapp-2024-perry-v-state/case.md`, formalized. A jury
verdict and a pardon are not holdings; see case.md. -/

namespace Cases.PerryVState

#date "the shooting" (date 2020 7 25)
def committed : Day := date 2020 7 25

/-- The shooting with the finding the guilty verdict requires if it rests on
reasonableness: he may have believed it, but the belief was not one an ordinary
and prudent person would hold. The verdict is general and does not say. -/
def onVerdict : Encounter :=
  { place := .publicPlace, capableOfDeathOrSBI := true, believedForceNecessary := true,
    believedDeadlyNecessary := true, foundReasonable := false }

/-- The pardon proclamation's account taken as true: Foster approached to within
18 inches and held the rifle at low ready, and Perry feared for his life. -/
def asRecited : Encounter := { onVerdict with foundReasonable := true }

#rules onVerdict committed

#claim "Verdict (a finding, not a holding): guilt fits § 9.32 if the belief was found unreasonable, or if provocation was found; either alone defeats the defense" :
  justifiedOn committed onVerdict = some false ∧
    justifiedOn committed { asRecited with provoked := true } = some false

#claim "On the proclamation's recited account, with the belief found reasonable, § 9.32 justifies it" :
  justifiedOn committed asRecited = some true

#disputed "Read as complete, the recital of § 9.32(c) in Proclamation No. 2024-0001 (a person 'otherwise lawfully present' need not retreat) reaches one who provoked"
  "§ 9.32(c) also requires that he not have provoked the other person and not be engaged in criminal activity" :
  noRetreatRequired { asRecited with provoked := true } = true

end Cases.PerryVState
