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
  teenage (Class B) hall too. Then, between 8 p.m. and 8 a.m., § 5-56(c)'s own
  age lines, 17 on school nights and 15 otherwise, bar no "minor" without a
  spouse present whom (b) does not already bar (`literal_51b_swallows_56c`), and
  a 17-year-old whom § 5-56(c) lets stay after 8 p.m. is one the operator may
  not admit (`seventeen_year_old_conflict`). Read by its heading, (b) is
  confined to Class A and § 5-56(c) governs Class B. § 5-56(a), "In addition to
  the other provisions of this article", favors the literal reading, under which
  § 5-56(c) still reaches a person accompanied only by a spouse (who counts
  under § 5-51 but not § 5-56(c)), one whose disabilities as a minor a court has
  removed, who is no "minor", and, on the choice that its night runs to noon, one
  still there after 8 a.m. (`curfew_reaches_beyond_51b`). Both readings are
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
  for a house, so a tethered club still may not fire within 300 yards of any
  house, unless the 125-yard downrange rule replaces the whole sentence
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
"daylight" is a parameter (sunrise for the day), not a fixed hour; "within 300
yards" includes 300; § 5-189's "This division" is read as "this article".

Not modelled: whether conduct is illegal (§ 5-52), whether a room is a
"sleeping room" (§ 5-53), what is "convenient" (§ 5-54) or "fraternizing"
(§ 5-55), whether a facility will cause a "noise disturbance" (§ 5-121(d)) or
"adequate safety is assured" (§ 5-124), each a Bool input; the Construction
Code and Fire Code (§§ 5-30, 5-48, 5-73, 5-174); the Harris County regulations
(§ 5-165); the fee amounts, which are in the city fee schedule; the § 1-9
hearing procedure and the § 1-10 grounds; § 5-118(a), (b), the baffle plate's
width and slope in (e), and who may stand behind the rail in (i). A reading aid,
not legal advice.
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
specified on the permit". Days are numbered. `firstDay`, `lastDay`: operation
(§ 5-27(8)); `placedDay`, `removedDay`: when the carnival "will be placed on the
property and the date it will be removed therefrom" (§ 5-27(7)). -/
structure CarnivalPermit where
  site : Nat
  firstDay : Nat
  lastDay : Nat
  placedDay : Nat := firstDay
  removedDay : Nat := lastDay
  deriving DecidableEq, Repr

/-- § 5-29: does the permit cover operation at this site on this day?
**A choice:** the dates specified for operation run from the first to the last
day of operation (§ 5-27(8)), both included. -/
def CarnivalPermit.covers (p : CarnivalPermit) (site day : Nat) : Bool :=
  p.site == site && decide (p.firstDay ≤ day ∧ day ≤ p.lastDay)

/-- § 5-29 for placement. **A choice:** a carnival may be on the property from the
placement date to the removal date the application gives (§ 5-27(7)), both
included, although it may operate only on the operation dates. -/
def CarnivalPermit.coversPlacement (p : CarnivalPermit) (site day : Nat) : Bool :=
  p.site == site && decide (p.placedDay ≤ day ∧ day ≤ p.removedDay)

/-- § 5-26: "No person shall permit a carnival to be placed on property under his
control or place or operate any carnival on any property within the city unless
a permit has been issued by the city for the operation of the carnival."
`operating`: the carnival is operated that day, not only placed. -/
def carnivalOffense (isCarn : Bool) (permit : Option CarnivalPermit) (site day : Nat)
    (operating : Bool := true) : Bool :=
  isCarn && match permit with
    | none => true
    | some p => if operating then !p.covers site day else !p.coversPlacement site day

/-- § 5-27: the nine items of a carnival application. -/
def carnivalApplicationItems : Nat := 9

/-- § 5-28: the director "shall issue a permit" on the filing of an application
and payment of the fee: issuance is not discretionary; § 5-30: the permit does
not excuse any other permit, license or inspection. -/
def carnivalPermitIssues (applicationFiled feePaid : Bool) : Bool := applicationFiled && feePaid

/-! ### Article III: dance halls (§§ 5-46 to 5-85) -/

/-- § 5-46 "Minor means a person under 18 years of age" whose disabilities as a
minor have not been removed by a court (`Attendee.isMinor`). -/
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

/-- § 5-59: "The provisions of this article do not apply to" the seven listed
dances and places. Every offense test of Article III below takes these, and finds
no offense when one applies; the measures (`floorMarkingOk`, the teenage hall's
hours, the security counts, readmission, the dress-code rule) say what the article asks of a hall it
governs. -/
structure DanceExemptions where
  privateDance : Bool := false
  governmentProperty : Bool := false
  schoolSupervised : Bool := false
  nonprofit : Bool := false
  exempt501c3 : Bool := false
  danceSchool : Bool := false
  hotelGuestsOnly : Bool := false
  deriving DecidableEq, Repr

def DanceExemptions.any (e : DanceExemptions) : Bool :=
  e.privateDance || e.governmentProperty || e.schoolSupervised || e.nonprofit ||
  e.exempt501c3 || e.danceSchool || e.hotelGuestsOnly

/-- A person present in a dance hall. -/
structure Attendee where
  age : Nat
  /-- accompanied by a parent or legal (legally appointed) guardian: counts under
  § 5-51 and § 5-56(c) -/
  accompanied : Bool
  /-- is a parent or legal guardian accompanying a minor (§ 5-56(d)) -/
  accompanyingMinor : Bool := false
  /-- accompanied by the minor's spouse: counts under § 5-51 only -/
  withSpouse : Bool := false
  /-- § 5-46: the disabilities of minority removed by a court -/
  disabilitiesRemoved : Bool := false
  /-- the licensee or operator did "suffer, allow or permit" the person to enter
  or be in attendance (§ 5-51(b)); the person was "permitted to remain"
  (§ 5-56(c)) -/
  permitted : Bool := true
  deriving DecidableEq, Repr

