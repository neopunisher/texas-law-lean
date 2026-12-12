import TxLaw.Rules.Core
import TxLaw.Rules.IN.HealthInformationDisclosure

/-!
# Health and Safety Code §§ 181.001(b)(2), 181.154: electronic disclosure of protected health information

Who is a "covered entity" under the Texas Medical Records Privacy Act, and when
it needs a separate authorization to disclose electronically. From the official
text.

§ 181.154 speaks only to **electronic** disclosure: it says nothing about a
telephone call or a paper bill. Terms the chapter does not define ("payment",
"treatment") carry their HIPAA meaning (§ 181.001(a)); which of them a
disclosure was for is an input.

Not modelled: the notice requirement of § 181.154(a), the form of an
authorization, and enforcement (which the chapter gives to public officers).
-/

namespace TxLaw.Rules.HS.PrivacyDisclosure

open TxLaw.Authority

def definitionsNode : Node :=
  { key := "HS-181.001", kind := .statute
    cite := "Tex. Health & Safety Code § 181.001(b)(2)"
    supplies := "A covered entity is any person who, for gain or on a cooperative, nonprofit or pro bono basis, knowingly handles protected health information; or comes into possession of it; or obtains or stores it under the chapter; or is an employee, agent or contractor of such a person insofar as they handle it."
    source := "data/derived/text/HS.jsonl"
    words := "comes into possession of protected health information;" }

def node : Node :=
  { key := "HS-181.154", kind := .statute
    cite := "Tex. Health & Safety Code § 181.154(b)-(c), (e)"
    supplies := "No separate authorization is needed for an electronic disclosure to another covered entity, or an Insurance Code § 602.001 covered entity, for treatment, payment, health care operations or a § 602.053 insurance function, or as otherwise authorized or required by law; the section does not apply to an Insurance Code covered entity that is not one under 45 C.F.R. § 160.103."
    source := "data/derived/text/HS.jsonl"
    words := "The authorization for electronic disclosure of protected health information described by Subsection (b) is not required if the disclosure is made:"
    restsOn := ["HS-181.001", "IN-602.001", "IN-602.053"] }

/-- § 181.001(b)(2)(A)–(D): the ways of being a covered entity. -/
structure Handler where
  /-- (A): for gain or on another listed basis, knowingly assembles, collects,
  analyzes, uses, evaluates, stores or transmits PHI (providers and payers among them). -/
  handlesPhi : Bool := false
  /-- (B): "comes into possession of protected health information". -/
  possessesPhi : Bool := false
  /-- (C): obtains or stores PHI under chapter 181. -/
  obtainsUnderChapter : Bool := false
  /-- (D): an employee, agent or contractor of one of the above, insofar as it
  handles PHI in that role. -/
  agentOfCovered : Bool := false
  deriving DecidableEq, Repr

/-- § 181.001(b)(2). -/
def coveredEntity (h : Handler) : Bool :=
  h.handlesPhi || h.possessesPhi || h.obtainsUnderChapter || h.agentOfCovered

/-- The purposes (c)(1)(A)–(D) name. -/
inductive Purpose where
  | treatment
  | payment
  | healthCareOperations
  /-- "performing an insurance or health maintenance organization function
  described by Section 602.053, Insurance Code" -/
  | insuranceFunction
  | other
  deriving DecidableEq, Repr

/-- One disclosure. -/
structure Disclosure where
  discloser : Handler
  recipient : Handler
  /-- The recipient is a covered entity "as that term is defined by Section
  602.001, Insurance Code". -/
  recipientInsuranceEntity : Bool := false
  electronic : Bool
  purpose : Purpose
  /-- (c)(2): "as otherwise authorized or required by state or federal law". -/
  otherwiseAuthorizedByLaw : Bool := false
  /-- The individual gave a separate authorization for this disclosure (b). -/
  separateAuthorization : Bool := false
  /-- (e): the discloser is an Insurance Code covered entity that is not a
  covered entity under 45 C.F.R. § 160.103. -/
  discloserInsurerOutsideHipaa : Bool := false
  deriving DecidableEq, Repr

/-- Whether § 181.154 applies to the disclosure at all. -/
def sectionApplies (d : Disclosure) : Bool :=
  coveredEntity d.discloser && d.electronic && !d.discloserInsurerOutsideHipaa

/-- (c)(1): to another covered entity, or an Insurance Code covered entity, for a
listed purpose. -/
def c1 (d : Disclosure) : Bool :=
  (coveredEntity d.recipient || d.recipientInsuranceEntity) && d.purpose != .other

/-- (c)(2). -/
def c2 (d : Disclosure) : Bool := d.otherwiseAuthorizedByLaw

/-- (b) and (c): whether a separate authorization is required. -/
def authorizationRequired (d : Disclosure) : Bool :=
  sectionApplies d && !c1 d && !c2 d

/-- Whether § 181.154 is satisfied. -/
def permitted (d : Disclosure) : Bool := !authorizationRequired d || d.separateAuthorization

/-- A disclosure to a covered entity for payment needs no authorization. -/
theorem payment_needs_no_authorization (d : Disclosure) (h : d.purpose = .payment)
    (hr : coveredEntity d.recipient = true) : authorizationRequired d = false := by
  have : c1 d = true := by
    unfold c1
    rw [h, hr]
    rfl
  simp [authorizationRequired, this]

/-- Anyone in possession of the information is a covered entity ((b)(2)(B)). If
a recipient's receipt of this very disclosure counts, what (c)(1) limits in
practice is the purpose; that reading is this module's, not a court's. -/
theorem recipient_in_possession_is_covered (h : Handler) (hp : h.possessesPhi = true) :
    coveredEntity h = true := by
  simp [coveredEntity, hp]

/-- The section is silent about a disclosure that is not electronic. -/
theorem not_electronic_untouched (d : Disclosure) (h : d.electronic = false) :
    authorizationRequired d = false := by
  simp [authorizationRequired, sectionApplies, h]

/-- (e) takes the discloser out of the section altogether. -/
theorem e_makes_section_silent (d : Disclosure) (h : d.discloserInsurerOutsideHipaa = true) :
    authorizationRequired d = false := by
  simp [authorizationRequired, sectionApplies, h]

def cites : List (Code × String) := [(.HS, "181.001"), (.HS, "181.154"), (.IN, "602.001"), (.IN, "602.053")]

#guard citesExist cites

end TxLaw.Rules.HS.PrivacyDisclosure
