import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Insurance Code §§ 602.001, 602.002, 602.051, 602.053: health information

Who is an Insurance Code "covered entity", when it may disclose nonpublic
personal health information without authorization, and which covered entities
the chapter does not reach at all. From the official text.

Not modelled: the form and life of an authorization (§§ 602.051(b)–(e),
602.052), and enforcement.
-/

namespace TxLaw.Rules.IN.HealthInformationDisclosure

open TxLaw.Authority

def node : Node :=
  { key := "IN-602.053", kind := .statute
    cite := "Tex. Ins. Code § 602.053"
    supplies := "A covered entity may disclose nonpublic personal health information as necessary to perform listed insurance functions, including claims administration, adjustment and management."
    source := "data/derived/text/IN.jsonl"
    words := "A covered entity may disclose nonpublic personal health information to the extent that the disclosure is necessary to perform the following insurance or health maintenance organization functions on behalf of the covered entity:"
    restsOn := ["IN-602.001"] }

def definitionsNode : Node :=
  { key := "IN-602.001", kind := .statute
    cite := "Tex. Ins. Code § 602.001"
    supplies := "A covered entity is a person holding or required to hold a license or other authorization under the insurance laws, including insurance companies, HMOs and agents."
    source := "data/derived/text/IN.jsonl"
    words := "\"Covered entity\" means a person who holds or is required to hold a license, registration, certificate of authority, or other authorization under this code or another insurance law of this state." }

/-- § 602.001(1) and § 602.002. -/
structure Entity where
  /-- "holds or is required to hold a license, registration, certificate of
  authority, or other authorization" under an insurance law of this state;
  includes insurance companies (county mutuals among them), HMOs and agents. -/
  licensedOrRequired : Bool
  /-- "required to comply with the standards governing the privacy of
  individually identifiable health information" under HIPAA (§ 602.002). -/
  subjectToHipaaPrivacy : Bool := false
  deriving DecidableEq, Repr

/-- § 602.001(1). -/
def coveredEntity (e : Entity) : Bool := e.licensedOrRequired

/-- § 602.002: whether chapter 602 applies to the entity at all. -/
def chapterApplies (e : Entity) : Bool := coveredEntity e && !e.subjectToHipaaPrivacy

/-- § 602.053(1)–(31), in order. -/
inductive Function where
  | fraudInvestigation            -- (1)
  | underwriting                  -- (2)
  | policyIssuance                -- (3)
  | lossControl                   -- (4)
  | ratemaking                    -- (5)
  | reinsurance                   -- (6)
  | riskManagement                -- (7)
  | caseManagement                -- (8)
  | diseaseManagement             -- (9)
  | qualityAssurance              -- (10)
  | qualityImprovement            -- (11)
  | performanceEvaluation         -- (12)
  | credentialingVerification     -- (13)
  | utilizationReview             -- (14)
  | peerReview                    -- (15)
  | research                      -- (16)
  | grievanceProcedures           -- (17)
  | internalAdministration        -- (18)
  | policyholderServices          -- (19)
  | auditing                      -- (20)
  | reporting                     -- (21)
  | databaseSecurity              -- (22)
  | consumerDisputes              -- (23)
  | accreditation                 -- (24)
  | benefitPlanReplacement        -- (25)
  | businessTransfer              -- (26)
  | hipaaPermitted                -- (27)
  | enforceRightsOrRequestedService -- (28)
  | claimsAdministration          -- (29) "claims administration, adjustment, and management"
  | lawRequired                   -- (30) otherwise permitted by law, required by a
                                  -- reporting authority, or legal process
  /-- (31): another function, with the three conditions the subdivision states. -/
  | other (commissionerApproves necessary fairToConsumers : Bool)
  deriving DecidableEq, Repr

/-- Whether the function is one § 602.053 lists. -/
def listed : Function → Bool
  | .other a n f => a && n && f
  | _ => true

/-- § 602.053: the disclosure is permitted without authorization to the extent
necessary to a listed function performed on behalf of the covered entity. -/
def excepted (f : Function) (necessary onBehalf : Bool) : Bool :=
  listed f && necessary && onBehalf

/-- §§ 602.051(a), 602.053: whether the covered entity needs authorization. -/
def authorizationRequired (e : Entity) (f : Function) (necessary onBehalf : Bool) : Bool :=
  chapterApplies e && !excepted f necessary onBehalf

/-- Claims administration needs no authorization when the disclosure is necessary. -/
theorem claims_administration_excepted (e : Entity) :
    authorizationRequired e .claimsAdministration true true = false := by
  simp [authorizationRequired, excepted, listed]

/-- No function excuses a disclosure that is not necessary to it. -/
theorem unnecessary_disclosure_needs_authorization (e : Entity) (f : Function) (b : Bool)
    (h : chapterApplies e = true) : authorizationRequired e f false b = true := by
  simp [authorizationRequired, excepted, h]

/-- For an entity bound by HIPAA's privacy standards the chapter demands nothing. -/
theorem hipaa_entity_outside_chapter (e : Entity) (h : e.subjectToHipaaPrivacy = true)
    (f : Function) (n b : Bool) : authorizationRequired e f n b = false := by
  simp [authorizationRequired, chapterApplies, h]

def cites : List (Code × String) := [(.IN, "602.001"), (.IN, "602.002"), (.IN, "602.051"), (.IN, "602.053")]

#guard citesExist cites

end TxLaw.Rules.IN.HealthInformationDisclosure
