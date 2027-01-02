import TxLaw.Rules.Core

/-!
# Business & Commerce Code ch. 521: identity theft and breach notice

The Identity Theft Enforcement and Protection Act, §§ 521.002, 521.051–.053,
521.101–.103, 521.151 and 521.152, written from the official text as downloaded
(current through 2025).

Three passes:

1. **Types** – the data, how it was taken, who holds it, the notices given.
2. **The text, clause by clause.**
3. **Statements and proofs** – two places where the text gives two answers
   (encrypted data whose key was taken; the $250,000 cap) and the boundaries.

**Dated deadlines** (§ 521.053(b), (i)), from the enrolled bills:

| Version | In force from | Act | Notice to individuals | Notice to the attorney general |
|---|---|---|---|---|
| `v2012` | 2012-09-01 | H.B. 300 (2011) | "as quickly as possible" | none |
| `v2020` | 2020-01-01 | H.B. 4390 § 1, § 3(b) | 60th day | 60th day, 250 residents |
| `v2023` | 2023-09-01 | S.B. 768 § 2 | 60th day | 30th day, 250 residents |

H.B. 3746 (1 September 2021) added the public listing and an item to the form
without moving a deadline. Neither H.B. 4390 nor S.B. 768 says which breaches
the new period governs; the dated rules take the day the person determines the
breach occurred (`CaseLaw.whichDateGoverns`). Earlier texts are not modelled.

Deadlines are counted under Gov't Code § 311.014, which applies to this code
(enacted by the 80th Legislature).

Not modelled: the content of an electronic notice under 15 U.S.C. § 7001; what
§ 521.053(i) asked of the attorney general notice before 1 September 2023
(`agNoticeComplete` is the present text); § 521.053(b-1) (a resident of a state
with its own notice law may be told under that law or under (b)); § 521.053(j)
(the attorney general's website); §§ 521.104–.105 (sealing and vacating a victim
order); venue. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.BreachNotice

def cites : List (Code × String) :=
  [(.BC, "521.002"), (.BC, "521.051"), (.BC, "521.052"), (.BC, "521.053"), (.BC, "521.101"),
   (.BC, "521.102"), (.BC, "521.103"), (.BC, "521.151"), (.BC, "521.152")]
#guard citesExist cites

/-! ## 1. Types -/

/-- What a set of computerized data holds about one individual. § 521.002(a)(2) -/
structure Record where
  /-- (A): "first name or first initial and last name". -/
  name : Bool := false
  /-- (A)(i) -/
  ssn : Bool := false
  /-- (A)(ii): "driver's license number or government-issued identification number". -/
  governmentId : Bool := false
  /-- (A)(iii): "account number or credit or debit card number". -/
  accountOrCardNumber : Bool := false
  /-- (A)(iii): the "security code, access code, or password that would permit access". -/
  accessCode : Bool := false
  /-- (A)(iii) asks for "any required" code: `false` when the account can be
  used with the number alone. -/
  codeRequired : Bool := true
  /-- (B): identifies the individual and relates to health or condition, health
  care, or payment for health care. -/
  healthInformation : Bool := false
  /-- (A): the name is encrypted. -/
  nameEncrypted : Bool := false
  /-- (A): the numbers are encrypted. -/
  itemsEncrypted : Bool := false
  /-- (b): "publicly available information that is lawfully made available to the
  public from the federal government or a state or local government". -/
  publicFromGovernment : Bool := false
  deriving DecidableEq, Repr

/-- How the data came to be acquired. § 521.053(a) -/
structure Acquisition where
  /-- "unauthorized acquisition of computerized data" -/
  unauthorized : Bool := true
  /-- it "compromises the security, confidentiality, or integrity" of the information. -/
  compromises : Bool := true
  /-- "the person accessing the data has the key required to decrypt the data". -/
  hasDecryptionKey : Bool := false
  /-- "Good faith acquisition ... by an employee or agent of the person for the
  purposes of the person". -/
  goodFaithByEmployee : Bool := false
  /-- "the person uses or discloses the ... information in an unauthorized manner". -/
  usedUnauthorized : Bool := false
  deriving DecidableEq, Repr

