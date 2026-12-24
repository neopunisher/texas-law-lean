import TxLaw.Rules.Core

/-!
# Public information: when a person's home and contact details are held back

Government Code §§ 552.117, 552.1175 and 552.137, the election in § 552.024
that § 552.117(a)(1) points to, and Tax Code § 25.025 (home addresses in
appraisal records). Written from the official text as downloaded (Tax Code
§ 25.025 and Government Code § 552.117 show amendments effective December 4,
2025). Older lists of covered people are not modelled, so this is not the text
for an earlier request. § 552.137 was last amended in 2009.

A person is described by what they have done (`Tie`s: a position, whether they
still hold it or how they left, and whose tie it is), and each section's list
is computed from that. Nothing here is a field saying "protected".

Each section does a different job and they do not line up:
* § 552.117 *excepts* home address, home telephone, emergency contact, social
  security number and family information. For some people an election is
  needed; for most on the list it is not. Date of birth is not in it.
* § 552.1175 makes those and date of birth *confidential*, only on the
  person's own choice, on a form, with evidence.
* Tax Code § 25.025 covers only the home address in appraisal records, and
  adds victims of violence who appear in neither Government Code list.
* § 552.137 covers e-mail addresses of members of the public.

Not modelled: other exceptions (common-law privacy under § 552.101, the
personnel-file exception of § 552.102), the § 552.301 ruling procedure, waiver,
rights of access of the person concerned (§ 552.023), the school-district rules
on employees' social security numbers (§§ 552.024(a-1), 552.147(a-1)), and
§ 552.147 beyond the redaction of a living person's number. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.GV.PersonalInformationExceptions
open TxLaw.Rules

def cites : List (Code × String) :=
  [(.GV, "552.003"), (.GV, "552.024"), (.GV, "552.117"), (.GV, "552.1175"), (.GV, "552.137"),
   (.GV, "552.147"), (.GV, "311.014"), (.GV, "662.021"), (.TX, "25.025"), (.EL, "1.005")]
#guard citesExist cites

/-! ## Who a person is -/

/-- The positions the three lists name. Where two sections word a group
differently the difference is kept. -/
inductive Position where
  /-- "official or employee of a governmental body" (§ 552.117(a)(1)), of no
  kind listed separately. -/
  | governmentalBodyStaff
  | peaceOfficer
  /-- "security officer commissioned under Section 51.212, Education Code". -/
  | campusSecurityOfficer
  /-- "special investigators as described by Article 2A.002" (§ 552.1175(a)(1)). -/
  | specialInvestigator
  | reserveOfficer
  | deputyGameWarden
  | correctionsOfficer
  | countyJailer
  /-- Texas Department of Criminal Justice. -/
  | tdcj
  /-- "commissioned security officer" (Occ. Code § 1702.002). -/
  | commissionedSecurityOfficer
  | communitySupervision
  | attorneyGeneralOffice
  | juvenileJusticeDepartment
  | juvenileProbationOfficer
  | juvenileSupervisionOfficer
  | juvenileDetentionOfficer
  | juvenileFacilityStaff
  | armedForces
  /-- District, criminal district, county or municipal attorney with criminal or
  child protective services jurisdiction. -/
  | prosecutor
  | prosecutorStaff
  | civilCommitmentOffice
  /-- Includes magistrate judges (Tax Code § 25.025(a-1)(2); Elec. Code § 1.005). -/
  | federalJudge
  | federalBankruptcyJudge
  | usMarshal
  | stateJudge
  | judgeStaff
  | usAttorney
  /-- Assistant United States attorney, federal public defender, deputy or
  assistant federal public defender. -/
  | federalProsecutorOrDefender
  | usCriminalInvestigator
  | federalProtectiveService
  | cbpOfficer
  | cpsCaseworker
  | cpsContractorStaff
  | dfpsAttorney
  | electedPublicOfficer
  | firefighterEms
  | publicDefenderStaff
  /-- Governing board member, chancellor or president of a college or system:
  the three are treated alike throughout. -/
  | higherEdLeader
  | countyOrDistrictClerkOffice
  | courtAdministration
  | officeOfCourtAdministration
  | judicialConductCommission
  | electionWorker
  | universityPrisonHealth
  | medicalExaminerForensic
  deriving DecidableEq, Repr

/-- The facts Tax Code § 25.025(a-1)(1-a) asks about someone who has left. -/
structure Departure where
  retiredInLieuOfDiscipline : Bool := false
  eligibleToRetire : Bool := false
  /-- "ineligible to retire only as a result of an injury received in the course
  of the individual's employment". -/
  onlyInjuryPreventedRetirement : Bool := false
  eligibleForPension : Bool := false
  /-- "the entity that employed the individual does not offer a pension". -/
  employerOffersNoPension : Bool := false
  deriving DecidableEq, Repr

