import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-whalon-v-state-2391538/case.md`, formalized. -/

namespace Cases.C2391538

open TxLaw.Rules.PE

#date "the theft was committed (arrest day, stand-in)" (date 1979 12 16)

/-- Theft of $200 to $10,000, third degree under the 1979 text, with one prior
felony: robbery by assault with a firearm (1968), pleaded true. -/
def theft : RepeatFelonyOffenders.Facts := { grade := .third, priors := [{ kind := .other }] }

#rules theft

#claim "The robbery plea alone authorized punishment for a second degree felony" :
  RepeatFelonyOffenders.punishment theft = .forGrade .second

#claim "Twenty years is within the second degree range" :
  RepeatFelonyOffenders.noShorter (maxConfinement .second) (.years 20) = true

#claim "Twenty years is outside the unenhanced third degree range" :
  RepeatFelonyOffenders.noShorter (maxConfinement .third) (.years 20) = false

end Cases.C2391538
