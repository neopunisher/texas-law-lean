import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Articles III and VIII: sexually oriented businesses

Written from the printed code (Supplement No. 92): Article III, §§ 28-121 to
28-136 (the enterprise permit, its location rules, signs and exterior,
revocation), and Article VIII, §§ 28-251 to 28-259 (permits for entertainers
and managers, and their conduct). Both articles are punished under Local
Government Code § 243.010(b), a Class A misdemeanor, each day a separate
offense (§§ 28-133, 28-259). §§ 28-122, 28-131(a), 28-253 and 28-258 state no
mental state, so § 1-6(b) requires knowledge (the `knew` facts).

What the text leaves open, each stated as a theorem:

* **§ 28-123(e) sets no deadline for the pending-application signs.** They
  "shall be erected not less than three days after the filing": read
  literally, a sign put up on day 3 or day 300 complies, and one put up on
  day 1 does not (`sign_deadline_literal`). The evident meaning, "not more
  than", is the other reading (`sign_deadline_intended`); recorded as
  `CaseLaw.notLessThanThreeDays`.
* **§ 28-125(i) cites "section 28-123(b)(4)" for the tract description**; the
  tract description is § 28-123(a)(4), and (b)(4) is a foreign corporation's
  certificate of authority (`tract_reference_is_a4`).
* **The 75 percent test can be tipped by one apartment complex.** Each
  "one-eighth acre ... or fraction thereof" of a multifamily tract counts as
  a residential tract; ten commercial tracts and one four-acre complex make
  32 of 42, over 75 percent (`one_complex_tips_the_circle`).
* **The primary sign's area and dimension limits each bind.** A 10 by 10
  foot face meets the height and length limits of § 28-130(b)(4) but not the
  75 square feet of (b)(3), and a 5 by 12 face the reverse
  (`primary_area_binds`); the secondary sign's 5 by 4 feet is exactly its 20
  square feet (`secondary_limits_agree`).
* **Article III's renewal clock does not leave the gap Article II's does**:
  a renewal filed 20 days ahead must be decided within 20 days, unless the
  applicant asks for more (`no_renewal_gap_in_III`).
* **§ 28-256(c)** presumes no permit unless displayed "as required under
  section (a) of this subsection"; read as § 28-256(a).