/-- § 5-46 "Minor": under 18 and the disabilities not removed. -/
def Attendee.isMinor (a : Attendee) : Bool := decide (a.age < minorAge) && !a.disabilitiesRemoved

/-- § 5-51: "accompanied by the minor's parent, spouse or legally appointed
guardian". -/
def Attendee.accompanied51 (a : Attendee) : Bool := a.accompanied || a.withSpouse

/-- § 5-51: "between the hours of 8:00 p.m. and 8:00 a.m." **A choice:** both
ends included. -/
def lateWindow (m : Nat) : Bool := inWindow (hm 20 0) (hm 8 0) m

/-- § 5-51(a): a minor commits an offense by being in a Class A hall in the
window unaccompanied. -/
def minorOffense51a (c : HallClass) (a : Attendee) (m : Nat) (e : DanceExemptions := {}) : Bool :=
  !e.any && (c == .classA && a.isMinor && !a.accompanied51 && lateWindow m)

/-- § 5-51(b), read as written: "the licensee or operator of a dance hall" may not
"suffer, allow or permit" a minor to be present in the window unaccompanied. Any
class. -/
def operatorOffense51bLiteral (_c : HallClass) (a : Attendee) (m : Nat)
    (e : DanceExemptions := {}) : Bool :=
  !e.any && (a.isMinor && !a.accompanied51 && lateWindow m && a.permitted)

/-- § 5-51(b), read by its heading "Minors in Class A halls": Class A only. -/
def operatorOffense51bHeading (c : HallClass) (a : Attendee) (m : Nat)
    (e : DanceExemptions := {}) : Bool :=
  c == .classA && operatorOffense51bLiteral c a m e

/-- § 5-51(c): "unlawful for any person who is not the parent, spouse or legally
appointed guardian of a minor to represent himself as" one "for the purpose of
enabling the minor to enter or remain in a dance hall". `a`: the minor. -/
def falseGuardianOffense (a : Attendee) (isParentSpouseOrGuardian representsSelfAsOne
    toEnableEntryOrStay : Bool) (e : DanceExemptions := {}) : Bool :=
  !e.any && (a.isMinor && !isParentSpouseOrGuardian && representsSelfAsOne && toEnableEntryOrStay)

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
in a teenage dance hall after 8:00 p.m. unless accompanied by a parent or legal
guardian". A spouse does not count, and the words are "person", not "minor".
"After" excludes 8:00 p.m. The text states no end: staying past the lawful
closing (§ 5-56(b)) is still remaining after 8:00 p.m. **A choice:** the night
runs until the hall may next open, at noon. -/
def teenCurfew56c (k : NightKind) (a : Attendee) (m : Nat) (e : DanceExemptions := {}) : Bool :=
  !e.any && (decide (a.age < teenCutoffAge k) && !a.accompanied && a.permitted &&
    decide (hm 20 0 < m ∨ m ≤ hm 12 0))

/-- § 5-56(d): "All persons over 20 years of age shall be refused admission ...
unless they are a parent or legal guardian accompanying a minor". -/
def mustRefuseOver20 (a : Attendee) (e : DanceExemptions := {}) : Bool :=
  !e.any && (decide (20 < a.age) && !a.accompanyingMinor)

/-- § 5-56(e): "The sale, consumption, or possession of any alcoholic beverages on
the premises of a teenage dance hall is prohibited, and no one under the
influence of any alcoholic beverage or showing any evidence thereof shall be
admitted". -/
def teenAlcoholViolation (soldConsumedOrPossessed admitted underInfluence showsEvidence : Bool)
    (e : DanceExemptions := {}) : Bool :=
  !e.any && (soldConsumedOrPossessed || (admitted && (underInfluence || showsEvidence)))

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

/-- § 5-71(a): "unlawful to conduct any public dance or teenage dance ... unless
and until the dance hall has been issued a license"; "this section shall not
apply to a facility or dance prescribed in section 5-59". -/
def unlicensedDanceOffense (publicOrTeen licensed : Bool) (e : DanceExemptions) : Bool :=
  publicOrTeen && !licensed && !e.any

/-- § 5-71(b): "unlawful for any person to dance at any unlicensed dance hall". -/
def dancingAtUnlicensedOffense (dances licensed : Bool) (e : DanceExemptions := {}) : Bool :=
  !e.any && (dances && !licensed)

/-- § 5-71(b): the "owner, proprietor or operator of an unlicensed dance hall who
suffers or permits any person to dance therein". -/
def ownerUnlicensedDancingOffense (licensed someoneDances suffersOrPermits : Bool)
    (e : DanceExemptions := {}) : Bool :=
  !e.any && (!licensed && someoneDances && suffersOrPermits)

/-- § 5-72(1): the corporate owners to be named: "each person who owns 20 percent
or more interest in the corporation". -/
def mustListOwner (percent : Nat) : Bool := 20 ≤ percent

/-- § 5-73: no license unless the premises comply with health, sanitation, fire
safety and the Construction Code, "notwithstanding" everything else; § 5-78:
issued "when all conditions of this article have been satisfied". -/
def danceLicenseIssues (applicationApproved premisesComply : Bool) : Bool :=
  applicationApproved && premisesComply

/-- § 5-76(b)–(d): paying, or soliciting pay, for "the privilege of dancing with a
minor" is unlawful whatever the minor's role and whoever takes the money, and
even where the dance comes bundled with food or drink. -/
def taxiDancingOffense (partnerAge : Nat) (valueForDancing : Bool)
    (disabilitiesRemoved : Bool := false) (e : DanceExemptions := {}) : Bool :=
  !e.any && (decide (partnerAge < minorAge) && !disabilitiesRemoved && valueForDancing)

