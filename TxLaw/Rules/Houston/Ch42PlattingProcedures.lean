import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 42, Articles I–II: platting and its procedures

Written from the printed code (Supplement No. 92; Chapter 42 as rewritten by
Ord. No. 2013-343 and amended through Ord. No. 2023-801), in three passes:

1. **Types** – where land lies (city or extraterritorial jurisdiction), a
   division of land, a plat's facts, a development, a variance or special
   exception request, a protest.
2. **The text, clause by clause** – the § 42-1 definitions the rules turn on
   (subdivision, class III plat, business day, title report currency, narrow
   lot, mid-rise and high-rise, multi-unit and multi-family residential,
   permanent access easement widths); scope and penalty (§§ 42-2, 42-5); the
   "more restrictive" rules (§§ 42-3, 42-9); building permits and utility
   connections (§§ 42-4, 42-7); when a subdivision plat or development plat
   is required (§§ 42-20 to 42-22); the plat classes (§ 42-23); the general
   plan's term and renewal (§ 42-24); street dedication plats (§§ 42-25,
   42-77); the replat notice trigger and publication period (§ 42-49); plat
   scales (§§ 42-42, 42-44, 42-50, 42-51); submittal times and the director's
   ten days (§ 42-53); doubled fees (§ 42-54); the existing conditions survey
   (§ 42-56); who approves what (§§ 42-70, 42-71, 42-78); deferral limits
   (§§ 42-72 to 42-75); reconsideration (§ 42-79); expiration and extension
   (§ 42-80); variances and special exceptions, and when either needs notice
   (§§ 42-81, 42-82); notice (§ 42-83); and the replat protest and three-fourths
   vote (§ 42-84).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 42-81(f)(1) points to a reserved section.** A general plan escapes the
  § 42-83 notice if it "does not request or require a variance from section
  42-135"; § 42-135 is reserved, so no general plan can request such a
  variance and every general plan variance escapes notice
  (`general_plan_variances_never_noticed`). The editor's note to § 42-134
  ("Formerly § 42-135") shows the reference was left behind when street
  extension was renumbered; read as § 42-134, general plans that seek a
  street-extension variance would need notice.
* **§ 42-25's exception is empty.** "Except as provided in this section, a
  street dedication plat shall not be approved unless the commission
  previously has approved a general plan"; the section provides no exception
  (`street_dedication_exception_is_empty`), and § 42-77 allows none.
* **"Class III" by definition and by option.** § 42-1 defines a class III plat
  as one "that is not a Class I plat or a Class II plat", and a class I or II
  plat as one meeting § 42-23; § 42-23(b) lets an applicant whose plat meets
  those criteria submit it "as a class III plat". By the definition such a
  plat is a class II plat and cannot be class III
  (`class_three_by_option_is_not_class_three_by_definition`). This is a
  drafting tension, not a live contradiction: § 42-1's definitions yield where
  "the context of their usage clearly indicates another meaning", and
  § 42-23(a) makes classes I and II "optional", so the applicant's election
  decides.
* **An amending plat that adds a street.** § 42-23(d) makes every amending
  plat a class I plat; § 42-23(b) requires a class III plat for any
  subdivision proposing a new street (`amending_plat_two_classes`). State law
  (Local Government Code § 212.016) limits what an amending plat may do, which
  likely closes this in practice.
* **A vacating plat with no street meets class II**, yet § 42-23(b) requires
  class III for it (`vacating_plat_two_classes`). Closed by the text: § 42-23(a)
  allows class I or II only "in lieu of" class III where the plat "meets the
  qualifications of this section", and (b) expressly requires class III.
* **Deferral clocks agree.** §§ 42-72 to 42-74 count 30 days "from the filing
  date", § 42-75 "from the date of initial commission consideration"; § 42-1
  defines the filing date as the day the plat is presented on the commission's
  agenda, so the two clocks are the same (`deferral_clocks_agree`).
* **Special minimum lot size areas** may hold 500 lots in one plat but only
  400 across several (`one_plat_allows_more_lots`).

Choices, each marked "**A choice:**" where made: "within N days" counts from
the next day (§ 1-2); areas in square feet; months are calendar months added
to the date; holidays are inputs to "business day"; any replat is a
subdivision, whatever the number, size or purpose of its parts, even one that
combines lots or would fall in the five-acre exclusion.