Not modelled: what is "primary business", "intended to provide sexual
stimulation", "materially false" (Bool inputs); the application's documents;
§ 1-10's disqualifying offenses (another chapter); hearing conduct; § 28-130(g),
signs of a commercial multi-unit center.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28SexuallyOriented

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The penalty statute, the state permit authority § 28-91 also names, and
the Penal Code sections § 28-127(a)(3) counts. -/
def cites : List (Code × String) :=
  [(.LG, "243.010"), (.LG, "243.002"), (.PE, "22.021"), (.PE, "22.011")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-121", "28-122", "28-123", "28-124", "28-125", "28-126", "28-127", "28-128",
   "28-129", "28-130", "28-131", "28-132", "28-133", "28-135", "28-136",
   "28-251", "28-253", "28-254", "28-255", "28-256", "28-257", "28-258", "28-259"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: §§ 28-121, 28-251 -/

/-- § 28-121 "Licensed day-care center": care for "more than 12 children under
14 years of age, where such children are not related by blood, marriage or
adoption to the owner or operator of the facility, for less than 24 hours a
day". `related` counts those of the children under 14 who are so related. -/
def dayCare (childrenUnder14 related hoursPerDay : Nat) (stateLicensed : Bool) : Bool :=
  stateLicensed && 12 < childrenUnder14 - related && hoursPerDay < 24

/-- Fifteen children, five of them the operator's relatives, count as ten. -/
example : dayCare 15 5 10 true = false ∧ dayCare 18 5 10 true = true := by decide

/-- § 28-121 "Multifamily tract": units for "three or more families". -/
def multifamily (units : Nat) : Bool := 3 ≤ units

/-- § 28-121 "Commercial multi-unit center": "three or more separate premises". -/
def multiUnitCenter (premises : Nat) : Bool := 3 ≤ premises

/-- § 28-121 "Enterprise" (article III): the primary-business test, with the
licensed-professional and apparel exclusions. Bool inputs. -/
def isEnterprise (primarilySexual licensedProfessional apparelRetailer : Bool) : Bool :=
  primarilySexual && !licensedProfessional && !apparelRetailer

/-- § 28-251 "Enterprise" (article VIII): the same, and the term "shall include
any premises for which a permit is required under either or both of articles II
and III of this chapter. However," it does not include the excluded
businesses. -/
def isEnterprise251 (primarilySexual articleIIOrIIIPermitRequired licensedProfessional
    apparelRetailer : Bool) : Bool :=
  isEnterprise (primarilySexual || articleIIOrIIIPermitRequired) licensedProfessional apparelRetailer

/-- An adult arcade needing an article II permit is an article VIII enterprise
though sexual material is not its primary business. -/
example : isEnterprise false false false = false ∧ isEnterprise251 false true false false = true ∧
    isEnterprise251 false true true false = false := by decide

/-! ## 2. Permit: §§ 28-122 to 28-128 -/

/-- § 28-122(a)–(c): a permit, posted at the principal entrance; unposted is
presumed absent. No mental state is stated and the offense is Class A, so
§ 1-6(b) asks that the actor "acted with knowledge with respect to the nature
of his conduct or to circumstances surrounding his conduct" (`knew`). -/
def operatingOffense (permit posted knew : Bool) : Bool := !(permit && posted) && knew

/-- A permit taken down without the operator's knowledge is no offense. -/
example : operatingOffense true false false = false ∧ operatingOffense true false true = true := by
  decide

/-- § 28-123(a)(6): a startup "more than ten days following" issuance needs an
explanation. -/
def startupExplanationNeeded (startupDays : Nat) : Bool := 10 < startupDays

/-- § 28-123(e): signs "at least 24 inches by 36 inches", letters "at least
one and one-half inches by two inches". Eighths of an inch for letters. -/
def pendingSignOk (wIn hIn letterW8 letterH8 : Nat) : Bool :=
  24 ≤ min wIn hIn && 36 ≤ max wIn hIn && 12 ≤ letterW8 && 16 ≤ letterH8

/-- § 28-123(e), literally: "erected not less than three days after the filing". -/
def signTimingLiteral (dayErected : Nat) : Bool := 3 ≤ dayErected

/-- § 28-123(e), as evidently intended: within three days. -/
def signTimingIntended (dayErected : Nat) : Bool := dayErected ≤ 3

/-- § 28-123(f): "two consecutive issues of a newspaper published in Houston,
Texas with a daily circulation of not less than 100,000 copies", in "10-point
boldface type", "within seven days after the application is filed".
`consecutiveIssues` counts issues in a row. -/
def publicationOk (publishedInHouston boldface : Bool)
    (circulation points daysAfterFiling consecutiveIssues : Nat) : Bool :=
  publishedInHouston && boldface && 100_000 ≤ circulation && 10 ≤ points &&
    daysAfterFiling ≤ 7 && 2 ≤ consecutiveIssues

/-- Not bold, not a Houston paper, or not consecutive: not published. -/
example : publicationOk true true 200_000 10 5 2 = true ∧
    publicationOk true false 200_000 10 5 2 = false ∧
    publicationOk false true 200_000 10 5 2 = false ∧
    publicationOk true true 200_000 10 5 1 = false := by decide

/-- § 28-123's own items, for § 28-125(i)'s reference. -/
inductive Item123 where
  /-- (a)(4) "The address, and legal description of the tract of land" -/
  | a4
  /-- (b)(4) a foreign corporation's certificate of authority -/
  | b4
  deriving DecidableEq, Repr

def item123Is : Item123 → String
  | .a4 => "tract description" | .b4 => "foreign corporation certificate"

/-- § 28-125(i): "the proposed enterprise tract description submitted ...
pursuant to section 28-123(b)(4)". -/
def tractRef125 : Item123 := .b4

/-- § 28-124: valid one year; renewal "at least 20 days prior to the expiration date". -/
def renewalTimely (daysBefore : Nat) : Bool := 20 ≤ daysBefore

/-- § 28-125(a), (d): decide "within 20 days of receipt"; the applicant may ask
for "not more than ten days" more. -/
def decisionDeadline (applicantExtensionDays : Nat) : Nat := 20 + min applicantExtensionDays 10

/-- § 28-125(b)(3): the circle's tracts. A multifamily tract counts as one
residential tract per "one-eighth acre of land or fraction thereof". Area in
square feet; an eighth acre is 5,445 square feet. -/
inductive Tract where
  | residential
  | multifamily (sqFt : Nat)
  | other
  deriving DecidableEq, Repr

/-- How many tracts one tract counts as. -/
def Tract.weight : Tract → Nat
  | .residential => 1
  | .multifamily a => (a + 5_444) / 5_445
  | .other => 1

def Tract.isRes : Tract → Bool
  | .other => false
  | _ => true

def residentialCount (ts : List Tract) : Nat := ((ts.filter Tract.isRes).map Tract.weight).sum
def totalCount (ts : List Tract) : Nat := (ts.map Tract.weight).sum

/-- "Seventy-five percent or more of the tracts within a circular area ... are
residential in character". An empty circle is not (the enterprise's own tract
is always in it). -/
def tooResidential (ts : List Tract) : Bool :=
  0 < totalCount ts && 3 * totalCount ts ≤ 4 * residentialCount ts