/-- § 5-76(a), (d): the licensee or operator may not "suffer or permit a minor to
engage in" taxi, dollar or pony dancing, or any activity in which pay is accepted
or solicited for dancing with a minor (`valueForDancing`). -/
def operatorTaxiDancingOffense (partnerAge : Nat) (valueForDancing suffersOrPermits : Bool)
    (disabilitiesRemoved : Bool := false) (e : DanceExemptions := {}) : Bool :=
  taxiDancingOffense partnerAge valueForDancing disabilitiesRemoved e && suffersOrPermits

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

/-- § 5-80: the license "shall be posted by the licensee in a conspicuous place at
or near the entrance" where the public may easily view it during hours of
operation, and so must the complete dress code if one is required. Each
`...Posted` input is posting in that manner. -/
def postingViolation (licensed licensePosted requiresDressCode dressCodePosted : Bool)
    (e : DanceExemptions := {}) : Bool :=
  !e.any && ((licensed && !licensePosted) || (requiresDressCode && !dressCodePosted))

/-- § 5-81: "personal to the licensee and shall not be assignable to any other
person or transferable to any other location". -/
def danceLicenseValidFor (licensee site holder place : Nat) : Bool :=
  licensee == holder && site == place

/-- § 5-83: "valid for a one-year term from the date of issuance": the term ends on
the anniversary. A year is "a calendar year" (§ 1-2), not 365 days.
**A choice:** from 29 February the anniversary is 1 March (`Common.anniversary`). -/
def danceLicenseExpiry (issued : Day) : Day := anniversary issued 1

/-- § 5-83: renewal is applied for "not more than 30 days and not less than 10
days prior to the expiration". `daysBefore`: days before expiration. -/
def renewalTimely (daysBefore : Nat) : Bool := decide (10 ≤ daysBefore ∧ daysBefore ≤ 30)

/-- § 5-84(b)(3): "convicted of violating any of the provisions of this article
on two or more occasions within the term of the license or ... within the 24
month period immediately preceding the date of application". `convictions`: the
days of conviction; `termStart`: the day the current license issued. **A choice:**
the term runs from that day up to the anniversary; the 24 calendar months run
from the same date two years before the application, that day included, up to
the application, its day excluded. -/
def convictionGround (convictions : List Day) (termStart application : Day) : Bool :=
  decide (2 ≤ (convictions.filter fun c =>
    termStart.n ≤ c.n ∧ c.n < (danceLicenseExpiry termStart).n).length) ||
  convictions.any fun c => (minusYears application 2).n ≤ c.n ∧ c.n < application.n

/-- What may be done to a license (§§ 5-76(e), 5-84(b)). -/
inductive LicenseAction where
  | deny | revoke | suspend | refuseRenewal
  deriving DecidableEq, Repr

/-- § 5-84(b): "denied, revoked, suspended, or refused for renewal" after notice and
hearing if "(1) The license was issued through error; (2) The applicant or
licensee provided materially false or incomplete information on the license
application; or (3)" the convictions (`convictionGround`). § 5-76(e): any
violation of § 5-76, convicted or not, "constitutes grounds for the revocation of
or refusal of renewal". -/
def danceLicenseGround (act : LicenseAction)
    (issuedThroughError falseOrIncompleteInfo convicted taxiDancingViolation : Bool) : Bool :=
  issuedThroughError || falseOrIncompleteInfo || convicted ||
    (taxiDancingViolation && (act == .revoke || act == .refuseRenewal))

/-- § 5-84(d): "wait a period of one year from the date the denial, revocation,
or refusal of renewal becomes final before becoming eligible to reapply": the
calendar year of § 1-2, to the anniversary. -/
def mayReapply (finalDay today : Day) : Bool := decide ((anniversary finalDay 1).n ≤ today.n)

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
directly into any residence, apartment house, boarding house or rooming house".
A Bool input: whether light shines directly into any of the four. -/
def lightsOffense (shinesIntoDwelling : Bool) : Bool := shinesIntoDwelling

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
  /-- (i) "equivalent protection" in place of the rail -/
  equivalentProtection : Bool := false
  /-- (e) the ceiling is open steel truss; joist construction needs no baffle -/
  openSteelTruss : Bool := true
  /-- (d) each opening in the rear and side walls: board inches, steel 1/16 in -/
  openings : List (Nat × Nat) := []
  /-- (f) each exposed steel girder: its distance from the firing position in
  inches, horizontal or vertical whichever is less, and whether boards protect it -/
  girders : List (Nat × Bool) := []
  /-- (h) how far the housing extends beyond the face of a vertical stop plate -/
  faceHousingInches : Nat := 0
  deriving DecidableEq, Repr

/-- § 5-118(c): walls of "not less than six-inch masonry or solid concrete", or
wood stud "faced with one inch boards, backed with one-quarter-inch steel plate". -/
def wallsOk (g : Gallery) : Bool :=
  decide (6 ≤ g.masonryInches) || decide (1 ≤ g.boardInches ∧ 4 ≤ g.steelSixteenths)

/-- § 5-118(d): "All openings of any nature in the rear and side walls shall be
protected with one inch board backed by a one-quarter inch steel plate." -/
def openingsOk (g : Gallery) : Bool := g.openings.all fun o => decide (1 ≤ o.1 ∧ 4 ≤ o.2)