/-- The person holding the data. §§ 521.052–.053 -/
structure Holder where
  /-- § 521.053(b): "conducts business in this state". -/
  conductsBusinessInTexas : Bool := true
  /-- (b): "owns or licenses computerized data". -/
  ownsOrLicenses : Bool := true
  /-- (c): "maintains computerized data ... not owned by the person". -/
  maintainsForAnother : Bool := false
  /-- A financial institution as defined by 15 U.S.C. § 6809. §§ 521.051(c)(1), 521.052(c) -/
  financialInstitution : Bool := false
  /-- A covered entity under Insurance Code § 601.001 or 602.001. § 521.051(c)(2) -/
  insuranceCoveredEntity : Bool := false
  /-- A "business", which in § 521.052 "includes a nonprofit athletic or sports
  association". -/
  business : Bool := true
  deriving DecidableEq, Repr

/-- The ways a notice may be given. § 521.053(e)–(g) -/
inductive Method where
  | writtenToLastAddress | electronicESign | substituteEmail | websitePosting | statewideMedia
  | ownPolicy
  deriving DecidableEq, Repr

/-- What § 521.053(f) and (g) ask before a substitute or own-policy notice. -/
structure NoticeSetting where
  /-- (f): the demonstrated cost of providing notice. -/
  cost : Cents := 0
  /-- (f): the number of affected persons. -/
  affected : Nat
  /-- (f): "does not have sufficient contact information". -/
  lacksContactInformation : Bool := false
  /-- (f)(1): "has electronic mail addresses for the affected persons". -/
  hasEmails : Bool := false
  /-- (g): maintains its own notification procedures in an information security
  policy that meets this section's timing. -/
  compliantOwnPolicy : Bool := false
  deriving DecidableEq, Repr

/-- The texts of the deadlines. -/
inductive Version where
  | v2012 | v2020 | v2023
  deriving DecidableEq, Repr

/-- The day each took effect. -/
def Version.since : Version → Day
  | .v2012 => date 2012 9 1 | .v2020 => date 2020 1 1 | .v2023 => date 2023 9 1

def Version.all : List Version := [.v2012, .v2020, .v2023]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- What a notice to the attorney general contains. § 521.053(i)(1)–(6) -/
structure AgNotice where
  electronicForm : Bool := true
  description : Bool := true
  residentsAffected : Bool := true
  residentsAlreadyNotified : Bool := true
  measuresTaken : Bool := true
  measuresIntended : Bool := true
  lawEnforcementInvolvement : Bool := true
  deriving DecidableEq, Repr

/-- What § 521.051 asks about a use of someone's identifying information. -/
structure Use where
  /-- (a): "obtain, possess, transfer, or use". -/
  handles : Bool := true
  /-- The other person consented. -/
  consented : Bool := false
  /-- (a-1)(1): the consent was "induced by force, threat, fraud, or coercion". -/
  consentCoerced : Bool := false
  /-- (a-1)(2): it was given by a person the actor knew was unable, by youth,
  mental illness or intellectual disability, to make reasonable decisions. -/
  consenterKnownIncapable : Bool := false
  /-- (a): "with intent to obtain a good, a service, insurance, an extension of
  credit, or any other thing of value in the other person's name". -/
  intentToObtainInTheirName : Bool := true
  /-- (b): covered by the Fair Credit Reporting Act. -/
  fcraCovered : Bool := false
  /-- (b)(2): and in compliance with it. -/
  fcraCompliant : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 521.002(a)(2)(A): name with a number, "if the name and the items are not
encrypted". Read as requiring both to be unencrypted. -/
def spiA (r : Record) : Bool :=
  r.name && (r.ssn || r.governmentId ||
      (r.accountOrCardNumber && (r.accessCode || !r.codeRequired)))
    && !r.nameEncrypted && !r.itemsEncrypted

/-- § 521.002(a)(2)–(b): "sensitive personal information". (B), health
information, has no encryption condition. -/
def sensitivePersonalInformation (r : Record) : Bool :=
  !r.publicFromGovernment && (spiA r || r.healthInformation)

/-- § 521.053(a) says a breach includes "data that is encrypted if the person
accessing the data has the key". To give those words effect, data whose key the
intruder holds is tested as if unencrypted. -/
def asSeenBy (r : Record) (a : Acquisition) : Record :=
  if a.hasDecryptionKey then { r with nameEncrypted := false, itemsEncrypted := false } else r

