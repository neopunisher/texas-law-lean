import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PublicInformationDeadlines
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2010-city-of-dallas-v-abbott/case.md`, formalized. -/

namespace Cases.CityOfDallasVAbbott

#date "the clarified request was received (28 May 2002)" (date 2002 5 28)

/-- Memorial Day 2002, a national holiday (§ 662.003(a)). -/
def memorialDay : Nat := day 2002 5 27

/-- The City's business days: weekdays other than Memorial Day. `day` counts
plain days, and `weekday d` puts Monday at 0, as the block's
`weekdays` expects. -/
def biz : GV.PublicInformationDeadlines.Calendar :=
  fun d => decide (weekday d < 5) && d != memorialDay

def originalRequest : Nat := day 2002 5 16
def clarificationAsked : Nat := day 2002 5 22
def clarificationReceived : Nat := day 2002 5 28
def agRequested : Nat := day 2002 6 10

example : weekday (day 2002 5 16) = 3 := by decide  -- a Thursday

/-- The clarified request, delivered by Hill's letter received 28 May (the
opinion does not say it came by mail, so (a-1) is not used). -/
def clarified : GV.PublicInformationDeadlines.Arrival :=
  { actual := clarificationReceived, provable := true }

#rules clarified biz clarificationReceived agRequested

#claim "Timeliness is measured from the clarified request: the City's 10 June request for an AG decision was timely" :
  GV.PublicInformationDeadlines.S301.b biz clarificationReceived agRequested = true

#rejected "Court of appeals / Attorney General (reversed): the City's request was untimely" :
  GV.PublicInformationDeadlines.S301.b biz clarificationReceived agRequested = false

#claim "Measured from the original 16 May request with no tolling, 10 June is past the 10th business day" :
  GV.PublicInformationDeadlines.S301.b biz originalRequest agRequested = false

end Cases.CityOfDallasVAbbott
