import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 2: administration (all but § 2-2)

Written from the printed code (Supplement No. 92). Chapter 2 creates the
city's departments and offices; most of its sections only do that. This file
writes out every section that states a number, a deadline, a threshold or a
condition (the council's rules of procedure, § 2-2, are in
`Ch02CouncilRules.lean`):

* **Officers and employees** (Art. I–II): the filing deadline (§ 2-3),
  circulator affidavits (§ 2-3.1), moving expenses past 100 miles (§ 2-22),
  solicitation of funds (§ 2-23), the compensation cap (§ 2-25), wage
  assignments (§ 2-26), facsimile signatures and Table 2-1001 (§§ 2-27, 2-1001),
  emergency action (§ 2-28), travel disclosure (§§ 2-31–2-33), the bond table
  and the blanket policy (§§ 2-36–2-40).
* **Finance and records** (Art. III–V): appropriation before purchase
  (§ 2-59), month-to-month rentals (§ 2-60), subpoena fees (§ 2-61), binding
  ordinances (§ 2-70), per-item fees (§§ 2-72, 2-73, 2-96, 2-97, 2-125),
  notices of claims (§§ 2-4, 2-74), the city seal (§§ 2-81–2-86), copies
  (§§ 2-95, 2-98, 2-101), remitting fees (§ 2-100), records management
  (§§ 2-111, 2-112, 2-118–2-122), setoff (§ 2-138), dishonored checks
  (§ 2-139), destroying vouchers after 15 years (§ 2-154), the deputy
  controller's bond (§ 2-155).
* **Property and legal** (Art. VI–X): accepting deeds (§ 2-201), selling and
  abandoning city land (§§ 2-236–2-241), right of entry (§ 2-261), settling
  contract disputes (§ 2-263), bond replacement fees (§§ 2-264, 2-265),
  nuisance suits (§§ 2-269, 2-270), the public works director (§ 2-277),
  training (§ 2-280), plan review fees (§ 2-283), building plan notices
  (§ 2-284), CDBG positions (§ 2-295), representation and indemnification of
  officers (§§ 2-302–2-305).
* **Boards** (Art. XI): residency (§ 2-316) and seven boards' sizes,
  compositions, terms, quorums, meetings and removal causes.
* **Security, non-discrimination, surplus property, climate plan**
  (Art. XII, XIV, XVI): the badge and secure-area offenses and their fine
  (§§ 2-411–2-419), the advisory committee (§ 2-436), the protected bases
  (§§ 2-451–2-456), surplus property tiers (§ 2-507), the climate action plan's
  dates (§ 2-523), the ADA transition plan (§ 2-390).

Findings, each stated as a theorem:

* **§ 2-3's 45 days is displaced.** Election Code § 143.007(c) closes filing on
  the 78th day before a uniform election date, so an application filed between
  the 78th and the 45th day is late (`section_2_3_days_displaced`), unless no one
  had filed for the office and § 143.008 carries the deadline to the 57th day.
* **Leases worth $1,000,000 or less need no appraisal.** § 2-241(c) covers
  sales and leases above $1,000,000; (d) covers only *sales* at or below it
  (`small_lease_no_appraisal_rule`). Charter Art. VII, § 9 requires two
  appraisers only above the value the ordinance sets, so this is consistent
  with the Charter; read as written, a small lease needs none.
* **"Department seal" is not defined.** § 2-86 makes it unlawful to misuse "the
  city seal or any department seal"; § 2-81 defines "department logo". The § 2-85
  uses of a logo are offenses anyway: § 2-85 "specifically prohibit[s]" them and
  § 1-6(a) punishes any prohibited act. What turns on the reading is a logo use
  that is neither official, approved nor listed in § 2-85: an offense only if a
  "department seal" is a department logo (`logo_offense_depends_on_reading`).
  § 2-83's caption uses "department seal" for the logo, but by § 1-3 a catchline
  is no part of the section.
* **February has no thirtieth.** § 2-100 requires fees to be paid over "on the
  fifteenth and thirtieth of each month" (`february_has_no_thirtieth`).
* **§ 2-139(b) says two things.** "This section does not apply" to checks on a
  frozen institution, yet the fee is waived only "if ... paid within ten days"
  of notice. Paid on day eleven: no fee under the first sentence, $24 under the
  second (`frozen_funds_readings_differ`).
* **Two quorums below a majority.** The racing events commission's quorum is
  five of eleven (`racing_quorum_below_majority`); the complete communities
  board's quorum is "a majority of the board members present", which any
  meeting meets (`cc_quorum_vacuous`).
* **Broken references.** § 2-120 cites Local Government Code
  "sections 203.044 through 203.045"; § 203.045 is not in the code, and
  § 2-259 cites "Chapter 45 of the Code of Criminal Procedure", now chapter 45A
  (`#guard`s below). § 2-260 cites Article 6701h, Revised Civil Statutes,
  repealed and recodified in the Transportation Code (not checkable here).
* **Readings of size.** § 2-98(e)'s "larger than 8 1/2 inches by 14 inches"
  reads as "does not fit" or "has more area"; a 9 by 13 inch sheet is larger
  only on the first (`large_document_readings_differ`).

Checks that come out right: the bond table totals $300,000; § 2-155's
designee is § 2-37's "Deputy city controller (designated)", bonded at $25,000
even while acting for the controller, whose $50,000 bond also covers faithful
performance (`acting_controller_bond`); Table 2-1001
requires a filed certificate ('A') for every category; § 2-304(d)'s limits are
the Tort Claims Act's for a municipality (Civ. Prac. & Rem. Code
§ 101.023(c)); § 2-119's two 20-day periods make its 40; the literacy center's
positions add to 24 and its three term groups expire one each year; § 2-507's
three tiers leave no item without a lawful disposal; § 2-419's fine is within
§ 1-6 and Local Government Code § 54.001(b).

