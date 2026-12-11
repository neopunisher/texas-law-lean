import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 5: amusements

Written from the printed code (Supplement No. 92; Chapter 5 as amended through
Ord. No. 2025-619), in three passes:

1. **Types** – a clock minute, an attendee of a dance hall, a dance hall and
   its class, a shooting gallery's construction, a skeet club's layout, a game
   room and its windows.
2. **The text, article by article** – Art. I bungee jumping (§§ 5-1 to 5-3);
   Art. II carnival permits (§§ 5-16, 5-26 to 5-30); Art. III dance halls: the
   classes, minors in Class A halls, the teenage dance hall rules (hours, the
   age lines of 17, 15 and 20, the 12-hour readmission rule, two security
   officers for each 100 persons), the exemptions, the license, its four kinds
   of fee, its one-year term and the 30-to-10-day renewal window, the grounds
   and the one-year wait of § 5-84, and the penalty (§§ 5-46 to 5-85); Art. IV
   golf and archery hours (§§ 5-101, 5-102); Art. V skeet clubs and shooting
   galleries: the construction specifications of § 5-118, the calibre rules,
   the special permit, the 300-yard rule and its two exceptions, the prorated
   license fee, the December 31 expiry and the ten-day appeal (§§ 5-116 to
   5-148); Art. VI game rooms: the amusement redemption machine's prize cap,
   the six-machine game room, the license and its 60-day renewal, the ten-day
   hearing request, the sign, the windows, and the per-day penalty
   (§§ 5-161 to 5-190).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 5-51(b) reaches every dance hall.** § 5-51 is headed "Minors in Class A
  halls" and its subsection (a) names Class A halls, but (b) makes it unlawful
  for "the licensee or operator of a dance hall" to let a minor (under 18) stay
  between 8 p.m. and 8 a.m. unaccompanied. Read literally, (b) governs a
  teenage (Class B) hall too, and then § 5-56(c)'s own age lines, 17 on school
  nights and 15 otherwise, never bar anyone (b) does not already bar
  (`literal_51b_swallows_56c`), and a 17-year-old whom § 5-56(c) lets stay
  after 8 p.m. is one the operator may not admit (`seventeen_year_old_conflict`).
  Read by its heading, (b) is confined to Class A and § 5-56(c) governs Class B.
  § 5-56(a), "In addition to the other provisions of this article", favors the
  literal reading, which leaves § 5-56(c) with nothing to do. Both readings are
  modelled.
* **"Two security officers for each 100 persons"** (§ 5-56(g)) read per whole
  hundred requires none for 99 patrons and two for 199; read per hundred or part,
  two and four (`security_readings_differ`).
* **The 12-hour readmission rule** (§ 5-56(f)) never matters on an ordinary
  day, since the hall may open only from noon to midnight; on December 31,
  when it may run to 1 a.m., a patron admitted at 12:30 p.m. could be readmitted
  at 12:30 a.m. under the 12-hour clause but not under "shall not be granted
  readmission privileges under any circumstances" (`new_year_readmission`).
  Read as barring in-and-out privileges within one admission, the second clause
  agrees with the first, and the conflict is confined to that hour.
* **"Other than 22 calibre"** (§ 5-120(a)) bars a .17 calibre rifle as well as
  a larger one, although the special permit (§ 5-121) speaks only of calibres
  "larger" than .22 (`smaller_rifle_barred`).
* **"No shot larger than No. 7 1/2"** (§ 5-124). Shot numbers run backwards:
  No. 11 shot is smaller than No. 7 1/2. Read by pellet size throughout, the two
  shot clauses fit (`size_reading_fits_tethered`). Read by the number throughout,
  they do not conflict, but the tethered exception's "No. 11 shot or smaller"
  adds nothing (`consistent_number_reading_vacuous`) and large shot is allowed.
  Only a mixed reading, the first clause by number and the exception by size,
  leaves the exception unusable (`number_reading_kills_tethered`). The size
  reading is the natural one.
* **The tethered exception leaves houses out.** It lifts the distance
  requirement for "streets, alleys, public grounds or business district" but not
  for a house, so a tethered club still needs 300 yards from any house, unless
  the 125-yard downrange rule replaces the whole sentence
  (`tethered_house_readings_differ`).
* **§ 5-148(b) points at nothing.** Skeet and gallery revocations follow
  "subsections (b) through (h) of section 5-85"; § 5-85 is the dance hall
  penalty and has no subsections, and even § 5-84, the dance hall revocation
  section, ends at (e) (`revocation_reference_broken`, checked against the
  parsed Code by `#guard`).
* **§ 5-175(a) and § 5-171.** § 5-175(a) addresses "any building, facility, or
  other place that contains five or fewer random generator machines", which
  includes a place with none (where (b) expressly exempts game rooms without
  such machines and (a) does not), and a place with fewer than six amusement
  redemption machines, which is no game room. But § 5-171 says Division 2
  applies only "to game rooms with only a city license", so (a) reaches only
  game rooms holding five or fewer of these machines, not the smaller places
  its words describe (`window_rule_outside_division`, `five_or_fewer_includes_zero`).
* **§ 5-188 counts days for a license "required by this division"**, but its
  Division 3 requires no license; the license is required by § 5-162, in
  Division 1 (`penalty_reference_misplaced`). Read as "this article".
* **§ 5-164 gives ten days to contest "the denial"**; it also covers revocation
  and suspension, for which it states no deadline (`hearing_deadline_only_for_denial`).
* **One year, or the calendar year.** §§ 5-163(f) and 5-187 make a game room
  license run one year from issuance, but § 5-163(f) renews it "for the
  following calendar year" (`renewal_year_mismatch` records the two dates).

Choices, each marked "**A choice:**" where made: "between" includes both ends;
"after" excludes its own instant; time is counted in minutes since midnight;
"daylight" is a parameter (sunrise for the day), not a fixed hour.

