import TxLaw.Cases.Harness
import TxLaw.Precedent.Mandamus
import TxLaw.Precedent.Sanctions
import TxLaw.Precedent.CurableError
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-delta-equine-center/case.md`, formalized. -/

namespace Cases.Tex2026InReDeltaEquineCenter

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-delta-equine-center", kind := .decision
    cite := "In re Delta Equine Ctr., Inc., No. 25-0340 (Tex. Dec. 4, 2026)"
    supplies := "A sanction of second-trial fees for a curable, single mention of insurance that violated no court order is a clear abuse of discretion, and requiring counsel to prepay the other side's trial fees leaves no adequate remedy by appeal."
    source := "data/raw/scotx/2026-12-04/txt/250340.txt"
    words := "a sanction of approximately $126,000 in second-trial fees for conduct that should not have resulted in a second trial was a clear abuse of discretion."
    restsOn := ["601_SW3d_704", "362_SW2d_308", "256_SW3d_678", "674_SW3d_289", "811_SW2d_913",
      "811_SW2d_922", "589_SW3d_850", "923_SW2d_590", "827_SW2d_833", "148_SW3d_124"] }

-- The day of the August 2024 trial is not given.
#date "counsel's statement at trial" (date 2024 8 1)

/-! ### Could the statement be cured? -/

/-- One unanswered sentence: "there is talk about insurance". -/
def statement : CurableError.Statement := { mentionsInsurance := true }

#rules statement

#claim "An instruction to disregard could have cured the reference" :
  CurableError.curable statement = true
#rejected "Trial court: no curative instruction could work, so a mistrial was required" :
  CurableError.mistrialRequired statement = true

/-! ### The bad-faith finding -/

/-- The parties agreed not to mention insurance; no order was signed or
pronounced. -/
def flouted : Sanctions.Finding := Sanctions.violatedOrder false true

/-- That counsel's statement forced a mistrial: it rests on the view that the
statement was incurable. -/
def forced : Sanctions.Finding :=
  { supportedByRecord := true
    restsOnLegalError := CurableError.forcedMistrialIsError statement }

/-- That counsel meant to force one: nothing in the record shows it. -/
def meantTo : Sanctions.Finding := { supportedByRecord := false }

/-- What had "some support": an intentional breach of counsel's own agreement. -/
def brokeAgreement : Sanctions.Finding := { supportedByRecord := true }

#rules flouted

#claim "No court order existed to violate, so that finding is set aside" :
  Sanctions.survives flouted = false
#claim "None of the trial court's grounds for bad faith survives" :
  Sanctions.badFaithStands [flouted, forced, meantTo] = false
#rejected "Trial court: counsel deliberately flouted the Court's limine" :
  Sanctions.survives flouted = true

/-! ### Proportion: even assuming an intentional breach of the agreement -/

/-- The sanction was measured by the fees of a second trial, which the
statement should not have caused, and nothing showed that far less would not
enforce the agreement. -/
def sanction : Sanctions.Tailoring :=
  { directRelation := CurableError.mistrialRequired statement
    lesserShownInadequate := false }

#rules sanction

#claim "A surviving ground does not save the sanction: it does not fit the offense" :
  Sanctions.badFaithStands [brokeAgreement] = true ∧ Sanctions.fitsOffense sanction = false
#rejected "Herring and the trial court: about $126,000 in second-trial fees was proper" :
  Sanctions.fitsOffense sanction = true

/-! ### Adequate remedy by appeal -/

def order : Sanctions.Order :=
  { dueBeforeAppealableJudgment := true        -- within thirty days
    contention :=
      { impairmentAsserted := true             -- "personally finance Herring's ... litigation"
        deferralRequested := false
        severanceSought := true }
    promptHearing := true
    writtenFindingsOfNoImpairment := true      -- insurer pays the defense; sanction is on counsel
    impairments := [.skewsTheCase, .interferesWithChosenCounsel] }

#rules order

#claim "Seeking severance was enough to invoke Braden and Casey" :
  Sanctions.raised order.contention = true
#claim "Findings about Delta Equine's finances do not answer the skew, so payment had to be deferred" :
  Sanctions.mustDefer order = true
#claim "Counsel made to fund the second trial on top of the party's own costs skews the case (Mayfield)" :
  Sanctions.skewedByAdvancingCosts true true = true
#rejected "Court of appeals: appeal was an adequate remedy" :
  Sanctions.appealAdequate order = true

/-! ### The writ -/

def review : Mandamus.Facts :=
  { arbitrary := !Sanctions.fitsOffense sanction
    misappliedLaw := !Sanctions.survives forced
    benefitsOutweighDetriments := !Sanctions.appealAdequate order }

#rules review

#claim "Mandamus is conditionally granted" : Mandamus.writIssues review = true

end Cases.Tex2026InReDeltaEquineCenter