/-- "Honorably retired", defined in the same words for ch. 552 (§ 552.003(1-b))
and for Tax Code § 25.025 (subsection (a-1)(1-a)): (A) is that there is a
departure at all; (B)–(D) follow. -/
def honorablyRetired (d : Departure) : Bool :=
  !d.retiredInLieuOfDiscipline &&
  (d.eligibleToRetire || d.onlyInjuryPreventedRetirement) &&
  (d.eligibleForPension || d.employerOffersNoPension)

/-- Whose tie it is. "Family member" means "a minor child, adult child, spouse,
or surviving spouse" (§§ 552.117(c), 552.1175(i); Tax Code § 25.025(a-1)(1)). -/
inductive Relation where
  | self | spouse | survivingSpouse | minorChild | adultChild
  /-- Parent, sibling, roommate: named by none of these sections. -/
  | other
  deriving DecidableEq, Repr

def familyMember (r : Relation) : Bool :=
  r == .spouse || r == .survivingSpouse || r == .minorChild || r == .adultChild

def isChild (r : Relation) : Bool := r == .minorChild || r == .adultChild

/-- One connection to a position: the person's own, or a relative's. -/
structure Tie where
  position : Position
  /-- `none` while the position is held. -/
  left : Option Departure := none
  relation : Relation := .self
  deriving DecidableEq, Repr

def Tie.current (t : Tie) : Bool := t.left.isNone
/-- "current or honorably retired". -/
def Tie.currentOrHonorablyRetired (t : Tie) : Bool := t.left.all honorablyRetired

/-- The choice under § 552.024: stated to the main personnel officer "not later
than the 14th day after" employment, election or the end of service, and
changeable afterwards in writing (e). `true` means public access is refused. -/
structure Choice where
  triggered : Day
  stated : Option (Day × Bool) := none
  /-- Later written requests under (e), oldest first. -/
  changes : List (Day × Bool) := []
  /-- The legal holidays (§ 662.021) around the 14th day; § 311.014 does not list
  them. -/
  legalHolidays : List Day := []
  deriving Repr

structure Person where
  ties : List Tie
  /-- "killed in the line of duty" (§ 552.117(a)(4)). -/
  killedInLineOfDuty : Bool := false
  /-- Dead of another cause. § 552.147 speaks only of "a living person". -/
  deceased : Bool := false
  /-- § 552.024 choice, if one was ever due. -/
  choice024 : Option Choice := none
  /-- § 552.1175(b)(1): "chooses to restrict public access". -/
  chooses1175 : Bool := false
  /-- § 552.1175(b)(2): notified on the body's form. -/
  form1175 : Bool := false
  /-- § 552.1175(b)(2): "accompanied by evidence of the individual's status". -/
  evidence1175 : Bool := false
  /-- Tax Code § 25.025(b)(2)(A): the comptroller's form was filed. -/
  formAppraisal : Bool := false
  /-- § 25.025(b)(2)(B): the Office of Court Administration has notified the
  appraisal district of the judge's qualification. -/
  ocaNotified : Option Day := none
  /-- (a)(6), (7): protective order, emergency protective order or "other
  independent documentary evidence" that the person, the person's child or
  someone in the household is a victim of family violence, sexual assault or
  abuse, stalking or trafficking. -/
  victimEvidence : Bool := false
  /-- (a)(8): certified participant in the address confidentiality program. -/
  addressConfidentialityParticipant : Bool := false
  /-- Tax Code § 25.025(a)(18): a current or former member of the armed forces
  who has served in a designated combat zone. -/
  servedInCombatZone : Bool := false
  deriving Repr

/-- The kinds of information the sections name. -/
inductive Info where
  | homeAddress | homeTelephone | emergencyContact | ssn | familyMembers
  | dateOfBirth
  /-- Not in §§ 552.117 or 552.1175; e-mail is § 552.137's subject. -/
  | personalEmail
  | workAddress
  deriving DecidableEq, Repr

/-- Where the record sits. -/
inductive Record where
  | governmentalBody
  /-- "documents filed with a county clerk and ... with a district clerk". -/
  | clerkFiling
  /-- "tax appraisal records of an appraisal district". -/
  | appraisalRecord
  deriving DecidableEq, Repr

/-! ## § 552.024: the employee's election -/

