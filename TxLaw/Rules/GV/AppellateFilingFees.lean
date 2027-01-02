import TxLaw.Rules.Core

/-!
# Government Code §§ 51.207, 51.208, 51.851, 51.941 and CPRC § 13.003:
# what an appeal costs, and when the record is free

From the official text, current through 2025. A reading aid, not legal advice.

**Modelled.**
* § 51.207: the court of appeals clerk's services and fees (a)–(c), the deposit
  rule and its bond exemption (d), the half-yearly report (e), and the split of
  the money (g), with § 56.002 for the other half.
* § 51.208 (the additional appeal fee, whose amount is the one set under
  § 51.0051(a), at most $50), § 51.851 (the $30 electronic filing fee and its
  waiver) and § 51.941 (the $25 legal services fee, its remittance and its
  definition of "indigent").
* Family Code §§ 231.202 and 231.204: no appellate fee to the Title IV-D side.
* CPRC §§ 6.001–6.003: who is exempt from the bond requirement, for § 51.207(d).
* CPRC § 13.003: the free reporter's record ("statement of facts") and clerk's
  record ("transcript"), with Tex. R. App. P. 28.4(b)(3), which takes parental
  termination, child protection and adult certification appeals out of it.

**Not modelled.**
* § 51.005 and § 51.0051(b)–(e): the supreme court's own fees and accounts.
  §§ 51.208(c)–(d), 51.942 and 51.943: how the accounts are spent.