/-- § 28-126(a): a transfer application "by the tenth day next following" a
change of owner or operator, or the permit is invalid. -/
def transferTimely (days : Nat) : Bool := days ≤ 10

/-- § 28-125(b): the facts the director checks. Distances in feet. -/
structure SobApplication where
  /-- to the nearest school, church, public park or licensed day-care -/
  distToProtectedFt : Nat
  /-- to the nearest permitted enterprise -/
  distToEnterpriseFt : Nat
  /-- to the nearest permitted enterprise other than the applicant's own
  existing location (matters only when relocating under (h)) -/
  distToOtherEnterpriseFt : Nat
  circle : List Tract
  complete : Bool
  falseInfo : Bool
  exteriorAndSignsOk : Bool
  otherRequirementsOk : Bool
  daysSinceRevocation : Option Nat
  rightToPremises : Bool
  /-- relocating within 1,000 feet of its own permitted site, under (h) -/
  relocatingOwn : Bool
  /-- for a transfer application under § 28-126, the days from the change of
  owner or operator to its filing; `none` for an original or renewal -/
  transferFiledAfterDays : Option Nat := none

/-- § 28-126(a), (c): reviewed as a transfer. One filed late "shall require the
filing of an original permit application". -/
def SobApplication.isTransfer (a : SobApplication) : Bool :=
  match a.transferFiledAfterDays with
  | some d => transferTimely d
  | none => false

/-- § 28-125(b): grant unless one of nine conditions. (h) excuses only
"proximity to its own existing enterprise location", not other enterprises. For
a transfer, § 28-126(c): "items (1), (2), and (3) of subsection (b) shall not
apply" (§ 28-126(d)'s bar while revocation is pending falls under (7)).
**A choice:** "within 1,500 feet" and "within 1,000 feet" include the end. -/
def mustIssue (a : SobApplication) : Bool :=
  (a.isTransfer ||                                               -- § 28-126(c)
    (1_500 < a.distToProtectedFt &&                              -- (1)
      (1_000 < a.distToEnterpriseFt ||                           -- (2)
        (a.relocatingOwn && 1_000 < a.distToOtherEnterpriseFt)) && -- (h): only its own site excused
      !tooResidential a.circle)) &&                              -- (3)
  a.complete && !a.falseInfo &&                                 -- (4), (5)
  a.exteriorAndSignsOk && a.otherRequirementsOk &&              -- (6), (7)
  (match a.daysSinceRevocation with                             -- (8)
   | some d => 180 < d
   | none => true) &&
  a.rightToPremises                                             -- (9)