Not modelled: whether conduct is illegal (§ 5-52), whether a room is a
"sleeping room" (§ 5-53), what is "convenient" (§ 5-54) or "fraternizing"
(§ 5-55), whether a facility will cause a "noise disturbance" (§ 5-121(d)) or
"adequate safety is assured" (§ 5-124), each a Bool input; the Construction
Code and Fire Code (§§ 5-30, 5-48, 5-73, 5-174); the Harris County regulations
(§ 5-165); the fee amounts, which are in the city fee schedule; the § 1-9
hearing procedure. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch05Amusements

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 5-46 adopts the Occupations Code definition of "security officer" used by
§ 5-56(g); Local Government Code § 54.001 is the authority to enforce the
chapter's penalties. -/
def cites : List (Code × String) := [(.OC, "1702.002"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["5-1", "5-2", "5-3", "5-16", "5-26", "5-27", "5-28", "5-29", "5-30",
   "5-46", "5-47", "5-48", "5-49", "5-51", "5-52", "5-53", "5-54", "5-55", "5-56",
   "5-57", "5-58", "5-59", "5-71", "5-72", "5-73", "5-76", "5-77", "5-78", "5-79",
   "5-80", "5-81", "5-83", "5-84", "5-85",
   "5-101", "5-102",
   "5-116", "5-117", "5-118", "5-119", "5-120", "5-121", "5-122", "5-123", "5-124",
   "5-125", "5-136", "5-137", "5-138", "5-139", "5-140", "5-141", "5-142", "5-143",
   "5-144", "5-145", "5-147", "5-148",
   "5-161", "5-162", "5-163", "5-164", "5-165", "5-171", "5-172", "5-173", "5-174",
   "5-175", "5-176", "5-177", "5-178", "5-186", "5-187", "5-188", "5-189"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/- Clock times are minutes since midnight (`Common.hm`: `hm 20 0` is 8:00 p.m.);
a day has `Common.minutesPerDay` of them. -/

/-! ## 2. The text -/

/-! ### Article I: bungee cord jumping (§§ 5-1 to 5-3) -/

/-- § 5-1: "Bungee cord jumping" and "reverse bungee cord jumping" both end "at a
point above the ground surface" with the person bouncing on a cord; an
"enterprise" is any establishment that "provides the services or facilities"
for either "or the demonstration or exhibition thereof". -/
structure BungeeFacts where
  /-- attached to a cord that stops or lengthens the fall, bouncing, to stop above the ground -/
  bungeeJump : Bool
  /-- launched upward from a fixed position on a cord, bouncing -/
  reverseJump : Bool
  /-- owns, operates or conducts an enterprise -/
  runsEnterprise : Bool
  deriving DecidableEq, Repr

/-- § 5-2: "It shall be unlawful for any person to engage in bungee cord jumping
or reverse bungee cord jumping in any form whatsoever, or for any person to
own, operate or conduct any enterprise." No exception is stated. -/
def bungeeOffense (f : BungeeFacts) : Bool :=
  f.bungeeJump || f.reverseJump || f.runsEnterprise

/-- § 5-3: "fined an amount not less than $200.00, nor more than $500.00 ...
Each day that any such violation continues shall constitute and be punishable as
a separate offense." The (least, greatest) fine for `days` days. -/
def bungeeFineRange (days : Nat) : Cents × Cents := (perDay (dollars 200) days, perDay (dollars 500) days)

/-! ### Article II: carnivals (§§ 5-16 to 5-30) -/

/-- § 5-16(2): "Carnival shall mean any traveling enterprise which offers the use
of one or more amusement rides." -/
def isCarnival (traveling : Bool) (rides : Nat) : Bool := traveling && 1 ≤ rides

/-- A carnival permit as § 5-29 limits it: "valid only for the location and dates
specified on the permit". Days are numbered. -/
structure CarnivalPermit where
  site : Nat
  firstDay : Nat
  lastDay : Nat
  deriving DecidableEq, Repr

/-- § 5-29: does the permit cover operation at this site on this day?
**A choice:** the dates specified run from the first to the last day of
operation (§ 5-27(8)), both included. -/
def CarnivalPermit.covers (p : CarnivalPermit) (site day : Nat) : Bool :=
  p.site == site && decide (p.firstDay ≤ day ∧ day ≤ p.lastDay)

/-- § 5-26: "No person shall permit a carnival to be placed on property under his
control or place or operate any carnival on any property within the city unless
a permit has been issued." -/
def carnivalOffense (isCarn : Bool) (permit : Option CarnivalPermit) (site day : Nat) : Bool :=
  isCarn && match permit with
    | none => true
    | some p => !p.covers site day

/-- § 5-27: the nine items of a carnival application. -/
def carnivalApplicationItems : Nat := 9

/-- § 5-28: the director "shall issue a permit" on the filing of an application
and payment of the fee: issuance is not discretionary; § 5-30: the permit does
not excuse any other permit, license or inspection. -/
def carnivalPermitIssues (applicationFiled feePaid : Bool) : Bool := applicationFiled && feePaid

/-! ### Article III: dance halls (§§ 5-46 to 5-85) -/

/-- § 5-46 "Minor means a person under 18 years of age" (whose disabilities have
not been removed). -/
def minorAge : Nat := 18

/-- § 5-46 "Teenage dance hall": a public dance conducted "exclusively for
persons under the legal age established by state law for purchase and
consumption of alcoholic beverages", which is 21. -/
def legalDrinkingAge : Nat := 21

/-- § 5-47: Class A (nightclubs and every hall not otherwise classified), Class B
(teenage dance halls). -/
inductive HallClass where
  | classA | classB
  deriving DecidableEq, Repr

/-- § 5-46 "Nightclub": open to the public, (1) food or alcohol served or
consumed, and (2) a designated area for dancing or dancing permitted. -/
def isNightclub (openToPublic foodOrAlcohol dancing : Bool) : Bool :=
  openToPublic && foodOrAlcohol && dancing

/-- § 5-47: a teenage dance hall is Class B, every other hall Class A. -/
def classify (teenage : Bool) : HallClass := if teenage then .classB else .classA

/-- § 5-49: "a two-inch band of highly visible paint or tape" around an elevated
dance floor; width in inches. -/
def floorMarkingOk (elevated : Bool) (bandInches : Nat) : Bool := !elevated || 2 ≤ bandInches

/-- A person present in a dance hall. `accompanied`: by a parent, spouse or
legally appointed guardian (§ 5-51); by a parent or legal guardian (§ 5-56(c)). -/
structure Attendee where
  age : Nat
  accompanied : Bool
  /-- is a parent or legal guardian accompanying a minor (§ 5-56(d)) -/
  accompanyingMinor : Bool := false
  deriving DecidableEq, Repr

/-- § 5-51: "between the hours of 8:00 p.m. and 8:00 a.m." **A choice:** both
ends included. -/
def lateWindow (m : Nat) : Bool := inWindow (hm 20 0) (hm 8 0) m

/-- § 5-51(a): a minor commits an offense by being in a Class A hall in the
window unaccompanied. -/
def minorOffense51a (c : HallClass) (a : Attendee) (m : Nat) : Bool :=
  c == .classA && decide (a.age < minorAge) && !a.accompanied && lateWindow m

/-- § 5-51(b), read as written: "the licensee or operator of a dance hall" may not
let a minor be present in the window unaccompanied. Any class. -/
def operatorOffense51bLiteral (_c : HallClass) (a : Attendee) (m : Nat) : Bool :=
  decide (a.age < minorAge) && !a.accompanied && lateWindow m

/-- § 5-51(b), read by its heading "Minors in Class A halls": Class A only. -/
def operatorOffense51bHeading (c : HallClass) (a : Attendee) (m : Nat) : Bool :=
  c == .classA && operatorOffense51bLiteral c a m

/-- § 5-56(b): teenage dance halls "shall not operate between the hours of 12:00
midnight and 12:00 noon; provided, however, on the thirty-first day of December
... may operate until 1:00 a.m. on the first day of January". `jan1`: the minute
is on January 1. **A choice:** midnight and noon both closed on an ordinary day;
on January 1 the hall runs on through midnight, and 1:00 a.m. is open. -/
def teenHallMayOperate (jan1 : Bool) (m : Nat) : Bool :=
  decide (hm 12 0 < m) || (jan1 && decide (m ≤ hm 1 0))

/-- § 5-56(c): the night precedes a regular school day, or a school holiday or
vacation day. -/
inductive NightKind where
  | schoolNight | holidayNight
  deriving DecidableEq, Repr

/-- § 5-56(c): the age below which a person may not remain after 8:00 p.m.
unaccompanied: "under 17" before a school day, "under 15" otherwise. -/
def teenCutoffAge : NightKind → Nat
  | .schoolNight => 17
  | .holidayNight => 15

/-- § 5-56(c): "no person under 17 [15] years of age shall be permitted to remain
in a teenage dance hall after 8:00 p.m. unless accompanied". "After" excludes
8:00 p.m.; it runs to closing, which is midnight, or 1:00 a.m. on January 1
(§ 5-56(b)), so the minutes up to 1:00 a.m. are "after 8:00 p.m." too. -/
def teenCurfew56c (k : NightKind) (a : Attendee) (m : Nat) : Bool :=
  decide (a.age < teenCutoffAge k) && !a.accompanied && decide (hm 20 0 < m ∨ m ≤ hm 1 0)

/-- § 5-56(d): "All persons over 20 years of age shall be refused admission ...
unless they are a parent or legal guardian accompanying a minor". -/
def mustRefuseOver20 (a : Attendee) : Bool := decide (20 < a.age) && !a.accompanyingMinor

/-- § 5-56(f): "Patrons shall be admitted ... only once in a 12-hour period and
shall not be granted readmission privileges under any circumstances." Read by
its first clause: a second admission is lawful 12 hours (720 minutes) after the
first. Times in minutes from one origin. -/
def readmissionOkTwelveHour (firstAdmit nowAdmit : Nat) : Bool := firstAdmit + 720 ≤ nowAdmit

/-- § 5-56(f), read by its second clause: no second admission at all on the same
operating period. -/
def readmissionOkNever (_firstAdmit _nowAdmit : Nat) : Bool := false

/-- § 5-56(g), per whole hundred: "not less than two security officers for each
100 persons in attendance". -/
def securityPerWholeHundred (persons : Nat) : Nat := 2 * (persons / 100)

/-- § 5-56(g), per hundred or part of a hundred. -/
def securityPerPartHundred (persons : Nat) : Nat := 2 * ((persons + 99) / 100)

/-- § 5-59: the seven exemptions from Article III. -/
structure DanceExemptions where
  privateDance : Bool
  governmentProperty : Bool
  schoolSupervised : Bool
  nonprofit : Bool
  exempt501c3 : Bool
  danceSchool : Bool
  hotelGuestsOnly : Bool
  deriving DecidableEq, Repr

def DanceExemptions.any (e : DanceExemptions) : Bool :=
  e.privateDance || e.governmentProperty || e.schoolSupervised || e.nonprofit ||
  e.exempt501c3 || e.danceSchool || e.hotelGuestsOnly

/-- § 5-71(a): "unlawful to conduct any public dance or teenage dance ... unless
and until the dance hall has been issued a license"; "this section shall not
apply to a facility or dance prescribed in section 5-59". (b) also makes it
unlawful to dance there. -/
def unlicensedDanceOffense (publicOrTeen licensed : Bool) (e : DanceExemptions) : Bool :=
  publicOrTeen && !licensed && !e.any

/-- § 5-72(1): the corporate owners to be named: "each person who owns 20 percent
or more interest in the corporation". -/
def mustListOwner (percent : Nat) : Bool := 20 ≤ percent

/-- § 5-73: no license unless the premises comply with health, sanitation, fire
safety and the Construction Code, "notwithstanding" everything else; § 5-78:
issued "when all conditions of this article have been satisfied". -/
def danceLicenseIssues (applicationApproved premisesComply : Bool) : Bool :=
  applicationApproved && premisesComply

/-- § 5-76(a)–(d): paying, or soliciting pay, for "the privilege of dancing with a
minor" is unlawful whatever the minor's role and whoever takes the money, and
even where the dance comes bundled with food or drink. -/
def taxiDancingOffense (partnerAge : Nat) (valueForDancing : Bool) : Bool :=
  decide (partnerAge < minorAge) && valueForDancing

/-- § 5-77(a): the four annual licenses. -/
inductive DanceLicense where
  | classA | classAOneNight | classB | classBThreeNights
  deriving DecidableEq, Repr

/-- § 5-77(a): the most nights per week each license allows. -/
def nightsAllowed : DanceLicense → Nat
  | .classA => 7 | .classAOneNight => 1 | .classB => 7 | .classBThreeNights => 3

/-- § 5-79(4): the class each license authorizes. -/
def DanceLicense.hallClass : DanceLicense → HallClass
  | .classA | .classAOneNight => .classA
  | .classB | .classBThreeNights => .classB

/-- § 5-77(b), (c): fees in advance; "cancelled automatically" on late payment;
"No refund ... for any cause whatsoever". The refund owed is always zero. -/
def danceRefund (_paid : Cents) : Cents := 0

/-- § 5-80: "If a dance hall ... does not have a dress code policy displayed near
the entrance, ... no dress code policy shall be enforced." -/
def dressCodeEnforceable (hasCode posted : Bool) : Bool := hasCode && posted

/-- § 5-81: "personal to the licensee and shall not be assignable to any other
person or transferable to any other location". -/
def danceLicenseValidFor (licensee site holder place : Nat) : Bool :=
  licensee == holder && site == place

/-- § 5-83: "valid for a one-year term from the date of issuance". Days. -/
def danceLicenseTermDays : Nat := 365

/-- § 5-83: renewal is applied for "not more than 30 days and not less than 10
days prior to the expiration". `daysBefore`: days before expiration. -/
def renewalTimely (daysBefore : Nat) : Bool := decide (10 ≤ daysBefore ∧ daysBefore ≤ 30)

/-- § 5-84(b)(3): "convicted of violating any of the provisions of this article
on two or more occasions within the term of the license or ... within the 24
month period immediately preceding the date of application". Months are
numbered; `termStart` is the month the current license issued. -/
def convictionGround (convictions : List Nat) (termStart application : Nat) : Bool :=
  decide (2 ≤ (convictions.filter fun c => termStart ≤ c ∧ c < termStart + 12).length) ||
  convictions.any fun c => application ≤ c + 24 ∧ c < application

/-- § 5-84(d): "wait a period of one year from the date the denial, revocation,
or refusal of renewal becomes final before becoming eligible to reapply". Days. -/
def mayReapply (finalDay today : Nat) : Bool := finalDay + 365 ≤ today

/-- § 5-85: "punished as provided in section 1-6 of this Code. Each violation
shall constitute and be punishable as a separate offense." § 1-6(a): "a fine of
not exceeding $500.00". The greatest total fine for `n` violations is
`Common.generalMaxFine n`. -/
example : generalMaxFine 3 = dollars 1_500 := rfl

/-- The subsections of § 5-85 as printed: none. § 5-148(b) cites "(b) through (h)". -/
def section5_85Subsections : List Char := []

/-- The subsections of § 5-84 as printed: (a) to (e). -/
def section5_84Subsections : List Char := ['a', 'b', 'c', 'd', 'e']

#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == "5-85" && s.subdivisions == 0
#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == "5-84" && s.subdivisions == 5

/-! ### Article IV: golf courses, driving ranges and archery ranges; § 5-123 -/

/-- §§ 5-101, 5-123: operation "between the hours of 12:30 a.m. and daylight is
hereby prohibited". `sunrise`: the minute daylight comes that day.
**A choice:** 12:30 a.m. itself is closed; the first minute of daylight is open. -/
def closedBeforeDaylight (sunrise m : Nat) : Bool := decide (hm 0 30 ≤ m ∧ m < sunrise)

/-- § 5-102: lights shall be shaded or hooded "to prevent the same from shining
directly into any residence". A Bool input: whether light shines directly in. -/
def lightsOffense (shinesIntoResidence : Bool) : Bool := shinesIntoResidence

/-! ### Article V: skeet clubs and shooting galleries (§§ 5-116 to 5-148) -/

/-- § 5-117: the article does not apply to a range owned and operated by the
United States, the State or a subdivision "and" used exclusively to train peace
officers; § 5-136 adds ROTC installations of school districts and colleges. -/
def articleVExempt (publicOwned peaceOfficersOnly rotc : Bool) : Bool :=
  (publicOwned && peaceOfficersOnly) || rotc

/-- The construction of a shooting gallery, for § 5-118. Lengths in inches;
plate thicknesses in sixteenths of an inch. -/
structure Gallery where
  /-- (c)(1) masonry or concrete walls, inches -/
  masonryInches : Nat
  /-- (c)(2) wood stud walls faced with boards (inches) backed by steel (1/16 in) -/
  boardInches : Nat
  steelSixteenths : Nat
  /-- (e) steel baffle: thickness, depth in inches, distance from firing position in inches,
  and whether boards protect it -/
  baffleSixteenths : Nat
  baffleDepthInches : Nat
  baffleDistInches : Nat
  baffleBoarded : Bool
  /-- (g) stop plate: thickness, extension beyond the bull's-eye ring, angle,
  housing beyond the top edge, sand depth -/
  stopSixteenths : Nat
  stopExtendInches : Nat
  stopAngle : Nat
  housingInches : Nat
  sandInches : Nat
  /-- (h) a vertical stop plate that existed on October 23, 1957 -/
  vertical1957 : Bool
  /-- (i) guard rail height -/
  railInches : Nat
  deriving DecidableEq, Repr

/-- § 5-118(c): walls of "not less than six-inch masonry or solid concrete", or
wood stud "faced with one inch boards, backed with one-quarter-inch steel plate". -/
def wallsOk (g : Gallery) : Bool :=
  decide (6 ≤ g.masonryInches) || decide (1 ≤ g.boardInches ∧ 4 ≤ g.steelSixteenths)

/-- § 5-118(e): "one-quarter inch steel baffle plate ... not less than five feet in
depth ... Baffle plates less than 15 feet from the firing position shall be
protected with one inch boards." -/
def baffleOk (g : Gallery) : Bool :=
  decide (4 ≤ g.baffleSixteenths ∧ 60 ≤ g.baffleDepthInches) &&
  (decide (180 ≤ g.baffleDistInches) || g.baffleBoarded)

/-- § 5-118(g), (h): an inclined stop plate of 1/4 inch, at 45 degrees, "not less
than eight inches beyond the outer ring", housed "not less than one foot beyond
the top edge", over "not less than six inches of sand"; a vertical plate in place
on October 23, 1957 instead needs 5/16 inch and three feet of housing. -/
def stopPlateOk (g : Gallery) : Bool :=
  decide (8 ≤ g.stopExtendInches ∧ 6 ≤ g.sandInches) &&
  if g.vertical1957 then decide (5 ≤ g.stopSixteenths ∧ 36 ≤ g.housingInches)
  else decide (4 ≤ g.stopSixteenths ∧ g.stopAngle = 45 ∧ 12 ≤ g.housingInches)

/-- § 5-118(i): "36-inch guard rails or equivalent protection". -/
def railOk (g : Gallery) : Bool := 36 ≤ g.railInches

/-- § 5-118(c)–(i), the measurable specifications. -/
def galleryOk (g : Gallery) : Bool := wallsOk g && baffleOk g && stopPlateOk g && railOk g

/-- A firearm at a shooting gallery: calibre in hundredths of an inch; whether it is
chambered for a cartridge more powerful than .22 long rifle rim fire. -/
structure Gun where
  rifle : Bool
  calibre : Nat
  overTwentyTwoLR : Bool
  deriving DecidableEq, Repr

/-- § 5-120(a), (b): a rifle must be .22 calibre and chambered no larger than
.22 rim fire long rifle; a pistol the same, unless the gallery holds a § 5-121
special permit, and then no larger than the permit's maximum calibre (the
permit's cartridge-power limit, § 5-120(b)(2), is not modelled). § 5-122: indoor
trap ranges are excepted. -/
def gunAllowed (g : Gun) (specialMax : Option Nat) (indoorTrap : Bool) : Bool :=
  indoorTrap ||
  if g.rifle then g.calibre == 22 && !g.overTwentyTwoLR
  else match specialMax with
    | none => g.calibre == 22 && !g.overTwentyTwoLR
    | some mx => decide (g.calibre ≤ mx)

/-- § 5-119: "Targets used at shooting galleries shall be of the stationary
bull's-eye type. All moving targets are prohibited." -/
def targetOk (moving : Bool) (indoorTrap : Bool) : Bool := indoorTrap || !moving

/-- § 5-121(d): the acoustical engineer must devote "at least 50 percent of his
practice time to acoustical design". -/
def acousticEngineerQualifies (percentAcoustic : Nat) (registeredFullTime : Bool) : Bool :=
  registeredFullTime && decide (50 ≤ percentAcoustic)

/-- § 5-121(c)–(f): the special permit issues only on the engineering certificate,
the acoustical certificate, a test-operation inspection showing safety and no
"noise disturbance" (a Bool input), and the other requirements of the article. -/
def specialPermitIssues (safetyCert acousticCert testPassed otherwiseOk : Bool) : Bool :=
  safetyCert && acousticCert && testPassed && otherwiseOk

/-- A skeet club's guns and layout, for § 5-124. Shot numbers in halves (`15` is
No. 7 1/2, `22` is No. 11); gun calibre in thousandths of an inch; distances in feet. -/
structure SkeetClub where
  shotgunsOnly : Bool
  shotNumberHalves : Nat
  calibreThou : Nat
  tethered : Bool
  preAnnexation : Bool
  /-- "after inspection, it is determined that adequate safety is assured" -/
  safetyAssured : Bool
  /-- nearest street, alley, public grounds or business district -/
  distPublic : Nat
  /-- nearest house -/
  distHouse : Nat
  downrange : Nat
  deriving DecidableEq, Repr

/-- § 5-124: "no shot larger than No. 7 1/2", read by pellet size: shot numbers
run backwards, so No. 7 1/2 and every higher number are allowed. -/
def shotOkBySize (c : SkeetClub) : Bool := 15 ≤ c.shotNumberHalves

/-- The same words read by the number: No. 7 1/2 and every lower number. -/
def shotOkByNumber (c : SkeetClub) : Bool := c.shotNumberHalves ≤ 15

/-- § 5-124: the tethered-gun exception: shotguns "of .310 caliber or smaller which
utilize No. 11 shot or smaller" (size reading: numbers 11 and up) with the barrel
tethered downrange, and "a minimum of 125 yards downrange". -/
def tetheredQualifies (c : SkeetClub) : Bool :=
  c.tethered && decide (c.calibreThou ≤ 310 ∧ 22 ≤ c.shotNumberHalves ∧ 375 ≤ c.downrange)

/-- § 5-124: "No gun shall be fired within 300 yards of any street, alley, public
grounds, business district or house", or the pre-annexation 150-foot rule. -/
def standardDistanceOk (c : SkeetClub) : Bool :=
  decide (900 ≤ c.distPublic ∧ 900 ≤ c.distHouse) ||
  (c.preAnnexation && c.safetyAssured && decide (150 ≤ c.distPublic ∧ 150 ≤ c.distHouse))

/-- § 5-124, the tethered exception read as written: "no additional distance
requirements with reference to streets, alleys, public grounds or business
district" — houses are not named, so the house distance stays. -/
def distanceOkHouseStays (c : SkeetClub) : Bool :=
  standardDistanceOk c ||
  (tetheredQualifies c && (decide (900 ≤ c.distHouse) ||
    (c.preAnnexation && c.safetyAssured && decide (150 ≤ c.distHouse))))

/-- The same, read as replacing every distance requirement with 125 yards downrange. -/
def distanceOkAllLifted (c : SkeetClub) : Bool :=
  standardDistanceOk c || tetheredQualifies c

/-- § 5-124 in full, by the size reading and the houses-stay reading. -/
def skeetOk (c : SkeetClub) : Bool :=
  c.shotgunsOnly && shotOkBySize c && distanceOkHouseStays c

/-- § 5-139: the annual fee "shall be prorated and ... the month during which the
license is issued shall be counted as one full month". Licenses expire
December 31 (§ 5-144). Months charged for issue in month `m` (1–12). -/
def monthsCharged (m : Nat) : Nat := 13 - m

/-- § 5-139: the prorated fee, in cents. **A choice:** the text does not say how
to round; this rounds down. -/
def proratedFee (annual : Cents) (m : Nat) : Cents := annual * monthsCharged m / 12

/-- § 5-147: an appeal to council "in writing within ten days after the decision
of the chief of police". -/
def skeetAppealTimely (decisionDay noticeDay : Nat) : Bool :=
  decide (decisionDay ≤ noticeDay ∧ noticeDay ≤ decisionDay + 10)

/-- § 5-148(a): the five grounds of revocation; (5) "acts, conduct or practices
detrimental to the health, safety or welfare" is a Bool input. -/
def skeetRevocable (violation illegalAct alcohol intoxicatedUser detrimental : Bool) : Bool :=
  violation || illegalAct || alcohol || intoxicatedUser || detrimental

/-! ### Article VI: game rooms (§§ 5-161 to 5-190) -/

/-- § 5-161 "Amusement redemption machine": noncash prizes "that have a wholesale
value ... of not more than ten times the amount charged to play the game or
device once, or $5.00, whichever amount is less". In cents. -/
def prizeCap (charge : Cents) : Cents := min (10 * charge) 5_00

def isRedemptionMachine (charge prize : Cents) (noncashOnly : Bool) : Bool :=
  noncashOnly && decide (prize ≤ prizeCap charge)

/-- § 5-161 "Game room means a building, facility, or other place that contains six
or more amusement redemption machines." -/
def isGameRoom (machines : Nat) : Bool := 6 ≤ machines

/-- § 5-161 "Game room owner", item (3): a shareholder "that holds more than ten
percent of the outstanding shares". -/
def ownerByShares (percent : Nat) : Bool := 10 < percent

/-- § 5-162(a): an owner or operator may not run a game room without a city
license, and a county permit if required; (b) the domino and card room. § 5-189:
fraternal lodges, social clubs and private-residence gatherings are not embraced. -/
def gameRoomOffense (gameRoom cityLicense countyRequired countyPermit exempt : Bool) : Bool :=
  gameRoom && !exempt && (!cityLicense || (countyRequired && !countyPermit))

/-- § 5-163(f): "beginning 60 days before the expiration": the first day, in days
before expiration, a renewal may be filed. -/
def gameRoomRenewalOpen (daysBefore : Nat) : Bool := daysBefore ≤ 60

/-- §§ 5-163(f), 5-187: valid one year, expiring on the anniversary of issuance. -/
def gameRoomExpiry (issueDay : Day) : Day := anniversary issueDay 1

/-- § 5-164(1): the hearing request "must be in writing and delivered to the
director within ten days of the denial. The applicant waives the right to
hearing if the request is not timely received." `none`: the action is not a
denial and no deadline is stated. -/
inductive GameRoomAction where
  | denial | revocation | suspension
  deriving DecidableEq, Repr

def hearingDeadlineDays : GameRoomAction → Option Nat
  | .denial => some 10
  | .revocation | .suspension => none

/-- § 5-171: "This division shall apply to game rooms with only a city license." -/
def division2Applies (gameRoom countyPermit : Bool) : Bool := gameRoom && !countyPermit

/-- § 5-173(a): "GAME ROOM" in letters four inches or larger, legible from 25 feet. -/
def signOk (letterInches legibleFeet : Nat) : Bool := decide (4 ≤ letterInches ∧ 25 ≤ legibleFeet)

/-- A window or transparent wall, for § 5-175(e); heights in inches above the
adjacent sidewalk or ground. -/
structure Window where
  lowInches : Nat
  highInches : Nat
  widthInches : Nat
  side : Nat
  deriving DecidableEq, Repr

/-- § 5-175(e)(2)–(4): lowest point "not more than four feet", highest "at least
eight feet", "at least four feet wide". -/
def windowOk (w : Window) : Bool :=
  decide (w.lowInches ≤ 48 ∧ 96 ≤ w.highInches ∧ 48 ≤ w.widthInches)

/-- § 5-175(e)(1): qualifying windows "on at least two sides". -/
def gameRoomWindowsOk (ws : List Window) (allVisible : Bool) : Bool :=
  allVisible && match ws.filter windowOk with
    | [] => false
    | w :: rest => rest.any fun v => v.side != w.side

/-- § 5-175(a): a place "that contains five or fewer random generator machines"
needs one front window meeting (e)(2)–(4). -/
def fiveOrFewerRuleReaches (rgms : Nat) : Bool := rgms ≤ 5

/-- § 5-175(d): six or more random generator machines only in a game room with "not
fewer than two windows". -/
def sixOrMoreNeedTwoWindows (rgms windows : Nat) : Bool := rgms < 6 || 2 ≤ windows

/-- § 5-177(b): refusing an officer's inspection is an offense; § 5-176: access
during business hours. -/
def inspectionOffense (refused : Bool) : Bool := refused

/- § 5-188: "fined as provided in section 1-6 of this Code for each day that such
room or place is so operated": up to $500 a day, `Common.generalMaxFine`. -/

/-! ### Duties stated as conditions over Bool inputs -/

/-- The facts of a dance hall's premises and conduct, for §§ 5-48 and 5-52 to 5-58.
Each judgment ("illegal", "sleeping rooms", "convenient", "fraternize") is an input. -/
structure DanceHallFacts where
  /-- § 5-48(a): built and kept to the Construction Code and Fire Code -/
  codeCompliant : Bool
  /-- § 5-48(b): annexed building lawful before annexation; meets the stairs, exits,
  occupant load and Fire Code rules, only the floor area exceeding the Building Code -/
  annexedException : Bool
  /-- § 5-52: the licensee or operator permits illegal activity -/
  permitsIllegal : Bool
  /-- § 5-53: connected to sleeping rooms open to patrons or the public, not employee quarters -/
  sleepingRooms : Bool
  /-- § 5-54: separate and convenient toilet facilities for each sex -/
  toiletsForEachSex : Bool
  /-- § 5-55: waiters, waitresses or entertainers eat, drink, dance or fraternize with patrons -/
  staffMingle : Bool
  /-- § 5-57: free access refused to law enforcement or fire marshal deputies -/
  entryRefused : Bool
  deriving DecidableEq, Repr

/-- §§ 5-48, 5-52 to 5-55, 5-57: the hall is in violation. § 5-58 makes the
licensee and operator answerable for each. -/
def danceHallViolation (f : DanceHallFacts) : Bool :=
  !(f.codeCompliant || f.annexedException) || f.permitsIllegal || f.sleepingRooms ||
  !f.toiletsForEachSex || f.staffMingle || f.entryRefused

/-- § 5-125: every licensed skeet club or gallery "shall be at all times open for
inspection", subject to constitutional limits (b). § 5-138: the chief inspects
before licensing. -/
def skeetInspectionOffense (refused constitutionallyPermitted : Bool) : Bool :=
  refused && constitutionallyPermitted

/-- §§ 5-136, 5-137, 5-140: a skeet club or gallery license issues on written
application, a certificate of occupancy, the chief's finding of compliance and
payment of the fee. § 5-141: an indoor trap range must also file plans and
describe its firearms, and the license is limited to them. -/
def skeetLicenseIssues (application certOccupancy compliant feePaid : Bool)
    (indoorTrap plansFiled : Bool) : Bool :=
  application && certOccupancy && compliant && feePaid && (!indoorTrap || plansFiled)

/-- § 5-141(a): an indoor trap range license "shall limit and restrict the
operation of such range to the described firearms, and no other". -/
def trapFirearmAllowed (described : List Nat) (firearm : Nat) : Bool := described.contains firearm

/-- §§ 5-142, 5-143, 5-145: the license names the club, its location and its
holders; it is displayed "at all times in some open and prominent place"; it is
"personal to the licensee and shall not be assigned or transferred". -/
def skeetLicenseOk (displayed : Bool) (licensee holder : Nat) : Bool :=
  displayed && licensee == holder

/-- § 5-165: a game room in Harris County needs the county permit as well, by one
application and one fee covering both. -/
def countyPermitRequired (inHarrisCounty : Bool) : Bool := inHarrisCounty

/-- §§ 5-172, 5-174, 5-176, 5-178: a current license displayed in plain sight;
egress doors that open without a key and no electronic locks during business
hours; immediate unrestricted access for officers; the owner present at
licensing inspections. -/
structure GameRoomDuties where
  licenseDisplayed : Bool
  egressFree : Bool
  electronicLocks : Bool
  officerAccess : Bool
  ownerAtInspection : Bool
  deriving DecidableEq, Repr

def gameRoomDutyBreached (d : GameRoomDuties) : Bool :=
  !d.licenseDisplayed || !d.egressFree || d.electronicLocks || !d.officerAccess ||
  !d.ownerAtInspection

/-- § 5-186: the article authorizes no machine the Constitution or Penal Code
ch. 47 forbids: a license never makes a gambling device lawful. -/
def machineLawful (licensed prohibitedByPenalCode47 : Bool) : Bool :=
  licensed && !prohibitedByPenalCode47

/-! ## 3. Statements and proofs -/

/-! ### Article I -/

/-- § 5-2 has no exception: any jump or enterprise is an offense. -/
theorem bungee_no_exception (f : BungeeFacts) :
    bungeeOffense f = false ↔ (f.bungeeJump = false ∧ f.reverseJump = false ∧ f.runsEnterprise = false) := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> decide

/-- Three days of a bungee enterprise: $600 to $1,500; the $500 top equals the
§ 1-6 general ceiling per day. -/
example : bungeeFineRange 3 = (dollars 600, dollars 1_500) := by decide

/-- The least fine never exceeds the greatest. -/
theorem bungee_range_consistent (d : Nat) : (bungeeFineRange d).1 ≤ (bungeeFineRange d).2 := by
  exact Nat.mul_le_mul_right d (by decide)

/-! ### Article II -/

/-- A carnival permit for site 7, days 10–14, covers day 14 but not 15 or another site. -/
example : (CarnivalPermit.mk 7 10 14).covers 7 14 = true := by decide
example : (CarnivalPermit.mk 7 10 14).covers 7 15 = false := by decide
example : carnivalOffense true (some ⟨7, 10, 14⟩) 8 12 = true := by decide
/-- A fixed (not traveling) set of rides is no "carnival" under § 5-16(2). -/
example : isCarnival false 5 = false := by decide

/-! ### Article III -/

/-- Under the literal reading of § 5-51(b), whenever § 5-56(c) bars a person from
a teenage hall, § 5-51(b) already bars the operator from permitting it:
§ 5-56(c)'s age lines add nothing. -/
theorem literal_51b_swallows_56c (k : NightKind) (a : Attendee) (m : Nat)
    (h : teenCurfew56c k a m = true) : operatorOffense51bLiteral .classB a m = true := by
  have hk : teenCutoffAge k ≤ 17 := by cases k <;> decide
  simp only [teenCurfew56c, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  have hw : lateWindow m = (decide (hm 20 0 ≤ m) || decide (m ≤ hm 8 0)) := rfl
  simp only [operatorOffense51bLiteral, hw, minorAge, hm, h2, Bool.not_false,
    Bool.and_true, Bool.and_eq_true, Bool.or_eq_true]
  simp only [hm] at h3
  refine ⟨decide_eq_true (by omega), ?_⟩
  rcases h3 with h | h
  · exact Or.inl (decide_eq_true (by omega))
  · exact Or.inr (decide_eq_true (by omega))

/-- A 17-year-old alone in a teenage hall at 9 p.m. before a school day: § 5-56(c)
does not bar her; the literal § 5-51(b) forbids the operator to let her stay;
by its heading it does not. -/
theorem seventeen_year_old_conflict :
    let a : Attendee := { age := 17, accompanied := false }
    teenCurfew56c .schoolNight a (hm 21 0) = false ∧
    operatorOffense51bLiteral .classB a (hm 21 0) = true ∧
    operatorOffense51bHeading .classB a (hm 21 0) = false := by decide

/-- The two readings of § 5-51(b) agree in Class A halls. -/
theorem readings_agree_class_A (a : Attendee) (m : Nat) :
    operatorOffense51bLiteral .classA a m = operatorOffense51bHeading .classA a m := by
  simp [operatorOffense51bHeading]

/-- In a Class A hall the minor's own offense and the operator's coincide. -/
theorem class_A_minor_and_operator (a : Attendee) (m : Nat) :
    minorOffense51a .classA a m = operatorOffense51bHeading .classA a m := by
  simp [minorOffense51a, operatorOffense51bHeading, operatorOffense51bLiteral, Bool.and_assoc]

/-- A teenage hall may open only from just after noon to just before midnight: 720
minutes less one, on an ordinary day, and an hour more into January 1. -/
theorem teen_hall_hours :
    teenHallMayOperate false (hm 12 0) = false ∧ teenHallMayOperate false (hm 12 1) = true ∧
    teenHallMayOperate false (hm 23 59) = true ∧ teenHallMayOperate false 0 = false ∧
    teenHallMayOperate true (hm 0 30) = true ∧ teenHallMayOperate true (hm 1 1) = false := by
  decide

/-- On an ordinary day, two admissions 12 hours apart cannot both fall in the
opening hours, so the 12-hour clause of § 5-56(f) never allows a readmission. -/
theorem twelve_hours_exceed_opening (a b : Nat) (ha : teenHallMayOperate false a = true)
    (hb : teenHallMayOperate false b = true) (hb' : b < minutesPerDay) :
    readmissionOkTwelveHour a b = false := by
  simp only [teenHallMayOperate, hm, Bool.false_and, Bool.or_false] at ha hb
  have ha' := of_decide_eq_true ha
  have hb'' := of_decide_eq_true hb
  simp only [minutesPerDay] at hb'
  exact decide_eq_false (by omega)

/-- On December 31, a patron admitted at 12:30 p.m. (minute 750) could come back
at 12:30 a.m. January 1 (minute 1470 from the same origin) under the 12-hour
clause, while the hall is still lawfully open; the "under any circumstances"
clause forbids it. -/
theorem new_year_readmission :
    teenHallMayOperate false (hm 12 30) = true ∧ teenHallMayOperate true (hm 0 30) = true ∧
    readmissionOkTwelveHour (hm 12 30) (minutesPerDay + hm 0 30) = true ∧
    readmissionOkNever (hm 12 30) (minutesPerDay + hm 0 30) = false := by decide

/-- § 5-56(g): the two readings of "two ... for each 100 persons". -/
theorem security_readings_differ :
    securityPerWholeHundred 99 = 0 ∧ securityPerPartHundred 99 = 2 ∧
    securityPerWholeHundred 199 = 2 ∧ securityPerPartHundred 199 = 4 ∧
    securityPerWholeHundred 200 = 4 ∧ securityPerPartHundred 200 = 4 := by decide

/-- The per-part reading never asks for fewer officers, and at most two more. -/
theorem security_bounds (n : Nat) :
    securityPerWholeHundred n ≤ securityPerPartHundred n ∧
    securityPerPartHundred n ≤ securityPerWholeHundred n + 2 := by
  simp only [securityPerWholeHundred, securityPerPartHundred]; omega

/-- § 5-56(d) and the definition agree: every patron a teenage hall serves is under
21, and anyone over 20 not escorting a minor must be refused. -/
theorem over_twenty_is_drinking_age (a : Attendee) (h : a.accompanyingMinor = false) :
    mustRefuseOver20 a = true ↔ legalDrinkingAge ≤ a.age := by
  simp [mustRefuseOver20, legalDrinkingAge, h]; omega

/-- § 5-56(d) refuses a parent escorting an 18-year-old, who is no "minor". -/
example : mustRefuseOver20 { age := 45, accompanied := false, accompanyingMinor := false } = true := by
  decide

/-- Each § 5-59 exemption alone defeats § 5-71's license requirement. -/
theorem exemption_defeats_license (e : DanceExemptions) (h : e.any = true) (p l : Bool) :
    unlicensedDanceOffense p l e = false := by
  simp [unlicensedDanceOffense, h]

/-- Paying to dance with a 17-year-old is an offense; with an 18-year-old it is not. -/
example : taxiDancingOffense 17 true = true := by decide
example : taxiDancingOffense 18 true = false := by decide

/-- The limited licenses allow fewer nights than the full ones of the same class. -/
theorem limited_licenses_fewer_nights :
    nightsAllowed .classAOneNight < nightsAllowed .classA ∧
    nightsAllowed .classBThreeNights < nightsAllowed .classB ∧
    DanceLicense.hallClass .classAOneNight = .classA ∧
    DanceLicense.hallClass .classBThreeNights = .classB := by decide

/-- § 5-83's renewal window is 21 days: day 30 through day 10 before expiration. -/
theorem renewal_window_days :
    ((List.range 400).filter renewalTimely).length = 21 := by decide

/-- A dress code not posted cannot be enforced. -/
example : dressCodeEnforceable true false = false := by decide

/-- One conviction in the 24 months before application is a ground; a single
conviction within the term, if older than 24 months, is not. -/
example : convictionGround [100] 90 110 = true := by decide
example : convictionGround [80] 80 110 = false := by decide
example : convictionGround [80, 85] 80 110 = true := by decide

/-- After a final denial on day 1,000, reapplication opens on day 1,365. -/
example : mayReapply 1_000 1_364 = false ∧ mayReapply 1_000 1_365 = true := by decide

/-- § 5-148(b) cites subsections (b)–(h) of § 5-85; § 5-85 has none, and § 5-84,
the revocation section it likely means, has no (f) to (h). -/
theorem revocation_reference_broken :
    'b' ∉ section5_85Subsections ∧ 'f' ∉ section5_84Subsections ∧
    'h' ∉ section5_84Subsections := by decide

/-! ### Articles IV and V -/

/-- With sunrise at 7:10 a.m., a driving range may run at 12:29 a.m. but not at
12:30 a.m. or 7:09 a.m.; it may open at 7:10. -/
example : closedBeforeDaylight (hm 7 10) (hm 0 29) = false ∧
    closedBeforeDaylight (hm 7 10) (hm 0 30) = true ∧
    closedBeforeDaylight (hm 7 10) (hm 7 9) = true ∧
    closedBeforeDaylight (hm 7 10) (hm 7 10) = false := by decide

/-- From midnight to 12:30 a.m. operation is lawful, whatever the sunrise. -/
theorem open_until_half_past (sunrise m : Nat) (h : m < hm 0 30) :
    closedBeforeDaylight sunrise m = false := by
  simp only [closedBeforeDaylight, decide_eq_false_iff_not]; omega

/-- A gallery meeting every § 5-118 measurement with a 1/4-inch inclined plate. -/
def sampleGallery : Gallery :=
  { masonryInches := 6, boardInches := 0, steelSixteenths := 0, baffleSixteenths := 4,
    baffleDepthInches := 60, baffleDistInches := 180, baffleBoarded := false,
    stopSixteenths := 4, stopExtendInches := 8, stopAngle := 45, housingInches := 12,
    sandInches := 6, vertical1957 := false, railInches := 36 }

/-- A 1957 vertical stop plate must be thicker (5/16 against 1/4 inch) and housed
three times as far (36 against 12 inches) as a new inclined one: the same 1/4-inch
plate and one-foot housing pass when inclined and fail when vertical. -/
theorem vertical_plate_stricter :
    galleryOk sampleGallery = true ∧
    stopPlateOk { sampleGallery with vertical1957 := true } = false ∧
    stopPlateOk { sampleGallery with
      vertical1957 := true, stopSixteenths := 5, housingInches := 36 } = true := by decide

/-- "Other than 22 calibre": a .17 rifle is barred, though smaller than a .22. -/
theorem smaller_rifle_barred :
    gunAllowed ⟨true, 17, false⟩ none false = false ∧
    gunAllowed ⟨true, 22, false⟩ none false = true := by decide

/-- A .45 pistol needs a special permit allowing at least .45. -/
example : gunAllowed ⟨false, 45, true⟩ none false = false ∧
    gunAllowed ⟨false, 45, true⟩ (some 45) false = true ∧
    gunAllowed ⟨false, 45, true⟩ (some 38) false = false := by decide

/-- A special permit never lets a rifle above .22 be fired. -/
theorem special_permit_not_for_rifles (c : Nat) (o : Bool) (mx : Nat) (h : c ≠ 22) :
    gunAllowed ⟨true, c, o⟩ (some mx) false = false := by
  simp [gunAllowed, h]

/-- An acoustical engineer at exactly half-time qualifies; at 49 percent not. -/
example : acousticEngineerQualifies 50 true = true ∧ acousticEngineerQualifies 49 true = false := by
  decide

/-- Read by the number in its first clause but by pellet size in the tethered
exception ("No. 11 shot or smaller"), "no shot larger than No. 7 1/2" leaves no
club able to use the exception. -/
theorem number_reading_kills_tethered (c : SkeetClub) :
    ¬ (shotOkByNumber c = true ∧ tetheredQualifies c = true) := by
  simp only [shotOkByNumber, tetheredQualifies, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Under the size reading, the two shot rules agree: No. 11 is allowed. -/
theorem size_reading_fits_tethered (c : SkeetClub) (h : tetheredQualifies c = true) :
    shotOkBySize c = true := by
  simp only [shotOkBySize, tetheredQualifies, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- The tethered exception's shot words read by the number too: "No. 11 shot or
smaller" means No. 11 or any lower number. -/
def tetheredShotByNumber (c : SkeetClub) : Bool := c.shotNumberHalves ≤ 22

/-- Read consistently by the number, the two shot clauses do not conflict, but the
exception's shot condition adds nothing: every shot the first clause allows
already meets it. -/
theorem consistent_number_reading_vacuous (c : SkeetClub) (h : shotOkByNumber c = true) :
    tetheredShotByNumber c = true := by
  simp only [shotOkByNumber, tetheredShotByNumber, decide_eq_true_eq] at *
  omega

/-- A tethered .310 club, No. 11 shot, 400 feet downrange, with a house 200 feet
away and the street 100 feet away: lawful if the exception lifts every distance,
unlawful if houses stay. -/
theorem tethered_house_readings_differ :
    let c : SkeetClub := ⟨true, 22, 310, true, false, false, 100, 200, 400⟩
    distanceOkAllLifted c = true ∧ distanceOkHouseStays c = false := by decide

/-- 300 yards is six times the grandfather clause's 150 feet. -/
theorem grandfather_is_one_sixth : 300 * 3 = 6 * 150 := by decide

/-- § 5-139: a license issued in January pays the full fee; in December, one
twelfth; on December 31, still one twelfth, for one day. -/
theorem proration_ends (annual : Cents) :
    proratedFee annual 1 = annual ∧ proratedFee annual 12 = annual / 12 := by
  simp [proratedFee, monthsCharged]

example : proratedFee 600_00 7 = 300_00 := by decide

/-- § 5-147: notice on day 10 after the decision is timely; day 11 is not. -/
example : skeetAppealTimely 0 10 = true ∧ skeetAppealTimely 0 11 = false := by decide

/-! ### Article VI -/

/-- The prize cap: ten times the price up to 50 cents a play, $5 above. -/
theorem prize_cap_switch :
    prizeCap 25 = 2_50 ∧ prizeCap 50 = 5_00 ∧ prizeCap 1_00 = 5_00 := by decide

theorem prize_cap_le_five (c : Cents) : prizeCap c ≤ 5_00 := Nat.min_le_right _ _

/-- Five machines is no game room; six is. -/
example : isGameRoom 5 = false ∧ isGameRoom 6 = true := by decide

/-- § 5-175(a) reaches a place with no random generator machines at all. -/
theorem five_or_fewer_includes_zero : fiveOrFewerRuleReaches 0 = true := by decide

/-- A place with three random generator machines and nothing else is not a game
room, so § 5-171 puts it outside Division 2, though § 5-175(a)'s words reach it;
a game room with three of them among its machines is reached. -/
theorem window_rule_outside_division :
    fiveOrFewerRuleReaches 3 = true ∧ isGameRoom 3 = false ∧
    division2Applies (isGameRoom 3) false = false ∧
    division2Applies (isGameRoom 8) false = true := by decide

/-- A game room that also holds a county permit is outside Division 2 entirely:
no sign, window or display rule of §§ 5-172 to 5-178 reaches it by § 5-171. -/
example : division2Applies true true = false := by decide

/-- § 5-188 counts days for a license "required by this division"; the license is
required by § 5-162 in Division 1, and Division 3 requires none. -/
def licenseRequiringSections : List (String × Nat) := [("5-162", 1), ("5-163", 1)]

theorem penalty_reference_misplaced :
    (licenseRequiringSections.filter fun p => p.2 == 3) = [] := by decide

/-- § 5-164 states a deadline only for a denial. -/
theorem hearing_deadline_only_for_denial :
    hearingDeadlineDays .denial = some 10 ∧ hearingDeadlineDays .revocation = none ∧
    hearingDeadlineDays .suspension = none := by decide

/-- A license issued 1 July 2026 expires 1 July 2027 (§§ 5-163(f), 5-187), not at
the end of a calendar year as "renewed for the following calendar year" suggests. -/
theorem renewal_year_mismatch :
    gameRoomExpiry (date 2026 7 1) = date 2027 7 1 ∧ date 2027 7 1 ≠ date 2027 12 31 := by
  decide

/-- Two compliant windows on different sides satisfy § 5-175(e); two on one side do not. -/
example : gameRoomWindowsOk [⟨36, 100, 48, 1⟩, ⟨36, 100, 48, 2⟩] true = true := by decide
example : gameRoomWindowsOk [⟨36, 100, 48, 1⟩, ⟨36, 100, 48, 1⟩] true = false := by decide
/-- A window starting 49 inches up fails (e)(2). -/
example : windowOk ⟨49, 100, 48, 1⟩ = false := by decide

/-- Three-inch letters fail § 5-173. -/
example : signOk 3 30 = false ∧ signOk 4 25 = true := by decide

/-- Ten days of operating an unlicensed game room: up to $5,000. -/
example : generalMaxFine 10 = dollars 5_000 := by decide

/-- An annexed hall that meets every rule but floor area is not in violation. -/
example : danceHallViolation ⟨false, true, false, false, true, false, false⟩ = false := by decide

/-- A license never legalizes a Penal Code ch. 47 gambling device. -/
theorem license_no_shield (l : Bool) : machineLawful l true = false := by simp [machineLawful]

/-- A fraternal lodge with ten machines and no license commits no § 5-162 offense
by § 5-189. -/
example : gameRoomOffense true false false false true = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def minorsAnyHall : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-51(b): does the operator's offense of permitting an \
    unaccompanied minor in a dance hall from 8 p.m. to 8 a.m. reach teenage (Class B) \
    halls, despite the heading 'Minors in Class A halls' and § 5-56(c)'s lower ages?"
  assumed := "Both readings are modelled (`operatorOffense51bLiteral`, \
    `operatorOffense51bHeading`); neither is taken as the law."

def securityCount : OpenQuestion where
  sections := [(.OC, "1702.002")]
  question := "Houston Code § 5-56(g): are 'two security officers for each 100 persons' \
    counted per whole hundred or per hundred or part?"
  assumed := "Both readings are modelled (`securityPerWholeHundred`, `securityPerPartHundred`)."

def shotSize : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-124: does 'no shot larger than No. 7 1/2' mean pellet \
    size or the shot number, and does the tethered-gun exception lift the distance from \
    houses?"
  assumed := "Pellet size (`shotOkBySize`); the house distance stays \
    (`distanceOkHouseStays`), with `distanceOkAllLifted` modelled beside it."

theorem minorsAnyHall_settled : Settled minorsAnyHall := sorry
theorem securityCount_settled : Settled securityCount := sorry
theorem shotSize_settled : Settled shotSize := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch05Amusements