/-- The last day to state the choice: (b) "not later than the 14th day after".
(d) calls this "the period established by this section", so a 14th day that is a
Saturday, Sunday or legal holiday is extended to the next day that is none of
those (§ 311.014(b)). -/
def deadline024 (c : Choice) : Day :=
  (c.triggered.plus 14).rollPast fun d => isWeekend d || c.legalHolidays.contains d

/-- Is public access closed on day `d`? (d): failing to choose in time leaves
the information public; (e) lets the person close or open it later. -/
def election024Restricts (c : Choice) (d : Day) : Bool :=
  let initial := match c.stated with
    | some (day, restrict) => decide (day ≤ deadline024 c) && decide (day ≤ d) && restrict
    | none => false
  c.changes.foldl (fun now (day, restrict) => if day ≤ d then restrict else now) initial

/-! ## § 552.117(a): the exception -/

def excepted117Info (i : Info) : Bool :=
  i == .homeAddress || i == .homeTelephone || i == .emergencyContact ||
  i == .ssn || i == .familyMembers

/-- (a)(2)–(27): the listed people, none of whom needs an election. -/
def listed117 (p : Person) (t : Tie) : Bool :=
  let self := t.relation == .self
  let selfOrFamily := self || familyMember t.relation
  match t.position with
  | .peaceOfficer => (self && t.currentOrHonorablyRetired) ||                        -- (2)
                     (self && p.killedInLineOfDuty)                                 -- (4)
  | .campusSecurityOfficer => self && t.currentOrHonorablyRetired                   -- (2)
  | .tdcj => self                                                                   -- (3)
  | .reserveOfficer | .deputyGameWarden | .correctionsOfficer =>
      self && p.killedInLineOfDuty                                                  -- (4)
  | .commissionedSecurityOfficer => self && t.current                               -- (5)
  | .communitySupervision => self && t.current                                      -- (6)
  | .attorneyGeneralOffice => selfOrFamily                                          -- (7)
  | .juvenileJusticeDepartment => self                                              -- (8)
  | .juvenileProbationOfficer | .juvenileSupervisionOfficer => self                 -- (9)
  | .juvenileFacilityStaff => self                                                  -- (10)
  | .armedForces => self                                                            -- (11)
  | .prosecutor => self                                                             -- (12)
  | .prosecutorStaff => self                                                        -- (13)
  | .civilCommitmentOffice => self                                                  -- (14)
  | .federalJudge | .federalBankruptcyJudge | .usMarshal | .stateJudge =>
      selfOrFamily                                                                  -- (15)
  | .usAttorney => selfOrFamily                                                     -- (15), (18)
  | .cpsCaseworker | .cpsContractorStaff => self                                    -- (16)
  | .electedPublicOfficer => self && t.current                                      -- (17)
  | .federalProsecutorOrDefender => self || t.relation == .spouse || isChild t.relation -- (18)
  | .firefighterEms => self && t.current                                            -- (19)
  | .publicDefenderStaff => self                                                    -- (20)
  | .higherEdLeader => self && t.current                                            -- (21)–(23)
  | .countyOrDistrictClerkOffice => self                                            -- (24)
  | .courtAdministration => self                                                    -- (25)
  | .officeOfCourtAdministration => self                                            -- (26)
  | .judicialConductCommission => self                                              -- (27)
  | .governmentalBodyStaff | .specialInvestigator | .countyJailer
  | .juvenileDetentionOfficer | .judgeStaff | .usCriminalInvestigator
  | .federalProtectiveService | .cbpOfficer | .dfpsAttorney | .electionWorker
  | .universityPrisonHealth | .medicalExaminerForensic => false

/-- Positions that make the holder an "official or employee of a governmental
body". Federal service and the military do not; nor do judges and their staff,
because "governmental body" does not include "the judiciary"
(§ 552.003(1)(B)(i)). Court administration, clerks' offices and the judicial
branch's agencies are left in: see `CaseLaw.whoIsTheJudiciary`. -/
def texasPublicPosition : Position → Bool
  | .armedForces | .federalJudge | .federalBankruptcyJudge | .usMarshal | .usAttorney
  | .federalProsecutorOrDefender | .usCriminalInvestigator | .federalProtectiveService
  | .cbpOfficer => false
  | .stateJudge | .judgeStaff => false
  | .commissionedSecurityOfficer | .juvenileFacilityStaff | .cpsContractorStaff => false
  | _ => true

/-! ## § 552.1175: confidentiality on the person's own choice -/