/-- § 521.053(a): the acquisition itself, apart from what was acquired. -/
def wrongfulAcquisition (a : Acquisition) : Bool :=
  a.compromises && (if a.goodFaithByEmployee then a.usedUnauthorized else a.unauthorized)

/-- § 521.053(a): "breach of system security", giving the encrypted-with-key
words effect (`CaseLaw.encryptedWithKey`). -/
def breach (r : Record) (a : Acquisition) : Bool :=
  wrongfulAcquisition a && sensitivePersonalInformation (asSeenBy r a)

/-- The other reading: "sensitive personal information" as § 521.002(a)(2)
defines it, which excludes encrypted name-and-number data altogether. -/
def breachByDefinitionAlone (r : Record) (a : Acquisition) : Bool :=
  wrongfulAcquisition a && sensitivePersonalInformation r

/-- § 521.053(b): must tell "any individual" whose information was, or is
reasonably believed to have been, acquired. -/
def mustNotifyIndividuals (h : Holder) (r : Record) (a : Acquisition) : Bool :=
  h.conductsBusinessInTexas && h.ownsOrLicenses && breach r a

/-- § 521.053(c): "Any person who maintains" data it does not own must tell the
owner "immediately after discovering the breach". No Texas-business condition
is stated. -/
def mustNotifyOwner (h : Holder) (r : Record) (a : Acquisition) : Bool :=
  h.maintainsForAnother && breach r a

/-- The last day of a period of `n` days after `from_`, moved past Saturdays,
Sundays and the listed legal holidays. Gov't Code § 311.014(a)–(b) -/
def lastDay (from_ : Day) (n : Nat) (off : Holidays := noHolidays) : Day :=
  (from_.plus n).rollPast fun d => isWeekend d || off d

/-- § 521.053(b): the number of days in the outer limit for notice to
individuals, if the version states one. -/
def Version.individualDays : Version → Option Nat
  | .v2012 => none | .v2020 => some 60 | .v2023 => some 60

/-- § 521.053(i): the number of days to notify the attorney general, if the
version requires it. -/
def Version.agDays : Version → Option Nat
  | .v2012 => none | .v2020 => some 60 | .v2023 => some 30

/-- § 521.053(b), (d): the last day to notify individuals, counted from the day
the person determines the breach occurred. `none` when no day is fixed: before
2020, or while a law enforcement agency has asked for delay. This reads the
words "except ... as necessary to determine the scope of the breach" as not
moving the 60th day; `individualNoticeByScopeReading` is the other reading
(`CaseLaw.scopeExceptionAndSixtyDays`). -/
def individualNoticeBy (determinedOn : Day) (lawEnforcementHold : Bool := false)
    (off : Day → Bool := noHolidays) : Option Day :=
  if lawEnforcementHold then none
  else (versionOn determinedOn).bind fun v => v.individualDays.map (lastDay determinedOn · off)

/-- The other reading: the exception runs through the whole sentence, so no day
is fixed while the work of determining scope and restoring integrity requires
delay. -/
def individualNoticeByScopeReading (determinedOn : Day) (stillNecessaryForScope : Bool)
    (lawEnforcementHold : Bool := false) (off : Day → Bool := noHolidays) : Option Day :=
  if stillNecessaryForScope then none
  else individualNoticeBy determinedOn lawEnforcementHold off

/-- § 521.053(i): must the attorney general be told? Only by "a person who is
required to disclose or provide notification" (the owner under (b), or on the
words the maintainer under (c), `CaseLaw.maintainerTellsAg`), of a breach that
involves "at least 250 residents of this state". -/
def mustNotifyAg (h : Holder) (r : Record) (a : Acquisition) (determinedOn : Day)
    (texasResidents : Nat) : Bool :=
  (mustNotifyIndividuals h r a || mustNotifyOwner h r a) &&
    match versionOn determinedOn with
    | some v => v.agDays.isSome && 250 ≤ texasResidents
    | none => false