Not modelled: drawing and content requirements of applications (§§ 42-40 to
42-48 and 42-50 to 42-52 beyond the title report, solid waste plan, recordation
items, scales and fees), forms (§ 42-8),
judicial remedies (§ 42-6), and every judgment the commission makes (hardship,
"reasonable use", "special circumstances"), which are inputs. Chapter 42
penalties are those of § 1-6 inside the city only (§ 42-5). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch42PlattingProcedures

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections chapter 42 cites or follows: Local Government Code ch. 212
(municipal plat approval, § 212.009 the 30-day period, § 212.015 replats, § 212.016
amending plats) and ch. 42 (extraterritorial jurisdiction). -/
def cites : List (Code × String) :=
  [(.LG, "212.002"), (.LG, "212.009"), (.LG, "212.015"), (.LG, "212.016"), (.LG, "42.021")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["42-1", "42-2", "42-3", "42-4", "42-5", "42-7", "42-9", "42-20", "42-21", "42-22",
   "42-23", "42-24", "42-25", "42-40", "42-42", "42-44", "42-45", "42-49", "42-50", "42-51",
   "42-53", "42-54", "42-55", "42-56", "42-70", "42-71", "42-72", "42-73", "42-74", "42-75",
   "42-76", "42-77", "42-78", "42-79", "42-80", "42-81", "42-82", "42-83", "42-84"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- Where land lies. -/
inductive Place where
  | city | etj
  deriving DecidableEq, Repr

/-- One acre in square feet. -/
def acre : Nat := squareFeetPerAcre

/-! ## 2. The text -/

/-! ### § 42-1: definitions the rules turn on -/

/-- § 42-1 "Business day means any day of the week except for Saturday, Sunday, any
legal holiday, or any other day on which city offices are closed." Weekday Monday `0`
to Sunday `6`; holidays and closures are an input. This is `Common.isBusinessDay`, used as is. -/
example : isBusinessDay noHolidays (date 2026 12 11) = true ∧
    isBusinessDay noHolidays (date 2026 12 12) = false ∧
    isBusinessDay (fun d => d == date 2026 12 10) (date 2026 12 10) = false := by decide

/-- § 42-1 "A title report shall be current if it certifies that the records were
examined not more than 30 days from the date of the application". -/
def titleReportCurrent (examined application : Day) : Bool :=
  examined.n ≤ application.n && withinDaysStrict examined application 30

/-- § 42-1 "Narrow lot means a lot that has less than 44 feet of frontage". -/
def narrowLot (frontageFt : Nat) : Bool := frontageFt < 44

/-- § 42-1 "High-rise means a structure greater than 75 feet in height measured from grade
to the finished floor of the highest habitable floor, or to the highest floor of a parking
garage." -/
def highRise (topFloorFt : Nat) : Bool := 75 < topFloorFt

/-- § 42-1 "Mid-rise means a structure 65 feet or greater measured from grade to the top of
structure but less than a high-rise". Two different measurements. -/
def midRise (topOfStructureFt topFloorFt : Nat) : Bool :=
  65 ≤ topOfStructureFt && !highRise topFloorFt

/-- § 42-1 "Multi-family residential means ... an aggregate of three or more dwelling units". -/
def multiFamily (units : Nat) : Bool := 3 ≤ units

/-- § 42-1 "Multi-unit residential (MUR) means the use of property located within the city
boundary ... containing an aggregate of three to eight dwelling units". -/
def multiUnit (p : Place) (units : Nat) : Bool := p == .city && 3 ≤ units && units ≤ 8

/-- § 42-1 "Type 1 permanent access easement shall mean a permanent access easement at least
50 feet in width"; "Type 2 ... at least 28 feet in width"; a permanent access easement
"provides for vehicular access to three or more single-family residential units". -/
def paeType1Width (w : Nat) : Bool := 50 ≤ w
def paeType2Width (w : Nat) : Bool := 28 ≤ w
def isPAEServing (units : Nat) : Bool := 3 ≤ units

/-- § 42-1 "Shared driveway ... provides access to two or more single-family residential lots". -/
def isSharedDrivewayServing (lots : Nat) : Bool := 2 ≤ lots

/-- § 42-1 "Single-family residential means the use of a lot with one building ... containing
not more than two separate unit[s] ... A lot upon which is located a free-standing building
containing one dwelling unit and a detached second dwelling unit of not more than 1500 square
feet shall also be considered single-family residential." -/
def singleFamily (unitsInBuilding : Nat) (detachedSecondSqFt : Option Nat) : Bool :=
  match detachedSecondSqFt with
  | none => unitsInBuilding ≤ 2
  | some a => unitsInBuilding = 1 && a ≤ 1500

/-- § 42-1 "Special minimum lot size area means the area ... composed of not less than five
contiguous blockfaces and not more than 500 lots within the same subdivision plat or not more
than 400 lots within two or more contiguous subdivision plats." -/
def specialLotSizeAreaOk (blockfaces lots plats : Nat) : Bool :=
  5 ≤ blockfaces && (if plats ≤ 1 then lots ≤ 500 else lots ≤ 400)

/-- § 42-1 "Special minimum building line block [and] special minimum lot size block ... not
less than one blockface and not more than two opposing blockfaces." `opposing`: two blockfaces
face each other; it does not matter for one. -/
def specialBlockOk (blockfaces : Nat) (opposing : Bool := false) : Bool :=
  blockfaces == 1 || (blockfaces == 2 && opposing)

#guard specialBlockOk 1 && specialBlockOk 2 true && !specialBlockOk 2 false &&
  !specialBlockOk 0 && !specialBlockOk 3 true

/-- A division of a tract. -/
structure Division where
  /-- the parts, in square feet -/
  parts : List Nat
  /-- "each part has access to a public street" -/
  allPublicAccess : Bool
  /-- "public improvement is required to be dedicated" -/
  improvementRequired : Bool
  /-- the division is a replat -/
  replat : Bool := false
  /-- the purpose: "to lay out a subdivision of the tract, to lay out suburban, building or other
  lots, or to lay out streets, alleys, squares, parks or other parts of the tract intended to be
  dedicated to public use or for the use of purchasers or owners of lots" -/
  toLayOut : Bool := true
  deriving DecidableEq, Repr

/-- § 42-1 "Subdivision shall mean the division of a tract of land ... into two or more parts
to lay out a subdivision of the tract, to lay out suburban, building or other lots, or to lay out
streets ... A subdivision does not include a division of land into parts greater than five acres,
where each part has access to a public street and no public improvement is required to be
dedicated. A subdivision includes a replat."

**A choice:** a replat is a subdivision whatever the number, size or purpose of its parts, so
one that combines lots, or leaves every part over five acres, still needs a subdivision plat
(`CaseLaw.replatOverFiveAcres`). -/
def isSubdivision (d : Division) : Bool :=
  d.replat ||
  (2 ≤ d.parts.length && d.toLayOut &&
   !(d.parts.all (fun a => 5 * acre < a) && d.allPublicAccess && !d.improvementRequired))

-- A replat combining two lots into one, and one leaving parts over five acres, are subdivisions.
#guard isSubdivision ⟨[10000], true, false, true, true⟩ &&
  isSubdivision ⟨[10 * acre, 10 * acre], true, false, true, true⟩
-- A division for none of the listed purposes is not one.
#guard !isSubdivision ⟨[10000, 10000], true, false, false, false⟩

/-! ### §§ 42-2, 42-5: scope and penalty -/

/-- § 42-2 "This chapter shall apply to all development and subdivision of land within the
city and its extraterritorial jurisdiction." -/
def applies (_ : Place) : Bool := true

/-- § 42-5(a) violations within the city "shall be punishable as provided by section 1-6"
(a fine not exceeding $500), "Each day a violation continues constitutes a separate offense";
(b) outside the city "shall not constitute an offense, and no fine shall be applicable". -/
def maxFine (p : Place) (days : Nat) : Cents :=
  match p with
  | .city => generalMaxFine days
  | .etj => 0

/-! ### §§ 42-3, 42-9: the more restrictive rule -/

/-- § 42-9 "To the extent of any inconsistency, the more restrictive provision shall govern."
§ 42-3: where a county rule "is less restrictive than that contained herein, the standards of
this chapter shall apply; provided, however, to the extent that this chapter conflicts with
any provision of the Harris County Road Law ..., then the provisions of that law ... shall
apply." For a minimum requirement (larger is stricter). -/
def governingMinimum (ch42 other : Nat) (roadLaw : Option Nat) : Nat :=
  match roadLaw with
  | some r => r
  | none => controllingFloor ch42 other

/-! ### §§ 42-4, 42-7: building permits and utilities -/

/-- § 42-4(b)(1) the building official shall not issue a permit "For construction on property
that was subdivided after March 15, 1963 unless the property is included in a subdivision plat
approved and recorded"; (2) "For a development unless there is attached ... a development plat
approved". `subdividedOn`: `none` if never subdivided. -/
def mayIssuePermit (subdividedOn : Option Day) (platRecorded isDevelopment devPlatApproved : Bool) :
    Bool :=
  (match subdividedOn with
   | some d => !(decide ((date 1963 3 15).n < d.n)) || platRecorded
   | none => true) &&
  (!isDevelopment || devPlatApproved)

/-- § 42-7(a) "The building official shall not issue any building permit or other permits
required for the installation of any utility ... to serve: (1) Lots or tracts within the city for
which a subdivision plat has not been properly recorded ... or (2) A development within the city
... for which a development plat has not been properly approved". -/
def mayIssueUtilityPermit (p : Place)
    (lotNeedsPlat platRecorded isDevelopment devPlatApproved : Bool) : Bool :=
  p == .etj || ((!lotNeedsPlat || platRecorded) && (!isDevelopment || devPlatApproved))

/-- § 42-7(b) "The utility official shall not permit any tract of land to receive any service from
the city water or wastewater collection systems unless, at the time of the application for service,
the applicant provides ... satisfactory evidence that the tract of land was subdivided or developed
in compliance with this chapter." Any tract, in the city or outside it. -/
def mayConnectUtility
    (lotNeedsPlat platRecorded isDevelopment devPlatApproved evidenceProvided : Bool) : Bool :=
  (!lotNeedsPlat || platRecorded) && (!isDevelopment || devPlatApproved) && evidenceProvided

/-- § 42-7(c) in the extraterritorial jurisdiction the utility official and the city engineer
"shall not approve any plans" for wastewater, water or storm drainage systems "within any utility
district for which the city has granted its consent for creation or enlargement, unless and until
the provisions of this chapter have been complied with for any tract of land served" by the
district. -/
def mayApproveDistrictPlans (p : Place) (inConsentedDistrict servedTractsComply : Bool) : Bool :=
  !(p == .etj && inConsentedDistrict) || servedTractsComply

-- Outside the city a permit is not barred by (a), but city water or wastewater service is by (b).
#guard mayIssueUtilityPermit .etj true false false false &&
  !mayIssueUtilityPermit .city true false false false
#guard !mayConnectUtility true false false false true &&
  mayConnectUtility true true false false true && !mayConnectUtility true true false false false
#guard !mayApproveDistrictPlans .etj true false && mayApproveDistrictPlans .etj true true &&
  mayApproveDistrictPlans .etj false false

/-! ### §§ 42-20, 42-21: subdivision plat required -/

/-- § 42-21 exceptions: (a) "a reserve tract that is part of a subdivision plat approved ... if
the reserve tract is not encumbered by a one-foot reserve and will not be used for single-family
residential purposes"; (b) "a remainder tract that is included in a general plan"; (c) "the
dedication of a public street ... through a street dedication plat". -/
structure Exceptions21 where
  reserveTract : Bool
  oneFootReserve : Bool
  singleFamilyUse : Bool
  remainderInGeneralPlan : Bool
  streetDedicationPlat : Bool
  deriving DecidableEq, Repr

def excepted (e : Exceptions21) : Bool :=
  (e.reserveTract && !e.oneFootReserve && !e.singleFamilyUse) ||
  e.remainderInGeneralPlan || e.streetDedicationPlat

/-- § 42-20(a) "Except as provided in section 42-21 ..., any subdivision of property in the city
and its extraterritorial jurisdiction shall require a subdivision plat". -/
def subdivisionPlatRequired (d : Division) (e : Exceptions21) : Bool :=
  isSubdivision d && !excepted e

/-! ### § 42-22: development plat -/

/-- A proposed development's facts. -/
structure Development where
  inCBD : Bool
  /-- an alteration: square feet added to the exterior, and whether it encroaches on the
  building line (an encroachment § 42-151 authorizes does not count) -/
  alteration : Bool
  addedSqFt : Nat
  encroaches : Bool
  /-- (3) a compliant detached single-family unit on a recorded or recognized plat -/
  compliantSingleFamily : Bool
  parkingLot : Bool
  /-- (5) a retaining wall, masonry wall or fence, its height in inches -/
  wallHeightIn : Option Nat
  tempClassroom : Bool
  deriving DecidableEq, Repr

/-- § 42-22 exemptions: "(1) ... within the central business district; (2) Alterations ... that
do not increase the exterior square footage by more than 100 square feet and that do not result
in an encroachment ...; (3) ... detached single-family residential unit ...; (4) A parking lot
...; (5) A retaining wall, masonry wall or fence under eight feet high; or (6) ... temporary
classroom building at a public school". -/
def devPlatExempt (x : Development) : Bool :=
  x.inCBD || (x.alteration && x.addedSqFt ≤ 100 && !x.encroaches) || x.compliantSingleFamily ||
  x.parkingLot || (match x.wallHeightIn with | some h => h < 96 | none => false) || x.tempClassroom

/-! ### § 42-23: classes of subdivision plat -/

/-- A subdivision plat's facts. -/
structure Plat where
  newStreet : Bool
  /-- dedication of an easement for public water, wastewater or storm sewer lines -/
  utilityEasement : Bool
  replat : Bool
  /-- a replat that requires notice to adjacent owners under ch. 212 -/
  notifyingReplat : Bool
  vacating : Bool
  amending : Bool
  lots : Nat
  allFrontExistingStreet : Bool
  deriving DecidableEq, Repr

/-- § 42-23(b) "A class III plat is required for subdivisions that require or propose the
creation of any new street or the dedication of any easement for public water, wastewater
collection or storm sewer lines. A class III plat is also required for a vacating plat." -/
def classIIIRequired (p : Plat) : Bool := p.newStreet || p.utilityEasement || p.vacating

/-- § 42-23(c) "A class II plat is a subdivision plat that: (1) Does not require or propose the
creation of any new street; (2) Does not require or propose the dedication of any easement ...;
and (3) Is not a replat that requires notification". -/
def meetsClassII (p : Plat) : Bool := !p.newStreet && !p.utilityEasement && !p.notifyingReplat

/-- § 42-23(d) "A class I plat is a subdivision plat that either meets the four criteria below
or is an amending plat: (1) Creates no more than four lots each fronting on an existing street;
(2) [no new street]; (3) [no easement]; and (4) Is not a replat." -/
def meetsClassI (p : Plat) : Bool :=
  p.amending ||
  (p.lots ≤ 4 && p.allFrontExistingStreet && !p.newStreet && !p.utilityEasement && !p.replat)

/-- § 42-1 "Class III plat means a subdivision plat that is not a Class I plat or a Class II plat." -/
def classIIIByDefinition (p : Plat) : Bool := !meetsClassI p && !meetsClassII p

/-- § 42-23(b) "Subdivisions that do not require or propose the creation of any new street or
the dedication of any easement ... at the option of the applicant ... may be submitted as a
class III plat." Any plat may be submitted as class III. -/
def mayBeSubmittedAsClassIII (_ : Plat) : Bool := true

/-! ### § 42-24: general plan term -/

/-- § 42-24(f)(2): the recorded section "represents the lesser of 20 percent of the total
acreage in the general plan or 25 acres". In acres. -/
def sectionLargeEnough (planAcres sectionAcres : Nat) : Bool :=
  planAcres ≤ 5 * sectionAcres || 25 ≤ sectionAcres

/-- § 42-24(f) "A general plan shall remain in effect for four years from the date of commission
approval"; recording a consistent, large enough section during the effective period "shall
renew the general plan for an additional four years from the expiration date"; so may a street
dedication plat dedicating a major thoroughfare or collector to its connections. "Any amendment
... shall not result in an extension". In months from approval: renewals, each at a month
within the then-current term. -/
def gpExpiry (renewals : List Nat) : Nat :=
  renewals.foldl (fun exp r => if r ≤ exp then exp + 48 else exp) 48

/-! ### §§ 42-25, 42-77: street dedication plats -/

/-- § 42-25 "Except as provided in this section": the exceptions the section provides. -/
def streetDedicationExceptions : List String := []

/-- § 42-25 a street dedication plat "shall not be approved unless the commission previously has
approved a general plan for the area"; § 42-77 approve it iff "consistent with a previously
approved general plan encompassing each street to be dedicated". -/
def streetDedicationApproved (gpApproved consistent : Bool) : Bool :=
  (gpApproved || !streetDedicationExceptions.isEmpty) && consistent

/-! ### §§ 42-40, 42-42, 42-44, 42-45, 42-55: completeness for filing and recording -/

/-- Which application is filed: a class I or class II plat (§ 42-42), or a preliminary (§ 42-43)
or final (§ 42-44) class III plat. -/
inductive PlatApplication where
  | classIorII | preliminaryIII | finalIII
  deriving DecidableEq, Repr

/-- § 42-40(b) "a subdivision plat that is a replat and not subject to the notice provisions of
section 42-49 ... shall also be accompanied by a current title report"; § 42-42(8), for class I
and II plats, "A current title report shall be submitted"; § 42-44(7), for a final class III
plat, "Include a current title report"; § 42-40(d) a single-family subdivision inside the city
needs an approved solid waste collection plan, "a prerequisite to plat approval". -/
def applicationReady (a : PlatApplication) (replat notice49 titleReport : Bool) (p : Place)
    (singleFamily wastePlan : Bool) : Bool :=
  (!(a != .preliminaryIII || (replat && !notice49)) || titleReport) &&
  (!(p == .city && singleFamily) || wastePlan)

-- Class I or II and final class III need a title report; a preliminary only if a non-notice replat.
#guard !applicationReady .classIorII false false false .city false false &&
  !applicationReady .finalIII false false false .city false false &&
  applicationReady .preliminaryIII false false false .city false false &&
  !applicationReady .preliminaryIII true false false .city false false

/-- § 42-45 recordation needs the original drawing, an updated title report, a map return
agreement, a tax certificate showing "no delinquent taxes", and for a vacating plat the original
vacation instrument; § 42-55 a written consent from each private easement or fee strip owner
whose easement is crossed. -/
def mayRecord (drawing titleUpdate mapReturn taxesPaid vacating vacationInstrument : Bool)
    (crossings consents : Nat) : Bool :=
  drawing && titleUpdate && mapReturn && taxesPaid && (!vacating || vacationInstrument) &&
  crossings ≤ consents

/-! ### § 42-49: replats requiring notice -/

/-- § 42-49(a) notice is required "if any lot in any preceding plat was limited by deed
restrictions, separately filed restrictions, or plat restrictions to single family residential
use or restricted to residential use for not more than two single family residential units per
lot"; (b) not if the restricting plat "was replatted in its entirety for any other use ... and the
plat restrictions were removed". -/
def replatNeedsNotice (sfRestricted maxUnitsPerLot : Option Nat) (replattedEntirelyRemoved : Bool) :
    Bool :=
  let restricted := (match sfRestricted with | some _ => true | none => false) ||
    (match maxUnitsPerLot with | some n => n ≤ 2 | none => false)
  restricted && !replattedEntirelyRemoved

/-- § 42-49(d) notice "published a minimum of 20 days before the date of the public hearing". -/
def publicationOk (published hearing : Day) : Bool := daysBefore 20 published hearing

/-! ### §§ 42-42, 42-44, 42-50, 42-51: scales (feet per inch) -/

/-- §§ 42-42(2), 42-44(3): "One inch to 20 feet; ... 30 ...; 40 ...; 50 ...; 60 ...; or ... 100
feet", unless the director authorizes another. -/
def platScales : List Nat := [20, 30, 40, 50, 60, 100]

/-- § 42-50(13) general plan scale "a minimum of 1" = 600' and no greater than 1" = 100'". -/
def generalPlanScaleOk (ftPerInch : Nat) : Bool := 100 ≤ ftPerInch && ftPerInch ≤ 600

/-- § 42-51(12) street dedication plat scale "a minimum of 1" = 100' and no greater than
1" = 20'". -/
def streetDedicationScaleOk (ftPerInch : Nat) : Bool := 20 ≤ ftPerInch && ftPerInch ≤ 100

/-! ### §§ 42-53, 42-54, 42-56 -/

/-- § 42-53(a) complete applications "submitted to the department by 11:00 a.m. on the submittal
due date ... shall be placed on the agenda". Minutes since midnight on the due date. -/
def onAgenda (minuteSubmitted : Nat) : Bool := minuteSubmitted ≤ hm 11 0

/-- § 42-53(d) class I plats and development plats "shall be reviewed and approved ... or referred
to the commission by the director not later than ten days from the date the complete application
was submitted". -/
def directorDeadline (submitted : Day) : Day := submitted.plus 10

/-- § 42-54(b) "Unless otherwise specified in the city fee schedule, application fees shall be
doubled for work performed without prior authorization". `scheduleSpecifies`: the amount the fee
schedule itself sets for such work, `none` if it says nothing. -/
def fee (base : Cents) (withoutAuthorization : Bool) (scheduleSpecifies : Option Cents := none) :
    Cents :=
  if withoutAuthorization then scheduleSpecifies.getD (2 * base) else base

#guard fee (dollars 1_000) true (some (dollars 1_500)) == dollars 1_500 &&
  fee (dollars 1_000) false (some (dollars 1_500)) == dollars 1_000

/-- § 42-56 the items the survey illustrates, by number. -/
inductive SurveyFeature where
  /-- (1) curbs, driveways, utility poles, meters, hydrants, inlets and other physical features -/
  | physical
  /-- (2) recorded easements -/
  | easement
  /-- (3) trees -/
  | tree
  /-- (4) roadways and sidewalks, with the paving section width -/
  | roadway
  /-- (5) public rights-of-way, with the width -/
  | publicRow
  deriving DecidableEq, Repr

/-- § 42-56 (a class II or class III preliminary plat for single-family use in the city):
(1) "on the tract or in the public right-of-way within ten feet of the tract", and the same for
(4) ("on the tract and in"); (2) "Recorded easements on the tract"; (3) "Trees located within the
public right-of-way within ten feet of the tract or within the building setback area"; (5) "on or
adjacent to the tract".
`distanceFt` is from the tract to a feature in the right-of-way. -/
def surveyShows (f : SurveyFeature) (onTract inRow : Bool) (distanceFt : Nat)
    (inSetbackArea adjacent : Bool := false) : Bool :=
  match f with
  | .physical | .roadway => onTract || (inRow && distanceFt ≤ 10)
  | .easement => onTract
  | .tree => (inRow && distanceFt ≤ 10) || inSetbackArea
  | .publicRow => onTract || adjacent

-- A tree on the tract outside the setback area, and an easement only in the right-of-way, are not
-- required; a pole in the right-of-way ten feet off is.
#guard !surveyShows .tree true false 0 && surveyShows .tree true false 0 true &&
  !surveyShows .easement false true 5 && surveyShows .easement true false 0 &&
  surveyShows .physical false true 10 && !surveyShows .physical false true 11 &&
  surveyShows .publicRow false false 0 false true

/-! ### §§ 42-70, 42-71, 42-78: who approves -/

inductive PlatType where
  | classI | classII | classIII | devPlat
  deriving DecidableEq, Repr

/-- The text: "the director is authorized to approve class I plats and development plats" (§ 42-70);
the commission acts on every class II and III plat and every plat requesting a variance or
special exception (§ 42-71(a)); class III plats are first submitted as preliminary plats
(§ 42-40(c)). -/
def directorMayApprove (t : PlatType) : Bool := t == .classI || t == .devPlat
def commissionAlways (t : PlatType) : Bool := t == .classII || t == .classIII
def commissionWithVariance (_ : PlatType) : Bool := true
def preliminaryRequired (t : PlatType) : Bool := t == .classIII

/-- The § 42-70 chart, row by row, "for illustrative purposes only": administrative approval
Yes/No/No/Yes; commission "Always" No/Yes/Yes/No; "For plat with variance or special exceptions"
Yes/Yes/Yes/Yes; "Preliminary approval required" No/No/Yes/N-A. -/
def chart : PlatType → Bool × Bool × Bool × Option Bool
  | .classI => (true, false, true, some false)
  | .classII => (false, true, true, some false)
  | .classIII => (false, true, true, some true)
  | .devPlat => (true, false, true, none)

/-- § 42-78(a) the director shall "(1) Approve ... if it complies ...; or (2) Refer ... to the
commission if ... it does not comply". -/
inductive DirectorAction where
  | approve | refer
  deriving DecidableEq, Repr

def directorAction (complies : Bool) : DirectorAction := if complies then .approve else .refer

/-! ### §§ 42-72 to 42-75: deferral -/

/-- § 42-1 "Filing date means the date on which a subdivision plat is formally presented to the
commission for its consideration as part of the commission's official meeting agenda". -/
def filingDate (firstConsideration : Day) : Day := firstConsideration

/-- §§ 42-72(a)(4), 42-73(4), 42-74(b)(4), (c)(2): "Defer action until the next regular meeting,
but not to exceed 30 days from the filing date". -/
def deferralOkPlat (firstConsideration nextMeeting : Day) : Bool :=
  withinDaysStrict (filingDate firstConsideration) nextMeeting 30

/-- § 42-75(a)(4): "not to exceed 30 days from the date of initial commission consideration". -/
def deferralOkDev (firstConsideration nextMeeting : Day) : Bool :=
  withinDaysStrict firstConsideration nextMeeting 30

/-! ### § 42-79: reconsideration -/

/-- § 42-79(a) reconsideration may be requested "at any time during the period a previous
commission approval ... remains valid, but prior to the time that the subdivision plat is filed of
record"; (b) "The director shall not calendar a request to reconsider the same requirement ...
once the commission has rendered a decision ... unless the applicant presents new information". -/
def mayCalendarReconsideration (approvalValid recorded alreadyDecided newInformation : Bool) : Bool :=
  approvalValid && !recorded && (!alreadyDecided || newInformation)

/-! ### § 42-80: expiration and extension -/

/-- § 42-80: the end of a plat approval's `k` months. **A choice:** where the last month has no
such day, the approval runs into the next month (approved February 29, 2028, it runs to March 1,
2029), as Common's `anniversary` reads a year, so that it is never "valid for" less than the full
period. Core's `plusMonths` ends on the month's last day instead (February 28, 2029). -/
def platApprovalMonths (d : Day) (k : Nat) : Day :=
  let (y, m, dd) := d.ymd
  let t := (m - 1) + k
  date (y + t / 12) (t % 12 + 1) dd

/-- § 42-80(a)–(b): approval of a class I, II or III plat is "valid for a period of 12 months from
the date on which the [director or] commission approved"; extended "for not more than 12 months
from the original expiration date"; (c) a development plat "until the completion of the project". -/
def platExpiry (approved : Day) (extensionMonths : Nat) : Day :=
  platApprovalMonths approved (12 + min extensionMonths 12)

/-- § 42-80(d): a class I extension request "not later the tenth day before the expiration date";
"Neither the commission nor the director shall consider any request for extension of approval
after the original expiration date". -/
def classIExtensionTimely (expiry request : Day) : Bool := daysBefore 10 request expiry
def extensionConsiderable (expiry considered : Day) : Bool := considered.n ≤ expiry.n

/-! ### § 42-81: variances -/

/-- A variance request. -/
structure VarianceReq where
  /-- (1)a. undue hardship depriving reasonable use, or b. infeasible / impractical (judgments) -/
  hardshipOrInfeasible : Bool
  /-- (2) not created by the applicant -/
  notSelfCreated : Bool
  /-- (3) intent and purposes preserved -/
  purposesKept : Bool
  /-- (4) not injurious -/
  notInjurious : Bool
  /-- (5) "Economic hardship is not the sole justification" -/
  notSolelyEconomic : Bool
  /-- "shall not consider or grant a variance from the performance standards or definitions of
  this chapter or from any provision of state law" -/
  fromPerformanceOrDefinitionOrStateLaw : Bool
  /-- (g) "shall not apply to the requirements of article IV" -/
  fromArticleIV : Bool
  /-- (c) a § 42-49 public hearing is required and has not been held -/
  hearingPending : Bool
  deriving DecidableEq, Repr

/-- § 42-81(a): the commission may grant a variance when each condition exists. -/
def varianceMayBeGranted (v : VarianceReq) : Bool :=
  !v.fromPerformanceOrDefinitionOrStateLaw && !v.fromArticleIV && !v.hearingPending &&
  v.hardshipOrInfeasible && v.notSelfCreated && v.purposesKept && v.notInjurious &&
  v.notSolelyEconomic

/-- § 42-81(e) "The commission shall grant a variance to an owner of a lot that is subject to a
special minimum building line requirement or a special minimum lot size requirement ... upon
determining that the owner has established a vested right": "in good faith and in material
reliance on the building line or lot size otherwise applicable", either (1) "expended a
substantial sum of money prior to the effective date ... that cannot be recovered", or (2)
"irreversibly changed position prior to the effective date ... that will require the expenditure of
substantial sums of money in the future". `spentUnrecoverableBefore` is the finding on (1): a
contract to purchase or an option on the property is rebuttably presumed not to be an expenditure
of a substantial sum. -/
def vestedRightVariance (goodFaith materialReliance spentUnrecoverableBefore
    changedPositionBefore willRequireFutureSpending : Bool) : Bool :=
  goodFaith && materialReliance &&
  (spentUnrecoverableBefore || (changedPositionBefore && willRequireFutureSpending))

-- No vested right without good faith or reliance, or from a change that will cost nothing more.
#guard vestedRightVariance true true true false false &&
  vestedRightVariance true true false true true &&
  !vestedRightVariance false true true false false &&
  !vestedRightVariance true false true false false &&
  !vestedRightVariance true true false true false

/-- § 42-81(a), 42-82(a) "by majority vote of those members present and voting". -/
def majorityOfVoting (yes voting : Nat) : Bool := voting < 2 * yes

/-- §§ 42-81(d), 42-82(d), 42-84(a) "the affirmative vote of at least three-fourths ... of the
members present". -/
def threeFourthsPresent (yes present : Nat) : Bool := 3 * present ≤ 4 * yes

/-- Which variance a § 42-81(f) application seeks or needs. -/
inductive VarianceFrom where
  /-- a section number of this chapter -/
  | section (n : Nat)
  /-- § 42-131, for a cul-de-sac meeting a street that forms no part of the plat boundary -/
  | culDeSacInterior
  /-- a division 3 building line along an interior street, adjacent to platted property -/
  | interiorBuildingLine
  deriving DecidableEq, Repr

/-- The ranges chapter 42 prints as "Reserved", first and last section of each. § 42-135 is in
"42-135—42-144. Reserved". -/
def reservedRanges : List (Nat × Nat) :=
  [(10, 19), (26, 39), (57, 69), (85, 99), (103, 119), (135, 144), (148, 149), (166, 169),
   (195, 196), (209, 209), (213, 229), (238, 250), (260, 270), (275, 600), (605, 620), (623, 650),
   (655, 700)]

def reserved (n : Nat) : Bool := reservedRanges.any fun r => r.1 ≤ n && n ≤ r.2

#guard reserved 10 && reserved 148 && reserved 250 && !reserved 42 && !reserved 134 &&
  !reserved 145

/-- A section that exists can be the subject of a variance. -/
def requestable : VarianceFrom → Bool
  | .section n => !reserved n
  | _ => true

/-- § 42-81(f): notice under § 42-83 is required for a variance application in the city
"unless ... (1) The application is for a general plan that does not request or require a
variance from section 42-135 ...; (2) The only variance ... is from ... section 42-132;
(3) ... section 42-131 for a cul-de-sac that intersects with a street that does not form any
part of the boundary ...; or (4) ... a building line requirement ... for property adjacent to a
street that does not form any part of the boundary". -/
def varianceNoticeRequired (inCity generalPlan : Bool) (vs : List VarianceFrom) : Bool :=
  inCity &&
  !((generalPlan && !vs.contains (.section 135)) ||
    vs.all (· == .section 132) || vs.all (· == .culDeSacInterior) ||
    vs.all (· == .interiorBuildingLine))

/-! ### § 42-82: special exceptions -/

/-- What a special exception would modify. -/
inductive Standard where
  | lotSize | compensatingOpenSpace | buildingLine | performanceStandard | otherArticleIII
  deriving DecidableEq, Repr

/-- § 42-82(a)(3) "the commission shall not be authorized to grant a special exception if the
modification of the standard is 33 percent or greater. A modification of a measurable standard by
10 percent or less shall be presumed to be not disproportionate"; (e) none for "(1) Lot size
requirements; (2) Compensating open space requirements; (3) Building line requirements; or
(4) Performance standards"; (c) none is granted or denied, where a § 42-49 public hearing is
required, "until after the hearing has been conducted". The other conditions are judgments.
`proportionate`: shown not disproportionate; `shownDisproportionate`: shown disproportionate,
which rebuts the 10 percent presumption. -/
def specialExceptionMayBeGranted (s : Standard) (modification standard : Nat)
    (special achievesResult proportionate purposesKept notInjurious : Bool)
    (shownDisproportionate : Bool := false) (hearingPending : Bool := false) : Bool :=
  s == .otherArticleIII && !hearingPending && 100 * modification < 33 * standard &&
  special && achievesResult &&
  (!shownDisproportionate && (proportionate || 100 * modification ≤ 10 * standard)) &&
  purposesKept && notInjurious

/-- § 42-82(f): notice under § 42-83 is required for a special exception application in the city
"unless ... (1) The only special exception requested or required is from ... section 42-132 ...;
or (2) ... section 42-131 ... for a cul-de-sac that intersects with a street that does not form
any part of the boundary of the subdivision plat". There is no general plan or building line
exception. -/
def specialExceptionNoticeRequired (inCity : Bool) (es : List VarianceFrom) : Bool :=
  inCity && !(es.all (· == .section 132) || es.all (· == .culDeSacInterior))

#guard specialExceptionNoticeRequired true [.section 128] &&
  specialExceptionNoticeRequired true [.section 132, .culDeSacInterior] &&
  !specialExceptionNoticeRequired true [.section 132] &&
  !specialExceptionNoticeRequired true [.culDeSacInterior] &&
  !specialExceptionNoticeRequired true [] && !specialExceptionNoticeRequired false [.section 128]

/-! ### § 42-83: notice -/

/-- § 42-83(a)(1) "Either: a. Mailing a letter to the owners of all lots or tracts that are within
300 feet of the boundary ... a minimum of 20 days before" the hearing or first meeting; "or b. By
causing the information to be readily available to the public in an electronic format". Item (2),
the letters or e-mail to associations, council offices and districts, is not modelled. -/
def mailedNoticeOk (distanceFt : Nat) (mailed meeting : Day)
    (electronicallyAvailable : Bool := false) : Bool :=
  electronicallyAvailable || !(distanceFt ≤ 300) || daysBefore 20 mailed meeting

#guard mailedNoticeOk 100 (date 2026 3 16) (date 2026 3 21) true &&
  !mailedNoticeOk 100 (date 2026 3 16) (date 2026 3 21)

/-- A notice sign, in feet. -/
structure NoticeSign where
  width : Nat
  height : Nat
  fromStreet : Nat
  deriving DecidableEq, Repr

/-- § 42-83(b) "Each sign shall be a minimum of four by eight feet in size and shall be posted no
more than 15 feet from the public street or private roadway"; posted "a minimum of 20 days
before" the meeting. -/
def noticeSignOk (s : NoticeSign) (posted meeting : Day) : Bool :=
  ((4 ≤ s.width && 8 ≤ s.height) || (8 ≤ s.width && 4 ≤ s.height)) && s.fromStreet ≤ 15 &&
  daysBefore 20 posted meeting

/-- § 42-83(b) "by posting at least one sign on the property"; "A sign shall face each public
street or private roadway bordering the site, provided, however, that if more than four signs would
be required ..., the applicant may request the director to approve an alternative". -/
def signsRequired (borderingStreets : Nat) : Nat := max 1 borderingStreets
def mayRequestAlternative (borderingStreets : Nat) : Bool := 4 < signsRequired borderingStreets

/-- § 42-83(d) "The applicant shall remove the signs within 60 days after the application being
acted upon". -/
def removalDeadline (acted : Day) : Day := acted.plus 60

/-! ### § 42-84: protest of a replat -/

/-- § 42-84(b) "written instruments signed by the owners of at least 20 percent of the area of
the lots or land immediately adjoining the area covered by the proposed replat and extending 200
feet from that area" (within the single-family-restricted original plat); (c) "the area of streets
and alleys shall be included" in computing the percentage. Areas in square feet. -/
def validProtest (protestingArea lotArea streetArea : Nat) (beforeHearingCloses : Bool) : Bool :=
  beforeHearingCloses && 100 * protestingArea ≥ 20 * (lotArea + streetArea)

/-- § 42-84(a), (d): the vote a § 42-49 replat needing a variance or special exception requires. -/
def replatApproved (needsVarianceOrSE protested designatedNonSF : Bool) (yes voting present : Nat) :
    Bool :=
  if needsVarianceOrSE && protested && !designatedNonSF then threeFourthsPresent yes present
  else majorityOfVoting yes voting

/-! ## 3. Statements and proofs -/

/-- A division of 20 acres into two 10-acre parts, each on a public street, needing no public
improvement, is not a subdivision; split into a 6- and a 4-acre part it is. -/
example : isSubdivision ⟨[10 * acre, 10 * acre], true, false, false, true⟩ = false ∧
    isSubdivision ⟨[6 * acre, 4 * acre], true, false, false, true⟩ = true := by decide

/-- Exactly five acres is not "greater than five acres". -/
example : isSubdivision ⟨[5 * acre, 7 * acre], true, false, false, true⟩ = true := by decide

/-- No fine in the extraterritorial jurisdiction, however long. -/
theorem no_fine_in_etj (days : Nat) : maxFine .etj days = 0 := rfl

/-- A month of an unplatted subdivision in the city: up to $15,000. -/
example : maxFine .city 30 = dollars 15_000 := rfl

/-- The governing minimum is at least the chapter's, unless the Road Law conflicts. -/
theorem governing_at_least_ch42 (a b : Nat) : a ≤ governingMinimum a b none :=
  (controlling_is_stricter a b).2.2.1

/-- Land subdivided on 15 March 1963 needs no recorded plat for a permit; a day later it does. -/
example : mayIssuePermit (some (date 1963 3 15)) false false false = true ∧
    mayIssuePermit (some (date 1963 3 16)) false false false = false := by decide

/-- A reserve tract for commercial use, not under a one-foot reserve, needs no new plat to be divided. -/
example : subdivisionPlatRequired ⟨[2 * acre, 2 * acre], true, false, false, true⟩
    ⟨true, false, false, false, false⟩ = false := by decide

/-- A 100 sq ft addition is exempt; 101 is not. A fence 7′11″ is exempt; 8′ is not. -/
example :
    devPlatExempt ⟨false, true, 100, false, false, false, none, false⟩ = true ∧
    devPlatExempt ⟨false, true, 101, false, false, false, none, false⟩ = false ∧
    devPlatExempt ⟨false, false, 0, false, false, false, some 95, false⟩ = true ∧
    devPlatExempt ⟨false, false, 0, false, false, false, some 96, false⟩ = false := by decide

/-- Every non-amending class I plat also meets class II. -/
theorem classI_is_classII (p : Plat) (ha : p.amending = false) (h : meetsClassI p = true)
    (hn : p.notifyingReplat = true → p.replat = true) : meetsClassII p = true := by
  rcases p with ⟨ns, ue, rp, nr, va, am, lots, fr⟩
  simp only at ha hn
  subst ha
  cases ns <;> cases ue <;> cases rp <;> cases nr <;> simp_all [meetsClassI, meetsClassII]

/-- A plat that meets class II is, by § 42-1, not class III, though § 42-23(b) lets it be submitted
as class III. -/
theorem class_three_by_option_is_not_class_three_by_definition (p : Plat)
    (h : meetsClassII p = true) : classIIIByDefinition p = false ∧ mayBeSubmittedAsClassIII p = true := by
  simp [classIIIByDefinition, h, mayBeSubmittedAsClassIII]

/-- An amending plat that proposes a street is class I by § 42-23(d) and must be class III by (b). -/
theorem amending_plat_two_classes :
    let p : Plat := ⟨true, false, false, false, false, true, 2, true⟩
    meetsClassI p = true ∧ classIIIRequired p = true := by decide

/-- A vacating plat with no new street or easement meets class II, and (b) requires class III. -/
theorem vacating_plat_two_classes :
    let p : Plat := ⟨false, false, false, false, true, false, 0, true⟩
    meetsClassII p = true ∧ classIIIRequired p = true := by decide

/-- Five lots is too many for class I. -/
example : meetsClassI ⟨false, false, false, false, false, false, 5, true⟩ = false := by decide

/-- § 42-24(f)(2): the 25-acre floor binds above 125 acres; below it, 20 percent. -/
example : sectionLargeEnough 100 20 = true ∧ sectionLargeEnough 100 19 = false ∧
    sectionLargeEnough 1000 25 = true ∧ sectionLargeEnough 1000 24 = false := by decide

theorem crossover_at_125 (s : Nat) : sectionLargeEnough 125 s = decide (25 ≤ s) := by
  simp only [sectionLargeEnough]
  cases h : decide (25 ≤ s) <;> simp_all <;> omega

/-- A plan with a section recorded in month 40 runs to month 96; a second in month 90, to 144;
a section recorded after expiry (month 50 with no earlier renewal) renews nothing. -/
example : gpExpiry [40] = 96 ∧ gpExpiry [40, 90] = 144 ∧ gpExpiry [50] = 48 := by decide

/-- § 42-25 provides no exception, so a street dedication plat needs an approved general plan. -/
theorem street_dedication_exception_is_empty (c : Bool) :
    streetDedicationExceptions = [] ∧ streetDedicationApproved false c = false := by
  simp [streetDedicationApproved, streetDedicationExceptions]

/-- A plat restricted to duplexes needs notice; one limited to four units per lot does not. -/
example : replatNeedsNotice none (some 2) false = true ∧ replatNeedsNotice none (some 4) false = false := by
  decide

/-- Notice published 20 days before the hearing suffices; 19 does not. -/
example : publicationOk (date 2026 3 1) (date 2026 3 21) = true ∧
    publicationOk (date 2026 3 2) (date 2026 3 21) = false := by decide

/-- Every class I, II and III scale is also a lawful street dedication plat scale; general plans
and street dedication plats share only 1″ = 100′. -/
theorem scales_consistent :
    platScales.all streetDedicationScaleOk = true ∧
    ∀ s, (generalPlanScaleOk s && streetDedicationScaleOk s) = true ↔ s = 100 := by
  refine ⟨by decide, fun s => ?_⟩
  simp only [generalPlanScaleOk, streetDedicationScaleOk, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Submitted at 11:00 a.m. is on time; 11:01 is not. -/
example : onAgenda 660 = true ∧ onAgenda 661 = false := by decide

/-- A $1,000 fee for work begun without approval is $2,000. -/
example : fee (dollars 1_000) true = dollars 2_000 := rfl

/-- The § 42-70 chart agrees with the text in every cell it fills. -/
theorem chart_matches_text (t : PlatType) :
    (chart t).1 = directorMayApprove t ∧ (chart t).2.1 = commissionAlways t ∧
    (chart t).2.2.1 = commissionWithVariance t ∧
    ((chart t).2.2.2 = none ∨ (chart t).2.2.2 = some (preliminaryRequired t)) := by
  cases t <;> decide

/-- The director never disapproves: a noncomplying plat is referred. -/
theorem director_refers (c : Bool) : directorAction c = .refer ↔ c = false := by
  cases c <;> simp [directorAction]

/-- Since the filing date is the first consideration, the plat and development plat clocks are
the same. -/
theorem deferral_clocks_agree (a b : Day) : deferralOkPlat a b = deferralOkDev a b := rfl

/-- First considered 5 March 2026: deferral to 2 April is allowed, to 9 April is not. -/
example : deferralOkPlat (date 2026 3 5) (date 2026 4 2) = true ∧
    deferralOkPlat (date 2026 3 5) (date 2026 4 9) = false := by decide

/-- A reconsideration already decided is re-calendared only with new information. -/
example : mayCalendarReconsideration true false true false = false ∧
    mayCalendarReconsideration true false true true = true := by decide

/-- Approved 10 June 2026: valid to 10 June 2027, at most to 10 June 2028; an extension of 18
months counts as 12. -/
example : platExpiry (date 2026 6 10) 0 = date 2027 6 10 ∧
    platExpiry (date 2026 6 10) 18 = date 2028 6 10 := by decide

/-- Approved on a February 29, a plat's 12 months end on March 1, a day after Core's count. -/
example : platExpiry (date 2028 2 29) 0 = date 2029 3 1 ∧
    plusMonths (date 2028 2 29) 12 = date 2029 2 28 := by decide +kernel

/-- A class I extension request for a plat expiring 10 June 2027 must be in by 31 May 2027. -/
example : classIExtensionTimely (date 2027 6 10) (date 2027 5 31) = true ∧
    classIExtensionTimely (date 2027 6 10) (date 2027 6 1) = false := by decide

/-- Economic hardship alone never supports a variance. -/
theorem economic_alone_fails (v : VarianceReq) (h : v.notSolelyEconomic = false) :
    varianceMayBeGranted v = false := by simp [varianceMayBeGranted, h]

/-- No variance from a performance standard, a definition or state law, whatever the hardship. -/
theorem no_variance_from_performance (v : VarianceReq)
    (h : v.fromPerformanceOrDefinitionOrStateLaw = true) : varianceMayBeGranted v = false := by
  simp [varianceMayBeGranted, h]

/-- § 42-135 is reserved, so no variance from it can be sought. -/
theorem section_135_not_requestable : requestable (.section 135) = false := rfl

/-- Hence every general plan variance application, whatever it seeks, escapes § 42-83 notice. -/
theorem general_plan_variances_never_noticed (vs : List VarianceFrom)
    (h : vs.all requestable = true) : varianceNoticeRequired true true vs = false := by
  have : vs.contains (.section 135) = false := by
    cases hc : vs.contains (.section 135)
    · rfl
    · have hm : VarianceFrom.section 135 ∈ vs := by simpa using hc
      have := List.all_eq_true.mp h _ hm
      rw [show requestable (.section 135) = false from rfl] at this
      contradiction
  unfold varianceNoticeRequired
  rw [this]
  rfl

/-- A subdivision plat with a building line variance on a boundary street needs notice. -/
example : varianceNoticeRequired true false [.section 150] = true := by decide

/-- A special exception of 32 percent may be granted; 33 may not; 10 percent is presumed
proportionate when nothing shows either way, but the presumption can be rebutted; and none is
granted while a § 42-49 hearing is pending. -/
example : specialExceptionMayBeGranted .otherArticleIII 32 100 true true true true true = true ∧
    specialExceptionMayBeGranted .otherArticleIII 33 100 true true true true true = false ∧
    specialExceptionMayBeGranted .otherArticleIII 10 100 true true false true true = true ∧
    specialExceptionMayBeGranted .otherArticleIII 11 100 true true false true true = false ∧
    specialExceptionMayBeGranted .otherArticleIII 10 100 true true false true true true = false ∧
    specialExceptionMayBeGranted .otherArticleIII 20 100 true true true true true false true
      = false := by decide

/-- No special exception to a building line, however small. -/
theorem no_special_exception_to_building_line (m s : Nat) (a b c d e f g : Bool) :
    specialExceptionMayBeGranted .buildingLine m s a b c d e f g = false := by
  simp [specialExceptionMayBeGranted]

/-- Nine commissioners present: seven yes is three-fourths, six is not; a simple majority of
nine voting is five. -/
example : threeFourthsPresent 7 9 = true ∧ threeFourthsPresent 6 9 = false ∧
    majorityOfVoting 5 9 = true := by decide

/-- Three-fourths of those present is always a majority of those voting when all present vote. -/
theorem three_fourths_is_majority (y p : Nat) (h : 0 < y) (ht : threeFourthsPresent y p = true) :
    majorityOfVoting y p = true := by
  simp only [threeFourthsPresent, majorityOfVoting, decide_eq_true_eq] at *
  omega

/-- A protest by owners of 20 percent of the 200-foot band, streets counted, is valid. -/
example : validProtest 20_000 80_000 20_000 true = true ∧
    validProtest 19_999 80_000 20_000 true = false := by decide

/-- Counting streets in the band makes a protest harder, never easier. -/
theorem streets_raise_the_bar (p l s : Nat) (h : validProtest p l s true = true) :
    validProtest p l 0 true = true := by
  simp only [validProtest, Bool.true_and, decide_eq_true_eq] at *
  omega

/-- A protested replat with a variance: 6 of 9 present fails although it is a majority. -/
example : replatApproved true true false 6 9 9 = false ∧ replatApproved true false false 6 9 9 = true := by
  decide

/-- Letters mailed 20 days ahead to owners within 300 feet suffice; owners at 301 feet need none. -/
example : mailedNoticeOk 300 (date 2026 3 1) (date 2026 3 21) = true ∧
    mailedNoticeOk 301 (date 2026 3 20) (date 2026 3 21) = true ∧
    mailedNoticeOk 300 (date 2026 3 2) (date 2026 3 21) = false := by decide

/-- A corner tract on five streets may ask for fewer signs; on four it may not. -/
example : mayRequestAlternative 5 = true ∧ mayRequestAlternative 4 = false := by decide

/-- A site bordering no street still posts one sign. -/
example : signsRequired 0 = 1 ∧ signsRequired 3 = 3 := by decide

/-- A one-plat special minimum lot size area may hold 500 lots; across two plats, 400. -/
theorem one_plat_allows_more_lots :
    specialLotSizeAreaOk 5 500 1 = true ∧ specialLotSizeAreaOk 5 450 2 = false := by decide

/-- A tower 80 feet to the top whose top floor is at 70 feet is mid-rise; one whose top floor is
at 76 feet is high-rise and not mid-rise. -/
example : midRise 80 70 = true ∧ highRise 76 = true ∧ midRise 90 76 = false := by decide

/-- Every multi-unit development is multi-family by unit count. -/
theorem mur_is_multifamily (p : Place) (n : Nat) (h : multiUnit p n = true) : multiFamily n = true := by
  simp only [multiUnit, multiFamily, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- A house with a 1,500 sq ft garage apartment is single-family; 1,501 is not. -/
example : singleFamily 1 (some 1500) = true ∧ singleFamily 1 (some 1501) = false := by decide

/-- A title report examined 30 days before the application is current; 31 is not. -/
example : titleReportCurrent (date 2026 1 1) (date 2026 1 31) = true ∧
    titleReportCurrent (date 2026 1 1) (date 2026 2 1) = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def section135 : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-81(f)(1): § 42-135 is reserved. Is every general plan \
    variance exempt from § 42-83 notice, or does the reference mean § 42-134 (street \
    extension, 'Formerly § 42-135')?"
  assumed := "Read as written: every general plan variance is exempt \
    (`general_plan_variances_never_noticed`)."

def classThreeOption : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code §§ 42-1, 42-23(b): may a plat that meets the class I or II \
    criteria be processed as a class III plat, though § 42-1 defines class III as a plat \
    that is not class I or II?"
  assumed := "Yes: § 42-23(b)'s express option controls the definition, which yields when \
    'the context of their usage clearly indicates another meaning'."

def replatOverFiveAcres : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-1 'Subdivision': is every replat a subdivision ('A subdivision \
    includes a replat'), or must a replat also be a division 'into two or more parts' for a \
    listed purpose and fall outside the exclusion ('does not include a division of land into \
    parts greater than five acres', each with street access and no improvement to be \
    dedicated)?"
  assumed := "A replat is always a subdivision, whatever the number, size or purpose of its \
    parts (`isSubdivision`)."

theorem section135_settled : Settled section135 := sorry
theorem replatOverFiveAcres_settled : Settled replatOverFiveAcres := sorry
theorem classThreeOption_settled : Settled classThreeOption := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch42PlattingProcedures