/-- (a): "This section applies only to" these. -/
def listed1175 (t : Tie) : Bool :=
  let self := t.relation == .self
  match t.position with
  | .peaceOfficer => self && t.currentOrHonorablyRetired          -- (1)
  | .specialInvestigator => self && t.currentOrHonorablyRetired   -- (1)
  | .countyJailer => self && t.currentOrHonorablyRetired          -- (2)
  | .tdcj => self                                                 -- (3)
  | .commissionedSecurityOfficer => self && t.current             -- (4)
  | .prosecutor => self                                           -- (5)
  | .prosecutorStaff => self                                      -- (5-a)
  | .communitySupervision => self && t.current                    -- (6)
  | .usCriminalInvestigator => self && t.current                  -- (7)
  | .federalProtectiveService => self && t.currentOrHonorablyRetired -- (8)
  | .attorneyGeneralOffice => self || familyMember t.relation     -- (9)
  | .juvenileProbationOfficer | .juvenileDetentionOfficer => self -- (10)
  | .juvenileFacilityStaff => self                                -- (11)
  | .juvenileJusticeDepartment => self                            -- (12)
  | .federalJudge | .federalBankruptcyJudge | .stateJudge => self -- (13)
  | .civilCommitmentOffice => self                                -- (14)
  | .armedForces => self                                          -- (15)
  | .cpsCaseworker | .cpsContractorStaff => self                  -- (16)
  | .electedPublicOfficer => self && t.current                    -- (17)
  | .firefighterEms => self && t.current                          -- (18)
  | .usAttorney | .federalProsecutorOrDefender => self            -- (19)
  | .publicDefenderStaff => self                                  -- (20)
  | .electionWorker => self                                       -- (21)
  | .higherEdLeader => self && t.current                          -- (22)–(24)
  | .countyOrDistrictClerkOffice => self                          -- (25)
  | .courtAdministration => self                                  -- (26)
  | .officeOfCourtAdministration => self                          -- (27)
  | .judicialConductCommission => self                            -- (28)
  | .governmentalBodyStaff | .campusSecurityOfficer | .reserveOfficer | .deputyGameWarden
  | .correctionsOfficer | .juvenileSupervisionOfficer | .usMarshal | .judgeStaff
  | .cbpOfficer | .dfpsAttorney | .universityPrisonHealth | .medicalExaminerForensic => false

def covered1175 (p : Person) : Bool := p.ties.any listed1175

/-- (b) information, confidential only if both (1) and (2); (d) it does not
reach appraisal records, (e) nor clerk filings. -/
def confidential1175 (p : Person) (i : Info) (r : Record) : Bool :=
  covered1175 p && (excepted117Info i || i == .dateOfBirth) &&
  p.chooses1175 && p.form1175 && p.evidence1175 && r == .governmentalBody

/-- "except as otherwise provided by Section 552.024" (§ 552.117(a)(1)), for a
current or former official or employee. § 552.024(f) takes the election away
from anyone to whom § 552.1175 applies, and then nothing is "otherwise
provided": the words leave (a)(1) standing with no election. See
`jailer_silent_still_excepted` and `CaseLaw.paragraphOneWithout024`. -/
def paragraphOne (p : Person) (t : Tie) (asOf : Day) : Bool :=
  t.relation == .self && texasPublicPosition t.position &&
  (covered1175 p || (p.choice024.any (election024Restricts · asOf)))

/-- Is the information excepted from disclosure by § 552.117 on day `asOf`?
(b): clerk filings are exempt from the section. -/
def excepted117 (p : Person) (i : Info) (r : Record) (asOf : Day) : Bool :=
  r != .clerkFiling && excepted117Info i &&
  p.ties.any fun t => listed117 p t || paragraphOne p t asOf

/-- May a governmental body withhold without asking the attorney general?
§ 552.024(c)(2) on an election; § 552.1175(f) for what (b) makes confidential;
§ 552.147(b) for a living person's social security number. Being on the
§ 552.117 list gives no such permission in these sections. -/
def mayRedactWithoutRuling (p : Person) (i : Info) (asOf : Day) : Bool :=
  (i == .ssn && !(p.killedInLineOfDuty || p.deceased)) ||
  confidential1175 p i .governmentalBody ||
  (excepted117Info i && !covered1175 p &&
   p.choice024.any (election024Restricts · asOf) &&
   p.ties.any fun t => t.relation == .self && texasPublicPosition t.position)

/-- §§ 552.117(b-1), 552.1175(e-1): a clerk must, on request, redact what the
clerk has posted on the Internet. -/
def clerkMustRedactPosting (p : Person) (i : Info) (asOf : Day) (requested : Bool) : Bool :=
  requested &&
  ((excepted117Info i && p.ties.any fun t => listed117 p t || paragraphOne p t asOf) ||
   (covered1175 p && (excepted117Info i || i == .dateOfBirth)))