/-- § 28-125(d), (e): appeal "within 20 days after he is given notice";
hearing "within 20 days after receipt" of the request; decision "within five
days after the conclusion of the hearing"; a panel "not to exceed ten". -/
def appealTimely (days : Nat) : Bool := days ≤ 20
def hearingTimely (days : Nat) : Bool := days ≤ 20
def decisionAfterHearingTimely (days : Nat) : Bool := days ≤ 5
def panelOk (members : Nat) : Bool := members ≤ 10

/-- § 28-125(h): a relocation "must be completed within 180 days". -/
def relocationTimely (days : Nat) : Bool := days ≤ 180

/-- § 28-127(a): grounds to request revocation. -/
structure RevocationFacts where
  knowinglyAdmittedMinor : Bool
  exteriorOrSignsBad : Bool
  /-- days of qualifying offenses on the premises -/
  violationDays : List Day
  /-- (i)–(iii): knowledge, no reasonable effort, or should have known -/
  culpableManagement : Bool
  falseInfo : Bool
  consecutiveDaysClosed : Nat
  closedBeyondControlDiligent : Bool
  lateTransfer : Bool
  erroneouslyIssued : Bool

/-- "Three or more cumulative violations ... in a consecutive period of 12
months", by the days of the violations. § 1-2: a "month" is a calendar month,
so the 12 months from 1 March 2027 take in 29 February 2028. **A choice:** the
period starts on any violation and runs up to the same date 12 months later; it
need not begin on the first of a month. -/
def threeInTwelveMonths (days : List Day) : Bool :=
  days.any fun s => 3 ≤ (days.filter fun d => s.n ≤ d.n && d.n < (plusMonths s 12).n).length

def revocationGrounds (r : RevocationFacts) : Bool :=
  r.knowinglyAdmittedMinor || r.exteriorOrSignsBad ||
  (threeInTwelveMonths r.violationDays && r.culpableManagement) ||
  r.falseInfo ||
  (30 ≤ r.consecutiveDaysClosed && !r.closedBeyondControlDiligent) ||
  r.lateTransfer || r.erroneouslyIssued

/-- § 28-127(d): a hearing "not less than 20 days after the notice"; a
suspension "not to exceed two months", unavailable on grounds (6) or (7).
§ 1-2: a "month" is a calendar month. `start` is the first day the permit is
suspended, `resumes` the first day it runs again. -/
def revocationHearingTimely (days : Nat) : Bool := 20 ≤ days

def suspensionAllowed (r : RevocationFacts) (start resumes : Day) : Bool :=
  resumes.n ≤ (plusMonths start 2).n && !r.lateTransfer && !r.erroneouslyIssued

/-- § 28-129(c): a single achromatic color, unless in a multi-unit center
painted alike or in its architectural pattern. (d): nothing "shall be
construed to require the painting of an otherwise unpainted exterior portion".
`colors` counts the colors painted on and `achromatic` describes them;
unpainted portions are not counted. -/
def exteriorColorOk (colors : Nat) (achromatic inCenter matchesCenter : Bool) : Bool :=
  colors == 0 || (colors == 1 && achromatic) || (inCenter && matchesCenter)

/-- An unpainted exterior need not be painted. -/
example : exteriorColorOk 0 false false false = true ∧ exteriorColorOk 1 false false false = false ∧
    exteriorColorOk 1 true false false = true ∧ exteriorColorOk 2 true false false = false := by
  decide