* Bookkeeping that states no test or date: the manner of collection
  (§§ 51.208(b), 51.851(f), 51.941(b)), the first sentence of § 51.207(e) (paying
  into the treasury under the comptroller's rules), and § 51.851(h) and (k)
  (remittance with no date, audit). § 51.207(f) and § 51.851(a), (c), (d), (g)
  and (j) are repealed.
* The Supreme Court's fee order, which is not in the corpus: the amounts it fixes
  under §§ 51.0051, 51.207(c)(4) and 51.208 are inputs here.
* Tex. R. App. P. 5 and 20.1 (who is excused from paying, and how indigence
  carries to the appeal): a finding, `excused`. Other statutes that excuse a
  fee are the same finding.
* Family Code § 109.003 (the county may be ordered to pay for a reporter's
  record) and § 231.209 (the Title IV-D agency may pay the reporter).
* CPRC § 6.001(a) and (c) beyond the exemption itself (bonds for writs).

The court rules cannot be listed in `cites` (they are not codes), so the words
relied on are quoted where used.
-/

namespace TxLaw.Rules.GV.AppellateFilingFees

/-! ## The filing -/

/-- What kind of case the filing is in. § 51.207(a) speaks of "a civil case";
§§ 51.851 and 51.941 of a "civil action or proceeding". -/
inductive Matter where
  | civil
  /-- An appeal from a bail bond forfeiture judgment in a criminal case. -/
  | bondForfeitureAppeal
  | criminal
  deriving DecidableEq, Repr

/-- What is filed in the court of appeals. -/
inductive FilingKind where
  /-- A case "appealed to and filed in the court of appeals from the district and
  county courts within its court of appeals district", § 51.207(b)(1). -/
  | appealFromDistrictOrCounty
  /-- A case appealed to and filed in the court of appeals from anywhere else. -/
  | otherAppeal
  /-- A "motion for leave to file petition for writ of mandamus, prohibition,
  injunction, and other similar proceedings originating in the court of appeals". -/
  | writProceeding
  /-- A "motion to file or to extend time to file record on appeal from district
  or county court". -/
  | recordMotion
  | counterclaim
  | crossAction
  | intervention
  | interpleader
  | thirdPartyAction
  /-- Any other paper. -/
  | otherFiling
  deriving DecidableEq, Repr

/-- Who would pay, as Family Code § 231.204 sorts them. -/
inductive Payer where
  /-- "the Title IV-D agency" -/
  | titleIVDAgency
  /-- "a private attorney ... that has entered into a contract to provide Title
  IV-D services" -/
  | contractedPrivateAttorney
  /-- a "political subdivision that has entered into a contract to provide Title
  IV-D services" -/
  | contractedPoliticalSubdivision
  | anyoneElse
  deriving DecidableEq, Repr

structure Filing where
  matter : Matter := .civil
  kind : FilingKind
  /-- A Supreme Court order or another law puts a filing fee on this filing apart
  from § 51.207(b). -/
  otherFilingFee : Bool := false
  /-- The fee is for services "rendered in, or in connection with, a Title IV-D case". -/
  titleIVDCase : Bool := false
  payer : Payer := .anyoneElse
  /-- Tex. R. App. P. 5: "excused by statute or these rules from paying costs". -/
  excused : Bool := false
  deriving Repr

/-! ## Family Code §§ 231.202, 231.204: the Title IV-D side -/

/-- Family Code § 231.204: "Except as provided by this subchapter, an appellate
court, a clerk of an appellate court, ... may not charge the Title IV-D agency or
a private attorney or political subdivision that has entered into a contract to
provide Title IV-D services any fees or other amounts otherwise imposed by law
for services rendered in, or in connection with, a Title IV-D case, including:
... (6) a filing fee or other costs payable to a clerk of an appellate court".
§ 231.202, which lists what the agency "shall pay only", names no appellate fee. -/
def s231_204 (titleIVDCase : Bool) (payer : Payer) : Bool :=
  titleIVDCase && payer != .anyoneElse

def ivdBarred (f : Filing) : Bool := s231_204 f.titleIVDCase f.payer

#guard ivdBarred { kind := .otherAppeal, titleIVDCase := true, payer := .titleIVDAgency }
#guard !ivdBarred { kind := .otherAppeal, titleIVDCase := true }
#guard !ivdBarred { kind := .otherAppeal, payer := .titleIVDAgency }

/-- May a civil appellate filing fee be charged on this filing at all?
"in a civil case"; not from the Title IV-D side; not from a party excused.
**A choice:** a bond forfeiture appeal is not a civil case
(`CaseLaw.bondForfeitureAppealFees`). § 51.208(a) does not itself say "civil"; a
criminal appeal is treated as one that does not "otherwise" require a filing
fee. -/
def chargeable (f : Filing) : Bool := f.matter == .civil && !ivdBarred f && !f.excused

#guard chargeable { kind := .writProceeding }
#guard !chargeable { kind := .writProceeding, matter := .bondForfeitureAppeal }
#guard !chargeable { kind := .writProceeding, excused := true }

/-! ## § 51.207(a)–(b): the basic fees -/

/-- (a)(1)–(5): the services for which the clerk "shall collect the fees
described in Subsection (b) in a civil case before the court". -/
inductive Service where
  /-- (1) "filing records, applications, motions, briefs, and other necessary and
  proper papers" -/
  | filingPapers
  /-- (2) "docketing and making docket and minute book entries" -/
  | docketing
  /-- (3) "issuing notices, citations, processes, and mandates" -/
  | issuingProcess
  /-- (4) "preparing transcripts on application for petition for review to the
  supreme court" -/
  | preparingPetitionTranscripts
  /-- (5) "performing other necessary clerical duties" -/
  | otherClericalDuties
  deriving DecidableEq, Repr

def aServices : List Service :=
  [.filingPapers, .docketing, .issuingProcess, .preparingPetitionTranscripts, .otherClericalDuties]

#guard aServices.length == 5

/-- (b)(1), (2), (4): the fee § 51.207 puts on the filing itself. (1) "$100";
(2) "$ 50"; (4) "$ 10". (3) is `b3`.

**A choice:** (b)(2) speaks of a "motion for leave to file petition"; it is read
to reach the petition that starts the original proceeding, with or without such
a motion (`CaseLaw.petitionWithoutMotionForLeave`). **A choice:** (b)(1) does not
reach an appeal from a body that is not a district or county court within the
district (`CaseLaw.appealFromElsewhere`). -/
def b207 : FilingKind → Cents
  | .appealFromDistrictOrCounty => 100_00
  | .writProceeding => 50_00
  | .recordMotion => 10_00
  | _ => 0

#guard b207 .appealFromDistrictOrCounty == 100_00 && b207 .writProceeding == 50_00
#guard b207 .recordMotion == 10_00 && b207 .otherAppeal == 0 && b207 .counterclaim == 0

/-- The § 51.207(b) fee actually collected. -/
def fee207 (f : Filing) : Cents := if chargeable f then b207 f.kind else 0

#guard fee207 { kind := .appealFromDistrictOrCounty } == 100_00
#guard fee207 { kind := .appealFromDistrictOrCounty, matter := .criminal } == 0

/-- (b)(3): "additional fee if the motion under Subdivision (2) is granted $ 75". -/
def b3 (f : Filing) (granted : Bool) : Cents :=
  if chargeable f && f.kind == .writProceeding && granted then 75_00 else 0

#guard b3 { kind := .writProceeding } true == 75_00
#guard b3 { kind := .writProceeding } false == 0 && b3 { kind := .recordMotion } true == 0

/-! ## §§ 51.208, 51.851, 51.941: the fees added on filing -/

/-- "otherwise requires a filing fee", "requiring a filing fee": a fee under
§ 51.207(b), or one some order or other law puts on the filing. -/
def requiresFilingFee (f : Filing) : Bool := 0 < b207 f.kind || f.otherFilingFee

#guard requiresFilingFee { kind := .writProceeding }
#guard !requiresFilingFee { kind := .crossAction }
#guard requiresFilingFee { kind := .crossAction, otherFilingFee := true }

/-- § 51.208(a): "any case appealed to and filed in the court of appeals".
**A choice:** an original proceeding is not "appealed to" the court
(`CaseLaw.additionalFeeOnOriginalProceeding`). -/
def appealedCase : FilingKind → Bool
  | .appealFromDistrictOrCounty | .otherAppeal => true
  | _ => false

#guard appealedCase .otherAppeal && !appealedCase .writProceeding

/-- §§ 51.851(b), 51.941(a): "any civil action or proceeding ..., including an
appeal, and ... any counterclaim, cross-action, intervention, interpleader, or
third-party action". **A choice:** a motion in a pending case is not itself an
action or proceeding (`CaseLaw.motionAsProceeding`); a petition that starts an
original proceeding is. -/
def actionOrProceeding : FilingKind → Bool
  | .recordMotion | .otherFiling => false
  | .appealFromDistrictOrCounty | .otherAppeal | .writProceeding
  | .counterclaim | .crossAction | .intervention | .interpleader | .thirdPartyAction => true

#guard actionOrProceeding .interpleader && !actionOrProceeding .recordMotion

/-- § 51.0051(a): the amount the supreme court sets by order or rule is "not to
exceed $50". -/
def a0051Lawful (amount : Cents) : Bool := amount ≤ 50_00

#guard a0051Lawful 50_00 && !a0051Lawful 50_01

/-- § 51.208(a): "an amount equal to the amount of the additional fee set by order
or rule of the supreme court and imposed under Section 51.0051". `set` is that
amount. -/
def fee208 (f : Filing) (set : Cents) : Cents :=
  if chargeable f && appealedCase f.kind && requiresFilingFee f then set else 0

#guard fee208 { kind := .appealFromDistrictOrCounty } 50_00 == 50_00
#guard fee208 { kind := .writProceeding } 50_00 == 0
#guard fee208 { kind := .otherAppeal } 50_00 == 0
#guard fee208 { kind := .otherAppeal, otherFilingFee := true } 50_00 == 50_00

/-- § 51.941(a): "a $25 fee on the filing of any civil action or proceeding
requiring a filing fee, including an appeal, and on the filing of any
counterclaim, cross-action, intervention, interpleader, or third-party action
requiring a filing fee". The supreme court's clerk collects it too. -/
def fee941 (f : Filing) : Cents :=
  if chargeable f && actionOrProceeding f.kind && requiresFilingFee f then 25_00 else 0

#guard fee941 { kind := .writProceeding } == 25_00
#guard fee941 { kind := .counterclaim } == 0
#guard fee941 { kind := .counterclaim, otherFilingFee := true } == 25_00
#guard fee941 { kind := .recordMotion } == 0

/-- § 51.851(e): "A court may waive payment of a fee due under this section for an
individual the court determines is indigent." Discretionary. -/
def e851MayWaive (individual courtDeterminesIndigent : Bool) : Bool :=
  individual && courtDeterminesIndigent

#guard e851MayWaive true true && !e851MayWaive false true && !e851MayWaive true false

/-- What bears on waiving the $30 fee under (e). -/
structure Waiver where
  /-- The fee is due for "an individual". -/
  individual : Bool := false
  /-- "the court determines is indigent". -/
  courtDeterminesIndigent : Bool := false
  /-- The court "may waive" it; whether it did. -/
  courtWaives : Bool := false
  deriving Repr

/-- (e): the fee is waived when the court, being allowed to, does so. -/
def e851Waived (w : Waiver) : Bool :=
  e851MayWaive w.individual w.courtDeterminesIndigent && w.courtWaives

#guard e851Waived ⟨true, true, true⟩
#guard !e851Waived ⟨true, true, false⟩ && !e851Waived ⟨false, true, true⟩
#guard !e851Waived ⟨true, false, true⟩

/-- § 51.851(b): "a $30 fee", on the same filings as § 51.941(a), unless waived
under (e). -/
def fee851 (f : Filing) (w : Waiver := {}) : Cents :=
  if chargeable f && actionOrProceeding f.kind && requiresFilingFee f && !e851Waived w then 30_00
  else 0

#guard fee851 { kind := .appealFromDistrictOrCounty } == 30_00
#guard fee851 { kind := .appealFromDistrictOrCounty } ⟨true, true, true⟩ == 0
-- A corporation cannot have it waived.
#guard fee851 { kind := .appealFromDistrictOrCounty } ⟨false, true, true⟩ == 30_00

/-- What is due when the paper is presented (Tex. R. App. P. 5: "at the time an
item is presented for filing"), apart from any fee the Supreme Court's order
alone imposes. The (b)(3) fee comes later. -/
def dueOnFiling (f : Filing) (set : Cents) (w : Waiver := {}) : Cents :=
  fee207 f + fee208 f set + fee941 f + fee851 f w

#guard dueOnFiling { kind := .appealFromDistrictOrCounty } 50_00 == 205_00
#guard dueOnFiling { kind := .writProceeding } 50_00 == 105_00
#guard dueOnFiling { kind := .recordMotion } 50_00 == 10_00

def agencyAppeal : Filing :=
  { kind := .appealFromDistrictOrCounty, titleIVDCase := true, payer := .titleIVDAgency }

#guard dueOnFiling agencyAppeal 50_00 == 0

/-! ## § 51.941(e): "indigent" -/

/-- (e): "'indigent' means an individual who earns not more than 125 percent of
the income standard established by applicable federal poverty guidelines." This
definition does not itself waive any fee. -/
def e941Indigent (individual : Bool) (earnings povertyStandard : Cents) : Bool :=
  individual && earnings * 100 ≤ povertyStandard * 125

#guard e941Indigent true 12_500_00 10_000_00
#guard !e941Indigent true 12_500_01 10_000_00
#guard !e941Indigent false 0 10_000_00

/-! ## § 51.207(c): other fees of the clerk

**A choice:** (c) says "In addition, the clerk of a court of appeals shall
collect" and does not repeat (a)'s "in a civil case"; the amounts are computed
for any case (`CaseLaw.otherFeesInCriminalCases`). Family Code § 231.204 reaches
these too ("any fees or other amounts ... for services rendered in, or in
connection with, a Title IV-D case"). The Rule 5 finding `excused` is applied to
the filing fees only. -/

/-- Who asks for a service under (c), and in what case. -/
structure Request where
  /-- The service is "rendered in, or in connection with, a Title IV-D case". -/
  titleIVDCase : Bool := false
  payer : Payer := .anyoneElse
  deriving Repr

/-- The amount the clerk may charge for the request. -/
def charged (r : Request) (amount : Cents) : Cents :=
  if s231_204 r.titleIVDCase r.payer then 0 else amount

def agencyRequest : Request := { titleIVDCase := true, payer := .titleIVDAgency }

#guard charged {} 5_00 == 5_00 && charged agencyRequest 5_00 == 0

/-- (c)(1): "a fee of $5 for administering an oath and giving a sealed
certificate of the oath". -/
def c1 (r : Request := {}) : Cents := charged r 5_00

#guard c1 == 500 && c1 agencyRequest == 0

/-- (c)(2): "a fee of $5, or $1 per page if more than five pages, for a certified
copy of any papers of record in the court offices". -/
def c2 (pages : Nat) (r : Request := {}) : Cents :=
  charged r (if 5 < pages then pages * 1_00 else 5_00)

#guard c2 1 == 5_00 && c2 5 == 5_00 && c2 6 == 6_00 && c2 40 == 40_00
#guard c2 40 agencyRequest == 0

/-- (c)(3): "a fee of $5, or $1 per page if more than five pages, for comparing
any document with the original filed in the offices of the court for purposes of
certification". -/
def c3 (pages : Nat) (r : Request := {}) : Cents :=
  charged r (if 5 < pages then pages * 1_00 else 5_00)

#guard c3 5 == 5_00 && c3 6 == 6_00 && c3 6 agencyRequest == 0

/-- (c)(4): "a reasonable fee fixed by the order or rule of the supreme court for
any official service performed by the clerk for which a fee is not otherwise
provided by this section". `none`: no fee under (c)(4). -/
def c4 (feeOtherwiseProvided : Bool) (fixedByOrder : Option Cents) (r : Request := {}) :
    Option Cents :=
  if feeOtherwiseProvided || s231_204 r.titleIVDCase r.payer then none else fixedByOrder

#guard c4 false (some 10_00) == some 10_00 && c4 true (some 10_00) == none && c4 false none == none
#guard c4 false (some 10_00) agencyRequest == none

/-! ## § 51.207(d): deposits, and who is exempt from the bond requirement -/

/-- The party "in the court of appeals", as CPRC ch. 6 sorts the exempt. -/
inductive Party where
  /-- § 6.001(b)(1): "this state" -/
  | thisState
  /-- (b)(2): "a department of this state" -/
  | stateDepartment
  /-- (b)(3): "the head of a department of this state" -/
  | departmentHead
  /-- (b)(4): "a county of this state" -/
  | county
  /-- (b)(5): "the Federal Housing Administration" -/
  | federalHousingAdministration
  /-- (b)(6): "the Federal National Mortgage Association" -/
  | fannieMae
  /-- (b)(7): "the Government National Mortgage Association" -/
  | ginnieMae
  /-- (b)(8): "the Veterans' Administration" -/
  | veteransAdministration
  /-- (b)(9): "the administrator of veterans affairs" -/
  | veteransAdministrator
  /-- (b)(10): "any national mortgage savings and loan insurance corporation
  created by an act of congress as a national relief organization that operates
  on a statewide basis" -/
  | nationalMortgageInsurer
  /-- (b)(11): "the Federal Deposit Insurance Corporation in its capacity as
  receiver or in its corporate capacity" -/
  | fdic (asReceiverOrCorporation : Bool)
  /-- § 6.002: "an incorporated city or town of this state" -/
  | city
  /-- § 6.003(b): a water, levee, drainage or similar district, or "an entity
  created under Section 52, Article III, or Section 59, Article XVI, Texas
  Constitution"; (a): "on an appeal or writ of error taken in a civil case that
  the entity is prosecuting or defending in its official capacity". -/
  | waterDistrict (officialCapacity : Bool)
  /-- Anyone else; whether another law exempts the party. -/
  | other (exemptByOtherLaw : Bool)
  deriving DecidableEq, Repr

/-- "exempt from the bond requirement". -/
def bondExempt : Party → Bool
  | .thisState | .stateDepartment | .departmentHead | .county => true
  | .federalHousingAdministration | .fannieMae | .ginnieMae => true
  | .veteransAdministration | .veteransAdministrator | .nationalMortgageInsurer => true
  | .fdic capacity => capacity
  | .city => true
  | .waterDistrict official => official
  | .other exempt => exempt

#guard bondExempt .county && bondExempt .city && bondExempt (.fdic true)
#guard !bondExempt (.fdic false) && !bondExempt (.waterDistrict false) && !bondExempt (.other false)

/-- (d): "The supreme court shall provide by order or rule for the making of
deposits to cover the costs ... A deposit may not be required in a case in which
the petitioner, relator, appellant, or movant in the court of appeals is exempt
from the bond requirement." -/
inductive Role where
  | petitioner
  | relator
  | appellant
  | movant
  | appellee
  | respondent
  | otherRole
  deriving DecidableEq, Repr

/-- The four roles (d) names: "the petitioner, relator, appellant, or movant". -/
def Role.named : Role → Bool
  | .petitioner | .relator | .appellant | .movant => true
  | .appellee | .respondent | .otherRole => false

/-- A party to the case in the court of appeals. -/
structure CaseParty where
  role : Role
  who : Party
  deriving DecidableEq, Repr

/-- (d), second sentence: may a deposit be required in the case, of anyone? Not
if a petitioner, relator, appellant or movant is exempt; an exempt appellee or
respondent does not bar it. **A choice:** where several hold those roles, one
exempt among them is enough (`CaseLaw.oneExemptAmongSeveral`). This is (d)'s
bar only: it does not ask whether Family Code § 231.204 keeps a deposit from
being taken from the Title IV-D side. -/
def dDepositMayBeRequired (parties : List CaseParty) : Bool :=
  !parties.any fun p => p.role.named && bondExempt p.who

-- A county's appeal: no deposit from anyone, the private appellee included.
#guard !dDepositMayBeRequired [⟨.appellant, .county⟩, ⟨.appellee, .other false⟩]
-- A private appellant against a county: the statute bars no deposit.
#guard dDepositMayBeRequired [⟨.appellant, .other false⟩, ⟨.appellee, .county⟩]
#guard !dDepositMayBeRequired [⟨.relator, .thisState⟩]

/-! ## § 51.207(e): the clerk's report -/

/-- The clerk's office is shut: § 311.014(b) names "a Saturday, Sunday, or legal
holiday". -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

inductive ReportDate where
  | january
  | july
  deriving DecidableEq, Repr

/-- (e): "a sworn report to the court not later than January 10 and July 10 of
each year", rolled past a weekend or holiday by § 311.014(b). -/
def eReportDue (holiday : Holidays) (year : Nat) : ReportDate → Day
  | .january => (date year 1 10).rollPast (closed holiday)
  | .july => (date year 7 10).rollPast (closed holiday)

#guard eReportDue noHolidays 2026 .july == date 2026 7 10
-- 10 January 2027 is a Sunday.
#guard eReportDue noHolidays 2027 .january == date 2027 1 11

/-- (e): "the amount of costs collected in the previous six months": first and
last day. **A choice:** the calendar half-year before the report's month
(`CaseLaw.previousSixMonths`). -/
def eCovers (year : Nat) : ReportDate → Day × Day
  | .january => (date (year - 1) 7 1, date (year - 1) 12 31)
  | .july => (date year 1 1, date year 6 30)

#guard eCovers 2027 .january == (date 2026 7 1, date 2026 12 31)
#guard eCovers 2026 .july == (date 2026 1 1, date 2026 6 30)

/-- (e): what the report must be and say. -/
structure Report where
  sworn : Bool
  /-- "the amount of costs collected in the previous six months" -/
  amount : Bool
  /-- "the cases in which the costs were collected" -/
  cases : Bool
  /-- "the disposition of the costs" -/
  disposition : Bool
  filed : Day
  deriving Repr

def eReportCompliant (holiday : Holidays) (year : Nat) (d : ReportDate) (r : Report) : Bool :=
  r.sworn && r.amount && r.cases && r.disposition && r.filed ≤ eReportDue holiday year d

#guard eReportCompliant noHolidays 2026 .july ⟨true, true, true, true, date 2026 7 10⟩
#guard !eReportCompliant noHolidays 2026 .july ⟨true, true, true, true, date 2026 7 11⟩
#guard !eReportCompliant noHolidays 2026 .july ⟨false, true, true, true, date 2026 7 1⟩

/-! ## § 51.207(g) and § 56.002: where the § 51.207 money goes -/

/-- (g): "One-half of the fees collected under this section shall be deposited to
the credit of the judicial fund." § 56.002: "Fifty percent ... shall be deposited
in the state treasury in the judicial and court personnel training fund". The
first of the pair is the judicial fund's share, the second the training fund's.
**A choice:** an odd cent goes to the training fund (`CaseLaw.oddCent`). -/
def g (collected : Cents) : Cents × Cents := (collected / 2, collected - collected / 2)

#guard g 100_00 == (50_00, 50_00) && g 3 == (1, 2)

/-! ## §§ 51.208(b), 51.941(c): sending the added fees to the comptroller -/

inductive Quarter where
  | q1 | q2 | q3 | q4
  deriving DecidableEq, Repr

/-- "not later than the last day of the month following each calendar quarter",
before any extension. `year` is the quarter's year. -/
def monthAfter (year : Nat) : Quarter → Day
  | .q1 => date year 4 30
  | .q2 => date year 7 31
  | .q3 => date year 10 31
  | .q4 => date (year + 1) 1 31

/-- The deadline, rolled past a weekend or holiday by § 311.014(b). The same
words govern § 51.208(b) and § 51.941(c). -/
def remitDue (holiday : Holidays) (year : Nat) (q : Quarter) : Day :=
  (monthAfter year q).rollPast (closed holiday)

#guard remitDue noHolidays 2026 .q1 == date 2026 4 30
-- 31 October 2026 is a Saturday.
#guard remitDue noHolidays 2026 .q3 == date 2026 11 2
-- 31 January 2027 is a Sunday.
#guard remitDue noHolidays 2026 .q4 == date 2027 2 1

/-- The four levies on a filing. -/
inductive Levy where
  | s207 | s208 | s851 | s941
  deriving DecidableEq, Repr

inductive Fund where
  | judicial
  | personnelTraining
  /-- "the supreme court support account" in the judicial fund, § 51.208(c). -/
  | supremeCourtSupport
  /-- "the statewide electronic filing system fund", § 51.851(i). -/
  | electronicFiling
  /-- "the basic civil legal services account of the judicial fund", § 51.941(d). -/
  | basicCivilLegalServices
  deriving DecidableEq, Repr

/-- §§ 51.207(g) and 56.002, 51.208(b)–(c), 51.851(i), 51.941(d). -/
def funds : Levy → List Fund
  | .s207 => [.judicial, .personnelTraining]
  | .s208 => [.supremeCourtSupport]
  | .s851 => [.electronicFiling]
  | .s941 => [.basicCivilLegalServices]

#guard funds .s207 == [.judicial, .personnelTraining] && funds .s941 == [.basicCivilLegalServices]

/-! ## CPRC § 13.003: the free record on appeal -/

/-- The two things § 13.003(a) names, in the words now used by the appellate
rules. -/
inductive RecordPart where
  /-- "a statement of facts", from the court reporter. -/
  | reportersRecord
  /-- "a transcript", from the clerk. -/
  | clerksRecord
  deriving DecidableEq, Repr

inductive AppealKind where
  | ordinaryCivil
  /-- Tex. R. App. P. 28.4(a)(2)(A): "a suit in which termination of the
  parent-child relationship is at issue". -/
  | parentalTermination
  /-- (B): "a suit affecting the parent-child relationship filed by a governmental
  entity for managing conservatorship". -/
  | childProtection
  /-- (C): an order "waiving juvenile court jurisdiction and transferring a child
  for prosecution" (Family Code § 54.02). -/
  | adultCertification
  /-- A criminal appeal: Tex. R. App. P. 20.2 governs. -/
  | criminal
  deriving DecidableEq, Repr

/-- (a)(1): what was filed about inability to pay. -/
inductive InabilityFiling where
  | nothing
  /-- "an affidavit of inability to pay the cost of the appeal ... filed under the
  Texas Rules of Appellate Procedure" -/
  | appellateAffidavit
  /-- A Statement of Inability to Afford Payment of Court Costs, filed in the
  trial court and carried to the appeal (Tex. R. Civ. P. 145; R. App. P. 20.1(b)). -/
  | statementOfInability
  deriving DecidableEq, Repr

structure RecordRequest where
  appeal : AppealKind := .ordinaryCivil
  /-- "for appealing a judgment from the court" -/
  appealsJudgment : Bool := true
  filing : InabilityFiling
  /-- (a)(2)(A): "the trial judge finds ... the appeal is not frivolous". -/
  foundNotFrivolous : Bool
  /-- (a)(2)(B): the judge finds "the statement of facts and the clerk's transcript
  is needed to decide the issue presented by the appeal". **A choice:** one
  finding covering both (`CaseLaw.onlyOneRecordNeeded`). -/
  foundNeeded : Bool
  /-- (b): "whether the appellant has presented a substantial question for
  appellate review". -/
  substantialQuestion : Bool := false
  deriving Repr

/-- Does § 13.003 govern this request? Tex. R. App. P. 28.4(b)(3): "Section
13.003 of the Civil Practice & Remedies Code does not apply to an appeal from a
parental termination or child protection case or an order certifying a child to
stand trial as an adult." **A choice:** nor does it govern a criminal appeal
(`CaseLaw.criminalAppealRecord`). -/
def governed (r : RecordRequest) : Bool :=
  r.appealsJudgment &&
    match r.appeal with
    | .ordinaryCivil => true
    | .parentalTermination | .childProtection | .adultCertification | .criminal => false

/-- A request that meets both (a)(1) and (a)(2), for the examples. -/
def goodRequest : RecordRequest :=
  { filing := .appellateAffidavit, foundNotFrivolous := true, foundNeeded := true }

#guard governed goodRequest
#guard !governed { goodRequest with appeal := .childProtection }

/-- (a)(1). **A choice:** a Statement of Inability counts as the "affidavit"
(`CaseLaw.statementAsAffidavit`). -/
def a1 : InabilityFiling → Bool
  | .nothing => false
  | .appellateAffidavit | .statementOfInability => true

#guard a1 .appellateAffidavit && a1 .statementOfInability && !a1 .nothing

/-- (a)(2): both findings, (A) "and" (B). -/
def a2 (r : RecordRequest) : Bool := r.foundNotFrivolous && r.foundNeeded

#guard a2 { filing := .nothing, foundNotFrivolous := true, foundNeeded := true }
#guard !a2 { filing := .nothing, foundNotFrivolous := true, foundNeeded := false }

/-- What § 13.003(a) says about a free record. -/
inductive Free where
  /-- "shall provide without cost" -/
  | without_cost
  /-- The "only if" is not met. -/
  | not_under_13003
  /-- § 13.003 does not reach the appeal; it answers neither way. -/
  | not_governed
  deriving DecidableEq, Repr

/-- (a): "a court reporter shall provide without cost a statement of facts and a
clerk of a court shall prepare a transcript for appealing a judgment from the
court only if: (1) ...; and (2) ...". **A choice:** when both are met the record
is owed; "only if" states what is necessary, and the "shall" is read as owing it
then (`CaseLaw.conditionsAreSufficient`). -/
def a (r : RecordRequest) : Free :=
  if !governed r then .not_governed
  else if a1 r.filing && a2 r then .without_cost
  else .not_under_13003

#guard a goodRequest == .without_cost
#guard a { goodRequest with filing := .nothing } == .not_under_13003
#guard a { goodRequest with foundNotFrivolous := false } == .not_under_13003
#guard a { goodRequest with appeal := .parentalTermination } == .not_governed
#guard a { goodRequest with appealsJudgment := false } == .not_governed

/-- (c): "The trial judge may order a clerk of a court to prepare a transcript,
or any part of the transcript, necessary for making the determination required by
Subsection (a)(2)." It reaches the clerk's record only. Discretionary. -/
def cMayOrder (part : RecordPart) (necessaryForDetermination : Bool) : Bool :=
  part == .clerksRecord && necessaryForDetermination

#guard cMayOrder .clerksRecord true
#guard !cMayOrder .clerksRecord false && !cMayOrder .reportersRecord true

/-- Does § 13.003 have this part prepared without cost? Under (a), or, "Subject
to Subsection (c)", because the judge has ordered it (`ordered`) as `cMayOrder`
allows. `false` for an appeal the section does not govern is no answer about
cost. **A choice:** what (c) orders is prepared without cost too, but only where
the (a)(1) affidavit is on file, since the order serves "the determination
required by Subsection (a)(2)" of a request under (a); (c) itself names neither
the affidavit nor who pays (`CaseLaw.costOfOrderedTranscript`). -/
def preparedWithoutCost (r : RecordRequest) (part : RecordPart)
    (ordered necessaryForDetermination : Bool) : Bool :=
  a r == .without_cost ||
    (governed r && a1 r.filing && ordered && cMayOrder part necessaryForDetermination)

#guard preparedWithoutCost goodRequest .reportersRecord false false
#guard preparedWithoutCost { goodRequest with foundNeeded := false } .clerksRecord true true
#guard !preparedWithoutCost { goodRequest with foundNeeded := false } .reportersRecord true true
#guard !preparedWithoutCost { goodRequest with foundNeeded := false } .clerksRecord false true
#guard !preparedWithoutCost { goodRequest with appeal := .childProtection } .clerksRecord true true
#guard !preparedWithoutCost { goodRequest with filing := .nothing } .clerksRecord true true

/-- Tex. R. Civ. P. 145(a) counts among "Costs" the "fees charged by the clerk or
court reporter for preparation of the appellate record", and (f): "When a
Statement has been filed, the declarant must not be ordered to pay costs unless
these procedural requirements have been satisfied". Is the declarant free of the
record fee under the rule? A neighbour to § 13.003, not part of it. -/
def rule145Excuses (statementFiled orderedToPayUnder145 : Bool) : Bool :=
  statementFiled && !orderedToPayUnder145

#guard rule145Excuses true false && !rule145Excuses true true && !rule145Excuses false false

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.GV, "51.207"), (.GV, "51.208"), (.GV, "51.0051"), (.GV, "51.851"), (.GV, "51.941"),
   (.GV, "56.002"), (.GV, "311.014"), (.CP, "13.003"), (.CP, "6.001"), (.CP, "6.002"),
   (.CP, "6.003"), (.FA, "231.202"), (.FA, "231.204"), (.CR, "44.44")]

#guard citesExist cites

/-- **Nothing is charged where no fee is chargeable**: not in a criminal case,
not to the Title IV-D side, not to an excused party. -/
theorem nothing_if_not_chargeable (f : Filing) (set : Cents) (w : Waiver) (granted : Bool)
    (h : chargeable f = false) : dueOnFiling f set w = 0 ∧ b3 f granted = 0 := by
  simp [dueOnFiling, fee207, fee208, fee941, fee851, b3, h]

/-- **The Title IV-D agency pays no appellate filing fee**, whatever is filed. -/
theorem ivd_pays_nothing (f : Filing) (set : Cents) (w : Waiver) (h₁ : f.titleIVDCase = true)
    (h₂ : f.payer = .titleIVDAgency) : dueOnFiling f set w = 0 :=
  (nothing_if_not_chargeable f set w false
    (by simp [chargeable, ivdBarred, s231_204, h₁, h₂])).1

/-- **Nor any § 51.207(c) fee**, however many pages. -/
theorem ivd_pays_no_other_fee (pages : Nat) (fixed : Option Cents) (provided : Bool) :
    c1 agencyRequest = 0 ∧ c2 pages agencyRequest = 0 ∧ c3 pages agencyRequest = 0 ∧
      c4 provided fixed agencyRequest = none := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  simp [c4, s231_204, agencyRequest]

/-- **With a lawful additional fee, the four statutory levies due on filing come
to $205 at most.** This does not bound what the filing costs: a fee that an order
or other law alone puts on it (`otherFilingFee`) is not in `dueOnFiling`, and
neither is the later (b)(3) fee. -/
theorem due_at_most (f : Filing) (set : Cents) (w : Waiver) (h : a0051Lawful set = true) :
    dueOnFiling f set w ≤ 205_00 := by
  have hb : b207 f.kind ≤ 100_00 := by cases f.kind <;> decide
  have h7 : fee207 f ≤ 100_00 := by
    unfold fee207; split
    · exact hb
    · exact Nat.zero_le _
  have hs : set ≤ 50_00 := by simpa [a0051Lawful] using h
  have h8 : fee208 f set ≤ 50_00 := by
    unfold fee208; split
    · exact hs
    · exact Nat.zero_le _
  have h9 : fee941 f ≤ 25_00 := by unfold fee941; split <;> decide
  have h5 : fee851 f w ≤ 30_00 := by unfold fee851; split <;> decide
  unfold dueOnFiling
  exact Nat.add_le_add (Nat.add_le_add (Nat.add_le_add h7 h8) h9) h5

/-- **The $25 and $30 fees fall on the same filings** unless the $30 one is
waived. -/
theorem same_filings (f : Filing) : (fee941 f = 0 ↔ fee851 f = 0) := by
  have w : e851Waived {} = false := rfl
  cases h : chargeable f && actionOrProceeding f.kind && requiresFilingFee f <;>
    simp [fee941, fee851, h, w]

/-- **A counterclaim in the court of appeals brings no added fee by itself**:
only if some order or law puts a filing fee on it. -/
theorem counterclaim_needs_a_fee (set : Cents) :
    dueOnFiling { kind := .counterclaim } set = 0 := by
  simp [dueOnFiling, fee207, fee208, fee941, fee851, b207, appealedCase, requiresFilingFee]

/-- **The bond exemption bars a deposit, not the fee**: § 51.207(d) says nothing
of the fee, and the county's appeal still carries it unless it is excused. -/
theorem exemption_is_from_deposit :
    dDepositMayBeRequired [⟨.appellant, .county⟩] = false ∧
      dueOnFiling { kind := .appealFromDistrictOrCounty } 50_00 = 205_00 := by decide

/-- **The per-page fee is the greater of $5 and $1 a page**, so there is no jump
at five pages. -/
theorem c2_max (pages : Nat) : c2 pages = max 5_00 (pages * 1_00) ∧ c3 pages = c2 pages := by
  refine ⟨?_, rfl⟩
  have h : c2 pages = if 5 < pages then pages * 100 else 500 := rfl
  rw [h]; show _ = max 500 (pages * 100); split <;> omega

/-- **The two halves account for every cent.** -/
theorem g_whole (x : Cents) : (g x).1 + (g x).2 = x := by
  have h : x / 2 + (x - x / 2) = x := Nat.add_sub_of_le (Nat.div_le_self x 2)
  exact h

/-- **The quarterly deadline is never earlier than the month's end.** -/
theorem remit_not_early (holiday : Holidays) (year : Nat) (q : Quarter) :
    monthAfter year q ≤ remitDue holiday year q :=
  Day.le_rollPast _ _ _

/-- **Without an inability filing § 13.003 gives no free record**, whatever the
judge finds or orders. -/
theorem affidavit_needed (r : RecordRequest) (h : r.filing = .nothing) (part : RecordPart)
    (ordered necessary : Bool) :
    a r ≠ .without_cost ∧ preparedWithoutCost r part ordered necessary = false := by
  have ha : a r ≠ .without_cost := by
    unfold a; split
    · decide
    · simp [h, a1]
  exact ⟨ha, by simp [preparedWithoutCost, h, a1, ha]⟩

/-- **A finding of frivolousness ends the (a) route.** -/
theorem frivolous_not_free (r : RecordRequest) (h : r.foundNotFrivolous = false) :
    a r ≠ .without_cost := by
  unfold a; split
  · decide
  · simp [a2, h]

/-- **(b) is a consideration, not a test**: the substantial question the
appellant presents does not by itself change the answer. -/
theorem b_does_not_decide (r : RecordRequest) (x : Bool) :
    a { r with substantialQuestion := x } = a r := rfl

/-- **(c) never gets the appellant a free reporter's record.** -/
theorem reporter_only_under_a (r : RecordRequest) (o n : Bool)
    (h : preparedWithoutCost r .reportersRecord o n = true) : a r = .without_cost := by
  simpa [preparedWithoutCost, cMayOrder] using h

/-- **Two answers for one set of facts**: a party with a Statement on file, whom
no order under Rule 145 requires to pay, whose appeal the judge does not find
non-frivolous, gets no free record under § 13.003 yet may not be made to pay for
it under Rule 145 (`CaseLaw.recordUnderRule145`). -/
theorem rule145_tension :
    a { goodRequest with filing := .statementOfInability, foundNotFrivolous := false }
        = .not_under_13003 ∧
      rule145Excuses true false = true := by decide

namespace CaseLaw

/-- `chargeable`. *Safety National Casualty Corp. v. State*, 305 S.W.3d 586
(Tex. Crim. App. 2010), holds of bond forfeiture appeals that "civil filing fee
statutes do not apply in such cases" (CourtListener opinion 2187377). That
opinion is not among the candidate texts `check_rulings.py` reads, so the stub
stays. -/
def bondForfeitureAppealFees : OpenQuestion where
  sections := [(.GV, "51.207"), (.GV, "51.208"), (.GV, "51.941"), (.CR, "44.44")]
  question := "Do the court of appeals' civil filing fees apply to an appeal from a bail bond \
    forfeiture judgment, which Code Crim. Proc. art. 44.44 sends through civil rules?"
  assumed := "No: none of the fees is charged (`chargeable`)."

theorem bondForfeitureAppealFees_settled : Settled bondForfeitureAppealFees := sorry

/-- `appealedCase`. -/
def additionalFeeOnOriginalProceeding : OpenQuestion where
  sections := [(.GV, "51.208")]
  question := "Is a mandamus or other original proceeding a \"case appealed to and filed in the \
    court of appeals\", so that the § 51.208 fee is collected on it?"
  assumed := "No: only on appeals (`appealedCase`)."

theorem additionalFeeOnOriginalProceeding_settled :
    Settled additionalFeeOnOriginalProceeding := sorry

/-- `actionOrProceeding`. -/
def motionAsProceeding : OpenQuestion where
  sections := [(.GV, "51.941"), (.GV, "51.851")]
  question := "Is a motion that itself carries a filing fee, such as the $10 motion to extend \
    time to file the record, a \"civil action or proceeding requiring a filing fee\"?"
  assumed := "No (`actionOrProceeding`)."

theorem motionAsProceeding_settled : Settled motionAsProceeding := sorry

/-- `b207`. -/
def petitionWithoutMotionForLeave : OpenQuestion where
  sections := [(.GV, "51.207")]
  question := "§ 51.207(b)(2) names a \"motion for leave to file petition\" for a writ. Is the \
    fee collected on a petition that is filed without a motion for leave?"
  assumed := "Yes (`b207`, `.writProceeding`)."

theorem petitionWithoutMotionForLeave_settled : Settled petitionWithoutMotionForLeave := sorry

/-- `b207`. -/
def appealFromElsewhere : OpenQuestion where
  sections := [(.GV, "51.207")]
  question := "Does the $100 fee of § 51.207(b)(1) reach an appeal that is not from a district \
    or county court within the court of appeals district, such as one from the business court \
    or one from a county outside the district?"
  assumed := "No: only an order or other law can put a fee on it (`b207`, `.otherAppeal`)."

theorem appealFromElsewhere_settled : Settled appealFromElsewhere := sorry

/-- § 51.207(c). -/
def otherFeesInCriminalCases : OpenQuestion where
  sections := [(.GV, "51.207")]
  question := "Are the oath, certified copy and comparison fees of § 51.207(c) collected in \
    criminal cases, or only in the civil cases that § 51.207(a) speaks of?"
  assumed := "In any case: `c1`, `c2`, `c3` take no account of the kind of case."

theorem otherFeesInCriminalCases_settled : Settled otherFeesInCriminalCases := sorry

/-- `eCovers`. -/
def previousSixMonths : OpenQuestion where
  sections := [(.GV, "51.207")]
  question := "Which \"previous six months\" does the clerk's January 10 or July 10 report \
    cover?"
  assumed := "The calendar half-year ending December 31 or June 30 (`eCovers`)."

theorem previousSixMonths_settled : Settled previousSixMonths := sorry

/-- `a`. -/
def conditionsAreSufficient : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "§ 13.003(a) says the record is provided without cost \"only if\" the affidavit \
    and findings are there. When they are, is the appellant owed it?"
  assumed := "Yes (`a`)."

def conditionsAreSufficient_statute : StatuteAnswer conditionsAreSufficient where
  citation := "Tex. Civ. Prac. & Rem. Code § 13.003(a)"
  code := .CP
  sect := "13.003"
  words := "a court reporter shall provide without cost a statement of facts and a clerk of a court \
    shall prepare a transcript for appealing a judgment from the court only if"
  holding := "Yes. § 13.003(a) says the reporter 'shall provide' the record without cost, and the clerk \
    'shall prepare' the transcript, 'only if' the affidavit has been filed and the judge makes \
    the findings. 'Shall' imposes a duty (Gov't Code § 311.016(2)) and the sentence names no \
    other condition, so when both are met the record is owed. This applies to appeals that § \
    13.003 governs."
  changed := false

/-- `RecordRequest.foundNeeded`. -/
def onlyOneRecordNeeded : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "If the judge finds that only the clerk's record, or only the reporter's record, \
    is needed to decide the appeal, is that one provided without cost?"
  assumed := "No: the finding is that \"the statement of facts and the clerk's transcript\" is \
    needed (`foundNeeded`)."

theorem onlyOneRecordNeeded_settled : Settled onlyOneRecordNeeded := sorry

/-- `preparedWithoutCost`. -/
def costOfOrderedTranscript : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "Is a transcript ordered under § 13.003(c), to let the judge make the findings, \
    prepared without cost to the appellant, and only where the affidavit of § 13.003(a)(1) has \
    been filed?"
  assumed := "Without cost, where the affidavit or Statement is on file (`preparedWithoutCost`)."

theorem costOfOrderedTranscript_settled : Settled costOfOrderedTranscript := sorry

/-- `dDepositMayBeRequired`. -/
def oneExemptAmongSeveral : OpenQuestion where
  sections := [(.GV, "51.207")]
  question := "§ 51.207(d) bars a deposit in a case in which \"the petitioner, relator, \
    appellant, or movant\" is exempt from the bond requirement. Where there are several and only \
    some are exempt, is a deposit barred in the case?"
  assumed := "Yes: one exempt party in a named role is enough (`dDepositMayBeRequired`)."

theorem oneExemptAmongSeveral_settled : Settled oneExemptAmongSeveral := sorry

/-- `g`. -/
def oddCent : OpenQuestion where
  sections := [(.GV, "51.207"), (.GV, "56.002")]
  question := "§ 51.207(g) sends one-half of the fees to the judicial fund and § 56.002 fifty \
    percent to the training fund. Which fund takes the odd cent of an odd total?"
  assumed := "The training fund (`g`)."

theorem oddCent_settled : Settled oddCent := sorry

/-- `governed`. -/
def criminalAppealRecord : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "§ 13.003(a) speaks of \"appealing a judgment from the court\". Does it reach a \
    criminal appeal, which Tex. R. App. P. 20.2 treats separately?"
  assumed := "No (`governed`)."

theorem criminalAppealRecord_settled : Settled criminalAppealRecord := sorry

/-- `a1`. -/
def statementAsAffidavit : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "Is a Statement of Inability to Afford Payment of Court Costs, which Rule 145 \
    lets a party swear before a notary or make under penalty of perjury and file in the trial \
    court, \"an affidavit of inability to pay ... filed under the Texas Rules of Appellate \
    Procedure\"?"
  assumed := "Yes (`a1`)."

theorem statementAsAffidavit_settled : Settled statementAsAffidavit := sorry

/-- `rule145_tension`. -/
def recordUnderRule145 : OpenQuestion where
  sections := [(.CP, "13.003")]
  question := "Tex. R. Civ. P. 145 excuses a declarant not ordered to pay from record fees \
    without any finding about frivolousness. Do § 13.003(a)(2)'s findings still condition a \
    free record for that party?"
  assumed := "`a` applies § 13.003 as written; `rule145Excuses` states the rule beside it, and \
    neither is made to yield."

theorem recordUnderRule145_settled : Settled recordUnderRule145 := sorry

end CaseLaw

end TxLaw.Rules.GV.AppellateFilingFees