/-- § 5-118(e): "Open steel truss ceilings shall be protected by a one-quarter inch
steel baffle plate ... not less than five feet in depth ... Baffle plates less
than 15 feet from the firing position shall be protected with one inch boards." -/
def baffleOk (g : Gallery) : Bool :=
  !g.openSteelTruss ||
  (decide (4 ≤ g.baffleSixteenths ∧ 60 ≤ g.baffleDepthInches) &&
    (decide (180 ≤ g.baffleDistInches) || g.baffleBoarded))

/-- § 5-118(f): "Exposed steel girders less than 15 feet (horizontal or vertical)
from the firing position shall be protected with one inch boards." **A choice:**
less than 15 feet either way is enough. -/
def girdersOk (g : Gallery) : Bool := g.girders.all fun x => decide (180 ≤ x.1) || x.2

/-- § 5-118(g), (h): an inclined stop plate of 1/4 inch, at 45 degrees, "not less
than eight inches beyond the outer ring", housed "not less than one foot beyond
the top edge", over "not less than six inches of sand". A vertical plate in place
on October 23, 1957 is accepted on the same terms, "except that" it needs 5/16
inch and housing "not less than three feet beyond the face". **A choice:** the
three feet beyond the face takes the place of the one foot beyond the top edge,
as 5/16 inch takes the place of 1/4 inch. -/
def stopPlateOk (g : Gallery) : Bool :=
  decide (8 ≤ g.stopExtendInches ∧ 6 ≤ g.sandInches) &&
  if g.vertical1957 then decide (5 ≤ g.stopSixteenths ∧ 36 ≤ g.faceHousingInches)
  else decide (4 ≤ g.stopSixteenths ∧ g.stopAngle = 45 ∧ 12 ≤ g.housingInches)

/-- § 5-118(i): "36-inch guard rails or equivalent protection". -/
def railOk (g : Gallery) : Bool := decide (36 ≤ g.railInches) || g.equivalentProtection

/-- § 5-118(c)–(i), the measurable specifications. § 5-122: they "shall not be
applicable to mechanically operated or coin-operated indoor trap ranges". -/
def galleryOk (g : Gallery) (indoorTrap : Bool := false) : Bool :=
  indoorTrap ||
  (wallsOk g && openingsOk g && baffleOk g && girdersOk g && stopPlateOk g && railOk g)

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

/-- § 5-120(c): "to possess or cause to be discharged" at a shooting gallery "any
rifle or pistol ammunition which is not authorized to be discharged" there by the
article and the gallery's permit. `round`: the cartridge (rifle or pistol, its
calibre, and whether more powerful than .22 long rifle rim fire), authorized as
the firearm for it would be; so, as in `gunAllowed`, a special permit's
cartridge-power limit is not modelled. -/
def ammunitionOffense (possessesOrCausesDischarge : Bool) (round : Gun) (specialMax : Option Nat)
    (indoorTrap : Bool) : Bool :=
  possessesOrCausesDischarge && !gunAllowed round specialMax indoorTrap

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
  /-- the nearest street, alley, public grounds or business district "back of any
  gun position" -/
  backPublic : Nat := distPublic
  /-- the nearest house back of any gun position -/
  backHouse : Nat := distHouse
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
grounds, business district or house", or for a club operating before annexation
"a distance of not less than 150 feet back of any gun position" to the nearest of
them, with safety found assured after inspection. **A choice:** exactly 300 yards
is "within 300 yards". The 150 feet is measured behind the gun positions only. -/
def standardDistanceOk (c : SkeetClub) : Bool :=
  decide (900 < c.distPublic ∧ 900 < c.distHouse) ||
  (c.preAnnexation && c.safetyAssured && decide (150 ≤ c.backPublic ∧ 150 ≤ c.backHouse))

/-- § 5-124, the tethered exception read as written: "no additional distance
requirements with reference to streets, alleys, public grounds or business
district" — houses are not named, so the house distance stays. -/
def distanceOkHouseStays (c : SkeetClub) : Bool :=
  standardDistanceOk c ||
  (tetheredQualifies c && (decide (900 < c.distHouse) ||
    (c.preAnnexation && c.safetyAssured && decide (150 ≤ c.backHouse))))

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

/-- § 5-161: a contrivance "designed, made, and adopted for bona fide amusement
purposes that rewards the player exclusively with noncash merchandise" within the
cap. -/
def isRedemptionMachine (charge prize : Cents) (noncashOnly bonaFideAmusement : Bool) : Bool :=
  bonaFideAmusement && noncashOnly && decide (prize ≤ prizeCap charge)

/-- § 5-161 "Game room means a building, facility, or other place that contains six
or more amusement redemption machines." -/
def isGameRoom (machines : Nat) : Bool := 6 ≤ machines

/-- § 5-161 "Game room owner", item (3): a shareholder "that holds more than ten
percent of the outstanding shares". -/
def ownerByShares (percent : Nat) : Bool := 10 < percent

/-- § 5-162(a): an owner or operator may not run a game room without a city
license, and a county permit if required. `exempt`: § 5-189's "bona fide
fraternal organizations and lodges, social clubs or social gatherings in private
residences for the sole purpose of sociability and amusement". **A choice:**
§ 5-189 says "This division", which is Division 3, while § 5-162 is in Division 1;
it is read as "this article", as § 5-188's "this division" is. By the words,
`exempt` would be `false` here. -/
def gameRoomOffense (gameRoom cityLicense countyRequired countyPermit exempt : Bool) : Bool :=
  gameRoom && !exempt && (!cityLicense || (countyRequired && !countyPermit))

