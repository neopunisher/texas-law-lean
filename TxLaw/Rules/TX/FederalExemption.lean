import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Tax Code §§ 11.01, 11.12, 23.12(f): property exempt by federal law

Tangible personal property the state has jurisdiction to tax is taxable unless
exempt (§ 11.01(a)); property exempt by federal law is exempt (§ 11.12). An
inventory owner may have the inventory appraised as of 1 September of the year
before the tax year (§ 23.12(f)). Whether federal law exempts is taken as a
fact here; see `TxLaw.Precedent.StreamOfExport` for the Import-Export Clause.
-/

namespace TxLaw.Rules.TX.FederalExemption

open TxLaw.Rules TxLaw.Authority

/-! ## Authorities -/

def s11_01 : Node :=
  { key := "TX-11.01", kind := .statute, cite := "Tex. Tax Code § 11.01(a)"
    supplies := "Property the state has jurisdiction to tax is taxable unless exempt by law."
    source := "data/derived/text/TX.jsonl"
    words := "All real and tangible personal property that this state has jurisdiction to tax is taxable unless exempt by law." }

def s11_12 : Node :=
  { key := "TX-11.12", kind := .statute, cite := "Tex. Tax Code § 11.12"
    supplies := "Property exempt from ad valorem taxation by federal law is exempt in Texas."
    source := "data/derived/text/TX.jsonl"
    words := "Property exempt from ad valorem taxation by federal law is exempt from taxation."
    restsOn := ["TX-11.01"] }

def s23_12 : Node :=
  { key := "TX-23.12", kind := .statute, cite := "Tex. Tax Code § 23.12(f)"
    supplies := "An inventory owner may elect appraisal as of September 1 of the year before the tax year."
    source := "data/derived/text/TX.jsonl"
    words := "may elect to have the inventory appraised at its market value as of September 1 of the year preceding the tax year" }

/-! ## Rules -/

structure Assessment where
  /-- § 11.01: the state has jurisdiction to tax the property. -/
  stateHasJurisdiction : Bool := true
  /-- § 11.12: federal law exempts the property from ad valorem tax. -/
  exemptByFederalLaw : Bool
  /-- § 23.12(f): the owner elected 1 September appraisal for this inventory. -/
  septemberElection : Bool := false
  taxYear : Nat
  deriving DecidableEq, Repr

/-- §§ 11.01(a), 11.12. -/
def taxable (a : Assessment) : Bool := a.stateHasJurisdiction && !a.exemptByFederalLaw

/-- The day as of which the property is appraised. -/
def appraisalDate (a : Assessment) : Day :=
  if a.septemberElection then date (a.taxYear - 1) 9 1 else date a.taxYear 1 1

/-! ## Citations -/

def cites : List (Code × String) := [(.TX, "11.01"), (.TX, "11.12"), (.TX, "23.12")]

#guard citesExist cites

/-! ## Statements -/

/-- A federal exemption ends the matter, whatever the election. -/
theorem federal_exemption_controls (a : Assessment) (h : a.exemptByFederalLaw = true) :
    taxable a = false := by
  simp [taxable, h]

/-- The election moves the date and never the taxability. -/
theorem election_does_not_exempt (a : Assessment) (b : Bool) :
    taxable { a with septemberElection := b } = taxable a := rfl

example : appraisalDate { exemptByFederalLaw := false, septemberElection := true, taxYear := 2023 }
    = date 2022 9 1 := by decide

end TxLaw.Rules.TX.FederalExemption