/-- § 28-130(c): what a sign says. -/
inductive SignWords where
  /-- (c)(1) "The name of the enterprise" -/
  | enterpriseName
  /-- (c)(2) a.–h., "Adult bookstore." to "Adult modeling studio." -/
  | listedPhrase
  /-- (c)(3) "Movie Titles Posted on Premises." -/
  | movieTitlesPosted
  | otherWords
  deriving DecidableEq, Repr

/-- § 28-130(b)–(f): a sign face, in feet. The defaults are a face with no
words or pictures, on a wall. -/
structure Face where
  heightFt : Nat
  lengthFt : Nat
  flashing : Bool
  flatRect : Bool
  words : List SignWords := []
  /-- "photographs, silhouettes, drawings or pictorial representations" -/
  pictorial : Bool := false
  /-- (d): each letter "of a solid color", all of "the same print-type, size
  and color" -/
  uniformLetters : Bool := true
  /-- (d): a background "of a uniform and solid color" -/
  solidBackground : Bool := true
  /-- the sign is an adult movie theatre's -/
  movieTheatre : Bool := false
  /-- (e)(4): "affixed or attached to any wall or door of the enterprise" -/
  onWallOrDoor : Bool := true

def Face.area (f : Face) : Nat := f.heightFt * f.lengthFt

/-- § 28-130(c), (d), which (f) applies to secondary signs too: no pictures,
only the name and the listed phrases, uniform lettering and background.
**A choice:** (f) carries (c)(3), written of "Primary signs for adult movie
theatres", to their secondary signs. -/
def Face.contentOk (f : Face) : Bool :=
  !f.pictorial &&
    (f.words.all fun w => w == .enterpriseName || w == .listedPhrase ||
      (w == .movieTitlesPosted && f.movieTheatre)) &&
    f.uniformLetters && f.solidBackground

/-- § 28-130(b): "no more than two display surfaces", each "Not exceed 75
square feet in area" and "Not exceed ten feet in height or ten feet in length". -/
def primaryOk (faces : List Face) : Bool :=
  faces.length ≤ 2 &&
    faces.all fun f => !f.flashing && f.flatRect && f.area ≤ 75 && f.heightFt ≤ 10 &&
      f.lengthFt ≤ 10 && f.contentOk

/-- § 28-130(e), (f): "only one display surface", "Not exceed 20 square feet",
"five feet in height and four feet in width", "affixed or attached to any wall
or door", and (b)(1), (c) and (d). -/
def secondaryOk (faces : List Face) : Bool :=
  faces.length == 1 &&
    faces.all fun f => !f.flashing && f.flatRect && f.area ≤ 20 && f.heightFt ≤ 5 &&
      f.lengthFt ≤ 4 && f.contentOk && f.onWallOrDoor

/-- A silhouette spoils either sign; a pole-mounted secondary sign is not
allowed; "Movie Titles Posted on Premises." is for movie theatres. -/
example :
    let p : Face := { heightFt := 7, lengthFt := 10, flashing := false, flatRect := true }
    let s : Face := { heightFt := 5, lengthFt := 4, flashing := false, flatRect := true }
    let titles : Face := { p with words := [.movieTitlesPosted] }
    primaryOk [p] = true ∧ primaryOk [{ p with pictorial := true }] = false ∧
      secondaryOk [{ s with words := [.enterpriseName, .listedPhrase] }] = true ∧
      secondaryOk [{ s with pictorial := true }] = false ∧
      secondaryOk [{ s with onWallOrDoor := false }] = false ∧
      primaryOk [titles] = false ∧ primaryOk [{ titles with movieTheatre := true }] = true := by
  decide

/-- § 28-130(a): "one primary sign and one secondary sign". -/
def signCountOk (primaries secondaries : Nat) : Bool := primaries ≤ 1 && secondaries ≤ 1