/-! ## Tax Code § 25.025: the home address in appraisal records -/

/-- (a)(1)–(37), the ties that bring someone within the section.

(a)(9) does not say "current or former". Former and retired judges come in through
the definitions of "federal judge" and "state judge" ((a-1)(2)–(3)); a marshal has
no such definition, so a former marshal and that marshal's family are outside it.
**A choice:** a surviving spouse, a "family member" ((a-1)(1)), is within it
however the tie records that the marshal left, as in (27): no living marshal has
one. -/
def listed25025 (t : Tie) : Bool :=
  let self := t.relation == .self
  let selfOrFamily := self || familyMember t.relation
  match t.position with
  | .peaceOfficer => self || t.relation == .spouse || t.relation == .survivingSpouse || -- (1)
                     (t.relation == .adultChild && t.current)                          -- (2)
  | .countyJailer => self && t.currentOrHonorablyRetired                -- (3)
  | .tdcj => self && t.current                                          -- (4)
  | .commissionedSecurityOfficer => self && t.current                   -- (5)
  | .federalJudge | .federalBankruptcyJudge | .stateJudge => selfOrFamily -- (9)
  | .usMarshal => t.relation == .survivingSpouse || (selfOrFamily && t.current) -- (9)
  | .prosecutor => self                                                 -- (10)
  | .prosecutorStaff => self                                            -- (11)
  | .communitySupervision => self && t.current                          -- (12)
  | .usCriminalInvestigator => self && t.current                        -- (13)
  | .federalProtectiveService => self && t.currentOrHonorablyRetired    -- (14)
  | .usAttorney | .federalProsecutorOrDefender =>
      self || t.relation == .spouse || isChild t.relation               -- (15)
  | .attorneyGeneralOffice => selfOrFamily                              -- (16)
  | .medicalExaminerForensic => self && t.current                       -- (17)
  | .juvenileJusticeDepartment => self                                  -- (19)
  | .juvenileProbationOfficer | .juvenileSupervisionOfficer => self     -- (20)
  | .juvenileFacilityStaff => self                                      -- (21)
  | .civilCommitmentOffice => self                                      -- (22)
  | .judgeStaff => self                                                 -- (23)
  | .cpsCaseworker | .cpsContractorStaff => self                        -- (24)
  | .electedPublicOfficer => self && t.current                          -- (25)
  | .firefighterEms => self && t.current                                -- (26)
  | .cbpOfficer => t.relation == .survivingSpouse ||
      ((self || t.relation == .spouse || t.relation == .adultChild) && t.current) -- (27)
  | .universityPrisonHealth => self                                     -- (28)
  | .dfpsAttorney => self                                               -- (29)
  | .higherEdLeader => self && t.current                                -- (30)–(32)
  | .publicDefenderStaff => self                                        -- (33)
  | .countyOrDistrictClerkOffice => self                                -- (34)
  | .courtAdministration => self                                        -- (35)
  | .officeOfCourtAdministration => self                                -- (36)
  | .judicialConductCommission => self                                  -- (37)
  | .governmentalBodyStaff | .campusSecurityOfficer | .specialInvestigator
  | .reserveOfficer | .deputyGameWarden | .correctionsOfficer
  | .juvenileDetentionOfficer | .armedForces | .electionWorker => false

/-- (a), with (6)–(8) and (18), which turn on the person's own showing. -/
def covered25025 (p : Person) : Bool :=
  p.ties.any listed25025 || p.victimEvidence || p.addressConfidentialityParticipant ||
  p.servedInCombatZone

/-- "a federal or state judge, or the spouse of a federal or state judge".
"Federal judge" includes a bankruptcy judge (§ 25.025(a-1)(2)(C)). -/
def judgeOrSpouse (p : Person) : Bool :=
  p.ties.any fun t => (t.position == .federalJudge || t.position == .federalBankruptcyJudge ||
      t.position == .stateJudge) &&
    (t.relation == .self || t.relation == .spouse)

/-- (b): the home address in appraisal records is confidential if the person is
covered and either filed the comptroller's form ((c): good until rescinded) or
is a judge or judge's spouse whose qualification the OCA has notified. -/
def appraisalAddressConfidential (p : Person) (asOf : Day) : Bool :=
  covered25025 p &&
  (p.formAppraisal || (judgeOrSpouse p && p.ocaNotified.any fun d => decide (d ≤ asOf)))

/-- (d): the address may still be disclosed as identifying *property*, if it
does not identify the individual who elected. -/
def mayDiscloseAsPropertyAddress (identifiesPerson : Bool) : Bool := !identifiesPerson

