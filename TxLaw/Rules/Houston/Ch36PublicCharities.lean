import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 36: public charities and trusts

Written from the printed code (Supplement No. 92; Article V as amended in its
entirety by Ord. No. 2005-1346), in three passes:

1. **Types** – years and positions for the board of public trusts, a household
   applying to the W.A.T.E.R. Fund, a charitable solicitation and its
   certificate.
2. **The text, clause by clause** – the board of public trusts (§§ 36-20 to
   36-30), the Houston Foundation (§§ 36-46 to 36-50), the W.A.T.E.R. Fund
   shares, cap and eligibility (§§ 36-61 to 36-64), and the solicitation rules,
   deadlines and penalty of article V (§§ 36-71 to 36-85).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The § 36-83 exceptions reach the fraud ban.** § 36-83 excepts members-only
  and on-premises solicitation "from the operation of sections 36-71 through
  36-81". That range includes § 36-73, so a knowingly false representation made
  while soliciting one's own members, or on premises one controls, is outside
  § 36-73 (`premises_exception_reaches_fraud_ban`); and it includes § 36-74, so
  a minor soliciting in a roadway with a property owner's permission is outside
  § 36-74(a)'s minor rule (`premises_exception_reaches_roadway_rule`); since a
  roadway is a public street, that second case needs the city's own permission
  as the one controlling the premises, so it is narrow. Other law (Penal Code,
  § 36-85) still applies; only these sections lapse.
* **City employees in the roadway.** § 36-74(a) bars standing in a roadway to
  solicit "Except as provided in section 36-75", and § 36-75(c) lets a city
  employee or agent do so, as Transportation Code § 552.0071(a) requires. But
  § 36-74(b)(3) and (4) bind everyone soliciting under a class A certificate,
  with no § 36-75 exception: stay "on a shoulder, improved shoulder, curb or
  sidewalk", and "not enter the roadway". On the words the employee the code
  lets into the roadway breaks (b) by being there
  (`city_employee_roadway_conflict`). The specific § 36-75(c), backed by state
  law, is the likely winner (`roadsideUnlawfulEmployeeReading`); recorded as an
  open question.
* **Class A timing.** A class A statement must be filed by the eleventh day
  before soliciting begins, and the director has five working days to act, so a
  timely filer always has a certificate or a deficiency notice by the start
  (`class_A_answer_before_start`), assuming no more than two holidays fall in
  the window.
* **The W.A.T.E.R. shares add up** to 100 percent (`water_shares_total`), and a
  recipient who reaches $100 waits six months.
* **Trustee terms.** Nine positions; five (the odd ones) turn over in odd years
  and four in even years (`odd_even_split`), each for two years, March 23 to
  March 22 (`term_is_two_years`).

Three sections whose headings the scan prints as "See." (§§ 36-27, 36-29 and
36-47) follow §§ 36-26, 36-28 and 36-46 in the text; `tools/houston.py` reads
the headings as "Sec." and the section index lists them.

Choices, each marked "**A choice:**" where made: "between the hours of 9:00
p.m. and 8:00 a.m." includes both ends; "within N working days" counts N
working days after receipt; a week has five working days less holidays; among
low-income applicants the three-month preference of § 36-62(3) comes before the
order of receipt.

