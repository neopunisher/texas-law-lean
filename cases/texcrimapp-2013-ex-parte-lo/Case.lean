import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Ex parte Lo, 424 S.W.3d 10 (Tex. Crim. App. 2013), PD-1560-12. See case.md. -/

namespace Cases.Texcrimapp2013ExParteLo

#date "the offense was alleged to have been committed" (date 2009 10 31)
def committed : Day := date 2009 10 31

/-- As indicted: "with the intent to arouse and gratify the sexual desire of the
defendant, intentionally communicate in a sexually explicit manner with [the
complainant], an individual whom the defendant believed to be younger than 17
years of age, by text message", the defendant being "more than 17 years of age".
The other person's true age is not alleged (17 is a placeholder that does not
make the person a minor), nor that the person represented an age. -/
def charged : OnlineFacts :=
  { actorAge := 18, otherAge := 17, believesUnder17 := true, electronic := true,
    intentional := true, sexuallyExplicit := true, intentToArouse := true,
    intentToCommitListedOffense := false }

#rules charged committed

#claim "The indictment alleged an offense under the words of § 33.021(b) as then written" :
  text33021bOn committed charged = some true

#claim "It is a third degree felony" :
  grade33021bOn committed charged = some .third

#rejected "Court of appeals (Lo v. State, 393 S.W.3d 290): § 33.021(b) is constitutional, so the prosecution proceeds" :
  punishable33021bOn committed charged = some true

#claim "§ 33.021(b) is unconstitutionally overbroad on its face: the indictment is to be dismissed" :
  punishable33021bOn committed charged = some false

-- Version in force (a test of the dating against the effective dates of the enrolled bills).
#claim "Subsection (b) as rewritten in 2015 does not reach these facts: no intent to commit a listed offense is alleged" :
  text33021bOn (date 2015 9 1) charged = some false

end Cases.Texcrimapp2013ExParteLo