example : signCountOk 1 1 = true ∧ signCountOk 2 0 = false ∧ signCountOk 0 2 = false := by decide

/-- § 28-131: no one "younger than 18 years of age" on the premises while
open; the attendant is presumed to know unless shown a driver's license or DPS
certificate. § 1-6(b): the offense needs knowledge (`knew`). -/
def minorOnPremises (age : Nat) (open_ knew : Bool) : Bool := open_ && age < 18 && knew

/-- § 28-131(b): "It shall be presumed that an attendant knew a person was
under the age of 18 unless such attendant asked for and was furnished" a
driver's license or DPS identification certificate. `furnishedAdultId`: asked
for, furnished, and showing 18 or older. A presumption only; evidence may
rebut it. -/
def attendantPresumedToKnow (furnishedAdultId : Bool) : Bool := !furnishedAdultId

/-- An attendant who never asked is presumed to know. -/
example : minorOnPremises 17 true (attendantPresumedToKnow false) = true ∧
    attendantPresumedToKnow true = false := by decide

/-- § 28-135(c): a suspension or revocation is not enforced "until the 20th day
following such notice", or the 60th if suit is filed within 20 days. -/
def enforceableFrom (suedWithinTwenty : Bool) : Nat := if suedWithinTwenty then 60 else 20

/-- § 28-136(d): "not less than one (1.0) footcandle". Tenths. -/
def lightingOk (tenths : Nat) : Bool := 10 ≤ tenths

/-- §§ 28-133, 28-259: Class A, per day. -/
def penaltyGrade : Grade := .classA
def maxFineForDays (days : Nat) : Cents := perDay (dollars (maxFine penaltyGrade)) days

/-! ## 3. Entertainers and managers: §§ 28-253 to 28-258 -/

/-- § 28-254(c): issue "within ten days from the date of filing", unless a
§ 1-10 disqualification; (e) a hearing "within ten days" of a request; (f) a
temporary permit, "upon written request", if either is late; (h) "at least 18
years old". -/
def workerPermitDue (age : Nat) (disqualified : Bool) : Bool := 18 ≤ age && !disqualified
def workerTemporaryDue (daysToDecide daysToHearing : Nat) (writtenRequest : Bool) : Bool :=
  (10 < daysToDecide || 10 < daysToHearing) && writtenRequest

/-- Late, but not asked for in writing: no temporary permit. -/
example : workerTemporaryDue 12 0 false = false ∧ workerTemporaryDue 12 0 true = true := by decide

/-- § 28-255: "valid for two years from the date of its issuance" (§ 1-2:
calendar years, so a span with a 29 February is 731 days); a new address
reported "within ten days". **A choice:** the permit has run out on the second
anniversary, as § 28-124 says of the enterprise permit. -/
def workerPermitValid (issued day : Day) : Bool :=
  issued.n ≤ day.n && day.n < (plusYears issued 2).n

/-- Issued 1 January 2027, it is good on 31 December 2028, the 730th day after. -/
example : workerPermitValid (date 2027 1 1) (date 2028 12 31) = true ∧
    workerPermitValid (date 2027 1 1) (date 2029 1 1) = false ∧
    workerPermitValid (date 2027 1 1) (date 2026 12 31) = false := by decide

def addressNoticeTimely (days : Nat) : Bool := days ≤ 10

/-- § 28-257: a revocation decree takes effect "on the 30th day following the mailing". -/
def revocationEffectiveDay : Nat := 30

/-- § 28-258(a), (b): "while engaging in entertainment or while exposing any
specified anatomical areas or engaging in any specified sexual activities"
(`performing`), an entertainer may not touch a customer or the customer's
clothing, nor approach "closer than three feet". Inches. § 1-6(b): `knew`. -/
def entertainerOffense (performing touches : Bool) (inchesToCustomer : Nat) (knew : Bool) : Bool :=
  performing && (touches || inchesToCustomer < 36) && knew

