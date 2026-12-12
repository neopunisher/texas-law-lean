import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Lawrence v. Texas, 539 U.S. 558 (2003), No. 02-102. See case.md. -/

namespace Cases.Scotus2003LawrenceVTexas

#date "the offense was committed (17 September 1998; from secondary accounts, not the opinions)" (date 1998 9 17)
def committed : Day := date 1998 9 17

/-- The complaints alleged "anal sex, with a member of the same sex". "The
petitioners were adults at the time of the alleged offense. Their conduct was in
private and consensual." `youngerAge := 18` stands for "adults". -/
def conduct : SexFacts :=
  { sameSex := true, genitalMouthOrAnusContact := true, youngerAge := 18,
    mutualConsent := true, inPrivate := true }

/-- The same act between persons of different sexes, the comparison the equal
protection question turned on. -/
def differentSex : SexFacts := { conduct with sameSex := false }

#rules conduct committed

#claim "The conduct was an offense under the words of § 21.06(a) (as the court of appeals affirmed)" :
  text2106On committed conduct = some true

#claim "The offense is a Class C misdemeanor (§ 21.06(b))" :
  grade2106On committed = some .classC

#claim "The statute does not reach the same act between persons of different sexes" :
  text2106On committed differentSex = some false

#rejected "Court of appeals (41 S.W.3d 349): section 21.06 is constitutional and the convictions stand" :
  punishable2106On committed conduct = some true

#claim "Private consensual conduct of adults cannot be punished under § 21.06" :
  punishable2106On committed conduct = some false

end Cases.Scotus2003LawrenceVTexas