/-! ## § 552.137: e-mail addresses -/

/-- The facts about an e-mail address in a governmental body's records. -/
structure Email where
  /-- "provided for the purpose of communicating electronically with a
  governmental body". -/
  providedToCommunicate : Bool := true
  /-- The sender is part of the very governmental body written to. -/
  senderPartOfThatBody : Bool := false
  /-- (c)(1): contractor or contractor's agent. -/
  fromContractor : Bool := false
  /-- (c)(2): vendor seeking to contract, or agent. -/
  fromVendorSeeking : Bool := false
  /-- (c)(3): in a bid or proposal response, or given in negotiating. -/
  inBidOrNegotiation : Bool := false
  /-- (c)(4): on a letterhead or other document "made available to the public". -/
  onPublicDocument : Bool := false
  /-- (c)(5): to comment on or get notices about a license application. -/
  licenseCommentOrNotice : Bool := false
  /-- (c)(5): "or receiving orders or decisions from a governmental body". -/
  toReceiveOrdersOrDecisions : Bool := false
  affirmativeConsent : Bool := false
  deriving Repr

/-- "a member of the public". The Austin court of appeals held that the phrase
"does not include a person who is part of the governmental body that was
“communicat[ed] . . . with” by email." (The Austin Bulldog v. Leffingwell, No.
03-13-00604-CV, April 8, 2016). -/
def memberOfThePublic (e : Email) : Bool := !e.senderPartOfThatBody

/-- (c). -/
def takenOutBy137c (e : Email) : Bool :=
  e.fromContractor || e.fromVendorSeeking || e.inBidOrNegotiation || e.onPublicDocument ||
  e.licenseCommentOrNotice || e.toReceiveOrdersOrDecisions

/-- (a): "confidential and not subject to disclosure". -/
def emailConfidential (e : Email) : Bool :=
  e.providedToCommunicate && memberOfThePublic e && !takenOutBy137c e

/-- Who is asking. (d) frees disclosure "to another governmental body or to a
federal agency". -/
inductive Recipient where
  | requestor | otherGovernmentalBody | federalAgency
  deriving DecidableEq, Repr

/-- (b), (d). -/
def mayDiscloseEmail (e : Email) (r : Recipient) : Bool :=
  !emailConfidential e || e.affirmativeConsent || r != .requestor

/-! ## What the text does -/

private def day0 : Day := date 2026 1 5
private def one (pos : Position) : Person := { ties := [{ position := pos }] }

/-- Someone on no list (an ordinary homeowner) gets nothing from these
sections. -/
theorem ordinary_person_address_not_excepted :
    excepted117 { ties := [] } .homeAddress .governmentalBody day0 = false ∧
    appraisalAddressConfidential { ties := [], formAppraisal := true } day0 = false := by decide

/-- When the 14th day is a weekday and no holiday, it is in time and the 15th is
not; a late statement is no election, though a later written request under (e)
closes access. -/
theorem election_fourteenth_day :
    election024Restricts { triggered := date 2026 3 2, stated := some (date 2026 3 16, true) }
      (date 2026 4 1) = true ∧
    election024Restricts { triggered := date 2026 3 2, stated := some (date 2026 3 17, true) }
      (date 2026 4 1) = false ∧
    election024Restricts { triggered := date 2026 3 2, changes := [(date 2026 3 17, true)] }
      (date 2026 4 1) = true := by decide

/-- A 14th day that is closed is extended (§ 311.014(b)). From Saturday 7 March
2026 it is Saturday the 21st, so Monday the 23rd is in time and the 24th is not.
From 11 December 2026 it is Christmas Day, a Friday, so Monday the 28th is in time
if the 25th is listed as a legal holiday. -/
theorem election_closed_fourteenth_day :
    election024Restricts { triggered := date 2026 3 7, stated := some (date 2026 3 23, true) }
      (date 2026 4 1) = true ∧
    election024Restricts { triggered := date 2026 3 7, stated := some (date 2026 3 24, true) }
      (date 2026 4 1) = false ∧
    election024Restricts { triggered := date 2026 12 11, stated := some (date 2026 12 28, true),
                           legalHolidays := [date 2026 12 25] } (date 2027 1 4) = true ∧
    election024Restricts { triggered := date 2026 12 11, stated := some (date 2026 12 28, true) }
      (date 2027 1 4) = false := by decide