Not modelled: the trust law of §§ 36-2 and 36-3 (who may sue and when a trust
fails); the general heads and powers of § 36-26 and the board's discretion in
§ 36-46; the contents of the registration statement beyond its numeric
thresholds. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch36PublicCharities

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the chapter cites: investment of trust funds (Local
Government Code ch. 104, § 104.001), and the roadway solicitation by city
employees § 36-75(c) refers to (Transportation Code § 552.0071); with the
general enforcement authority § 36-84 relies on (Local Government Code § 54.001). -/
def cites : List (Code × String) := [(.LG, "104.001"), (.TN, "552.0071"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["36-1", "36-20", "36-21", "36-23", "36-24", "36-26", "36-27", "36-28", "36-29", "36-46", "36-47", "36-48", "36-49",
   "36-50", "36-61", "36-62", "36-63", "36-71", "36-72", "36-73", "36-74", "36-75", "36-76",
   "36-77", "36-78", "36-79", "36-80", "36-81", "36-82", "36-83", "36-84", "36-85"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1–2. Article I: the city's charitable budget -/

/-- § 36-1: the city "shall, as a part of its fixed budget, designate and limit the
amount of moneys which it shall expend through such boards, and will not be
responsible in any one year for obligations of a charitable or social service
nature beyond such budget." The city's share of a year's obligations. -/
def cityResponsible (obligations budget : Cents) : Cents := min obligations budget

/-! ## Article II: board of public trusts -/

/-- § 36-20: "consisting ... of nine members". -/
def trustees : Nat := 9

/-- § 36-20: each "shall be a resident of the city ... Any person holding or
seeking political office shall be disqualified". The skill and character
standards are judgment, as a Bool input. -/
def trusteeQualified (resident holdsOrSeeksOffice meetsStandards : Bool) : Bool :=
  resident && !holdsOrSeeksOffice && meetsStandards

/-- § 36-21: "The terms for members in odd-numbered positions shall commence on
March 23 of each odd-numbered year and end on March 22 of the next following
odd-numbered year", and the even positions in even years. Does a term of
position `p` begin in `year`? -/
def termBegins (p year : Nat) : Bool := p % 2 == year % 2

/-- § 36-21: the year a term beginning in `year` ends (March 22). -/
def termEnds (year : Nat) : Nat := year + 2

/-- Positions one through nine. -/
def positions : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9]

/-- § 36-24: the president "shall hold such office for two years". -/
def presidentTermYears : Nat := 2

/-- § 36-23: trustees "shall serve without compensation". -/
def trusteePay : Nat := 0

/-- § 36-26(b)(5), § 36-28: city charity money "shall be disbursed and spent
exclusively by the board". § 36-29 and § 36-50: each
payment by check or warrant "signed by the director of treasury and
countersigned by the president or secretary of the board" and showing its
purpose. -/
def disbursementValid (treasurySigned presidentCountersigned secretaryCountersigned
    showsPurpose : Bool) : Bool :=
  treasurySigned && (presidentCountersigned || secretaryCountersigned) && showsPurpose

/-- § 36-27: bylaws and the appointment and pay of
agents and employees are "subject to the approval of the city council". -/
def employeeAppointmentValid (boardActs councilApproves : Bool) : Bool :=
  boardActs && councilApproves

/-! ## Article III: the Houston Foundation -/

/-- § 36-46: the foundation's purposes are at "the discretion of a majority in
number of the trustees"; "provided, that no gratuity that is purely personal,
and no pension, shall be granted to any individual". -/
def grantAllowed (votesFor : Nat) (personalGratuity pension : Bool) : Bool :=
  decide (trustees < 2 * votesFor) && !personalGratuity && !pension

/-- § 36-46: diverting income or principal from a donor's expressed wishes, when
"it shall seem to the trustees then in office wise", needs "the majority of such
trustees, with the approval of the city council". `inOffice` is the number then
in office, all nine unless there are vacancies. -/
def diversionAllowed (votesFor : Nat) (councilApproves : Bool) (inOffice : Nat := trustees) : Bool :=
  decide (inOffice < 2 * votesFor) && councilApproves

/-- What the instrument creating the trust says about a sale, lease, transfer
or exchange. -/
inductive InstrumentTerms where
  /-- nothing "otherwise specifically provided" -/
  | silent
  | forbids
  /-- it provides its own power and conditions, met or not -/
  | ownConditions (met : Bool)
  deriving DecidableEq, Repr

/-- § 36-47: "unless otherwise specifically provided in the instrument creating
the trust, the trustees ... shall have power, by unanimous vote and with the
approval of the mayor and city council, to sell, lease, transfer or exchange".
Where the instrument provides otherwise, it governs. -/
def saleAllowed (votesFor : Nat) (mayor council : Bool) : InstrumentTerms → Bool
  | .silent => votesFor == trustees && mayor && council
  | .forbids => false
  | .ownConditions met => met

/-- § 36-48: real estate is conveyed on a board resolution, "a like resolution
... passed by the city council", and the mayor's deed. -/
def conveyanceValid (boardResolution councilResolution mayorDeed : Bool) : Bool :=
  boardResolution && councilResolution && mayorDeed

/-- § 36-49: no mortgage, pledge or lien on foundation property "unless expressly
authorized to do so by the instrument creating such estate". -/
def lienAllowed (instrumentAuthorizes : Bool) : Bool := instrumentAuthorizes

/-! ## Article IV: the W.A.T.E.R. Fund -/

/-- § 36-61: gifts to the fund are "deposited in the city's trust and agency
account", "may be invested pursuant to Chapter 104, Texas Local Government
Code", and "shall not be diverted to the ordinary corporate purposes of the
city"; § 36-49 says the same of the Houston Foundation. -/
def fundUseAllowed (forStatedPurpose ordinaryCorporatePurpose : Bool) : Bool :=
  forStatedPurpose && !ordinaryCorporatePurpose

/-- § 36-62: "Eighty percent ... for assisting the elderly ..., five percent ...
for assisting persons with disability, and the remaining 15 percent ... for
assisting certain other residents". -/
def waterShares : List Nat := [80, 5, 15]

/-- The three classes of § 36-62. -/
inductive WClass where
  | elderly | disabled | lowIncome
  deriving DecidableEq, Repr

/-- A household applying, with money in cents a month. -/
structure Household where
  age : Nat
  disabled : Bool
  monthlyIncome : Cents
  unreimbursedMedical : Cents
  povertyGuideline : Cents
  singleFamilyCustomer : Bool
  serviceInApplicantsName : Bool
  residesThere : Bool
  includesCityEmployee : Bool
  deriving DecidableEq, Repr

/-- The conditions every recipient must meet: a single-family residential
customer, service "in the name of the applicant who must reside at the
property", and (4) no "active city employee" in the household. -/
def baseEligible (h : Household) : Bool :=
  h.singleFamilyCustomer && h.serviceInApplicantsName && h.residesThere && !h.includesCityEmployee

/-- § 36-62(1), (2): income "when adjusted by subtracting all medical bills for the
month not reimbursed ... is less than or equal to the current year's poverty
guidelines". -/
def adjustedWithin (h : Household) : Bool := h.monthlyIncome - h.unreimbursedMedical ≤ h.povertyGuideline

/-- § 36-62(1)–(3): the class, if any, a household qualifies in. (1) elderly: "at
least sixty years old" and adjusted income within the guideline; (2) disabled
and adjusted income within; (3) "Other residents who are otherwise ineligible"
with unadjusted income at most 100 percent of the guideline. -/
def qualifies (h : Household) : Option WClass :=
  if !baseEligible h then none
  else if 60 ≤ h.age && adjustedWithin h then some .elderly
  else if h.disabled && adjustedWithin h then some .disabled
  else if h.monthlyIncome ≤ h.povertyGuideline then some .lowIncome
  else none

/-- § 36-62: "The city shall give assistance ... based on the date of initial
application in the order that the applications are actually received"; § 36-63:
the utility official "shall select the recipients from those determined to be
qualified based on the order their applications are received". Of two
qualified applicants, does the first (received at `a`) come first? Among
low-income applicants see `servedFirstLowIncome`. -/
def servedFirst (a b : Nat) : Bool := a ≤ b

/-- § 36-62(3), low income residents: "Preference shall be given to those who
have met the guidelines for at least three months or more." Does the first
applicant (received at `a`, having met them `monthsA` months) come first?
**A choice:** the preference comes before the order of receipt, which decides
between two applicants alike in it (`lowIncomePreference`). -/
def servedFirstLowIncome (a b monthsA monthsB : Nat) : Bool :=
  if decide (3 ≤ monthsA) == decide (3 ≤ monthsB) then servedFirst a b else decide (3 ≤ monthsA)

/-- § 36-62: "Once a recipient has received benefits ... in the sum of $100.00 the
recipient shall not be entitled to any further benefits ... until a period of
six months has expired." -/
def mayReceiveMore (receivedSoFar : Cents) (monthsSinceCap : Nat) : Bool :=
  receivedSoFar < dollars 100 || 6 ≤ monthsSinceCap

/-! ## Article V: solicitation of funds for charitable purposes -/

/-- § 36-71 "Adult means an individual who has attained the age of 18 ... Minor
means an individual who has not attained the age of 18." -/
def isMinor (age : Nat) : Bool := age < 18

/-- The two certificates of § 36-71: class A includes "the solicitation of
occupants of vehicles on public streets"; class B does not. -/
inductive Cert where
  | classA | classB
  deriving DecidableEq, Repr

/-- How a request is communicated, for § 36-71: "limited to a solicitation
communicated in the physical presence of any individual or by telephone call
placed and received within the corporate limits of the city". -/
inductive Means where
  | inPerson | localTelephone
  /-- mail, the internet, a call not placed and received within the city -/
  | other
  deriving DecidableEq, Repr

/-- The facts of one act of solicitation. -/
structure Solicitation where
  /-- minutes after midnight -/
  minute : Nat
  registered : Bool
  certExpired : Bool
  purposeAsRegistered : Bool
  claimsCityEndorsement : Bool
  minorSoliciting : Bool
  animalHazard : Bool
  knowinglyFalse : Bool
  /-- 36-83: from the organization's own members -/
  fromMembers : Bool
  /-- 36-83: on premises owned or controlled, or with the owner's permission -/
  onPremises : Bool
  /-- 36-71: an "offer of membership in any organization" -/
  offerOfMembership : Bool
  /-- 36-71: made "by a governmental agency or political subdivision" -/
  byGovernment : Bool
  means : Means
  deriving DecidableEq, Repr

/-- § 36-72(3): "between the hours of 9:00 p.m. and 8:00 a.m." **A choice:** both
ends included. -/
def quietHours (minute : Nat) : Bool := inWindow (hm 21 0) (hm 8 0) minute

/-- § 36-83: "The following are excepted from the operation of sections 36-71
through 36-81: (1) ... from its members; (2) ... on premises owned or
controlled by the person soliciting funds or with the permission of the person
who owns or controls the premises". -/
def excepted (s : Solicitation) : Bool := s.fromMembers || s.onPremises

/-- § 36-71 "Solicit funds": "Expressly excluded ... are any offer of membership
in any organization and any solicitation of funds for any purpose either by a
governmental agency or political subdivision", and the means are limited
(`Means`). -/
def isSolicitationOfFunds (s : Solicitation) : Bool :=
  !s.offerOfMembership && !s.byGovernment && s.means != .other

/-- §§ 36-72 and 36-73: the solicitation is unlawful. (1)–(2) no certificate;
(3) quiet hours; (4) expired; (5) other purpose; (6) claimed endorsement;
(8) a minor; (9) an animal in hazard; § 36-73 a knowingly false
representation. All within § 36-83's excepted range. § 36-72(7) is not here: it
makes the failure to file the offense, not the solicitation (`failsToFile`). -/
def unlawful (s : Solicitation) : Bool :=
  isSolicitationOfFunds s && !excepted s &&
  (!s.registered || quietHours s.minute || s.certExpired || !s.purposeAsRegistered ||
   s.claimsCityEndorsement || s.minorSoliciting || s.animalHazard || s.knowinglyFalse)

/-- A roadside class A solicitation, for § 36-74. Distances in feet. -/
structure Roadside where
  inRoadway : Bool
  minor : Bool
  cityEmployee : Bool
  vest : Bool
  /-- distance to a signalized all-stop intersection -/
  distToSignalFt : Nat
  onShoulderCurbOrSidewalk : Bool
  onMedian : Bool
  obstructs : Bool
  /-- others soliciting simultaneously at the same location -/
  othersHere : Nat
  firstAidPresent : Bool
  locationInCert : Bool
  premisesException : Bool
  /-- (a) the minor's standing there is "permitted by the traffic laws of the state" -/
  trafficLawPermits : Bool
  deriving DecidableEq, Repr

/-- § 36-74(a): "Except as provided in section 36-75, it shall be unlawful for any
person to stand in a roadway to solicit funds. It shall be unlawful for a minor
to stand in a roadway for any purpose, including solicitation of funds, except
as permitted by the traffic laws of the state." § 36-75(c): a city employee or
agent "may solicit funds while standing in a roadway as authorized by Section
552.0071 of the Texas Transportation Code". The traffic-law exception is in the
minor sentence only, so a soliciting minor who is not a city employee or agent
is still within the first. -/
def sec74a (r : Roadside) : Bool :=
  (r.inRoadway && !r.cityEmployee) || (r.inRoadway && r.minor && !r.trafficLawPermits)

/-- § 36-74(b)–(d), for anyone soliciting "pursuant to a class A certificate":
(b)(1) vest; (2) "only within 40 feet of an intersection controlled by a traffic
signal"; (3) "only while located on a shoulder, improved shoulder, curb or
sidewalk adjacent to the roadway, excluding any median"; (4) "Does not enter
the roadway to solicit or retrieve funds"; (5) no obstruction; (c) first aid
"where more than four individuals are also soliciting"; (d) only at a location
in the certificate. Unlike (a), (b) carries no "Except as provided in section
36-75". -/
def sec74bcd (r : Roadside) : Bool :=
  !r.vest || 40 < r.distToSignalFt || !r.onShoulderCurbOrSidewalk || r.onMedian ||
  r.inRoadway || r.obstructs || (4 < r.othersHere && !r.firstAidPresent) || !r.locationInCert

/-- § 36-74 as written, for a class A roadside solicitation; all within § 36-83's
excepted range. -/
def roadsideUnlawful (r : Roadside) : Bool :=
  !r.premisesException && (sec74a r || sec74bcd r)

/-- The reading that gives § 36-75(c) effect: a city employee's place in the
roadway (and so off the shoulder) is not held against them under (b)(3)–(4). -/
def roadsideUnlawfulEmployeeReading (r : Roadside) : Bool :=
  if r.cityEmployee && r.inRoadway then
    roadsideUnlawful { r with inRoadway := false, onShoulderCurbOrSidewalk := true, onMedian := false }
      || (sec74a r && !r.premisesException)
  else roadsideUnlawful r

/-- § 36-75(a), (b): a city employee or agent may solicit for a nonprofit only if
the nonprofit holds a class A certificate. -/
def cityEmployeeSolicitationOK (orgHoldsClassA : Bool) : Bool := orgHoldsClassA

/-- § 36-76(c): with city employees soliciting, liability insurance "in the
amount of at least $1,000,000.00". -/
def insuranceOK (usesCityEmployees : Bool) (coverage : Cents) : Bool :=
  !usesCityEmployees || dollars 1_000_000 ≤ coverage

/-- § 36-76(a)(2)d., (5), (10), (12): the statement's numeric options. An
association may list only officers "if there are more than ten members"; only 20
organizers "If there are more than 20"; only five cities "in more than five other
cities"; convictions "within the past seven years". -/
def mayListOfficersOnly (members : Nat) : Bool := 10 < members

/-- § 36-76(a)(5): "If there are more than 20 such individuals, the person
registering may alternatively list the 20". -/
def organizersToList (n : Nat) : Nat := if 20 < n then 20 else n

/-- § 36-76(a)(10): "in more than five other cities, the person registering may
list the five most populated". -/
def citiesToList (n : Nat) : Nat := if 5 < n then 5 else n

/-- The kinds of offense § 36-76(a)(12) distinguishes. -/
inductive Offense where
  | felony | misdemeanorMoralTurpitude | otherMisdemeanor
  deriving DecidableEq, Repr

/-- § 36-76(a)(12): one "who within the past seven years has been convicted of
(or been incarcerated for any conviction of) a felony or a misdemeanor involving
moral turpitude". `lastIncarcerated` is the last day of any incarceration for
it; `filing` is the day of the registration statement. -/
def convictionReportable (o : Offense) (filing convicted : Day)
    (lastIncarcerated : Option Day) : Bool :=
  o != .otherMisdemeanor &&
  (decide (minusYears filing 7 ≤ convicted) ||
   lastIncarcerated.any fun d => decide (minusYears filing 7 ≤ d))

/-- § 36-77: a fee, "provided that no fee shall be charged to a nonprofit ... that
uses only employees or agents of the city to solicit funds pursuant to a class A
certificate". The fee is nonrefundable. -/
def feeCharged (c : Cert) (onlyCityEmployees : Bool) : Bool :=
  !(c == .classA && onlyCityEmployees)

/-- § 36-78(a): a class A statement "shall be filed not later than the eleventh
day before the date the solicitation of funds is to begin". -/
def classATimelyFiled (fileDay startDay : Nat) : Bool := fileDay + 11 ≤ startDay

/-- § 36-78: the director acts "Within five working days" (class A) or "ten
working days" (class B). -/
def actionWorkingDays : Cert → Nat
  | .classA => 5
  | .classB => 10

/-- Calendar days to cover `w` working days, starting the day after receipt,
with weekends and `holidays` extra days off. An upper bound: every 5 working days
need at most 7 calendar days. -/
def calendarBound (w holidays : Nat) : Nat := (w + holidays) / 5 * 7 + (w + holidays) % 5 + 2

/-- § 36-79: each certificate states, in red, "The issuance of this certificate of
registration is not an endorsement by the City of Houston", its period of
validity and a registration number, and (b) a class A certificate "each
location at which funds may be solicited"; § 36-80: it is "NOT TRANSFERABLE",
and "the authority a certificate confers shall be conferred only on the holder
named therein". -/
structure Certificate where
  kind : Cert
  disclaimerInRed : Bool
  showsPeriod : Bool
  hasNumber : Bool
  listsLocations : Bool
  notTransferableInRed : Bool
  deriving DecidableEq, Repr

/-- §§ 36-79, 36-80: a certificate in proper form. -/
def certificateInForm (c : Certificate) : Bool :=
  c.disclaimerInRed && c.showsPeriod && c.hasNumber && c.notTransferableInRed &&
  (c.kind != .classA || c.listsLocations)

/-- § 36-80: the certificate authorizes only the named holder. -/
def certAuthorizes (holder solicitor : String) : Bool := holder == solicitor

/-- § 36-82: registration and closing statements are "public records ... whether
or not a certificate of registration has been issued". § 36-85: compliance
"shall not be deemed to excuse compliance with any other valid and applicable
laws". -/
def statementPublic (_certificateIssued : Bool) : Bool := true

/-- § 36-85: compliance with article V excuses nothing else. -/
def lawfulOverall (compliesArticleV compliesOtherLaw : Bool) : Bool :=
  compliesArticleV && compliesOtherLaw

/-- § 36-81(a): class A expires "not later than 30 days from the date of issuance,
or upon the termination of the solicitation period specified, whichever is
less"; class B, "not later than one year from the date of issuance, or upon the
termination ...". § 1-2: "year" is a calendar year (`plusYears`), 365 or 366
days. Days after issuance. -/
def expiresAfter (c : Cert) (issued : Day) (periodDays : Nat) : Nat :=
  match c with
  | .classA => min 30 periodDays
  | .classB => min (daysBetween issued (plusYears issued 1)) periodDays

/-- § 36-81(b), (c): a preliminary closing statement "no later than 30 days" and
the closing statement "Not later than 120 days after the expiration". -/
def preliminaryDue (expiry : Nat) : Nat := expiry + 30

/-- § 36-81(b): the closing statement "Not later than 120 days after the
expiration of its certificate". -/
def closingDue (expiry : Nat) : Nat := expiry + 120

/-- A statement due on day `due` has not been filed on time, as of day `today`;
`filed` is the day it was filed, if it was. -/
def missedDue (due today : Nat) : Option Nat → Bool
  | some d => due < d
  | none => due < today

/-- § 36-72(7): "For any person issued a certificate of registration hereunder to
fail to file any financial statement required to be filed under this article":
the preliminary closing statement (§ 36-81(c)) and the closing statement
(§ 36-81(b)). An IRS information return filed in place of either (§ 36-81(d))
counts as filing it. Days as in `preliminaryDue`. -/
def failsToFile (issuedCertificate : Bool) (expiry today : Nat)
    (preliminaryFiled closingFiled : Option Nat) : Bool :=
  issuedCertificate &&
  (missedDue (preliminaryDue expiry) today preliminaryFiled ||
   missedDue (closingDue expiry) today closingFiled)

/-- § 36-81(b): funds held "for over 30 days before disbursement" require the
name of the financial institution. -/
def bankNameRequired (daysHeld : Nat) : Bool := 30 < daysHeld

/-- § 36-81(b): food may be valued "to the nearest multiple of $100.00".
**A choice:** a half rounds up. -/
def foodValueRounded (value : Cents) : Cents := (value + dollars 50) / dollars 100 * dollars 100

/-- § 36-84: "punished as provided by section 1-6", at most $500; "Each day that
any violation continues shall constitute a separate offense"; but an offense
that "also constitutes an offense pursuant to state law shall be punishable in
accordance with the applicable state law". Highest city fine over `days` days;
`none` when state law governs. -/
def maxCityFine (days : Nat) (alsoStateOffense : Bool) : Option Cents :=
  if alsoStateOffense then none else some (generalMaxFine days)

/-! ## 3. Statements and proofs -/

/-- The nine positions split five odd and four even: five terms begin in odd
years, four in even years. -/
theorem odd_even_split :
    (positions.filter fun p => termBegins p 2025).length = 5 ∧
    (positions.filter fun p => termBegins p 2026).length = 4 := by decide

/-- Each term runs two years, and a position's next term begins in a year of the
same parity, the year its last term ended. -/
theorem term_is_two_years (p y : Nat) (h : termBegins p y = true) :
    termEnds y - y = 2 ∧ termBegins p (termEnds y) = true := by
  simp [termBegins, termEnds] at *; omega

/-- A majority of nine is five; four votes cannot divert a gift. -/
example : diversionAllowed 5 true = true := by decide
example : diversionAllowed 4 true = false := by decide
/-- With two vacancies, four of the seven then in office are a majority. -/
example : diversionAllowed 4 true 7 = true ∧ diversionAllowed 3 true 7 = false := by decide

/-- § 36-47's unanimity: eight of nine cannot sell foundation property. -/
example : saleAllowed 8 true true .silent = false := by decide
example : saleAllowed 9 true true .silent = true := by decide
/-- An instrument that forbids a sale is not a permission to sell. -/
example : saleAllowed 0 false false .forbids = false ∧ saleAllowed 9 true true .forbids = false := by
  decide

/-- The W.A.T.E.R. shares add up to the whole. -/
theorem water_shares_total : waterShares.sum = 100 := by decide

/-- After $100 a recipient waits six months. -/
example : mayReceiveMore (dollars 100) 5 = false := by decide
example : mayReceiveMore (dollars 100) 6 = true := by decide
example : mayReceiveMore (dollars 99) 0 = true := by decide

/-- A 65-year-old with $1,500 a month income, $400 unreimbursed medical bills,
and a $1,255 guideline qualifies as elderly; without the medical deduction the
same income would not meet the low-income test. -/
theorem elderly_medical_deduction :
    let h : Household := ⟨65, false, dollars 1500, dollars 400, dollars 1255, true, true, true, false⟩
    qualifies h = some .elderly ∧ decide (h.monthlyIncome ≤ h.povertyGuideline) = false := by
  decide

/-- A city employee in the household bars every class. -/
theorem city_employee_bars (h : Household) (he : h.includesCityEmployee = true) :
    qualifies h = none := by
  simp [qualifies, baseEligible, he]

/-- A solicitation from members, with every other fault present, including a
knowingly false representation, is outside §§ 36-72 and 36-73. -/
theorem premises_exception_reaches_fraud_ban :
    let s : Solicitation := ⟨22 * 60, false, true, false, true, true, true, true,
      true, false, false, false, .inPerson⟩
    unlawful s = false ∧ unlawful { s with fromMembers := false } = true := by decide

/-- A minor standing in a roadway is outside § 36-74 when the § 36-83(2)
premises exception applies; without it the same facts are unlawful. -/
theorem premises_exception_reaches_roadway_rule :
    let r : Roadside := ⟨true, true, false, false, 100, false, true, true, 6, false, false, true, false⟩
    roadsideUnlawful r = false ∧ roadsideUnlawful { r with premisesException := false } = true := by
  decide

/-- Outside § 36-71's "solicit funds": a government agency, a mailed letter, an
offer of membership. A registered daytime solicitation is lawful though no
closing statement is yet due. -/
example :
    let s : Solicitation := ⟨720, false, false, true, false, false, false, false, false, false,
      false, false, .localTelephone⟩
    unlawful s = true ∧ unlawful { s with byGovernment := true } = false ∧
    unlawful { s with means := .other } = false ∧
    unlawful { s with offerOfMembership := true } = false ∧
    unlawful { s with registered := true } = false := by decide

/-- § 36-72(7): nothing is overdue on day 30 after expiry; on day 31 the
preliminary statement is. -/
example : failsToFile true 100 130 none none = false ∧ failsToFile true 100 131 none none = true ∧
    failsToFile true 100 200 (some 130) none = false ∧
    failsToFile true 100 221 (some 130) none = true ∧
    failsToFile false 100 221 none none = false := by decide

/-- A minor city agent standing in a roadway as state traffic law permits is not
within § 36-74(a); one it does not permit is. -/
example :
    let r : Roadside := ⟨true, true, true, true, 30, false, false, false, 0, false, true, false, true⟩
    sec74a r = false ∧ sec74a { r with trafficLawPermits := false } = true := by decide

/-- Three months on the guideline puts a later low-income applicant first. -/
example : servedFirstLowIncome 1 2 1 6 = false ∧ servedFirstLowIncome 2 1 6 1 = true ∧
    servedFirstLowIncome 1 2 6 3 = true := by decide

/-- A class B certificate issued 1 March 2027 lasts to 1 March 2028. -/
example : expiresAfter .classB (date 2027 3 1) 400 = 366 ∧
    expiresAfter .classB (date 2026 3 1) 400 = 365 := by decide

/-- A felony nine years old is reported if incarceration for it ran into the
last seven years. -/
example :
    convictionReportable .felony (date 2026 12 23) (date 2017 12 23) (some (date 2021 12 23)) = true ∧
    convictionReportable .felony (date 2026 12 23) (date 2017 12 23) none = false ∧
    convictionReportable .felony (date 2026 12 23) (date 2019 12 23) none = true ∧
    convictionReportable .otherMisdemeanor (date 2026 12 23) (date 2025 1 1) none = false := by decide

/-- Quiet hours: 8:59 p.m. and 8:01 a.m. are allowed; 9:00 p.m. and 8:00 a.m. are not. -/
example : quietHours (hm 20 59) = false ∧ quietHours (hm 8 1) = false ∧
    quietHours (hm 21 0) = true ∧ quietHours (hm 8 0) = true := by decide

/-- First aid is needed with five others soliciting (six in all), not with four. -/
example : roadsideUnlawful ⟨false, false, false, true, 30, true, false, false, 4, false, true, false, false⟩
    = false := by decide
example : roadsideUnlawful ⟨false, false, false, true, 30, true, false, false, 5, false, true, false, false⟩
    = true := by decide

/-- 40 feet from the signal is allowed, 41 is not. -/
example : roadsideUnlawful ⟨false, false, false, true, 40, true, false, false, 0, false, true, false, false⟩
    = false := by decide
example : roadsideUnlawful ⟨false, false, false, true, 41, true, false, false, 0, false, true, false, false⟩
    = true := by decide

/-- § 36-74(a) lets a city employee stand in the roadway (through § 36-75(c)),
but § 36-74(b)(3) and (4), which bind every class A solicitor and carry no
§ 36-75 exception, forbid leaving the shoulder or entering the roadway. On the
words the employee breaks (b); read to give § 36-75(c) (and Transportation Code
§ 552.0071(a)'s "shall grant authorization") effect, the employee does not. -/
theorem city_employee_roadway_conflict :
    let r : Roadside := ⟨true, false, true, true, 30, false, false, false, 0, false, true, false, false⟩
    sec74a r = false ∧ sec74bcd r = true ∧ roadsideUnlawful r = true ∧
    roadsideUnlawfulEmployeeReading r = false := by decide

/-- A minor whom state traffic law does not permit to stand in the roadway may
not do so, even as a city agent, on either reading. -/
example : let r : Roadside := ⟨true, true, true, true, 30, false, false, false, 0, false, true, false, false⟩
    roadsideUnlawful r = true ∧ roadsideUnlawfulEmployeeReading r = true := by decide

/-- With up to two holidays, five working days fit within eleven calendar days
(a bound: weekends and holidays placed worst), so a class A statement filed by
the eleventh day before solicitation is answered no later than the day
solicitation begins. -/
theorem class_A_answer_before_start (fileDay startDay holidays : Nat) (hh : holidays ≤ 2)
    (ht : classATimelyFiled fileDay startDay = true) :
    fileDay + calendarBound (actionWorkingDays .classA) holidays ≤ startDay := by
  simp [classATimelyFiled, calendarBound, actionWorkingDays] at *
  omega

/-- No certificate outlasts its solicitation period; class A lasts at most 30
days, class B at most one calendar year; and the preliminary statement always
comes due before the closing one. -/
theorem expiry_and_statements (c : Cert) (d : Day) (p e : Nat) :
    expiresAfter c d p ≤ p ∧ expiresAfter .classA d p ≤ 30 ∧
    expiresAfter .classB d p ≤ daysBetween d (plusYears d 1) ∧
    preliminaryDue e < closingDue e := by
  refine ⟨?_, Nat.min_le_left _ _, Nat.min_le_left _ _, ?_⟩
  · cases c <;> exact Nat.min_le_right _ _
  · simp only [preliminaryDue, closingDue]; omega

/-- Food worth $1,249 is reported as $1,200; $1,250 as $1,300. -/
example : foodValueRounded (dollars 1249) = dollars 1200 ∧
    foodValueRounded (dollars 1250) = dollars 1300 := by decide

/-- § 36-1: the city answers for no more than its budget. -/
example : cityResponsible (dollars 120_000) (dollars 100_000) = dollars 100_000 := by decide

/-- A class A certificate without its locations is not in form; a class B one
need not list them. -/
example : certificateInForm ⟨.classA, true, true, true, false, true⟩ = false ∧
    certificateInForm ⟨.classB, true, true, true, false, true⟩ = true := by decide

/-- Ten days of soliciting without a certificate: at most $5,000 under § 1-6. -/
example : maxCityFine 10 false = some (dollars 5_000) := by decide

/-- Fee exemption only for class A run entirely by city employees. -/
example : feeCharged .classA true = false ∧ feeCharged .classB true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def exceptionsReachFraud : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 36-83 excepts members-only and on-premises solicitation 'from the \
    operation of sections 36-71 through 36-81'. Does that range, read literally, take such \
    solicitation outside the § 36-73 ban on knowingly false representations and the § 36-74(a) \
    rule on minors in roadways?"
  assumed := "Read literally (`unlawful`, `roadsideUnlawful`); a court might confine the \
    exceptions to the registration requirements."

def employeeInRoadway : OpenQuestion where
  sections := [(.TN, "552.0071")]
  question := "Houston Code § 36-75(c) lets a city employee solicit 'while standing in a \
    roadway'; § 36-74(b)(3)-(4) require every class A solicitor to stay on a shoulder, curb or \
    sidewalk and not enter the roadway, with no § 36-75 exception. Does (b) bind city employees?"
  assumed := "Both readings are modelled (`roadsideUnlawful`, \
    `roadsideUnlawfulEmployeeReading`)."

def lowIncomePreference : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 36-62(3): does the preference for low-income residents who have \
    met the guidelines three months outrank the order in which applications are received \
    (§§ 36-62, 36-63), or only break ties in it?"
  assumed := "It outranks the order of receipt (`servedFirstLowIncome`)."

theorem lowIncomePreference_settled : Settled lowIncomePreference := sorry
theorem exceptionsReachFraud_settled : Settled exceptionsReachFraud := sorry
theorem employeeInRoadway_settled : Settled employeeInRoadway := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch36PublicCharities
