import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Business & Commerce Code §§ 322.002(13), 322.009: whose electronic signature it is

The Uniform Electronic Transactions Act's attribution rule. Written from the
text in `data/derived/text/BC.jsonl`.

§ 322.009(a) has one test (the signature "was the act of the person") and says
the act may be shown in any manner; the efficacy of a security procedure is one
manner, not the only one. Whether either showing is made is the fact finder's,
and is an input here.

Not modelled: § 322.009(b) (the effect of an attributed signature), whether the
parties agreed to deal electronically (§ 322.005), and how much evidence a
motion needs (see `TxLaw.Precedent.ElectronicSignature`). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.BC.ElectronicSignature

open TxLaw.Rules TxLaw.Authority

def s322_009 : Node :=
  { key := "BC-322.009", kind := .statute
    cite := "Tex. Bus. & Com. Code § 322.009(a)"
    supplies := "An electronic signature is attributable to a person if it was the person's act, which may be shown in any manner, including the efficacy of a security procedure."
    source := "data/derived/text/BC.jsonl"
    words := "An electronic record or electronic signature is attributable to a person if it was the act of the person. The act of the person may be shown in any manner, including a showing of the efficacy of any security procedure applied to determine the person to which the electronic record or electronic signature was attributable."
    restsOn := ["BC-322.002"] }

def s322_002 : Node :=
  { key := "BC-322.002", kind := .statute
    cite := "Tex. Bus. & Com. Code § 322.002(13)"
    supplies := "A security procedure is one employed to verify that an electronic signature, record or performance is a specific person's, or to detect changes or errors."
    source := "data/derived/text/BC.jsonl"
    words := "\"Security procedure\" means a procedure employed for the purpose of verifying that an electronic signature, record, or performance is that of a specific person or for detecting changes or errors in the information in an electronic record." }

/-- A procedure the party relying on the signature used. -/
structure Procedure where
  /-- Employed to verify that a signature, record or performance is a specific person's. -/
  verifiesPerson : Bool := false
  /-- Employed to detect changes or errors in an electronic record. -/
  detectsChanges : Bool := false
  deriving DecidableEq, Repr

/-- § 322.002(13). -/
def isSecurityProcedure (p : Procedure) : Bool := p.verifiesPerson || p.detectsChanges

/-- What has been shown about one signature. -/
structure Attribution where
  /-- The procedure applied to determine who signed, if one is shown. -/
  procedure : Option Procedure := none
  /-- That procedure is shown to be effective (e.g. the record cannot be made
  without the person's own credentials). -/
  efficacyShown : Bool := false
  /-- The signature is shown to be the person's act in some other manner. -/
  otherwiseShown : Bool := false
  deriving DecidableEq, Repr

/-- § 322.009(a): the showing is made by any manner, a security procedure's
efficacy among them. -/
def attributable (a : Attribution) : Bool :=
  a.otherwiseShown ||
    (a.efficacyShown && match a.procedure with
      | some p => isSecurityProcedure p
      | none => false)

/-- A security procedure is not required. -/
theorem any_manner (p : Option Procedure) (e : Bool) :
    attributable { procedure := p, efficacyShown := e, otherwiseShown := true } = true := rfl

/-- A procedure whose efficacy is not shown adds nothing. -/
theorem unproven_procedure_adds_nothing (a : Attribution) (h : a.efficacyShown = false) :
    attributable a = a.otherwiseShown := by
  simp [attributable, h]

def cites : List (Code × String) := [(.BC, "322.002"), (.BC, "322.009")]

#guard citesExist cites

end TxLaw.Rules.BC.ElectronicSignature