/-- A police officer need do nothing to have the address excepted, but the
date of birth is outside § 552.117 and needs the § 552.1175 election. -/
theorem officer_birth_date_needs_election :
    excepted117 (one .peaceOfficer) .homeAddress .governmentalBody day0 = true ∧
    excepted117 (one .peaceOfficer) .dateOfBirth .governmentalBody day0 = false ∧
    confidential1175 (one .peaceOfficer) .dateOfBirth .governmentalBody = false ∧
    confidential1175 { one .peaceOfficer with
      chooses1175 := true, form1175 := true, evidence1175 := true }
      .dateOfBirth .governmentalBody = true := by decide

/-- Excepted, yet not something the body may black out on its own: that
permission comes with an election or with § 552.1175, not with the list. -/
theorem listed_but_must_ask :
    excepted117 (one .peaceOfficer) .homeAddress .governmentalBody day0 = true ∧
    mayRedactWithoutRuling (one .peaceOfficer) .homeAddress day0 = false ∧
    mayRedactWithoutRuling (one .peaceOfficer) .ssn day0 = true := by decide

/-- An officer who was fired (not honorably retired) drops off both Government
Code lists for officers but stays within Tax Code § 25.025(a)(1), which says
"current or former". -/
theorem fired_officer :
    let p : Person := { ties := [{ position := .peaceOfficer,
                                   left := some { retiredInLieuOfDiscipline := true } }],
                        formAppraisal := true }
    excepted117 p .homeAddress .governmentalBody day0 = false ∧
    covered1175 p = false ∧ appraisalAddressConfidential p day0 = true := by decide

/-- A county jailer is not on the § 552.117 list beyond (a)(1), and § 552.024(f)
removes the election, so read literally the address is excepted although the
jailer chose nothing, while § 552.1175 would have required a choice. -/
theorem jailer_silent_still_excepted :
    excepted117 (one .countyJailer) .homeAddress .governmentalBody day0 = true ∧
    confidential1175 (one .countyJailer) .homeAddress .governmentalBody = false := by decide

/-- An ordinary city employee who never chose is public. -/
theorem city_employee_silent_is_public :
    excepted117 (one .governmentalBodyStaff) .homeAddress .governmentalBody day0 = false := by decide

/-- § 552.117(a)(11) has no election and no employment by a Texas body: a
former service member's home address is excepted in any body's records. -/
theorem veteran_address_excepted :
    excepted117 { ties := [{ position := .armedForces, left := some {} }] }
      .homeAddress .governmentalBody day0 = true := by decide

/-- Two juvenile officers, two lists that differ: a detention officer is in
§ 552.1175 but not § 552.117; a supervision officer is in § 552.117 but not
§ 552.1175. -/
theorem juvenile_officer_lists_differ :
    listed117 (one .juvenileDetentionOfficer) { position := .juvenileDetentionOfficer } = false ∧
    listed1175 { position := .juvenileDetentionOfficer } = true ∧
    listed117 (one .juvenileSupervisionOfficer) { position := .juvenileSupervisionOfficer } = true ∧
    listed1175 { position := .juvenileSupervisionOfficer } = false := by decide

/-- A federal public defender's surviving spouse is outside § 552.117(a)(18),
"the spouse or child", while a United States attorney's family, including a
surviving spouse, is within (15). -/
theorem surviving_spouse_of_federal_defender :
    listed117 { ties := [] } { position := .federalProsecutorOrDefender,
                               relation := .survivingSpouse } = false ∧
    listed117 { ties := [] } { position := .usAttorney, relation := .survivingSpouse } = true := by
  decide

/-- Judges and their staff are not employees of a "governmental body", so an
election under § 552.024 does nothing for a judge's staff member. -/
theorem judge_staff_election :
    excepted117 { ties := [{ position := .judgeStaff }],
                  choice024 := some { triggered := date 2026 3 2,
                                      changes := [(date 2026 3 2, true)] } }
      .homeAddress .governmentalBody (date 2026 4 1) = false := by decide

/-- A bankruptcy judge needs no form once the OCA has notified. -/
theorem bankruptcy_judge_without_form :
    appraisalAddressConfidential { ties := [{ position := .federalBankruptcyJudge }],
                                   ocaNotified := some (date 2026 1 1) } day0 = true := by decide

/-- A stalking victim on no list can close the appraisal record but gets
nothing from § 552.117. -/
theorem stalking_victim :
    let p : Person := { ties := [], victimEvidence := true, formAppraisal := true }
    appraisalAddressConfidential p day0 = true ∧
    excepted117 p .homeAddress .governmentalBody day0 = false := by decide