Judgment standards (reasonable, practicable, best interest, detrimental,
public interest) are Bool inputs. Not modelled: duties and functions of
departments, purposes of boards, and the fee amounts kept in the city fee
schedule. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch02Administration

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State sections the chapter cites or rests on. -/
def cites : List (Code × String) :=
  [(.CP, "101.023"), (.CP, "101.101"), (.BC, "3.506"), (.LG, "203.044"), (.LG, "203.025"),
   (.LG, "202.001"), (.LG, "252.021"), (.LG, "54.001"), (.PE, "30.05"), (.PE, "46.03"),
   (.GV, "618.001"), (.EL, "41.001"), (.EL, "143.005"), (.EL, "143.007"),
   (.EL, "143.008"), (.EL, "1.006")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["2-3", "2-3.1", "2-4", "2-22", "2-23", "2-25", "2-26", "2-27", "2-28", "2-31", "2-32",
   "2-33", "2-36", "2-37", "2-38", "2-39", "2-40", "2-59", "2-60", "2-61", "2-70", "2-72",
   "2-73", "2-74", "2-81", "2-83", "2-84", "2-85", "2-86", "2-95", "2-96", "2-97", "2-98",
   "2-100", "2-101", "2-111", "2-112", "2-118", "2-119", "2-120", "2-121", "2-122", "2-125",
   "2-138", "2-139", "2-154", "2-155", "2-201", "2-236", "2-237", "2-238", "2-239", "2-240",
   "2-241", "2-261", "2-263", "2-264", "2-265", "2-269", "2-270", "2-277", "2-280", "2-283",
   "2-284", "2-295", "2-302", "2-303", "2-304", "2-305", "2-316", "2-327", "2-328", "2-329",
   "2-331", "2-347", "2-348", "2-349", "2-351", "2-361", "2-362", "2-363", "2-365", "2-366",
   "2-367", "2-372", "2-373", "2-381", "2-382", "2-383", "2-384", "2-386", "2-390", "2-392",
   "2-393", "2-394", "2-395", "2-397", "2-403", "2-407", "2-408", "2-409", "2-410", "2-410.2",
   "2-411", "2-412", "2-414", "2-415", "2-416", "2-417", "2-418", "2-419", "2-436", "2-451",
   "2-452", "2-453", "2-454", "2-456", "2-507", "2-523", "2-1001"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/- § 2-120's "sections 203.044 through 203.045": § 203.045 is not in the
Local Government Code; § 2-259's "Chapter 45 of the Code of Criminal Procedure"
is now chapter 45A. -/
#guard citesExist [(.LG, "203.044")] && !citesExist [(.LG, "203.045")]
#guard !citesExist [(.CR, "45.001")] && citesExist [(.CR, "45A.001")]

/-! ## 1. Officers and employees: Art. I–II -/

/-- § 2-3: candidates file "with the mayor at least 45 days prior to the
election day" and pay the Charter filing fee "or submitting in lieu of a filing
fee a nomination petition". The 45 days does not govern: Election Code
§ 143.007(c) sets "the day of the filing deadline" for an election on a uniform
election date at "the 78th day before election day", and § 143.005(a) supersedes
even a home-rule charter's "timely filing" requirement with it. § 143.007(a):
filing opens "the 30th day before the date of the filing deadline".
§ 143.008: for "an office with a four-year term", if "no candidate has filed" by
that deadline it "is extended to ... the 57th day before election day", except
for an election held on the date of the state and county general election.
§ 1.006(a): a last day on a weekend or legal holiday runs to the next business
day. A city general election is taken to be on a uniform date (§ 41.001(a)); the
5 p.m. closing hour is not modelled. `qualified` (all legally applicable
qualifications) is a Bool input; `noneFiledByDeadline`: no candidate had filed
for the office by the 78th-day deadline. -/
def onBallot (qualified feePaid petition : Bool) (filed election : Day)
    (noneFiledByDeadline : Bool := false) (fourYearTerm : Bool := true)
    (onStateElectionDate : Bool := false) (holiday : Holidays := noHolidays) : Bool :=
  let daysOut := if noneFiledByDeadline && fourYearTerm && !onStateElectionDate then 57 else 78
  let lastDay := Day.rollPast (fun d => isWeekend d || holiday d) ⟨election.n - daysOut⟩
  qualified && (feePaid || petition) && decide (filed.n ≤ lastDay.n) &&
  decide (election.n ≤ filed.n + (78 + 30))

/-- For an election on 2 November 2027 filing runs from 17 July to 16 August. -/
example : onBallot true true false (date 2027 8 16) (date 2027 11 2) = true := by decide
example : onBallot true true false (date 2027 8 17) (date 2027 11 2) = false := by decide
example : onBallot true true false (date 2027 7 17) (date 2027 11 2) = true := by decide
example : onBallot true true false (date 2027 7 16) (date 2027 11 2) = false := by decide

/-- With no one filed, the deadline moves to the 57th day, 6 September 2027;
that is Labor Day, so 7 September is still in time. -/
example :
    let laborDay : Holidays := fun d => d == date 2027 9 6
    onBallot true true false (date 2027 9 7) (date 2027 11 2)
      (noneFiledByDeadline := true) (holiday := laborDay) = true ∧
    onBallot true true false (date 2027 9 8) (date 2027 11 2)
      (noneFiledByDeadline := true) (holiday := laborDay) = false ∧
    onBallot true true false (date 2027 9 7) (date 2027 11 2) (holiday := laborDay) = false := by
  decide

/-- 18 September 2027 is 45 days before the election, and too late. -/
theorem section_2_3_days_displaced :
    daysBefore 45 (date 2027 9 18) (date 2027 11 2) = true ∧
    onBallot true true false (date 2027 9 18) (date 2027 11 2) = false := by decide

/-- § 2-3.1(b): the affidavit form is for a circulator who "(a) is not
registered to vote in the City of Houston or (b) is not a resident", and swears
"I am 18 years of age or older". -/
def circulatorAffidavitFits (registered resident : Bool) (age : Nat) : Bool :=
  (!registered || !resident) && 18 ≤ age

/-- § 2-4: no officer or employee "shall have authority to waive" the Charter's
notice of claims (Art. IX, § 11); § 2-74: a notice "not filed with the city
secretary's office ... shall be presumed not to have been received by the
city". A presumption, so proof that the city did receive the notice rebuts it
(`receiptProved`). Whether "actual notice" makes a notice unnecessary at all
(Civil Practice and Remedies Code § 101.101(c)) is a separate question. -/
def noticeOfClaimReceived (filedWithCitySecretary _waivedByOfficer : Bool)
    (receiptProved : Bool := false) : Bool :=
  filedWithCitySecretary || receiptProved

/-- Handed to the city attorney and acknowledged, never filed: received. -/
example : noticeOfClaimReceived false false true = true := rfl

/-- An officer's waiver does not stand in for filing or proof of receipt. -/
theorem no_waiver (w : Bool) : noticeOfClaimReceived false w = false := rfl

/-- § 2-22: moving expenses may be paid for a person with "special professional
skills and experience, whose residence at the time of employment is located
more than 100 miles from the city". -/
def movingExpensesPayable (specialSkills : Bool) (miles : Nat) : Bool := specialSkills && 100 < miles

/-- § 2-23(a): the functions exempt from the ban on soliciting funds. -/
inductive ExemptFunction where
  | policeBall | firemensBandDance | employeesUnionDance | firemensBall
  | cityCountyUnionDance | christmasShoeFund | funeralFlowers
  deriving DecidableEq, Repr

/-- § 2-23(a): a city employee may not solicit funds or sell tickets for a
function "not approved and permitted by law or ordinance or approved by the city
council", except the seven exempt functions. (b): an employee taking part in the
solicitation of funds for a non-exempt purpose "must first obtain the approval
and permission of the city council". **A choice:** (a) lets "law or ordinance"
permit what (b) says the council must first approve; for funds (b) is followed, so
permission by law or ordinance alone is not enough (§ 1-2: the greater
restriction controls) (`CaseLaw.lawPermittedSolicitation`). `councilApproved`:
obtained beforehand; `solicitingFunds` is `false` for selling tickets only.
(c): a violation is "grounds for termination or other appropriate disciplinary
action". -/
def solicitationUnlawful (exempt : Option ExemptFunction) (permittedByLaw councilApproved : Bool)
    (solicitingFunds : Bool := true) : Bool :=
  exempt.isNone && !councilApproved && (solicitingFunds || !permittedByLaw)

example : solicitationUnlawful none true false = true := rfl
example : solicitationUnlawful none true false (solicitingFunds := false) = false := rfl
example : solicitationUnlawful (some .funeralFlowers) false false = false := rfl

/-- § 2-25: an employee injured on the job "shall not receive more than his base
salary, plus longevity" when payments come from general funds. Cents. -/
def compensationCapOk (fromGeneralFunds : Bool) (payment baseSalary longevity : Cents) : Bool :=
  !fromGeneralFunds || payment ≤ baseSalary + longevity

/-- § 2-26: no assignment of wages or power of attorney to collect wages "shall
ever be recognized by the city"; wages are paid "to the employee who actually
earned said wages". -/
def wagePayee (_assignee : Option String) (earner : String) : String := earner

/-! ### Facsimile signatures: §§ 2-27, 2-1001 -/

/-- Officers named in Table 2-1001. -/
inductive Officer where
  | mayor | controller | mayorProTem | viceMayorProTem
  deriving DecidableEq, Repr

/-- The five rows of Table 2-1001. -/
inductive DocCategory where
  /-- (1) contracts and other written agreements -/
  | contracts
  /-- (2) purchase orders, release orders, month-to-month office equipment agreements -/
  | purchaseOrders
  /-- (3) acceptances of deeds etc. under § 2-201 -/
  | acceptances
  /-- (4) letters of indefinite suspension -/
  | suspensionLetters
  /-- (5) notices to contractors, including change orders -/
  | contractorNotices
  deriving DecidableEq, Repr

/-- Table 2-1001's special requirements. -/
inductive Req where
  /-- an effective facsimile signature certificate on file when affixed -/
  | A
  /-- accompanied by a countersignature named on the certificate -/
  | B
  /-- the city seal and the city secretary's attestation -/
  | C
  /-- the purchasing agent's signature -/
  | D
  deriving DecidableEq, Repr

/-- Table 2-1001, the officers column. -/
def tableOfficers : DocCategory → List Officer
  | .contracts => [.mayor, .controller, .mayorProTem, .viceMayorProTem]
  | .purchaseOrders => [.mayor, .controller]
  | .acceptances => [.mayor, .mayorProTem, .viceMayorProTem]
  | .suspensionLetters => [.mayor]
  | .contractorNotices => [.mayor, .controller, .mayorProTem, .viceMayorProTem]

/-- Table 2-1001, the special requirements column. -/
def tableReqs : DocCategory → List Req
  | .contracts => [.A, .B, .C]
  | .purchaseOrders => [.A, .D]
  | .acceptances => [.A]
  | .suspensionLetters => [.A, .B]
  | .contractorNotices => [.A, .B]

/-- The facts at the moment a facsimile signature is affixed. -/
structure FacsimileFacts where
  /-- a certificate was filed with the city secretary -/
  certificateFiled : Bool
  /-- Table 2-1001 'A': the certificate "contains a likeness of the facsimile signature" -/
  hasLikeness : Bool
  /-- 'A': "the signature of the officer who has adopted it" -/
  hasOfficerSignature : Bool
  /-- 'A': "a description of the documents to which the facsimile signature may be affixed",
  which covers this one -/
  describesDocument : Bool
  /-- a revocation notice was filed (§ 2-27(d)) -/
  revoked : Bool
  /-- the certifying officer still holds office (§ 2-27(d)) -/
  inOffice : Bool
  countersigned : Bool
  sealAndAttested : Bool
  /-- under § 2-56(a) the purchasing agent's functions fall to the director of finance -/
  purchasingAgentSigned : Bool
  deriving DecidableEq, Repr

/-- § 2-27(d): a certificate is effective only "if it contains the required
elements and is filed with the city secretary" (the elements: Table 2-1001 'A');
it "shall automatically lose its effectiveness when the person making the
certificate ceases to hold office", and a revoked one when the revocation notice
is filed. -/
def certificateEffective (f : FacsimileFacts) : Bool :=
  f.certificateFiled && f.hasLikeness && f.hasOfficerSignature && f.describesDocument &&
  !f.revoked && f.inOffice

def Req.met (f : FacsimileFacts) : Req → Bool
  | .A => certificateEffective f
  | .B => certificateEffective f && f.countersigned
  | .C => f.sealAndAttested
  | .D => certificateEffective f && f.purchasingAgentSigned

/-- § 2-1001: the authorization extends to the officers in the row, "but no such
facsimile signature shall be valid unless all of the corresponding special
requirements ... are present". -/
def facsimileValid (c : DocCategory) (o : Officer) (f : FacsimileFacts) : Bool :=
  (tableOfficers c).contains o && (tableReqs c).all (Req.met f)

/-- Every row requires 'A', an effective certificate on file. -/
theorem every_row_needs_certificate (c : DocCategory) : (tableReqs c).contains .A = true := by
  cases c <;> decide

/-- Under § 2-27's authorization no facsimile signature is valid once its maker
has left office. § 2-27(f) leaves other council or Government Code ch. 618
authority open. -/
theorem left_office_invalid (c : DocCategory) (o : Officer) (f : FacsimileFacts)
    (h : f.inOffice = false) : facsimileValid c o f = false := by
  cases c <;> simp [facsimileValid, tableReqs, Req.met, certificateEffective, h]

/-- Table 2-1001 does not extend § 2-27's authority over purchase orders to the
mayor pro tem. § 2-27(f) "shall not preclude" facsimile signatures the council or
Government Code ch. 618 otherwise authorizes, which this does not model. -/
example : (tableOfficers .purchaseOrders).contains .mayorProTem = false := by decide

/-- A filed certificate that does not describe the documents is not effective. -/
example : facsimileValid .acceptances .mayor
    ⟨true, true, true, false, false, true, false, false, false⟩ = false := by decide
example : facsimileValid .acceptances .mayor
    ⟨true, true, true, true, false, true, false, false, false⟩ = true := by decide

/-- § 2-28(b): an officer, agent or employee responding to an emergency within
the course and scope of employment may act "to deal reasonably and effectively"
with it, and neither the city nor the employee "shall be liable for any failure
to use ordinary care in such emergency". Liability for ordinary negligence. -/
def liableForOrdinaryNegligence (emergency inCourseAndScope : Bool) : Bool :=
  !(emergency && inCourseAndScope)

/-! ### Travel: §§ 2-31–2-33 -/

/-- Who paid for travel, as § 2-31 sorts them: the traveler, a person related
within `degree` degrees, the city, or another source. -/
inductive Payer where
  | traveler | relative (degree : Nat) | city | other
  deriving DecidableEq, Repr

/-- § 2-31: costs paid "from non-city sources (other than by the employee or
elected official or by a person related ... within the second degree of affinity
or consanguinity)" must be disclosed. -/
def mustDisclose : Payer → Bool
  | .other => true
  | .relative d => 2 < d
  | _ => false

/-- § 2-31: a companion's costs are included when the companion is related
"within the first degree", except when the companion pays or a person related
within the second degree pays. Only non-city funding is disclosed at all, so a
companion's costs paid by the city or the traveler are not. -/
def companionIncluded (companionDegree : Nat) (payer : Payer) : Bool :=
  companionDegree ≤ 1 && mustDisclose payer

/-- § 2-32: names of co-travelers on "a trade or economic mission" who "are part
of the city coterie" go in an "Accompanying Travelers" exhibit. -/
def accompanyingExhibit (tradeMission coterie : Bool) : Bool := tradeMission && coterie

/-- § 2-33: a duplicate is filed with the city secretary "at the same time" as
under the administrative procedure. -/
def duplicateTimely (adminFiled secretaryFiled : Day) : Bool := secretaryFiled.n ≤ adminFiled.n

/-! ### Fidelity coverage: §§ 2-36–2-40, 2-155 -/

/-- The titles of § 2-37(a). -/
inductive Title where
  | mayor | controller | treasurer | taxAssessor | asstTreasurer | asstDirTreasury
  | asstTaxAssessor | deputyController | deputyAssessor | clerkMunicipalCourts
  deriving DecidableEq, Repr

def Title.all : List Title :=
  [.mayor, .controller, .treasurer, .taxAssessor, .asstTreasurer, .asstDirTreasury,
   .asstTaxAssessor, .deputyController, .deputyAssessor, .clerkMunicipalCourts]

/-- § 2-37(a): "Mayor $50,000.00 / City controller 50,000.00 / ... 25,000.00"
for each other title. -/
def bondAmount : Title → Cents
  | .mayor | .controller => dollars 50_000
  | _ => dollars 25_000

/-- The table totals $300,000. -/
theorem bond_table_total : (Title.all.map bondAmount).sum = dollars 300_000 := by decide

/-- § 2-38: every bond indemnifies against dishonest acts; "In addition, the bonds
covering the offices of mayor and city controller shall be conditioned for the
faithful performance of the duties of those respective offices." -/
def faithfulPerformanceBond : Title → Bool
  | .mayor | .controller => true
  | _ => false

/-- How a person is covered: § 2-36 "either by individual public official bonds
or by the blanket crime policy"; § 2-39 the policy covers "all employees other
than" those § 2-37 bonds. -/
inductive Coverage where
  | individual (amount : Cents)
  | blanket
  deriving DecidableEq, Repr

/-- § 2-37(b): "only one public official bond need be provided for such person,
and it shall cover him in all capacities". The amount is not stated.
**A choice:** the largest amount among the person's titles. -/
def coverage (titles : List Title) : Coverage :=
  match titles with
  | [] => .blanket
  | t :: ts => .individual ((ts.map bondAmount).foldl max (bondAmount t))

/-- § 2-155: the designated deputy controller acts for the controller with "all
of the powers" and "shall be bonded as provided in section 2-37". § 2-37(a)
lists "Deputy city controller (designated)" at $25,000, so the reference is
exact: $25,000, while the controller's bond is $50,000 and, by § 2-38, also
covers faithful performance. A worked check, not a gap. -/
theorem acting_controller_bond :
    coverage [.deputyController] = .individual (dollars 25_000) ∧
    coverage [.controller] = .individual (dollars 50_000) ∧
    faithfulPerformanceBond .deputyController = false := by decide

/-- § 2-40: who approves a bond's form: the council, by motion, for the mayor
and the controller; the director of administration and regulatory affairs for
every other officer and the blanket policy. -/
def formApprovedByCouncil : Title → Bool
  | .mayor | .controller => true
  | _ => false

/-! ## 2. Finance and records: Art. III–V -/

/-- § 2-59: the director "shall refuse" any requisition, contract, bid or
purchase if there is no appropriation from which it can be paid. -/
def purchaseAllowed (appropriationAvailable : Bool) : Bool := appropriationAvailable

/-- § 2-60(a), (e): office equipment may be rented month to month "without taking
formal bids when the monthly rental does not exceed" the Charter Art. II, § 19a
limit; a price increase above it sends the rental to competitive bids. (d):
agreements are authorized "when the obligations therefor are governed by the laws
of the state and the obligations of the city do not exceed that of a bailee for
hire", and every lease lets the city terminate "upon 30 days' written notice".
Cents. -/
def rentalWithoutBids (monthly charterLimit : Cents)
    (terminableOn30Days governedByStateLaw atMostBaileeForHire : Bool) : Bool :=
  monthly ≤ charterLimit && terminableOn30Days && governedByStateLaw && atMostBaileeForHire

example : rentalWithoutBids 500_00 1_000_00 true true true = true := by decide
/-- A lease that makes the city insure the equipment is not authorized. -/
example : rentalWithoutBids 500_00 1_000_00 true true false = false := by decide

/-- § 2-61: fees for subpoenaed fire department records when "the city is not a
party", unless prohibited by state or federal law, and never "in excess of any
fee limitation". Cents; `stateLimit` is `none` when no law limits the fee. -/
def subpoenaFeeOk (cityIsParty prohibited : Bool) (fee : Cents) (stateLimit : Option Cents) : Bool :=
  !cityIsParty && !prohibited && match stateLimit with
    | some l => fee ≤ l
    | none => true

/-- § 2-70: typed ordinances are kept loose "until not less than 250 leaves or
500 pages of typewriting have accumulated", then bound. "In lieu of such books"
the city secretary may keep permanent indexed microfilm copies, or copies in an
electronic format, "stored or maintained in an electronic storage system or in a
manner that enables searching or locating" (`keptInLieu`). -/
def mustBind (leaves pages : Nat) (keptInLieu : Bool := false) : Bool :=
  !keptInLieu && (250 ≤ leaves || 500 ≤ pages)

example : mustBind 250 500 = true ∧ mustBind 250 500 (keptInLieu := true) = false := by decide

/-- §§ 2-72 ("each certificate"), 2-73 ("each petition or request for
consent"), 2-96 (certified copies), 2-97 ("each letter issued") and 2-125 ("the
initial recordable release ... and for each additional subsequent release"):
the fee in the city fee schedule is charged per item. -/
def perItemFees (scheduleFee : Cents) (items : Nat) : Cents := scheduleFee * items

/-- § 2-125: an initial release and two later releases of the same lien are
three fees. -/
example : perItemFees 25_00 (1 + 2) = 75_00 := rfl

/-! ### The city seal: §§ 2-81–2-86 -/

/-- § 2-81: the two marks the division defines: "City seal" and "Department
logo". -/
inductive Mark where
  | citySeal | departmentLogo
  deriving DecidableEq, Repr

/-- The kinds of use §§ 2-83 to 2-85 sort. -/
inductive SealUse where
  /-- § 2-83(b), (c): official city business or city-sanctioned events -/
  | official
  /-- § 2-84(a)(1)–(3): reference works, museums, noncommercial productions -/
  | approvedPurpose
  /-- § 2-85(1): candidates, ballot measures, campaign literature -/
  | campaign
  /-- § 2-85(2): advertisement or promotion -/
  | advertisement
  /-- § 2-85(3): material likely to mislead the public -/
  | misleading
  | other
  deriving DecidableEq, Repr

/-- § 2-84(b), (c), (d): the conditions on an approved use. -/
structure Approval where
  mayorApproved : Bool
  /-- "promotes the interests of the city and is not detrimental to the image of the city" -/
  promotesInterest : Bool
  agreesToConform : Bool
  samplesSubmitted : Bool
  acknowledgesInspection : Bool
  agreementExecuted : Bool
  /-- "shall not be assignable or transferable" -/
  transferred : Bool
  /-- "limited to only the event or item for which the approval is granted" -/
  sameEventOrItem : Bool
  /-- § 2-84(e): permission terminated for a breach not cured to the city's satisfaction -/
  terminated : Bool := false
  /-- § 2-84(f): revoked for false or inaccurate information or a violation of the division -/
  revoked : Bool := false
  deriving DecidableEq, Repr

def Approval.ok (a : Approval) : Bool :=
  a.mayorApproved && a.promotesInterest && a.agreesToConform && a.samplesSubmitted &&
  a.acknowledgesInspection && a.agreementExecuted && !a.transferred && a.sameEventOrItem &&
  !a.terminated && !a.revoked

/-- §§ 2-83–2-85: a use is permitted if official by a city employee or official,
or an approved purpose with every § 2-84 condition met; the § 2-85 uses are
"specifically prohibited". -/
def usePermitted (u : SealUse) (cityPersonnel : Bool) (a : Approval) : Bool :=
  match u with
  | .official => cityPersonnel
  | .approvedPurpose => a.ok
  | _ => false

/-- § 2-85: the uses "specifically prohibited" for "the city seal or any
department logo"; (2) advertisement or promotion is prohibited "Except as
provided in section 2-83". § 2-83(b) covers city personnel only "in connection
with the performance of official city business or city sanctioned events", so a
promotion within it is classed `.official`; any other `.advertisement` is
prohibited, whoever makes it. -/
def prohibited285 (u : SealUse) (_cityPersonnel : Bool) : Bool :=
  match u with
  | .campaign | .advertisement | .misleading => true
  | _ => false

/-- § 2-86: "It shall be unlawful for any person to use the city seal or any
department seal in violation of this division." "Department seal" is not
defined; `logoIsSeal` reads it as § 2-81's "department logo". Independently,
§ 1-6(a) punishes any act "prohibited" by the Code, which reaches the § 2-85
uses of either mark. -/
def sealOffense (logoIsSeal : Bool) (m : Mark) (u : SealUse) (cityPersonnel : Bool) (a : Approval) : Bool :=
  prohibited285 u cityPersonnel ||
  (!usePermitted u cityPersonnel a && match m with
    | .citySeal => true
    | .departmentLogo => logoIsSeal)

/-- A department logo on campaign literature is an offense on either reading
(§§ 2-85, 1-6); an unapproved use of a logo outside § 2-85 is an offense only if
a "department seal" is a department logo. -/
theorem logo_offense_depends_on_reading (a : Approval) :
    sealOffense false .departmentLogo .campaign false a = true ∧
    sealOffense true .departmentLogo .other false a = true ∧
    sealOffense false .departmentLogo .other false a = false := by
  refine ⟨rfl, rfl, rfl⟩

/-- A city employee's logo on an advertisement for his own business is an offense. -/
example (a : Approval) : sealOffense false .departmentLogo .advertisement true a = true := rfl

/-- A revoked approval no longer permits the use. -/
example :
    let a : Approval := ⟨true, true, true, true, true, true, false, true, false, true⟩
    usePermitted .approvedPurpose false a = false ∧
    sealOffense false .citySeal .approvedPurpose false a = true := by decide

/- § 1-6(a), for § 2-86 and the other offenses with no fine of their own: "a
fine of not exceeding $500.00"; "Each day any violation ... shall continue shall
constitute a separate offense." That is `Common.generalMaxFine`. -/

/-! ### Copies: §§ 2-95, 2-98, 2-100, 2-101 -/

/-- § 2-95: a copy of an accident report requires a request "signed by the
person involved authorizing the delivery ... and releasing such department from
all claims". -/
def accidentReportReleasable (signedByPersonInvolved authorizes releases : Bool) : Bool :=
  signedByPersonInvolved && authorizes && releases

/-- § 2-98(c): the charge for mimeographed copies of council records may be
waived by the council or the mayor "whenever ... it of public interest"; the
city secretary may waive it for "a governing body, official, or employee of any
city". -/
def copyChargeWaived (councilOrMayorWaives publicInterest secretaryWaives governmentRequester : Bool) :
    Bool :=
  (councilOrMayorWaives && publicInterest) || (secretaryWaives && governmentRequester)

/-- § 2-98(e): copies of documents "larger than 8 1/2 inches by 14 inches" are
charged at actual cost. Sizes in half inches: 8 1/2 is 17, 14 is 28. First
reading: the sheet does not fit within 8 1/2 by 14 either way round. -/
def largerByFit (w h : Nat) : Bool := !((w ≤ 17 && h ≤ 28) || (h ≤ 17 && w ≤ 28))

/-- Second reading: the sheet has more area than 8 1/2 by 14. -/
def largerByArea (w h : Nat) : Bool := 17 * 28 < w * h

/-- A sheet larger by area never fits, but a 9 by 13 inch sheet does not fit and
has less area: the readings differ. -/
theorem large_document_readings_differ :
    (∀ w h, largerByArea w h = true → largerByFit w h = true) ∧
    largerByFit 18 26 = true ∧ largerByArea 18 26 = false := by
  refine ⟨fun w h hA => ?_, by decide, by decide⟩
  simp only [largerByArea, largerByFit, decide_eq_true_eq] at *
  by_cases h1 : w ≤ 17 <;> by_cases h2 : h ≤ 28 <;> by_cases h3 : h ≤ 17 <;> by_cases h4 : w ≤ 28 <;>
    simp_all <;>
    first
    | (have : w * h ≤ 17 * 28 := Nat.mul_le_mul h1 h2; omega)
    | (have : h * w ≤ 17 * 28 := Nat.mul_le_mul h3 h4; rw [Nat.mul_comm] at this; omega)

/-- § 2-100: fees are paid over "semi-monthly, on the fifteenth and thirtieth of
each month"; failing to collect or pay over "shall be deemed a malfeasance in
office" and the officer "shall be removed". -/
def remitDays : List Nat := [15, 30]

/-- The thirtieth of February 2026 is the second of March: in February the
second remittance day does not exist. **A reading:** the last day of February. -/
theorem february_has_no_thirtieth :
    (date 2026 2 30).ymd = (2026, 3, 2) ∧ (date 2028 2 30).ymd = (2028, 3, 1) := by decide

/-- § 2-101: a laid-off employee is entitled, "without charge upon request", to
"one copy of the civil service rule provisions applicable to his or her layoff
and one copy of his or her personnel file". Copies chargeable, out of the copies
of each requested. -/
def chargeableCopies (laidOff : Bool) (ruleCopies fileCopies : Nat) : Nat :=
  if laidOff then (ruleCopies - 1) + (fileCopies - 1) else ruleCopies + fileCopies

/-- One of each is free: two copies of each cost two. -/
example : chargeableCopies true 2 2 = 2 ∧ chargeableCopies true 1 1 = 0 := by decide

/-! ### Records management: §§ 2-111–2-122 -/

/-- § 2-111: the six things "City record ... does not include". -/
inductive NotARecord where
  | extraCopies | personalNotes | blankForms | publicationStocks | libraryMaterials | publicCopies
  deriving DecidableEq, Repr

/-- § 2-111: a city record is any medium "created or received by the city ...
pursuant to law ... or in the transaction of public business", less the
exclusions. -/
def cityRecord (createdOrReceivedOnBusiness : Bool) (excluded : Option NotARecord) : Bool :=
  createdOrReceivedOnBusiness && excluded.isNone

/-- §§ 2-112, 2-118, 2-122: records may be destroyed, transferred or disposed of
"only according to" a records control schedule; "unauthorized destruction ... is
prohibited" (an offense under § 1-6, $500 a day). § 2-120 allows one exception
before schedules exist, a one-time destruction: `oneTimeDestruction` is the
result of `oneTimeDestructionOk`, for a destruction only. -/
def disposalLawful (record scheduledNow : Bool) (oneTimeDestruction : Bool := false) : Bool :=
  !record || scheduledNow || oneTimeDestruction

/-- § 2-121: permanent records shall never be transferred to private
individuals, historical societies, museums, colleges or universities. -/
def permanentTransferOk (permanent toPrivate : Bool) : Bool := !(permanent && toPrivate)

/-- § 2-119(a): the city attorney answers "within 20 working days" or asks for
"additional time not to exceed 20 additional working days"; the period "shall not
exceed 40 working days". The attorney's deadline after `extension` days asked. -/
def attorneyDeadline (extension : Nat) : Nat := 20 + min 20 extension

/-- The two periods make the forty. -/
theorem schedule_review_max (e : Nat) : attorneyDeadline e ≤ 40 ∧ attorneyDeadline 20 = 40 := by
  simp only [attorneyDeadline]; omega

/-- § 2-119(a): at the end of the period, "if no objection has been submitted,
the records control schedule shall be adopted". -/
def scheduleAdopted (workingDaysElapsed extension : Nat) (objected : Bool) : Bool :=
  attorneyDeadline extension ≤ workingDaysElapsed && !objected

/-- § 2-120: "Prior to the adoption of records control schedules for an office, a
one-time destruction of accumulated obsolete records of that office may be made
by or under the supervision of the records management officer if approved by the
director and librarian". It is "one-time": `alreadyUsed` means the office has had
its destruction under this section. `obsolete` stays a finding: the term "shall include"
records no longer created and no longer needed. The city attorney "shall give notice
within 30 working days of any records he believes should not be destroyed".
**A choice:** destruction waits until the 30 working days have run. -/
def oneTimeDestructionOk (workingDaysSinceList : Nat)
    (heldBack approvedByDirectorAndLibrarian obsolete underRecordsOfficer : Bool)
    (schedulesAdopted : Bool := false) (alreadyUsed : Bool := false) : Bool :=
  !schedulesAdopted && !alreadyUsed && obsolete && underRecordsOfficer &&
  approvedByDirectorAndLibrarian && 30 ≤ workingDaysSinceList && !heldBack

example : oneTimeDestructionOk 30 false true true true = true ∧
    oneTimeDestructionOk 30 false false true true = false ∧
    oneTimeDestructionOk 30 false true false true = false ∧
    oneTimeDestructionOk 30 false true true false = false ∧
    oneTimeDestructionOk 30 false true true true (schedulesAdopted := true) = false ∧
    oneTimeDestructionOk 30 false true true true (alreadyUsed := true) = false := by decide
/-- An approved one-time destruction is lawful without a schedule. -/
example : disposalLawful true false (oneTimeDestructionOk 30 false true true true) = true := by decide

/-! ### Payments to and from the city: §§ 2-138, 2-139, 2-154 -/

/-- § 2-138(b): the mayor "shall withhold the payment of the claim" of a
creditor who owes the city taxes or another debt until it is paid; (a) or the
city sets it off. Cents: what the city pays out now. -/
def paymentToCreditor (claim owedToCity : Cents) (setOff : Bool) : Cents :=
  if owedToCity = 0 then claim else if setOff then claim - owedToCity else 0

/-- Business and Commerce Code § 3.506(b): "a maximum processing fee of $30". -/
def bcMaxProcessingFee : Cents := 30_00

/-- § 2-139(a)(2): "An additional dishonored instrument fee equal to 80 percent of
the maximum processing fee permitted by § 3.506"; if referred to a collection
agency, "the collection fee specified in the contract or the maximum fee
permitted by state law, whichever is less". -/
def dishonoredFee (referred : Bool) (contractFee : Cents) : Cents :=
  if referred then min contractFee bcMaxProcessingFee else bcMaxProcessingFee * 80 / 100

example : dishonoredFee false 0 = 24_00 := rfl
example : dishonoredFee true 35_00 = 30_00 := rfl

/-- § 2-139(b), first sentence: the section "does not apply" to an instrument
drawn on an institution whose funds are frozen after the attempt to pay. -/
def feeFrozenFirst (frozenAfterAttempt : Bool) (_daysToPay : Nat) : Cents :=
  if frozenAfterAttempt then 0 else dishonoredFee false 0

/-- § 2-139(b), second sentence: the fee is not charged "if the ... obligation is
paid within ten days from the date such party has been mailed a written notice". -/
def feeFrozenSecond (frozenAfterAttempt : Bool) (daysToPay : Nat) : Cents :=
  if frozenAfterAttempt && daysToPay ≤ 10 then 0 else dishonoredFee false 0

/-- Paid on the eleventh day after notice: no fee on the first sentence, $24 on
the second. -/
theorem frozen_funds_readings_differ :
    feeFrozenFirst true 11 = 0 ∧ feeFrozenSecond true 11 = 24_00 ∧
    feeFrozenFirst true 10 = feeFrozenSecond true 10 := by decide

/-- § 2-154: the controller may destroy "old vouchers, warrants and checks,
representing completed transactions, and still in his possession, after the lapse
of 15 years from the date of issuance" (cancelled bonds and coupons, from
cancellation), with the legal department's approval. For bonds and coupons
`issued` is the cancellation date and the first two conditions are not stated:
pass `true`. **A choice:** the anniversary itself counts as lapsed. -/
def mayDestroy (legalApproval completedTransaction inPossession : Bool) (issued today : Day) : Bool :=
  legalApproval && completedTransaction && inPossession && decide (anniversary issued 15 ≤ today)

example : mayDestroy true true true (date 2010 6 1) (date 2025 6 1) = true := by decide
example : mayDestroy true true true (date 2010 6 1) (date 2025 5 31) = false := by decide
/-- A check still outstanding is not a completed transaction. -/
example : mayDestroy true false true (date 2010 6 1) (date 2025 6 2) = false := by decide

/-! ## 3. City property and legal matters: Art. VI–X -/

/-- § 2-201: the mayor may accept deeds and the like without council action when
given "as a gift or for a consideration not to exceed $25.00, or for a recited
consideration that has been previously approved". Cents; `none` for a gift. -/
def mayorMayAccept (consideration : Option Cents) (previouslyApproved : Bool) : Bool :=
  match consideration with
  | none => true
  | some c => c ≤ 25_00 || previouslyApproved

/-- § 2-236(a): city land "determined not to be needed for city purposes, shall
be advertised and may be sold to the highest bidder upon authorization of the
city council"; the price "shall never be for less than the market value fixed by
city council". -/
def landSaleOk (notNeeded advertised authorized highestBid : Bool) (price marketValue : Cents) :
    Bool :=
  notNeeded && advertised && authorized && highestBid && marketValue ≤ price

example : landSaleOk true true true true 100 100 = true := by decide
example : landSaleOk true false true true 100 100 = false := by decide

/-- §§ 2-237, 2-238, 2-239(2): streets, alleys, easements and narrow strips sell
for the fee-schedule fee, the appraised value ("not less than one appraisal") or
the city's prorated cost plus improvements, "whichever is greatest". -/
def abandonmentPrice (scheduleFee appraised cityCost : Cents) : Cents :=
  max scheduleFee (max appraised cityCost)

theorem abandonment_price_covers (f a c : Nat) :
    f ≤ abandonmentPrice f a c ∧ a ≤ abandonmentPrice f a c ∧ c ≤ abandonmentPrice f a c := by
  simp only [abandonmentPrice]; refine ⟨?_, ?_, ?_⟩ <;> omega

/-- § 2-240(b): the applicant deposits "$300.00 plus the city's estimate of its
cost to obtain appraisals ... or any re-appraisal". -/
def abandonmentDeposit (firstAppraisals reappraisals : Cents) : Cents := 300_00 + firstAppraisals + reappraisals

/-- § 2-240(b): if the sale is completed, "The $300.00 deposit, and the amount
deposited for the first appraisal(s) only" go toward the price; if not, "The
entire amount so deposited shall be forfeited". What the applicant gets credit for. -/
def depositCredit (completed : Bool) (firstAppraisals _reappraisals : Cents) : Cents :=
  if completed then 300_00 + firstAppraisals else 0

/-- A re-appraisal the applicant asked for is never credited. -/
theorem reappraisal_never_credited (c : Bool) (a r : Nat) :
    depositCredit c a r + r ≤ abandonmentDeposit a r := by
  cases c <;> simp [depositCredit, abandonmentDeposit] <;> omega

/-- A city real estate transaction under § 2-241. -/
inductive Transaction where
  | sale | lease
  deriving DecidableEq, Repr

/-- What § 2-241 requires. -/
inductive AppraisalRule where
  /-- (c) two qualified appraisers from the list of appointed appraisers -/
  | twoListed
  /-- (d) at least one appraisal report from a listed appraiser; `cityEmployeeOk` when
  the value does not exceed $50,000 -/
  | oneListed (cityEmployeeOk : Bool)
  deriving DecidableEq, Repr

/-- § 2-241(c): "In any sale ... estimated to exceed $1,000,000.00 or in any lease in
which the value of the fee estate is estimated to exceed $1,000,000.00", two
appraisers; (d): "In any sale ... estimated to not exceed $1,000,000.00", at least
one, and at or below $50,000 a qualified city employee may appraise. `none`: no
rule stated. -/
def appraisalRule : Transaction → Cents → Option AppraisalRule
  | .sale, v =>
    if dollars 1_000_000 < v then some .twoListed else some (.oneListed (decide (v ≤ dollars 50_000)))
  | .lease, v => if dollars 1_000_000 < v then some .twoListed else none

/-- Leases of property worth $1,000,000 or less have no appraisal rule. Charter
Art. VII, § 9 asks the council to set "the minimum monetary value ... at which
the Council must appoint two qualified appraisers", so below it none is
required: read as written, a small lease needs no appraisal. -/
theorem small_lease_no_appraisal_rule (v : Cents) (h : v ≤ dollars 1_000_000) :
    appraisalRule .lease v = none := by
  simp [appraisalRule, Nat.not_lt.mpr h]

/-- Every sale has one. -/
theorem every_sale_has_rule (v : Cents) : (appraisalRule .sale v).isSome = true := by
  simp only [appraisalRule]; split <;> rfl

/-- § 2-241(a), (b): an appraiser may be removed from the list "for not less than
one year nor more than three years"; council designates the list "for a period of
not less than one year nor more than three years". -/
def periodOk (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-- § 2-261: the city attorney may accept a right-of-entry instrument when the
Director of Houston Public Works certifies an emergency requiring immediate
possession. -/
def rightOfEntryOk (directorCertifiesEmergency : Bool) : Bool := directorCertifiesEmergency

/-- Local Government Code § 252.021(a): competitive procedures for "an expenditure
of more than $100,000". -/
def bidThreshold : Cents := dollars 100_000

/-- § 2-263(a): the city attorney may settle a contract dispute without council
approval when the city's payment is "less than or equal to" the amount the city
may spend without competitive bids. -/
def attorneyMaySettle (payment : Cents) : Bool := payment ≤ bidThreshold

example : attorneyMaySettle (dollars 100_000) = true ∧ attorneyMaySettle (dollars 100_001) = false := by
  decide

/-- § 2-264(a): a lost, stolen or destroyed bond is replaced "upon receipt by the
city of an indemnity satisfactory to the city together with an affidavit
satisfactory to the city". -/
def replacementBondOk (indemnity affidavit : Bool) : Bool := indemnity && affidavit

/-- § 2-265(b): the owner is "assessed the applicable fees only once" for bonds or
coupons of the same series requested at the same time, and once "for each separate
request ... from different bond series". A replacement: (request number, bond
series). -/
def replacementFeeCount (items : List (Nat × Nat)) : Nat := items.eraseDups.length

/-- Three bonds of series 7 in one request and one of series 9: two fees. A
second request for series 7: a third. -/
example : replacementFeeCount [(1, 7), (1, 7), (1, 7), (1, 9)] = 2 := by decide
example : replacementFeeCount [(1, 7), (2, 7)] = 2 := by decide

/-- § 2-269: before a Chapter 125 nuisance suit the city attorney notifies the
owners "Whenever practicable", unless notice "would not be in the best interest
of the public". -/
def noticeBeforeSuit (practicable notInPublicInterest : Bool) : Bool :=
  practicable && !notInPublicInterest

/-- § 2-270(a): the city attorney may forbear a suit "upon a written undertaking"
to take "one or more" of six actions. Actions numbered 1 to 6. -/
def mayForbear (written : Bool) (actions : List Nat) : Bool :=
  written && actions.any (fun a => 1 ≤ a && a ≤ 6)

/-- § 2-277(a): the Director of Houston Public Works is a registered Texas
professional engineer, has "at least five years of full-time experience in an
executive position", or an equivalent combination (a judgment); (b): if not an
engineer, engineering duties fall to the city engineer. -/
def directorQualified (engineer : Bool) (execYears : Nat) (equivalent : Bool) : Bool :=
  engineer || 5 ≤ execYears || equivalent

/-- § 2-280: non-employees may attend a training class only "to the extent that
any excess capacity may exist ... after city needs have been accommodated". -/
def outsiderSeats (capacity cityDemand : Nat) : Nat := capacity - cityDemand

/-- § 2-283: "25 percent of the total plan review fee (nonrefundable) shall be paid
upon submission", "the remainder ... upon completion"; resubmittal pages "paid in
full upon resubmission". Cents. -/
def planFeeUpfront (total : Cents) : Cents := total * 25 / 100
def planFeeOnCompletion (total : Cents) : Cents := total - planFeeUpfront total

theorem plan_fee_adds_up (t : Nat) : planFeeUpfront t + planFeeOnCompletion t = t := by
  have h : planFeeUpfront t ≤ t := by show t * 25 / 100 ≤ t; omega
  exact Nat.add_sub_cancel' h

/-- § 2-284: the building-plans notice service runs for "each two-year
registration period"; it is discontinued on failure to renew and "shall resume
upon renewal"; (g): no notice for a request by a governmental entity or law
enforcement agency. `renewed` is the day of registration or renewal. A year is
"a calendar year" (§ 1-2 "Year, month"). **A choice:** the period ends with the
day before the second anniversary (`CaseLaw.registrationPeriodEnd`). -/
def ownerNotified (renewed today : Day) (governmentRequest : Bool) : Bool :=
  decide (renewed ≤ today) && decide (today < plusYears renewed 2) && !governmentRequest

/-- A period spanning 29 February 2028 has 731 days. -/
example : ownerNotified (date 2027 3 1) (date 2029 2 28) false = true ∧
    ownerNotified (date 2027 3 1) (date 2029 3 1) false = false := by decide
/-- A request made before the owner registered draws no notice. -/
example : ownerNotified (date 2027 3 1) (date 2027 2 28) false = false := by decide

/-- § 2-295: outside the housing and community development department, no position
may be funded with CDBG money "unless the funding of the position with those funds
is authorized by the city council in the personnel ordinance"; reimbursements under
approved interdepartmental agreements are not barred. -/
def cdbgFundingOk (inHCDD councilAuthorized reimbursementUnderAgreement : Bool) : Bool :=
  inHCDD || councilAuthorized || reimbursementUnderAgreement

/-! ### Representation and indemnification: §§ 2-302–2-305 -/

/-- § 2-302: who is a "covered person". -/
inductive CoveredRole where
  | electedOfficial | boardMember | employee
  /-- "approved in writing by and works under the direction of" the mayor, the
  controller, a council member or a city employee, and issued a city badge -/
  | volunteer (approvedInWriting underDirection badge : Bool)
  /-- a super neighborhood member, while acting at a meeting -/
  | superNeighborhood (atMeeting : Bool)
  | none
  deriving DecidableEq, Repr

def CoveredRole.covered : CoveredRole → Bool
  | .electedOfficial | .boardMember | .employee => true
  | .volunteer a d b => a && d && b
  | .superNeighborhood m => m
  | .none => false

example : (CoveredRole.volunteer true false true).covered = false := rfl

/-- Facts of a claim against a covered person. -/
structure ClaimFacts where
  role : CoveredRole
  /-- § 2-303(a): the claim is one "alleging acts or omissions ... during the course
  and scope of his assigned duties" -/
  inCourseAndScope : Bool
  /-- § 2-303(e)(1): the alleged acts are intentional or willful -/
  allegedWillful : Bool
  /-- § 2-303(e)(1): the city attorney determined a willful violation or bad faith -/
  attorneyFoundWillful : Bool
  /-- § 2-303(e)(2) -/
  broughtByCity : Bool
  /-- § 2-305(1): working days from receipt of written notice to notifying the city attorney -/
  notifiedAfter : Nat
  /-- § 2-305(1): and "as soon as practicable" -/
  asSoonAsPracticable : Bool := true
  /-- § 2-305(2): cooperated and, on request, assisted in settlements, suits and contribution -/
  cooperated : Bool := true
  /-- § 2-305(3): attended hearings and trials and assisted with evidence and witnesses -/
  attendedAndAssisted : Bool := true
  /-- § 2-305(4): voluntarily paid, assumed an obligation or incurred an expense
  without the city's consent -/
  paidWithoutConsent : Bool := false
  /-- § 2-305(4): "except at the covered person's own cost" -/
  atOwnCost : Bool := false
  deriving DecidableEq, Repr

/-- § 2-305: what a covered person "must" do "to receive the benefits": notify,
cooperate, attend, and make no voluntary payment without consent. -/
def dutiesMet (c : ClaimFacts) : Bool :=
  c.asSoonAsPracticable && c.notifiedAfter ≤ 5 && c.cooperated && c.attendedAndAssisted &&
  !(c.paidWithoutConsent && !c.atOwnCost)

/-- §§ 2-303, 2-305: the city represents a covered person on a claim "alleging
acts or omissions ... during the course and scope of his assigned duties", except
a willful case so determined or a suit by the city, if the person meets the
§ 2-305 duties. -/
def represented (c : ClaimFacts) : Bool :=
  c.role.covered && c.inCourseAndScope && !(c.allegedWillful && c.attorneyFoundWillful) &&
  !c.broughtByCity && dutiesMet c

/-- Timely notice is not enough if the person then fails to cooperate. -/
example : represented {
    role := .employee, inCourseAndScope := true, allegedWillful := false,
    attorneyFoundWillful := false, broughtByCity := false, notifiedAfter := 1,
    cooperated := false } = false := by decide

/-- § 2-304(c): payments "shall not exceed $100,000.00 to any one person or
$300,000.00 for any single occurrence of personal injury or death or $10,000.00 for
a single occurrence of property damage". (per person, per occurrence). -/
def indemnityCaps (propertyOnly : Bool) : Cents × Cents :=
  if propertyOnly then (dollars 10_000, dollars 10_000) else (dollars 100_000, dollars 300_000)

/-- § 2-304(d): where the Tort Claims Act limits the city's liability, all
payments for one person's injury or death "shall not exceed $250,000.00" and for a
single occurrence "$500,000.00". -/
def ttcaCombinedCaps : Cents × Cents := (dollars 250_000, dollars 500_000)

/-- Civil Practice and Remedies Code § 101.023(c): a municipality's liability is
"$250,000 for each person and $500,000 for each single occurrence for bodily
injury or death and $100,000 for each single occurrence for injury to or
destruction of property". -/
def ttcaMunicipality : Cents × Cents × Cents := (dollars 250_000, dollars 500_000, dollars 100_000)

/-- § 2-304(d) repeats the Act's municipal limits; (c)'s per-covered-person caps
sit under them. -/
theorem indemnity_within_ttca :
    ttcaCombinedCaps = (ttcaMunicipality.1, ttcaMunicipality.2.1) ∧
    (indemnityCaps false).1 ≤ ttcaCombinedCaps.1 ∧ (indemnityCaps false).2 ≤ ttcaCombinedCaps.2 ∧
    (indemnityCaps true).2 ≤ ttcaMunicipality.2.2 := by decide

/-- § 2-304(a)–(c): what the city pays of a judgment against a represented person.
(b) excludes exemplary damages and damages for official misconduct. (c) caps the
payments on behalf of one covered person: per claimant (`paidBefore`, already
paid to this one) and per single occurrence (`paidToOthers`, already paid to
other claimants from the same occurrence). -/
def cityPays (c : ClaimFacts) (compensatory _exemplary misconduct paidBefore : Cents)
    (propertyOnly : Bool) (paidToOthers : Cents := 0) : Cents :=
  if represented c then
    min (compensatory - misconduct)
      (min ((indemnityCaps propertyOnly).1 - paidBefore)
        ((indemnityCaps propertyOnly).2 - (paidBefore + paidToOthers)))
  else 0

/-- Exemplary damages are never paid. -/
theorem exemplary_not_paid (c : ClaimFacts) (comp ex mis pb others : Nat) (p : Bool) :
    cityPays c comp ex mis pb p others ≤ comp := by
  unfold cityPays; split
  · exact Nat.le_trans (Nat.min_le_left _ _) (Nat.sub_le _ _)
  · exact Nat.zero_le _

/-- The fourth $100,000 claimant from one occurrence gets nothing, and a second
$10,000 property claim likewise. -/
example :
    let c : ClaimFacts := {
      role := .employee, inCourseAndScope := true, allegedWillful := false,
      attorneyFoundWillful := false, broughtByCity := false, notifiedAfter := 1 }
    cityPays c (dollars 100_000) 0 0 0 false (dollars 300_000) = 0 ∧
    cityPays c (dollars 100_000) 0 0 0 false (dollars 250_000) = dollars 50_000 ∧
    cityPays c (dollars 10_000) 0 0 0 true (dollars 10_000) = 0 := by decide

/-! ## 4. Boards and commissions: Art. XI -/

/-- § 2-316(a): a board member must reside in the city at appointment and
throughout, except where the board's ordinance provides otherwise, for full-time
city employees, and for one "presently serving" (and reappointment). (b): one who
"removes his actual residence or domicile" from the city during a term is
disqualified and the seat is vacant. **A choice:** (a)(3) does not excuse such a
move, or (b) would never operate; the exceptions for an ordinance and for
full-time employees, who need not live in the city at all, do
(`CaseLaw.residencyAfterMove`). -/
def residencyOk (resident ordinanceException fullTimeEmployee incumbent : Bool)
    (movedOutDuringTerm : Bool := false) : Bool :=
  ordinanceException || fullTimeEmployee || (!movedOutDuringTerm && (resident || incumbent))

/-- A sitting member who moves to Katy mid-term loses the seat. -/
example : residencyOk false false false true (movedOutDuringTerm := true) = false := rfl
example : residencyOk false false false true = true := rfl

/-- How a board's quorum is counted. -/
inductive Quorum where
  /-- a majority of the members -/
  | majorityOfMembers
  /-- a fixed number of members present -/
  | fixed (n : Nat)
  /-- "a majority of the board members present" -/
  | majorityOfPresent
  deriving DecidableEq, Repr

def majorityOf (n : Nat) : Nat := n / 2 + 1

/-- Whether `present` members out of `members` make a quorum. -/
def hasQuorum (q : Quorum) (members present : Nat) : Bool :=
  match q with
  | .majorityOfMembers => majorityOf members ≤ present
  | .fixed n => n ≤ present
  | .majorityOfPresent => majorityOf present ≤ present

/-- The boards' numbers as the sections state them. -/
structure Board where
  /-- regular members -/
  members : Nat
  quorum : Quorum
  /-- regular meetings at least this many times a year -/
  minMeetings : Nat
  /-- term in years -/
  termYears : Nat
  deriving DecidableEq, Repr

/-- §§ 2-327, 2-328(c), 2-329: Women's Commission, "no less than 15 and no more
than 25" (here 25), four-year terms, at least four meetings, quorum "not less than
a majority of the members". -/
def womens : Board := ⟨25, .majorityOfMembers, 4, 4⟩
/-- §§ 2-347, 2-348(c), 2-349: Food Insecurity Board, 19 members, two-year terms. -/
def food : Board := ⟨19, .majorityOfMembers, 4, 2⟩
/-- §§ 2-361, 2-362(d), 2-372: Center for Literacy, 24 members, three-year terms
("each third successive year"), at least four meetings, majority quorum. -/
def literacy : Board := ⟨24, .majorityOfMembers, 4, 3⟩
/-- §§ 2-381, 2-382(d), 2-383: Commission on Disabilities, 14 members, four-year
terms, "at least six times a year". -/
def disabilities : Board := ⟨14, .majorityOfMembers, 6, 4⟩
/-- §§ 2-392, 2-393(b), 2-394: Music Advisory Board, nine members, two-year
terms, "at least three times per year", "Five members ... shall constitute a
quorum". -/
def music : Board := ⟨9, .fixed 5, 3, 2⟩
/-- § 2-403: racing events commission, "eleven regular members", two-year terms,
"Five regular members ... shall constitute a quorum"; meets at the chair's call. -/
def racing : Board := ⟨11, .fixed 5, 0, 2⟩
/-- §§ 2-407–2-409: Complete Communities Advisory Board, one member per
neighborhood (`n`), two-year terms, "at least three times per year", "A majority
of the board members present at any meeting shall constitute a quorum". -/
def completeCommunities (n : Nat) : Board := ⟨n, .majorityOfPresent, 3, 2⟩

/-- § 2-327: positions 1 through 25, "up to ten positions may be left vacant":
the 15-member floor. -/
theorem womens_vacancies : womens.members - 10 = 15 := rfl

/-- The music board's five is a majority of nine. -/
theorem music_quorum_is_majority : hasQuorum music.quorum 9 5 = true ∧ hasQuorum music.quorum 9 4 = false := by
  decide

/-- The racing commission can do business with five of eleven, fewer than a
majority. -/
theorem racing_quorum_below_majority :
    hasQuorum racing.quorum 11 5 = true ∧ hasQuorum .majorityOfMembers 11 5 = false := by decide

/-- Any meeting of the complete communities board with a member present has a
quorum. -/
theorem cc_quorum_vacuous (n present : Nat) (h : 0 < present) :
    hasQuorum (completeCommunities n).quorum n present = true := by
  simp only [completeCommunities, hasQuorum]
  exact decide_eq_true (by unfold majorityOf; omega)

/-- § 2-394: at the music board "a majority vote of those members of the board
present at any meeting shall prevail": with a bare quorum, three of nine members
carry a matter. The ordinary quorum-and-majority-present rule, not a defect; the
closing "except by authority of majority vote" refers to that vote. -/
theorem music_three_of_nine : majorityOf 5 = 3 ∧ 3 < majorityOf 9 := by decide

/-- Whether a term ending in year `y` falls in a series beginning `base` and
recurring every `period` years. -/
def expiresIn (base period y : Nat) : Bool := base ≤ y && (y - base) % period == 0

/-- § 2-328(c): odd positions expire on 2 January 2023 and every four years;
even positions on 2 January 2025 and every four years. Never in the same year. -/
theorem womens_terms_alternate (y : Nat) : !(expiresIn 2023 4 y && expiresIn 2025 4 y) = true := by
  simp only [expiresIn]
  by_cases h1 : 2023 ≤ y <;> by_cases h2 : 2025 ≤ y <;> simp_all <;> omega

/-- § 2-362(d): positions 3, 6, …, 21 expire 1 January 2014; 4, 7, …, 22 in 2015;
5, 8, …, 20 in 2013; "and on the same date in each third successive year". The
first year of each group; positions 1 and 2 have no set term unless a designee
holds them (then with 3); 23 and 24 are ex officio. -/
def literacyGroupBase (p : Nat) : Option Nat :=
  if 3 ≤ p ∧ p ≤ 22 then
    some (if p % 3 = 0 then 2014 else if p % 3 = 1 then 2015 else 2013)
  else none

/-- The three listed groups are exactly the positions 3 to 22, by remainder mod 3. -/
theorem literacy_groups_listed :
    ([3, 6, 9, 12, 15, 18, 21].all fun p => literacyGroupBase p == some 2014) = true ∧
    ([4, 7, 10, 13, 16, 19, 22].all fun p => literacyGroupBase p == some 2015) = true ∧
    ([5, 8, 11, 14, 17, 20].all fun p => literacyGroupBase p == some 2013) = true := by decide

/-- One group expires every year from 2013 on. -/
theorem literacy_one_group_each_year (y : Nat) (h : 2015 ≤ y) :
    (expiresIn 2013 3 y || expiresIn 2014 3 y || expiresIn 2015 3 y) = true := by
  simp only [expiresIn, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  omega

/-- § 2-362(a): positions 1–17 by the mayor, 18–22 by the council, 23–24 the two
library directors; the seven kinds of seat in (1)–(7). Both add to § 2-361's 24. -/
theorem literacy_positions_add_up :
    17 + 5 + 2 = literacy.members ∧ 2 + 10 + 1 + 2 + 2 + 5 + 2 = literacy.members := by decide

/-- § 2-362(c): "No person shall serve more than two consecutive terms"; § 2-382(c)
the same for full terms on the disabilities commission. -/
def consecutiveTermsOk (terms : Nat) : Bool := terms ≤ 2

/-- § 2-362(g): positions exempt from § 2-316(a) residency if the holder works or
has a business in the city ("provided those positions are occupied by persons
working or having a business within the corporate limits"). -/
def literacyResidencyExempt (p : Nat) (worksOrHasBusinessInCity : Bool) : Bool :=
  [1, 2, 4, 5, 7, 12, 15, 23, 24].contains p && worksOrHasBusinessInCity

example : literacyResidencyExempt 4 true = true ∧ literacyResidencyExempt 4 false = false := by
  decide

/-- § 2-363: the coalition submits "at least three months before each term
expires a list of at least five candidates" for positions 16 and 17; otherwise
"the mayor shall select". Months before expiry and names listed. -/
def coalitionNominates (monthsBefore names : Nat) : Bool := 3 ≤ monthsBefore && 5 ≤ names

/-- Literacy center officers (§ 2-366). -/
inductive LitOffice where
  | chair | viceChair | secretary
  deriving DecidableEq, Repr

/-- Longest run of equal entries at the head of a list satisfying `p`. -/
def runLen {α} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => if p x then runLen p xs + 1 else 0

/-- Longest run anywhere. -/
def maxRun {α} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => max (runLen p (x :: xs)) (maxRun p xs)

/-- § 2-366: officers hold office "for one year"; "No officer shall serve more
than two consecutive terms in the same office, and no person shall serve more than
four consecutive years as an officer." A person's history, year by year. -/
def officerHistoryOk (h : List (Option LitOffice)) : Bool :=
  maxRun Option.isSome h ≤ 4 &&
  [LitOffice.chair, .viceChair, .secretary].all fun o => maxRun (· == some o) h ≤ 2

/-- Two years as chair and two as vice chair is allowed; a fifth year as
secretary is not. -/
example : officerHistoryOk [some .chair, some .chair, some .viceChair, some .viceChair] = true := by decide
example : officerHistoryOk [some .chair, some .chair, some .viceChair, some .viceChair,
  some .secretary] = false := by decide
example : officerHistoryOk [some .chair, some .chair, some .chair] = false := by decide

/-- § 2-367(11): the literacy report is submitted "in December of each year"; "A
one-month extension of time ... may be given by the mayor". Month of submission
(12 = December, 1 = January of the next year). -/
def literacyReportTimely (month : Nat) (extended : Bool) : Bool := month == 12 || (extended && month == 1)

/-- § 2-373: the council may remove a literacy center member for "Four consecutive
absences from regular meetings". Attendance, `true` for present. -/
def fourConsecutiveAbsences (attended : List Bool) : Bool := 4 ≤ maxRun (· == false) attended

example : fourConsecutiveAbsences [false, false, true, false, false, false, false] = true := by decide
example : fourConsecutiveAbsences [false, false, false, true, false, false, false] = false := by decide

/-- §§ 2-384(1), 2-395(1), 2-410(1): removal for "Three absences from regular
meetings ... during any 12-month period". Absence dates, earliest first. **A
choice:** a period runs from a date to the day before its anniversary. -/
def threeAbsencesIn12Months : List Day → Bool
  | a :: b :: c :: rest =>
    (decide (c < anniversary a 1) && decide (a ≤ b) && decide (b ≤ c)) ||
    threeAbsencesIn12Months (b :: c :: rest)
  | _ => false

example : threeAbsencesIn12Months [date 2025 1 10, date 2025 6 10, date 2026 1 9] = true := by decide
example : threeAbsencesIn12Months [date 2025 1 10, date 2025 6 10, date 2026 1 10] = false := by decide

/-- §§ 2-331, 2-351: members "shall serve without compensation, provided that any
member who is a city employee shall continue to receive regular compensation";
§§ 2-365, 2-386, 2-397, 2-410.2: members "shall abstain from voting upon matters in
which they have or may have a conflict of interest". -/
def keepsRegularPay (cityEmployee : Bool) : Bool := cityEmployee
def mayVote (conflict : Bool) : Bool := !conflict

/-- § 2-382(b): disabilities commission positions 1–9 are residents with
disabilities; 10–14 advocates who may live in the census statistical area.
Together § 2-381's fourteen. -/
theorem disabilities_positions_add_up : 9 + 5 = disabilities.members := rfl

/-- § 2-382(d): odd positions expire 26 July 2024 and every four years, even
positions 26 July 2022 and every four years: the two halves alternate every two
years. -/
theorem disabilities_terms_alternate (y : Nat) (h : 2024 ≤ y) (he : y % 2 = 0) :
    (expiresIn 2024 4 y != expiresIn 2022 4 y) = true := by
  have h1 : 2022 ≤ y := by omega
  rcases (show y % 4 = 0 ∨ y % 4 = 2 by omega) with h4 | h4
  · obtain ⟨a, b⟩ : (y - 2024) % 4 = 0 ∧ (y - 2022) % 4 = 2 := ⟨by omega, by omega⟩
    simp only [expiresIn, decide_eq_true h, decide_eq_true h1, a, b]; rfl
  · obtain ⟨a, b⟩ : (y - 2024) % 4 = 2 ∧ (y - 2022) % 4 = 0 := ⟨by omega, by omega⟩
    simp only [expiresIn, decide_eq_true h, decide_eq_true h1, a, b]; rfl

/-- § 2-393(b): music board odd positions expire 2 January 2025, even 2 January
2024, "every two years thereafter": one half each year. -/
theorem music_terms_alternate (y : Nat) (h : 2025 ≤ y) :
    (expiresIn 2025 2 y != expiresIn 2024 2 y) = true := by
  have h1 : 2024 ≤ y := by omega
  rcases (show y % 2 = 0 ∨ y % 2 = 1 by omega) with h2 | h2
  · obtain ⟨a, b⟩ : (y - 2025) % 2 = 1 ∧ (y - 2024) % 2 = 0 := ⟨by omega, by omega⟩
    simp only [expiresIn, decide_eq_true h, decide_eq_true h1, a, b]; rfl
  · obtain ⟨a, b⟩ : (y - 2025) % 2 = 0 ∧ (y - 2024) % 2 = 1 := ⟨by omega, by omega⟩
    simp only [expiresIn, decide_eq_true h, decide_eq_true h1, a, b]; rfl

/-- § 2-403(b): racing commission terms for even positions "commence on January 1
of each even-numbered year and end on December 31 of the following odd-numbered
year"; odd positions the reverse. The years a term starting in `start` covers. -/
def racingTermYears (position start : Nat) : Option (Nat × Nat) :=
  if position % 2 == start % 2 then some (start, start + 1) else none

example : racingTermYears 4 2026 = some (2026, 2027) ∧ racingTermYears 3 2026 = none := by decide

/-- § 2-403(h): § 2-316's residency rule "shall not be applicable to the
commission". -/
def racingResidencyApplies : Bool := false

/-- § 2-390(4): the Mayor's Office on Disabilities updates the ADA Transition
Plan "at least every three years", calendar years (§ 1-2): current through the
third anniversary of the last update (28 February after a 29 February update,
as `plusYears` counts). -/
def transitionPlanCurrent (updated today : Day) : Bool := decide (today ≤ plusYears updated 3)

/- The three years from 1 March 2027 take in 29 February 2028. -/
example : transitionPlanCurrent (date 2027 3 1) (date 2030 3 1) = true ∧
    transitionPlanCurrent (date 2027 3 1) (date 2030 3 2) = false ∧
    transitionPlanCurrent (date 2028 2 29) (date 2031 3 1) = false := by decide

/-- § 2-436: an advisory committee "of not less than five persons". -/
def advisoryCommitteeOk (size : Nat) : Bool := 5 ≤ size

/-! ## 5. Security: Art. XII -/

/-- The facts §§ 2-411–2-418 turn on. -/
structure SecurityFacts where
  /-- § 2-412: the place is under the airport's federal security system or the
  municipal courts' chapter 16 system -/
  excludedSystem : Bool
  /-- § 2-414: entered or attempted to enter a secure area "without fully complying" -/
  enteredWithoutComplying : Bool
  /-- § 2-416: counterfeited, imitated or altered (or attempted to) a city badge -/
  counterfeited : Bool
  /-- § 2-417: used or attempted to use an expired or deactivated badge to enter -/
  usedExpiredBadge : Bool
  /-- § 2-418(a): a holder let someone else use the badge -/
  lentBadge : Bool
  /-- § 2-418(b): used a badge issued to someone else -/
  usedOthersBadge : Bool
  deriving DecidableEq, Repr

/-- §§ 2-414, 2-416–2-418, with § 2-412's exclusion. -/
def securityViolation (f : SecurityFacts) : Bool :=
  !f.excludedSystem &&
  (f.enteredWithoutComplying || f.counterfeited || f.usedExpiredBadge || f.lentBadge ||
   f.usedOthersBadge)

/-- § 2-419: "fined an amount not less than $100.00, nor more than $500.00. Each
day that any such violation continues shall constitute and be punishable as a
separate offense." Over `days` days. -/
def securityFineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- § 2-419's daily maximum is § 1-6's and Local Government Code § 54.001(b)'s
$500. -/
theorem security_fine_within_limits (days : Nat) :
    (securityFineRange days).2 = generalMaxFine days ∧
    (securityFineRange days).1 ≤ (securityFineRange days).2 := by
  refine ⟨rfl, ?_⟩
  exact Nat.mul_le_mul_right days (by decide)

/-- And the daily $500 is within Local Government Code § 54.001(b). -/
example : withinStateCap .ordinary (dollars 500) = true := by decide

/-- § 2-415(d), (e): a person who fails to comply with weapons regulations may be
told to depart; one who "enters or remains on city premises after written notice
not to enter or verbal notice to depart" is subject to prosecution for criminal
trespass under Penal Code § 30.05. -/
def trespassExposure (noticeGiven remainedOrEntered : Bool) : Bool := noticeGiven && remainedOrEntered

/-! ## 6. Non-discrimination: Art. XIV -/

/-- § 2-451: the bases on which the city may not "distinguish, differentiate,
separate, or segregate". -/
inductive Basis where
  | race | color | nationalOrigin | maritalStatus | religion | age | gender
  | sexualOrientationGenderIdentity | disability | militaryService
  deriving DecidableEq, Repr

/-- §§ 2-451–2-454, 2-456: discrimination in employment, contracting or services
on a listed basis, "except as required by federal or state law or court order";
the article does not reach fringe benefits furnished through third-party
contracts or under state pension laws. -/
def discriminates (basis : Option Basis) (requiredByLaw fringeBenefit : Bool) : Bool :=
  basis.isSome && !requiredByLaw && !fringeBenefit

/-! ## 7. Surplus property and the climate action plan: Art. XVI -/

/-- What § 2-507(b) allows. -/
inductive Disposal where
  /-- (1) donate to a nonprofit or government, or destroy -/
  | donateOrDestroy
  /-- (2) informal bid, auction, negotiated sale or other lawful method, after a week's notice -/
  | informal
  /-- (3) a publicly advertised auction -/
  | publicAuction
  deriving DecidableEq, Repr

/-- § 2-507(b): (1) items worth "$25.00, or less" may be donated or destroyed "only
if ... the cost of maintaining the item in inventory and the probable cost of
attempting to sell the item exceed the market value"; (2) items not so disposed of
worth "$5,000.00 or less" by an informal method; (3) items worth "more than
$5,000.00 ... only at a publicly advertised auction", and if unsold, "as provided
in item (2)". Cents. -/
def disposals (value : Cents) (costsExceedValue unsoldAtAuction : Bool) : List Disposal :=
  (if value ≤ 25_00 && costsExceedValue then [.donateOrDestroy] else []) ++
  (if value ≤ 5_000_00 || unsoldAtAuction then [.informal] else []) ++
  (if 5_000_00 < value then [.publicAuction] else [])

/-- Every item has a lawful disposal. -/
theorem surplus_no_gap (v : Nat) (c u : Bool) : disposals v c u ≠ [] := by
  unfold disposals
  by_cases h : v ≤ 5_000_00
  · have : (v ≤ 5_000_00 || u) = true := by simp [h]
    simp [this]
  · have : 5_000_00 < v := by omega
    simp [this]

/-- § 2-507(b)(2): "at least one week's notice prior to such disposition". -/
def informalNoticeOk (daysNotice : Nat) : Bool := 7 ≤ daysNotice

/-- § 2-523(b)(2), (3): the climate action plan reduces emissions "to zero percent
of the 2014 baseline by the year 2050", and is updated "not later than five years
after the adoption of the most recent" plan. A year is a calendar year (§ 1-2). -/
def climatePlanCurrent (adopted today : Day) : Bool := decide (today ≤ plusYears adopted 5)

example : climatePlanCurrent (date 2020 4 22) (date 2025 4 22) = true ∧
    climatePlanCurrent (date 2020 4 22) (date 2025 12 1) = false := by decide

/-- The target, as a percentage of the 2014 baseline, in a year. -/
def climateTarget (year : Nat) : Option Nat := if year = 2050 then some 0 else none

/-! ### Questions for case law -/

namespace CaseLaw

def departmentSeal : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 2-86: does 'any department seal' mean a 'department logo' as \
    § 2-81 defines it, so that an unapproved use of a department logo outside § 2-85's \
    prohibited uses is an offense? (§ 2-85 uses are offenses through § 1-6 either way.)"
  assumed := "Both readings are modelled (`sealOffense` with `logoIsSeal`)."

def frozenFunds : OpenQuestion where
  sections := [(.BC, "3.506")]
  question := "Houston Code § 2-139(b): for a check drawn on an institution whose funds are \
    frozen after the attempt to pay, is the dishonored instrument fee never charged, or only \
    waived if the debt is paid within ten days of the mailed notice?"
  assumed := "Both readings are modelled (`feeFrozenFirst`, `feeFrozenSecond`)."

def lawPermittedSolicitation : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 2-23(a), (b): may a city employee solicit funds for a \
    non-exempt purpose that a law or ordinance permits, without the city council's prior \
    approval?"
  assumed := "No: (b) requires the council's approval first for any non-exempt solicitation \
    of funds."

def residencyAfterMove : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 2-316(a), (b): does a board member who moves out of the city \
    during a term keep the seat under any of subsection (a)'s exceptions?"
  assumed := "Yes under an ordinance exception or as a full-time city employee; no merely as a \
    member presently serving."

def registrationPeriodEnd : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 2-284(b), (d): is the second anniversary of registration or \
    renewal inside the two-year registration period?"
  assumed := "No: the period ends with the day before the anniversary."

theorem departmentSeal_settled : Settled departmentSeal := sorry
theorem frozenFunds_settled : Settled frozenFunds := sorry
theorem lawPermittedSolicitation_settled : Settled lawPermittedSolicitation := sorry
theorem residencyAfterMove_settled : Settled residencyAfterMove := sorry
theorem registrationPeriodEnd_settled : Settled registrationPeriodEnd := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch02Administration
