import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PublicInformationDeadlines
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2010-city-of-dallas-v-abbott/case.md`, formalized. -/

namespace Cases.CityOfDallasVAbbott

#date "the clarified request was received (28 May 2002)" (date 2002 5 28)

/-- Memorial Day 2002, a national holiday (§ 662.003(a)). -/
def memorialDay : Day := date 2002 5 27

/-- The legal holidays that matter here. -/
def legalHolidays : Holidays := (· == memorialDay)

/-- The City's business days: weekdays other than Memorial Day. -/
def biz : GV.PublicInformationDeadlines.Calendar := ⟨isBusinessDay legalHolidays⟩

def originalRequest : Day := date 2002 5 16
def clarificationAsked : Day := date 2002 5 22
def clarificationReceived : Day := date 2002 5 28
def agRequested : Day := date 2002 6 10

example : (date 2002 5 16).weekday = 3 := by decide  -- a Thursday

/-- The clarified request, delivered by Hill's letter received 28 May (the
opinion does not say it came by mail, so (a-1) is not used). -/
def clarified : GV.PublicInformationDeadlines.Arrival :=
  { actual := clarificationReceived, provable := true }

#rules clarified biz legalHolidays clarificationReceived agRequested

#claim "Timeliness is measured from the clarified request: the City's 10 June request for an AG decision was timely" :
  GV.PublicInformationDeadlines.S301.b biz clarificationReceived agRequested = true

#rejected "Court of appeals / Attorney General (reversed): the City's request was untimely" :
  GV.PublicInformationDeadlines.S301.b biz clarificationReceived agRequested = false

#claim "Measured from the original 16 May request with no tolling, 10 June is past the 10th business day" :
  GV.PublicInformationDeadlines.S301.b biz originalRequest agRequested = false

end Cases.CityOfDallasVAbbott
