import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Ex parte Thompson, 442 S.W.3d 325 (Tex. Crim. App. 2014), PD-1371-13. See case.md. -/

namespace Cases.Texcrimapp2014ExParteThompson

#date "the offenses were alleged to have been committed (dates not in the opinion; under the 2007 text)" (date 2011 6 1)
def committed : Day := date 2011 6 1

/-- A count as indicted: "with intent to arouse or gratify the sexual desire of
THE DEFENDANT, did by electronic means record another . . . at a location that
was not a bathroom or private dressing room", some counts naming swimsuits at a
water park. Lack of consent is taken as alleged; intent to invade privacy was
not an element and was not alleged; the areas recorded were exposed to the public. -/
def recording : RecordingFacts :=
  { act := .photographOrRecord, place := .elsewhere, consent := false, intentToArouse := true,
    intentToInvadePrivacy := false, intimateArea := true, expectedOutOfPublicView := false }

#rules recording committed

#claim "Each count alleges an offense under the words of § 21.15(b)(1) as then written" :
  text2115On committed recording = some true

#claim "It is a state jail felony (§ 21.15(c))" :
  grade2115On committed = some .stateJail

#claim "(b)(1), as to taking photographs and recording images, is facially unconstitutional: the counts cannot be punished" :
  punishable2115On committed recording = some false

#claim "The holding does not reach the broadcast or transmission of images under (b)(1)" :
  punishable2115On committed { recording with act := .broadcastOrTransmit } = some true

#claim "Nor does it reach a recording made in a bathroom or private dressing room, under (b)(2)" :
  punishable2115On committed { recording with place := .bathroom } = some true

end Cases.Texcrimapp2014ExParteThompson