/-- § 521.053(i): the last day to tell the attorney general ("as soon as
practicable and not later than" it, on the present words). -/
def agNoticeBy (determinedOn : Day) (off : Day → Bool := noHolidays) : Option Day :=
  (versionOn determinedOn).bind fun v => v.agDays.map (lastDay determinedOn · off)

/-- § 521.053(i)(1)–(6), electronically on the attorney general's form. The
present text only: the section was last amended 1 September 2023, and H.B. 3746
had added an item on 1 September 2021. For a breach of a given day use
`agNoticeCompleteOn`. -/
def agNoticeComplete (n : AgNotice) : Bool :=
  n.electronicForm && n.description && n.residentsAffected && n.residentsAlreadyNotified
    && n.measuresTaken && n.measuresIntended && n.lawEnforcementInvolvement

/-- `agNoticeComplete` for a breach the person determines occurred on
`determinedOn` (`CaseLaw.whichDateGoverns`). `none` before 1 September 2023:
the earlier wording of § 521.053(i) is not modelled. -/
def agNoticeCompleteOn (determinedOn : Day) (n : AgNotice) : Option Bool :=
  if versionOn determinedOn = some .v2023 then some (agNoticeComplete n) else none

#guard agNoticeCompleteOn (date 2020 6 1) { residentsAlreadyNotified := false } = none
#guard agNoticeCompleteOn (date 2023 8 31) {} = none
#guard agNoticeCompleteOn (date 2023 9 1) { residentsAlreadyNotified := false } = some false
#guard agNoticeCompleteOn (date 2023 9 1) {} = some true

/-- § 521.053(f): substitute notice is open if cost "would exceed $250,000", the
affected "exceeds 500,000", or contact information is insufficient. -/
def substituteAllowed (s : NoticeSetting) : Bool :=
  250_000_00 < s.cost || 500_000 < s.affected || s.lacksContactInformation

/-- § 521.053(e)–(g): may this method be used? -/
def methodAllowed (s : NoticeSetting) : Method → Bool
  | .writtenToLastAddress | .electronicESign => true
  | .substituteEmail => substituteAllowed s && s.hasEmails
  | .websitePosting | .statewideMedia => substituteAllowed s
  | .ownPolicy => s.compliantOwnPolicy

/-- § 521.053(h): more than 10,000 persons "at one time": also notify the
nationwide consumer reporting agencies. -/
def mustNotifyConsumerReportingAgencies (notifiedAtOneTime : Nat) : Bool :=
  10_000 < notifiedAtOneTime

/-- § 521.051(a-1): consent that counts. -/
def effectiveConsent (u : Use) : Bool :=
  u.consented && !u.consentCoerced && !u.consenterKnownIncapable

/-- § 521.051(a)–(c): a violation, with the FCRA defense and the two exempt
kinds of actor. -/
def unauthorizedUse (h : Holder) (u : Use) : Bool :=
  u.handles && !effectiveConsent u && u.intentToObtainInTheirName
    && !(u.fcraCovered && u.fcraCompliant)
    && !h.financialInstitution && !h.insuranceCoveredEntity

/-- § 521.052(a), (c), (d): a business must keep reasonable procedures for the
sensitive information it collects or maintains "in the regular course of
business". -/
def violatesProtectDuty (h : Holder) (collectedOrMaintainedInRegularCourse
    reasonableProcedures : Bool) : Bool :=
  h.business && !h.financialInstitution && collectedOrMaintainedInRegularCourse
    && !reasonableProcedures

/-- § 521.052(b): "customer records containing sensitive personal information"
that are not to be retained must be shredded, erased or otherwise made
unreadable. -/
def violatesDestructionDuty (h : Holder) (customerRecordsWithSensitiveInformation
    notToBeRetained shreddedErasedOrUnreadable : Bool) : Bool :=
  h.business && !h.financialInstitution && customerRecordsWithSensitiveInformation
    && notToBeRetained && !shreddedErasedOrUnreadable

/-- § 521.151(a): "at least $2,000 but not more than $50,000 for each violation". -/
def penaltyRange (violations : Nat) : Cents × Cents :=
  (violations * 2_000_00, violations * 50_000_00)

/-- § 521.151(a-1): up to $100 per individual per day of failing "to take
reasonable action to comply with Section 521.053(b)", not over $250,000 per breach. -/
def noticeFailureMax (individuals days : Nat) : Cents :=
  min (individuals * days * 100_00) 250_000_00

/-- The most recoverable reading the $250,000 cap as covering only (a-1). -/
def maxTotalCapOnNoticeOnly (violations individuals days : Nat) : Cents :=
  (penaltyRange violations).2 + noticeFailureMax individuals days

/-- The most recoverable reading "Civil penalties under this section may not
exceed $250,000 for all individuals ... after a single breach" as capping (a)
too, for one breach. -/
def maxTotalCapOnSection (violations individuals days : Nat) : Cents :=
  min (maxTotalCapOnNoticeOnly violations individuals days) 250_000_00

/-- § 521.152: only a violation of § 521.051 is made a deceptive trade practice. -/
def isDeceptiveTradePractice : String → Bool
  | "521.051" => true
  | _ => false

/-- § 521.101(a): who may apply for an order declaring identity theft. -/
def mayApplyForVictimOrder (injuredBy521051 filedComplaintUnderPC3251 : Bool) : Bool :=
  injuredBy521051 || filedComplaintUnderPC3251

/-- §§ 521.102, 521.103(a): "After notice and hearing", the court "shall enter"
the order on a preponderance, and the applicant is presumed a victim if the
person charged under Penal Code § 32.51 is convicted. -/
def mustEnterVictimOrder (afterNoticeAndHearing provedByPreponderance chargedPersonConvicted : Bool)
    (presumptionRebutted : Bool := false) : Bool :=
  afterNoticeAndHearing &&
    (provedByPreponderance || (chargedPersonConvicted && !presumptionRebutted))

/-! ## 3. Statements and proofs -/

/-- **Two answers.** A name and social security number, encrypted, taken by
someone who has the key: § 521.053(a) calls that a breach, while § 521.002(a)(2)
says encrypted name-and-number data is not sensitive personal information at all. -/
theorem encrypted_with_key_collision :
    let r : Record := { name := true, ssn := true, nameEncrypted := true, itemsEncrypted := true }
    let a : Acquisition := { hasDecryptionKey := true }
    breach r a = true ∧ breachByDefinitionAlone r a = false := by decide

/-- Health information has no encryption condition: encrypted health data taken
without the key is still "sensitive personal information", and a breach if the
taking compromises it. -/
theorem encrypted_health_data_still_counts :
    breach { healthInformation := true, nameEncrypted := true, itemsEncrypted := true } {} = true := by
  decide

/-- A name with an e-mail address and password is not "sensitive personal
information" under (A): an account number "in combination with" a code is
needed, and an e-mail address is not on the list. -/
theorem name_and_login_is_not_listed :
    sensitivePersonalInformation { name := true, accessCode := true } = false ∧
    sensitivePersonalInformation { name := true, accountOrCardNumber := true } = false := by decide

/-- An employee who looks in good faith commits no breach until the information
is misused. -/
theorem good_faith_employee :
    let r : Record := { name := true, ssn := true }
    breach r { goodFaithByEmployee := true } = false ∧
    breach r { goodFaithByEmployee := true, usedUnauthorized := true } = true := by decide

/-- A vendor that does not do business in Texas still must tell the data's
owner; it owes individuals nothing. -/
theorem vendor_tells_owner :
    let h : Holder := { conductsBusinessInTexas := false, ownsOrLicenses := false,
                        maintainsForAnother := true }
    let r : Record := { name := true, governmentId := true }
    mustNotifyOwner h r {} = true ∧ mustNotifyIndividuals h r {} = false := by decide

/-- The thresholds are strict for substitute notice and the credit bureaus, and
inclusive for the attorney general. -/
theorem thresholds :
    substituteAllowed { affected := 500_000, cost := 250_000_00 } = false ∧
    substituteAllowed { affected := 500_001 } = true ∧
    mustNotifyConsumerReportingAgencies 10_000 = false ∧
    mustNotifyConsumerReportingAgencies 10_001 = true ∧
    mustNotifyAg {} { name := true, ssn := true } {} (date 2025 1 6) 249 = false ∧
    mustNotifyAg {} { name := true, ssn := true } {} (date 2025 1 6) 250 = true := by decide

/-- The attorney general's period fell from 60 days to 30 on 1 September 2023. -/
theorem sb768_halved_the_ag_period :
    agNoticeBy (date 2023 8 31) = some (date 2023 10 30) ∧
    agNoticeBy (date 2023 9 1) = some (date 2023 10 2) := by decide

/-- **Two answers.** Ten violations and a long failure to give notice: $750,000
if the cap is only on (a-1), $250,000 if "this section" means all of it. -/
theorem cap_readings_differ :
    maxTotalCapOnNoticeOnly 10 1000 30 = 750_000_00 ∧ maxTotalCapOnSection 10 1000 30 = 250_000_00 := by
  decide

/-- Selling stolen identities to others, with no intent to obtain anything "in
the other person's name", is outside § 521.051 as written. -/
theorem selling_identities_is_not_in_their_name :
    unauthorizedUse {} { intentToObtainInTheirName := false } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `breach`, `breachByDefinitionAlone`. -/
def encryptedWithKey : OpenQuestion where
  sections := [(.BC, "521.002"), (.BC, "521.053")]
  question := "Is it a breach when encrypted name-and-number data is taken by someone with the \
    key, although § 521.002(a)(2)(A) excludes encrypted data from \"sensitive personal \
    information\"?"
  assumed := "Yes: § 521.053(a)'s specific words control (`breach`)."

/-- `spiA`. -/
def oneOfNameOrItemEncrypted : OpenQuestion where
  sections := [(.BC, "521.002")]
  question := "\"If the name and the items are not encrypted\": is the data sensitive when only \
    one of the name and the number is encrypted?"
  assumed := "No: both must be unencrypted."

/-- `individualNoticeBy`. -/
def scopeExceptionAndSixtyDays : OpenQuestion where
  sections := [(.BC, "521.053")]
  question := "Does the exception \"as necessary to determine the scope of the breach and \
    restore the reasonable integrity of the data system\" extend the 60-day outer limit, or \
    only the \"without unreasonable delay\" standard?"
  assumed := "It does not extend the 60th day (`individualNoticeBy`)."

/-- `mustNotifyAg`. -/
def maintainerTellsAg : OpenQuestion where
  sections := [(.BC, "521.053")]
  question := "Is a person who only maintains the data, and owes notice to its owner under (c), \
    \"a person who is required to disclose or provide notification\" who must also tell the \
    attorney general under (i)?"
  assumed := "Yes, on the words."

/-- `versionOn`. -/
def whichDateGoverns : OpenQuestion where
  sections := [(.BC, "521.053")]
  question := "When the notice periods changed, did the new period govern by the date of the \
    breach, the date it was determined, or the date notice was due?"
  assumed := "The date the person determines the breach occurred."

/-- `maxTotalCapOnSection`, `cap_readings_differ`. -/
def scopeOfTheCap : OpenQuestion where
  sections := [(.BC, "521.151")]
  question := "Does the $250,000 per breach cap in § 521.151(a-1), worded \"civil penalties \
    under this section\", also limit the per-violation penalties of (a)?"
  assumed := "Both totals are reported (`maxTotalCapOnNoticeOnly`, `maxTotalCapOnSection`)."

def encryptedWithKey_statute : StatuteAnswer encryptedWithKey where
  citation := "Tex. Bus. & Com. Code § 521.053(a)"
  code := .BC
  sect := "521.053"
  words := "including data that is encrypted if the person accessing the data has the key required to \
    decrypt the data."
  holding := "Yes. § 521.053(a), which defines the breach that triggers the notice duty, expressly \
    includes data 'that is encrypted if the person accessing the data has the key required to \
    decrypt the data'. Applying § 521.002(a)(2)(A)'s not-encrypted condition to exclude that \
    data would leave those words with no effect, since health information under (a)(2)(B) is \
    covered whether or not it is encrypted."
  changed := false

theorem oneOfNameOrItemEncrypted_settled : Settled oneOfNameOrItemEncrypted := sorry
theorem scopeExceptionAndSixtyDays_settled : Settled scopeExceptionAndSixtyDays := sorry
theorem maintainerTellsAg_settled : Settled maintainerTellsAg := sorry
theorem whichDateGoverns_settled : Settled whichDateGoverns := sorry
theorem scopeOfTheCap_settled : Settled scopeOfTheCap := sorry

end CaseLaw

/-- The sections whose amendments since 1 September 2012 the dated rules account
for. § 521.053(a) and (c)–(h) were unchanged in what is modelled here. Of (i),
the dated rules give the deadlines; the contents of the notice are answered only
from 1 September 2023 (`agNoticeCompleteOn`). -/
def versioned : List (Code × String) := [(.BC, "521.053")]

end TxLaw.Rules.BC.BreachNotice