/-- § 28-258(c): no "employee" may so entertain or expose "in the presence of a
customer in any separate area within an enterprise to which entry or access is
blocked or obscured by any door, curtain or other barrier". § 1-6(b): `knew`. -/
def closedAreaOffense (performing customerPresent inClosedArea knew : Bool) : Bool :=
  performing && customerPresent && inClosedArea && knew

/-- § 28-253, § 28-256(c): acting without a displayed permit. § 1-6(b): `knew`. -/
def workerPermitOffense (actsAsEntertainerOrManager permitDisplayed knew : Bool) : Bool :=
  actsAsEntertainerOrManager && !permitDisplayed && knew

/-! ## 4. Statements and proofs -/

/-- Read literally, § 28-123(e) is met by a sign on day 300 and not by one on day 1. -/
theorem sign_deadline_literal :
    signTimingLiteral 300 = true ∧ signTimingLiteral 1 = false := by decide

/-- The two readings share only day 3. -/
theorem sign_deadline_intended (d : Nat) :
    (signTimingLiteral d = true ∧ signTimingIntended d = true) ↔ d = 3 := by
  simp [signTimingLiteral, signTimingIntended]; omega

theorem tract_reference_is_a4 :
    item123Is tractRef125 = "foreign corporation certificate" ∧ tractRef125 ≠ .a4 := by decide

/-- Ten commercial tracts and one four-acre (174,240 sq ft) complex: 32 of 42
count as residential, past 75 percent. -/
theorem one_complex_tips_the_circle :
    let ts := List.replicate 10 Tract.other ++ [Tract.multifamily 174_240]
    residentialCount ts = 32 ∧ totalCount ts = 42 ∧ tooResidential ts = true := by decide

/-- A tract a square foot over an eighth acre counts as two. -/
example : (Tract.multifamily 5_445).weight = 1 ∧ (Tract.multifamily 5_446).weight = 2 := by decide

/-- Exactly 75 percent is "75 percent or more". -/
example : tooResidential [.residential, .residential, .residential, .other] = true ∧
    tooResidential [.residential, .residential, .other, .other] = false := by decide

/-- A 10 by 10 face meets the dimension limits but not the area limit. -/
theorem primary_area_binds :
    let f : Face := { heightFt := 10, lengthFt := 10, flashing := false, flatRect := true }
    f.heightFt ≤ 10 ∧ f.lengthFt ≤ 10 ∧ primaryOk [f] = false ∧
      primaryOk [{ f with heightFt := 7 }] = true := by
  decide

/-- A 5 by 12 face is within 75 square feet but too long. -/
example :
    let f : Face := { heightFt := 5, lengthFt := 12, flashing := false, flatRect := true }
    f.area = 60 ∧ primaryOk [f] = false := by decide

/-- The secondary sign's dimension limits already imply its area limit. -/
theorem secondary_limits_agree (h l : Nat) (hh : h ≤ 5) (hl : l ≤ 4) : h * l ≤ 20 :=
  Nat.mul_le_mul hh hl

/-- A renewal filed 20 days ahead is decided by expiry unless the applicant
asks for more time (§§ 28-124, 28-125(a)). -/
theorem no_renewal_gap_in_III (filedBefore : Nat) (h : renewalTimely filedBefore = true) :
    decisionDeadline 0 ≤ filedBefore := by
  simp [renewalTimely, decisionDeadline] at *; omega

/-- § 28-125(b)(1), (2): 1,500 feet from a school is too close; 1,501 is not;
1,000 feet from another enterprise is too close. -/
theorem distance_boundaries :
    let base : SobApplication := ⟨1_501, 1_001, 1_001, [], true, false, true, true, none, true, false, none⟩
    mustIssue base = true ∧
    mustIssue { base with distToProtectedFt := 1_500 } = false ∧
    mustIssue { base with distToEnterpriseFt := 1_000 } = false ∧
    mustIssue { base with distToEnterpriseFt := 10, relocatingOwn := true } = true ∧
    mustIssue { base with distToEnterpriseFt := 10, distToOtherEnterpriseFt := 900, relocatingOwn := true } = false := by
      decide