/-- § 5-162(b): a place "where persons are permitted to play at any game of
dominoes, cards or other games", where money, its equivalent or a check or counter
is paid or received for the use or privilege, "or where memberships are sold" for
it, may not be run without a license, however many machines it has. `exempt` as
in `gameRoomOffense`. -/
def cardRoomOffense (playPermitted paidToPlay membershipSoldToPlay licensed exempt : Bool) : Bool :=
  playPermitted && (paidToPlay || membershipSoldToPlay) && !licensed && !exempt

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

/-- § 5-171: "This division shall apply to game rooms with only a city license."
**A choice:** the room holds a city license and no county permit, as the words
read. They could also mean a room that needs only a city license, licensed or
not: § 5-178 speaks of inspections "related to obtaining permits or licenses",
and on the reading taken an unlicensed room escapes this division's window and
access rules (it still offends § 5-162(a)). -/
def division2Applies (gameRoom countyPermit cityLicense : Bool) : Bool :=
  gameRoom && cityLicense && !countyPermit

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

/-- § 5-175(b): "to provide transparent glass in each game room window"; not for
"game rooms without any random generator machines". -/
def windowGlassViolation (gameRoom : Bool) (rgms : Nat) (everyWindowTransparent : Bool) : Bool :=
  gameRoom && decide (0 < rgms) && !everyWindowTransparent

/-- § 5-175(c): "Unless otherwise excepted", no person may "cover the windows of a
game room or other location with a random generator machine or otherwise block or
obscure the full view through such window" of the machine's screen and controls.
Covering the windows is named as an act of its own. -/
def windowBlockingOffense (rgms : Nat) (coversWindows blocksViewOfScreenAndControls excepted : Bool) :
    Bool :=
  !excepted && decide (0 < rgms) && (coversWindows || blocksViewOfScreenAndControls)

/-- § 5-175(d): six or more random generator machines only in a game room with "not
fewer than two windows or transparent walls or panels ... that permit a clear,
unobstructed view of both the interior of the game room and each random generator
machine", by a person outside in a publicly accessible area whenever the room is
in operation (`viewFromPublicArea`). `wallsOrPanels`: transparent walls or
panels, which serve in place of windows. **A choice:** "two" counts windows,
walls and panels together, and the view is asked of windows too. Returns whether
(d) is met. -/
def sixOrMoreNeedTwoWindows (rgms windows : Nat) (viewFromPublicArea : Bool)
    (wallsOrPanels : Nat := 0) : Bool :=
  rgms < 6 || (decide (2 ≤ windows + wallsOrPanels) && viewFromPublicArea)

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
def danceHallViolation (f : DanceHallFacts) (e : DanceExemptions := {}) : Bool :=
  !e.any && (!(f.codeCompliant || f.annexedException) || f.permitsIllegal || f.sleepingRooms ||
    !f.toiletsForEachSex || f.staffMingle || f.entryRefused)

/-- § 5-125: every licensed skeet club or gallery "shall be at all times open for
inspection", subject to constitutional limits (b). § 5-138: the chief inspects
before licensing. -/
def skeetInspectionOffense (refused constitutionallyPermitted : Bool) : Bool :=
  refused && constitutionallyPermitted

/-- §§ 5-136, 5-137, 5-140: a skeet club or gallery license issues on written
application, a certificate of occupancy, the chief's finding of compliance and
payment of the fee. § 5-141(a): an indoor trap range must also submit plans and a
description of the premises, "describe the nature, size and muzzle velocity of
the firearms", and "affirmatively disclose" that walls, floor and ceiling are
thick enough to stop what those firearms fire. -/
def skeetLicenseIssues (application certOccupancy compliant feePaid : Bool)
    (indoorTrap plansFiled : Bool)
    (premisesDescribed firearmsDescribed thicknessDisclosed : Bool := false) : Bool :=
  application && certOccupancy && compliant && feePaid &&
    (!indoorTrap || (plansFiled && premisesDescribed && firearmsDescribed && thicknessDisclosed))

/-- § 5-144: a license "shall expire on the thirty-first day of December of the
year for which issued". **A choice:** it is good through that day. -/
def skeetLicenseCurrent (licenseYear : Nat) (today : Day) : Bool :=
  decide ((date licenseYear 1 1).n ≤ today.n ∧ today.n ≤ (date licenseYear 12 31).n)

/-- § 5-136: "unlawful for a person to establish, maintain or operate ... a skeet
club or shooting gallery without having first secured a license". `licenseYear`:
the year of the license held, if any. The exceptions are §§ 5-117 and 5-136
(`articleVExempt`). -/
def unlicensedRangeOffense (establishesMaintainsOrOperates : Bool) (licenseYear : Option Nat)
    (today : Day) (publicOwned peaceOfficersOnly rotc : Bool) : Bool :=
  establishesMaintainsOrOperates && !articleVExempt publicOwned peaceOfficersOnly rotc &&
    match licenseYear with
    | none => true
    | some y => !skeetLicenseCurrent y today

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

/-- § 5-186: the article "shall not be construed to authorize or permit" any
machine "prohibited by the constitution of this state or Chapter 47 of the Texas
Penal Code". Whether the article can authorize a machine at all; it does not make
a license a condition of a machine's lawfulness. -/
def articleMayAuthorize (prohibitedByPenalCode47 prohibitedByConstitution : Bool) : Bool :=
  !prohibitedByPenalCode47 && !prohibitedByConstitution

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
example : ({ site := 7, firstDay := 10, lastDay := 14 } : CarnivalPermit).covers 7 14 = true := by decide
example : ({ site := 7, firstDay := 10, lastDay := 14 } : CarnivalPermit).covers 7 15 = false := by decide
example : carnivalOffense true (some { site := 7, firstDay := 10, lastDay := 14 }) 8 12 = true := by
  decide
