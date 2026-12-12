import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! State v. Johnson (Terence), 475 S.W.3d 860 (Tex. Crim. App. 2015). See case.md. -/

namespace Cases.Texcrimapp2015StateVJohnson

#date "the offense was alleged to have been committed" (date 2012 4 29)
def committed : Day := date 2012 4 29

/-- As alleged: "intentionally or knowingly damage, deface, or mutilate a flag
of the United States by throwing the flag onto the ground/roadway". The flag
hung on a staff; no disposal statute was followed; no political demonstration
(the appellee said he was "mad" at a local merchant). `knewWouldSeriouslyOffend`
is not an element of § 42.11 and was not alleged. -/
def thrown : FlagFacts :=
  { flag := .unitedStates, treatment := .damaged, intentionalOrKnowing := true,
    knewWouldSeriouslyOffend := false }

#rules thrown committed

#claim "The information alleges an offense under the words of § 42.11: damaging a flag of the United States" :
  flagTextOn committed thrown = some true

#claim "The offense charged is a Class A misdemeanor (§ 42.11(d))" :
  gradeFlagOn committed = some .classA

#claim "§ 42.11 is invalid on its face, so this conduct cannot be punished, though the court of appeals found it not expressive" :
  punishableFlagOn committed thrown = some false

#claim "The invalidity is on the face: even a flag burned in a way that breaches the peace cannot be punished under § 42.11" :
  punishableFlagOn committed { thrown with treatment := .burned, breachOfPeace := true } = some false

end Cases.Texcrimapp2015StateVJohnson
