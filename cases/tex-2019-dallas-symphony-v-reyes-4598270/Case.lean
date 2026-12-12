import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2019-dallas-symphony-v-reyes-4598270/case.md`,
formalized. -/

namespace Cases.C4598270

#date "the trial court signed the orders partly denying summary judgment (date not stated)" (date 2015 6 1)

/-- D Magazine's order: summary judgment partly denied; its defences rest on free
speech and Chapter 73. -/
def magazine : Order :=
  { signed := date 2015 6 1, actionFiled := date 2014 6 1, motion := .summaryJudgment,
    movant := .media, grounds := { mediaFreeSpeech := true }, outcome := .denied }

/-- The Orchestra's order: its advisory was published by the media. -/
def orchestra : Order := { magazine with movant := .quotedByMedia }

#rules magazine
#rules orchestra

#claim "D Magazine may appeal the partial denial under § 51.014(a)(6)" :
  subdivisions magazine = [6]

#claim "The Orchestra, whose communication the media published, may appeal under (a)(6)" :
  subdivisions orchestra = [6]

end Cases.C4598270
