import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Texas v. Johnson, 491 U.S. 397 (1989), No. 88-155. See case.md. -/

namespace Cases.Scotus1989TexasVJohnson

#date "the offense was committed (22 August 1984, during the Republican National Convention; the day is from a secondary account, not the opinions)" (date 1984 8 22)
def committed : Day := date 1984 8 22

/-- "Johnson unfurled the American flag, doused it with kerosene, and set it on
fire" at a political demonstration; "No one was physically injured or threatened
with injury, though several witnesses testified that they had been seriously
offended by the flag burning". The knowledge field is the jury's finding behind
the conviction. -/
def burning : FlagFacts :=
  { flag := .unitedStates, treatment := .burned, intentionalOrKnowing := true,
    knewWouldSeriouslyOffend := true, politicalDemonstration := true, breachOfPeace := false }

/-- The opinion's own variation: burned to dispose of a dirty or torn flag, so
not done knowing it would seriously offend. -/
def disposal : FlagFacts :=
  { burning with knewWouldSeriouslyOffend := false, politicalDemonstration := false,
                 properDisposal := true }

/-- Words only: the statute "does not on its face permit conviction for remarks
critical of the flag". -/
def chanting : FlagFacts := { burning with treatment := .wordsOnly }

#rules burning committed

#claim "The burning was within former § 42.09(a)(3): desecration of a state or national flag (as the jury found and the Dallas court of appeals affirmed)" :
  flagTextOn committed burning = some true

#claim "The one-year sentence assessed is within a Class A misdemeanor (§ 42.09(c))" :
  gradeFlagOn committed = some .classA ∧ (gradeFlagOn committed).map maxConfinement = some (.years 1)

#rejected "Court of appeals (706 S.W.2d 120): section 42.09 may constitutionally be applied, so Johnson may be punished" :
  punishableFlagOn committed burning = some true

#claim "The State's interests do not justify his conviction for political expression: the burning cannot be punished" :
  punishableFlagOn committed burning = some false

-- Not a holding: a boundary test. The Court decided the statute as applied and said
-- that prosecution of a person not engaged in expressive conduct "would pose a different case".
#claim "The holding is as applied: the recorded holding does not reach a burning that was not political expression" :
  punishableFlagOn committed { burning with politicalDemonstration := false } = some true

#claim "Had he burned a dirty or torn flag to dispose of it, he would not have been guilty of desecration" :
  flagTextOn committed disposal = some false

#claim "The statute does not permit conviction for words critical of the flag" :
  flagTextOn committed chanting = some false

end Cases.Scotus1989TexasVJohnson