/-- § 28-126(c): a timely transfer is not refused for distance or the circle,
though it is for an incomplete application; a late one is tested as an original. -/
example :
    let t : SobApplication :=
      ⟨1_000, 10, 10, [.residential], true, false, true, true, none, true, false, some 10⟩
    mustIssue t = true ∧ mustIssue { t with complete := false } = false ∧
      mustIssue { t with transferFiledAfterDays := some 11 } = false := by decide

/-- § 28-127(a)(3): with a first offense on 1 March 2027, a third on 29
February 2028 is within 12 months, though 365 days on; on 1 March 2028 it is
not. -/
theorem three_in_twelve_boundary :
    threeInTwelveMonths [date 2027 3 1, date 2027 6 1, date 2028 2 29] = true ∧
      threeInTwelveMonths [date 2027 3 1, date 2027 6 1, date 2028 3 1] = false := by decide

/-- § 28-127(d): no suspension in lieu of revocation for a late transfer. -/
example : suspensionAllowed ⟨false, false, [], false, false, 0, false, true, false⟩
    (date 2027 3 1) (date 2027 3 31) = false := by decide

/-- Two calendar months from 1 February 2027 end on 1 April, 59 days on; from
1 July, 62 days on. -/
example :
    let r : RevocationFacts := ⟨true, false, [], false, false, 0, false, false, false⟩
    suspensionAllowed r (date 2027 2 1) (date 2027 4 1) = true ∧
      suspensionAllowed r (date 2027 2 1) (date 2027 4 4) = false ∧
      suspensionAllowed r (date 2027 7 1) (date 2027 9 1) = true := by decide

/-- § 28-135(c): enforcement waits 20 days, or 60 if suit is filed in time. -/
example : enforceableFrom false = 20 ∧ enforceableFrom true = 60 := by decide

/-- § 28-258(b): while performing, 36 inches is lawful and 35 is not. Shaking a
hand off duty, or being alone in a curtained room, is no offense. -/
example : entertainerOffense true false 36 true = false ∧ entertainerOffense true false 35 true = true ∧
    entertainerOffense false true 0 true = false ∧ closedAreaOffense true false true true = false ∧
    closedAreaOffense true true true true = true := by decide

/-- § 1-6(b) applies: the Class A fine is over $500. -/
example : knowledgeRequired (maxFineForDays 1) false = true := by decide

/-- An enterprise open a week without a permit: up to $28,000. -/
example : maxFineForDays 7 = dollars 28_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def notLessThanThreeDays : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-123(e): do signs 'erected not less than three days after \
    the filing' have to go up within three days, or no earlier than the third day?"
  assumed := "Both readings are modelled (`signTimingLiteral`, `signTimingIntended`); the \
    file takes neither as the law."

def twelveMonths : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-127(a)(3): does 'a consecutive period of 12 months' run \
    from any violation, or only over 12 whole calendar months?"
  assumed := "From any violation (`threeInTwelveMonths`)."

def secondAnniversary : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-255(a): is a permit 'valid for two years from the date of its \
    issuance' still valid on the second anniversary?"
  assumed := "No (`workerPermitValid`)."

def movieTitlesOnSecondary : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-130(c)(3), (f): may an adult movie theatre's secondary sign \
    carry 'Movie Titles Posted on Premises.'?"
  assumed := "Yes (`Face.contentOk`)."

theorem secondAnniversary_settled : Settled secondAnniversary := sorry
theorem movieTitlesOnSecondary_settled : Settled movieTitlesOnSecondary := sorry
theorem notLessThanThreeDays_settled : Settled notLessThanThreeDays := sorry
theorem twelveMonths_settled : Settled twelveMonths := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28SexuallyOriented