/-- Placed on day 9, the application's placement date, the carnival is no offense;
operating it that day is one. -/
example :
    let p : CarnivalPermit := { site := 7, firstDay := 10, lastDay := 14, placedDay := 9, removedDay := 15 }
    carnivalOffense true (some p) 7 9 (operating := false) = false ∧
    carnivalOffense true (some p) 7 9 = true ∧
    carnivalOffense true (some p) 7 8 (operating := false) = true := by decide
/-- A fixed (not traveling) set of rides is no "carnival" under § 5-16(2). -/
example : isCarnival false 5 = false := by decide

/-! ### Article III -/

/-- Under the literal reading of § 5-51(b), between 8 p.m. and 8 a.m., whenever
§ 5-56(c) bars a "minor" who has no spouse with her from a teenage hall,
§ 5-51(b) already bars the operator from permitting it. -/
theorem literal_51b_swallows_56c (k : NightKind) (a : Attendee) (m : Nat)
    (hr : a.disabilitiesRemoved = false) (hs : a.withSpouse = false) (hn : lateWindow m = true)
    (h : teenCurfew56c k a m = true) : operatorOffense51bLiteral .classB a m = true := by
  have hk : teenCutoffAge k ≤ 17 := by cases k <;> decide
  simp only [teenCurfew56c, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
  obtain ⟨_, ⟨⟨h1, h2⟩, h3⟩, _⟩ := h
  have hage : a.age < minorAge := by simp only [minorAge]; omega
  simp [operatorOffense51bLiteral, Attendee.isMinor, Attendee.accompanied51, DanceExemptions.any,
    hage, hr, hs, h2, h3, hn]

/-- What § 5-56(c) reaches that the literal § 5-51(b) does not: a 16-year-old with
only a spouse, a 16-year-old whose disabilities a court has removed, and a
14-year-old still there at 9 a.m. -/
theorem curfew_reaches_beyond_51b :
    let spouse : Attendee := { age := 16, accompanied := false, withSpouse := true }
    let freed : Attendee := { age := 16, accompanied := false, disabilitiesRemoved := true }
    let late : Attendee := { age := 14, accompanied := false }
    teenCurfew56c .schoolNight spouse (hm 21 0) = true ∧
    operatorOffense51bLiteral .classB spouse (hm 21 0) = false ∧
    teenCurfew56c .schoolNight freed (hm 21 0) = true ∧
    operatorOffense51bLiteral .classB freed (hm 21 0) = false ∧
    teenCurfew56c .holidayNight late (hm 9 0) = true ∧
    operatorOffense51bLiteral .classB late (hm 9 0) = false := by decide

/-- Still in the hall at 1:30 a.m. is still "after 8:00 p.m.". -/
example : teenCurfew56c .holidayNight { age := 14, accompanied := false } (hm 1 30) = true := by
  decide

/-- A court-emancipated 17-year-old is no "minor" (§ 5-46). -/
example :
    let a : Attendee := { age := 17, accompanied := false, disabilitiesRemoved := true }
    minorOffense51a .classA a (hm 21 0) = false ∧
    operatorOffense51bLiteral .classA a (hm 21 0) = false ∧
    taxiDancingOffense 17 true (disabilitiesRemoved := true) = false := by decide

/-- § 5-76(a) asks that the licensee or operator suffered or permitted it; (b) and
(c) do not. -/
example : taxiDancingOffense 16 true = true ∧ operatorTaxiDancingOffense 16 true false = false ∧
    operatorTaxiDancingOffense 16 true true = true := by decide

/-- A spouse satisfies § 5-51; a minor who slips in unpermitted offends, the
operator does not. -/
example :
    minorOffense51a .classA { age := 17, accompanied := false, withSpouse := true } (hm 21 0) = false ∧
    minorOffense51a .classA { age := 16, accompanied := false, permitted := false } (hm 21 0) = true ∧
    operatorOffense51bLiteral .classA { age := 16, accompanied := false, permitted := false }
      (hm 21 0) = false := by decide

/-- No § 5-59 dance or place is reached by any of these Article III tests. -/
theorem exemption_defeats_article (e : DanceExemptions) (h : e.any = true) (c : HallClass)
    (k : NightKind) (a : Attendee) (m n : Nat) (x y z w : Bool) (f : DanceHallFacts) :
    minorOffense51a c a m e = false ∧ operatorOffense51bLiteral c a m e = false ∧
    operatorOffense51bHeading c a m e = false ∧ falseGuardianOffense a x y z e = false ∧
    teenCurfew56c k a m e = false ∧ mustRefuseOver20 a e = false ∧
    teenAlcoholViolation x y z w e = false ∧ dancingAtUnlicensedOffense x y e = false ∧
    ownerUnlicensedDancingOffense x y z e = false ∧ taxiDancingOffense n x y e = false ∧
    operatorTaxiDancingOffense n x y z e = false ∧
    postingViolation x y z w e = false ∧ danceHallViolation f e = false := by
  simp [minorOffense51a, operatorOffense51bLiteral, operatorOffense51bHeading,
    falseGuardianOffense, teenCurfew56c, mustRefuseOver20, teenAlcoholViolation,
    dancingAtUnlicensedOffense, ownerUnlicensedDancingOffense, taxiDancingOffense,
    operatorTaxiDancingOffense, postingViolation, danceHallViolation, h]

/-- A private dance: the 16-year-old alone at 9 p.m. is no offense. -/
example : minorOffense51a .classA { age := 16, accompanied := false } (hm 21 0)
    { privateDance := true } = false := by decide

/-- An adult friend posing as guardian (§ 5-51(c)); beer on a teenage hall's
premises, or an intoxicated patron admitted (§ 5-56(e)); dancing at an unlicensed
hall (§ 5-71(b)); a license kept in the back office (§ 5-80). -/
example :
    falseGuardianOffense { age := 16, accompanied := false } false true true = true ∧
    teenAlcoholViolation true false false false = true ∧
    teenAlcoholViolation false true true false = true ∧
    dancingAtUnlicensedOffense true false = true ∧
    ownerUnlicensedDancingOffense false true true = true ∧
    postingViolation true false false false = true := by decide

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

/-- In a Class A hall the minor's own offense and the operator's coincide, when the
operator permitted the attendance. -/
theorem class_A_minor_and_operator (a : Attendee) (m : Nat) (h : a.permitted = true) :
    minorOffense51a .classA a m = operatorOffense51bHeading .classA a m := by
  simp [minorOffense51a, operatorOffense51bHeading, operatorOffense51bLiteral, h, Bool.and_assoc]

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
  simp [mustRefuseOver20, DanceExemptions.any, legalDrinkingAge, h]; omega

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

/-- One conviction in the 24 months before application is a ground, one earlier
in the same month included; one more than 24 months old is not, though it fell 24
month-numbers back. Two within the term are a ground at any later date. -/
example : convictionGround [date 2026 6 1] (date 2026 1 1) (date 2026 6 20) = true := by decide
example : convictionGround [date 2024 6 1] (date 2024 1 1) (date 2026 6 30) = false := by decide
example : convictionGround [date 2024 6 30] (date 2024 1 1) (date 2026 6 30) = true := by decide
example : convictionGround [date 2023 2 1, date 2023 3 1] (date 2023 1 1) (date 2026 6 30) = true := by
  decide

/-- A license issued through error may be revoked without any conviction; a taxi
dancing violation supports revocation, not denial, without one. -/
example : danceLicenseGround .revoke true false false false = true ∧
    danceLicenseGround .revoke false false false true = true ∧
    danceLicenseGround .deny false false false true = false := by decide

/-- A denial final on 1 March 2027: reapplication opens on 1 March 2028, not 365
days later on 29 February. A license issued that day expires on the same date. -/
example : mayReapply (date 2027 3 1) (date 2028 2 29) = false ∧
    mayReapply (date 2027 3 1) (date 2028 3 1) = true ∧
    danceLicenseExpiry (date 2027 3 1) = date 2028 3 1 := by decide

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
three feet beyond its face: the same 1/4-inch plate passes when inclined and
fails when vertical. A figure measured beyond the top edge does not stand in for
the one measured beyond the face, and a vertical plate is not asked for it. -/
theorem vertical_plate_stricter :
    galleryOk sampleGallery = true ∧
    stopPlateOk { sampleGallery with vertical1957 := true } = false ∧
    stopPlateOk { sampleGallery with
      vertical1957 := true, stopSixteenths := 5, faceHousingInches := 36 } = true ∧
    stopPlateOk { sampleGallery with
      vertical1957 := true, stopSixteenths := 5, housingInches := 0,
      faceHousingInches := 36 } = true ∧
    stopPlateOk { sampleGallery with
      vertical1957 := true, stopSixteenths := 5, housingInches := 36,
      faceHousingInches := 6 } = false := by decide

/-- A joist ceiling needs no baffle (§ 5-118(e)); equivalent protection serves for
the rail ((i)); a bare side-wall doorway ((d)) or a bare girder 5 feet away ((f))
fails; an indoor trap range is outside § 5-118 (§ 5-122). -/
example :
    galleryOk { sampleGallery with
      openSteelTruss := false, baffleSixteenths := 0, baffleDepthInches := 0 } = true ∧
    galleryOk { sampleGallery with railInches := 0, equivalentProtection := true } = true ∧
    galleryOk { sampleGallery with openings := [(0, 0)] } = false ∧
    galleryOk { sampleGallery with girders := [(60, false)] } = false ∧
    galleryOk { sampleGallery with masonryInches := 0, railInches := 0 } true = true := by decide

/-- § 5-120(c): a .45 round at a gallery with no special permit. -/
example : ammunitionOffense true ⟨false, 45, true⟩ none false = true ∧
    ammunitionOffense true ⟨false, 45, true⟩ (some 45) false = false := by decide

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
    let c : SkeetClub :=
      { shotgunsOnly := true, shotNumberHalves := 22, calibreThou := 310, tethered := true,
        preAnnexation := false, safetyAssured := false, distPublic := 100, distHouse := 200,
        downrange := 400 }
    distanceOkAllLifted c = true ∧ distanceOkHouseStays c = false := by decide

/-- Exactly 300 yards is "within 300 yards". A club from before annexation with 500
feet behind its guns passes with a house 100 feet to the side. -/
example :
    let c : SkeetClub :=
      { shotgunsOnly := true, shotNumberHalves := 15, calibreThou := 410, tethered := false,
        preAnnexation := false, safetyAssured := false, distPublic := 900, distHouse := 900,
        downrange := 0 }
    standardDistanceOk c = false ∧
    standardDistanceOk { c with
      preAnnexation := true, safetyAssured := true, distHouse := 100, backPublic := 900,
      backHouse := 500 } = true := by decide

/-- § 5-141(a): plans alone do not get an indoor trap range its license. -/
example : skeetLicenseIssues true true true true true true = false ∧
    skeetLicenseIssues true true true true true true true true true = true := by decide

/-- A 2025 license does not cover 2 January 2026 (§§ 5-136, 5-144). -/
example : unlicensedRangeOffense true (some 2025) (date 2025 12 31) false false false = false ∧
    unlicensedRangeOffense true (some 2025) (date 2026 1 2) false false false = true ∧
    unlicensedRangeOffense true none (date 2026 1 2) false false false = true := by decide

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

/-- A device not made for bona fide amusement is no redemption machine. -/
example : isRedemptionMachine 100 500 true true = true ∧
    isRedemptionMachine 100 500 true false = false := by decide

/-- § 5-162(b): a card room charging to play needs a license with no machines. -/
example : cardRoomOffense true true false false false = true := by decide

/-- § 5-175(b)–(d): opaque glass, a blocked screen, two windows with no view in;
two transparent panels, or a window and a panel, serve as two windows. -/
example : windowGlassViolation true 6 false = true ∧ windowGlassViolation true 0 false = false ∧
    windowBlockingOffense 1 false true false = true ∧
    windowBlockingOffense 1 true false false = true ∧ sixOrMoreNeedTwoWindows 6 2 false = false ∧
    sixOrMoreNeedTwoWindows 6 2 true = true ∧
    sixOrMoreNeedTwoWindows 6 0 true (wallsOrPanels := 2) = true ∧
    sixOrMoreNeedTwoWindows 6 1 true (wallsOrPanels := 1) = true ∧
    sixOrMoreNeedTwoWindows 6 0 true (wallsOrPanels := 1) = false := by decide

/-- Five machines is no game room; six is. -/
example : isGameRoom 5 = false ∧ isGameRoom 6 = true := by decide

/-- § 5-175(a) reaches a place with no random generator machines at all. -/
theorem five_or_fewer_includes_zero : fiveOrFewerRuleReaches 0 = true := by decide

/-- A place with three random generator machines and nothing else is not a game
room, so § 5-171 puts it outside Division 2, though § 5-175(a)'s words reach it;
a game room with three of them among its machines is reached. -/
theorem window_rule_outside_division :
    fiveOrFewerRuleReaches 3 = true ∧ isGameRoom 3 = false ∧
    division2Applies (isGameRoom 3) false true = false ∧
    division2Applies (isGameRoom 8) false true = true := by decide

/-- A game room that also holds a county permit is outside Division 2 entirely:
no sign, window or display rule of §§ 5-172 to 5-178 reaches it by § 5-171. -/
example : division2Applies true true true = false := by decide
/-- Nor is an unlicensed game room one "with only a city license". -/
example : division2Applies true false false = false := by decide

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

/-- The article authorizes no machine that either Penal Code ch. 47 or the Texas
Constitution prohibits. -/
theorem article_no_shield (x : Bool) :
    articleMayAuthorize true x = false ∧ articleMayAuthorize x true = false := by
  simp [articleMayAuthorize]

/-- A fraternal lodge with ten machines and no license commits no § 5-162 offense
when § 5-189 is read to reach the whole article (by its words it reaches only
Division 3, and the offense stands). -/
example : gameRoomOffense true false false false true = false := by decide
example : gameRoomOffense true false false false false = true := by decide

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

def carnivalPlacement : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 5-26, 5-29: may a permitted carnival be placed on the \
    property from the placement date of § 5-27(7), before its first operating date?"
  assumed := "Yes: placement is covered from the placement date to the removal date \
    (`CarnivalPermit.coversPlacement`)."

def teenCurfewEnd : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-56(c): until when does the bar on remaining 'after 8:00 \
    p.m.' run?"
  assumed := "Until noon, when the hall may next open (`teenCurfew56c`)."

def dancePeriods : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 5-83, 5-84: how is a year from 29 February counted, is \
    the anniversary within the license term, and is the day 24 months before an \
    application within the 24-month period?"
  assumed := "The anniversary of 29 February is 1 March (`danceLicenseExpiry`, \
    `mayReapply`); the term stops before the anniversary; the day 24 months back is \
    included (`convictionGround`)."

def galleryMeasures : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-118(f), (h): is a girder covered when it is within 15 \
    feet either horizontally or vertically, and does a vertical stop plate's three \
    feet of housing beyond the face replace the one foot beyond the top edge?"
  assumed := "Yes to both (`girdersOk`, `stopPlateOk`)."

def skeetLimits : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 5-124, 5-144: is exactly 300 yards 'within 300 yards', \
    is the grandfathered 150 feet measured only behind the gun positions, and is a \
    license good on December 31?"
  assumed := "Yes to all three (`standardDistanceOk`, `skeetLicenseCurrent`)."

def gameRoomExemption : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-189: does 'This division' exempt lodges, social clubs \
    and private gatherings from the § 5-162 license requirement in Division 1?"
  assumed := "Yes, read as 'this article' (`gameRoomOffense`, `cardRoomOffense`)."

def cityLicenseOnly : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-171: does 'game rooms with only a city license' reach a \
    game room that needs only a city license but has none?"
  assumed := "No (`division2Applies`)."

def windowCount : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 5-175(d): in 'not fewer than two windows or transparent \
    walls or panels ... that permit' a view, does 'two' count walls and panels with \
    windows, and must windows also permit the view?"
  assumed := "Yes to both (`sixOrMoreNeedTwoWindows`)."

theorem windowCount_settled : Settled windowCount := sorry
theorem carnivalPlacement_settled : Settled carnivalPlacement := sorry
theorem teenCurfewEnd_settled : Settled teenCurfewEnd := sorry
theorem dancePeriods_settled : Settled dancePeriods := sorry
theorem galleryMeasures_settled : Settled galleryMeasures := sorry
theorem skeetLimits_settled : Settled skeetLimits := sorry
theorem gameRoomExemption_settled : Settled gameRoomExemption := sorry
theorem cityLicenseOnly_settled : Settled cityLicenseOnly := sorry
theorem minorsAnyHall_settled : Settled minorsAnyHall := sorry
theorem securityCount_settled : Settled securityCount := sorry
theorem shotSize_settled : Settled shotSize := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch05Amusements