/-- A judge's spouse needs no form once the OCA has notified; a judge's child does. -/
theorem judge_spouse_without_form :
    appraisalAddressConfidential { ties := [{ position := .stateJudge, relation := .spouse }],
                                   ocaNotified := some (date 2026 1 1) } day0 = true ∧
    appraisalAddressConfidential { ties := [{ position := .stateJudge, relation := .adultChild }],
                                   ocaNotified := some (date 2026 1 1) } day0 = false := by decide

/-- A marshal and the marshal's family are within Tax Code § 25.025(a)(9) only
while the marshal serves, apart from a surviving spouse; a former judge stays
within it. -/
theorem former_marshal_appraisal :
    let p (pos : Position) (r : Relation) (l : Option Departure) : Person :=
      { ties := [{ position := pos, relation := r, left := l }], formAppraisal := true }
    appraisalAddressConfidential (p .usMarshal .self none) day0 = true ∧
    appraisalAddressConfidential (p .usMarshal .spouse none) day0 = true ∧
    appraisalAddressConfidential (p .usMarshal .self (some {})) day0 = false ∧
    appraisalAddressConfidential (p .usMarshal .spouse (some {})) day0 = false ∧
    appraisalAddressConfidential (p .usMarshal .survivingSpouse (some {})) day0 = true ∧
    appraisalAddressConfidential (p .stateJudge .spouse (some {})) day0 = true := by decide

/-- Deeds and court filings are outside both Government Code exceptions. -/
theorem clerk_filings_exempt :
    excepted117 (one .peaceOfficer) .homeAddress .clerkFiling day0 = false ∧
    clerkMustRedactPosting (one .peaceOfficer) .homeAddress day0 true = true := by decide

theorem email_resident_and_vendor :
    emailConfidential {} = true ∧
    emailConfidential { fromVendorSeeking := true } = false ∧
    mayDiscloseEmail {} .requestor = false ∧
    mayDiscloseEmail {} .federalAgency = true := by decide

/-! ## Open questions -/

namespace CaseLaw

def paragraphOneWithout024 : OpenQuestion where
  sections := [(.GV, "552.117"), (.GV, "552.024"), (.GV, "552.1175")]
  question := "For a public employee to whom § 552.1175 applies and whom § 552.117(a)(2)-(27) does not list, does (a)(1) except the information with no election, since § 552.024 does not apply to that person, or is § 552.1175(b)'s choice the only route?"
  assumed := "The words: (a)(1) excepts, nothing being otherwise provided."

theorem paragraphOneWithout024_settled : Settled paragraphOneWithout024 := sorry

def whoIsTheJudiciary : OpenQuestion where
  sections := [(.GV, "552.003"), (.GV, "552.117"), (.GV, "552.024")]
  question := "Which court, clerk's-office and judicial-agency employees are in 'the judiciary' that § 552.003(1)(B)(i) leaves out of 'governmental body', so that § 552.117(a)(1) and § 552.024 do not reach them?"
  assumed := "Judges and judges' staff only."

theorem whoIsTheJudiciary_settled : Settled whoIsTheJudiciary := sorry

def formerMarshal : OpenQuestion where
  sections := [(.GV, "552.117")]
  question := "In § 552.117(a)(15), do the words 'current or former' reach a marshal or a United States attorney, or only the judges they stand next to?"
  assumed := "They reach them: the position is read at any time."

theorem formerMarshal_settled : Settled formerMarshal := sorry

def survivingSpouseOfMarshal : OpenQuestion where
  sections := [(.TX, "25.025")]
  question := "Tax Code § 25.025(a)(9) covers a family member, which includes a surviving spouse ((a-1)(1)), of 'a marshal of the United States Marshals Service', without the words 'current or former'. Is the surviving spouse of a marshal who has died covered, and must the marshal have held office at death?"
  assumed := "Covered, however the marshal left office."

theorem survivingSpouseOfMarshal_settled : Settled survivingSpouseOfMarshal := sorry

def electionDate : OpenQuestion where
  sections := [(.GV, "552.024"), (.GV, "552.117")]
  question := "Which day's election governs a pending request: the day the request is received, the day of the response, or some other?"
  assumed := "The caller passes the day; the cases use the day of the request."

theorem electionDate_settled : Settled electionDate := sorry

def ordersOrDecisions : OpenQuestion where
  sections := [(.GV, "552.137")]
  question := "In § 552.137(c)(5), does 'or receiving orders or decisions from a governmental body' stand alone, or only in connection with a license application?"
  assumed := "It stands alone."

theorem ordersOrDecisions_settled : Settled ordersOrDecisions := sorry

end CaseLaw

end TxLaw.Rules.GV.PersonalInformationExceptions
