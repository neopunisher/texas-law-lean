import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Johnson v. State, 755 S.W.2d 92 (Tex. Crim. App. 1988). See case.md. -/

namespace Cases.C2406010

#date "the offense was committed" (date 1984 8 22)
def committed : Day := date 1984 8 22

/-- An American flag burned at a political rally; no violence; an onlooker was
seriously offended. -/
def burning : FlagFacts :=
  { flag := .unitedStates, treatment := .burned, intentionalOrKnowing := true,
    knewWouldSeriouslyOffend := true, politicalDemonstration := true, breachOfPeace := false }

#rules burning committed

#claim "The burning was desecration of a flag under former § 42.09(a)(3)" :
  flagTextOn committed burning = some true

#claim "The First Amendment obviates the conviction: it cannot be punished" :
  punishableFlagOn committed burning = some false

#rejected "Court of appeals: the State's interests outweigh his First Amendment rights, so he may be punished" :
  punishableFlagOn committed burning = some true

end Cases.C2406010
