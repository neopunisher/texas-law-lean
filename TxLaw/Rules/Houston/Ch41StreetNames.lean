import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 41: street names and site addresses

Written from the printed code (Supplement No. 92; Chapter 41 as rewritten by
Ord. No. 2014-364), in three passes:

1. **Types** – a street (its class and the facts the suffix rules turn on), a
   street name suffix, a petition (owners and signers), a parcel's plat status.
2. **The text, clause by clause** – the § 41-1 conflict rule, the § 41-2
   definition of a non-public street, the § 41-3 fee condition, the § 41-22
   naming parameters and suffix table, the § 41-23 addressing parameters, who
   may change a site address under § 41-24, the § 41-31 marker rules, the
   § 41-36 "majority", the §§ 41-38 and 41-46 petition thresholds, the
   § 41-46(c) comment period, the § 41-47 90-day effective date, and the
   § 41-39 public-safety override.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **"Expressway" is in two lists.** § 41-22(a)(4)b. and c. both say their
  suffixes "shall be used only to designate" certain streets, and both list
  "Expressway". Read as "all lists must be met", an Expressway must be a highway
  or freeway under TxDOT jurisdiction *and* a street list b. allows (a
  thoroughfare or collector, high-volume or divided); read as "any list will
  do", either is enough (`expressway_two_readings`). Every other suffix is in one list
  (`only_expressway_is_listed_twice`).
* **An extension that is non-public.** § 41-22(a)(1) requires "a new street
  that is a direct extension of an existing street" to keep its name;
  (a)(2) forbids a non-public street that extends a public street to keep it.
  For a new non-public street extending a public one both apply and cannot both
  be met (`extension_rules_conflict`). Read with the specific rule controlling,
  (a)(2) governs (`specific_reading_is_satisfiable`).
* **No item (5).** § 41-22(a) runs (1)–(4), (6)–(11) (`item_five_missing`).
* **"Majority" means 51 percent.** § 41-36 defines it so; for 200 owners, 101
  signers are a majority in the ordinary sense but not 51 percent
  (`fifty_one_is_not_majority`). Every 51 percent is an ordinary majority
  (`fifty_one_implies_majority`).
* **Two authorities before recordation.** Before a plat is recorded, a parcel
  in it is "not located in a recorded subdivision plat", so § 41-24(c) lets the
  building official change its address for a fee while § 41-24(a) lets the
  director change it on request with no fee stated
  (`two_authorities_before_recordation`).
* **§ 41-37 points to division 2**, which holds only the marker rules of
  § 41-31; the naming parameters are in division 1 (§ 41-22). § 41-22 applies
  to every "street", non-public ones included (§ 41-2), so the parameters still
  bind; the cross-reference adds only the marker designation
  (`division_two_adds_only_marker_rules` records the reading).

Choices, each marked "**A choice:**" where made: a suffix not listed in
§ 41-22(a)(4) is unrestricted; percentages are met when signers × 100 ≥
percent × owners; "after" in § 41-47 counts from the day after approval
(§ 1-2, computation of time).

Not modelled: the director's program and regulations (§ 41-21), the content
of an addressing plan (§ 41-23(c)), posting of numbers (§ 41-25, which defers to
chapter 10, article V), the directional prefix and suffix condition of
§ 41-22(a)(3), the Postal Service abbreviation rule of § 41-22(a)(4)h, the
contents of the title report and survey
(§ 41-38(a)(1)–(3)) beyond their being present, notice mechanics (§§ 41-46(b),
41-47(b)). Chapter 41 states no penalty of its own; the general penalty of
§ 1-6 (a fine not exceeding $500, each day a separate offense) is used for the
§ 41-31 marker duties. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch41StreetNames

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing municipal ordinances (Local Government
Code § 54.001); chapter 41 cites no state section of its own. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["41-1", "41-2", "41-3", "41-22", "41-23", "41-24", "41-31", "41-36", "41-37",
   "41-38", "41-39", "41-46", "41-47"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- § 41-22(c): street classes as chapter 42 defines them, plus state highways. -/
inductive StreetClass where
  | majorThoroughfare | majorCollector | collector | localStreet
  /-- a highway or freeway of the state department of transportation that has
  no chapter 42 class; see also `Street.stateJurisdiction` -/
  | stateHighway
  | other
  deriving DecidableEq, Repr

/-- The facts the § 41-22(a)(4) suffix rules turn on. -/
structure Street where
  cls : StreetClass
  /-- (4)b. "designed to handle traffic volumes in excess of normal neighborhood
  traffic generation" – a judgment, taken as an input. -/
  highVolume : Bool := false
  /-- (4)b. "divided streets with at least two lanes of traffic in each
  direction separated by a median". -/
  dividedTwoEachWay : Bool := false
  /-- (4)a. terminates at a cul-de-sac or is configured as a loop street. -/
  culDeSacOrLoop : Bool := false
  /-- (4)f. provides underground or underwater passage. -/
  underground : Bool := false
  /-- (4)c. a highway or freeway "subject to the jurisdiction of the state
  department of transportation", whatever its chapter 42 class. -/
  stateJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- Street name suffixes named in § 41-22(a)(4); `other` is any suffix not listed. -/
inductive Suffix where
  | circle | court | loop
  | boulevard | crossing | crossroad | expressway | motorway | parkway | speedway | throughway
  | bypass | freeway | highway
  | avenue | drive | road | street
  | bridge | fork | lane | oval | passage | path | place | trail | way
  | tunnel
  | other
  deriving DecidableEq, Repr

/-- The lettered lists (a.–f.) of § 41-22(a)(4). -/
inductive SuffixList where
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-- § 41-1 "To the extent of any conflict between ... this chapter and ...
chapter 42 of this Code, the terms and provisions of chapter 42 shall control."
The chapters whose rules apply to a point: without a conflict, every chapter
that addresses it. -/
def controlling (inCh41 inCh42 conflict : Bool) : List Nat :=
  if inCh41 && inCh42 && conflict then [42]
  else (if inCh41 then [41] else []) ++ (if inCh42 then [42] else [])

/-! ### § 41-2: non-public street -/

/-- The facts of an area of land, for the § 41-2 definition of non-public street. -/
structure Land where
  isPublicStreet : Bool
  /-- (1) "no other access from a public street than over" this land -/
  soleAccess : Bool
  dwellingUnits : Nat
  businesses : Nat
  /-- (2)a. connects two public streets; b. used by the general public to travel between them -/
  connectsTwoPublic : Bool
  usedByPublicThrough : Bool
  /-- (3) a private drive, private street or permanent access easement (chapter 42) -/
  ch42PrivateWay : Bool
  /-- exclusions (1), (2), (4): service driveway, store parking, shared driveway -/
  excluded : Bool
  /-- exclusion (3): an entranceway or roadway between the units of a single
  industrial establishment or of a group under common control -/
  industrialRoadway : Bool
  /-- (3) its entrances upon public streets -/
  publicStreetEntrances : Nat
  /-- (3) "at each of such entrances, gates, chains, or watchmen" keep out all
  but employees and those with business there -/
  everyEntranceControlled : Bool
  deriving DecidableEq, Repr

/-- § 41-2 exclusion (3), the proviso: an industrial roadway "shall be considered
a non-public street ... if it has entrances upon two or more public streets,
unless there are, at each of such entrances, gates, chains, or watchmen". -/
def industrialProviso (x : Land) : Bool :=
  x.industrialRoadway && 2 ≤ x.publicStreetEntrances && !x.everyEntranceControlled

/-- § 41-2 "Non-public street means: (1) Any area ... to which there is no other
access from a public street ... and that: a. Is not a public street; and b.
Provides access ... to any building ... for occupancy by: [1] Two or more
dwelling units; [2] Two or more business, industrial or commercial
establishments; or [3] One or more ... establishments and two or more dwelling
units; or (2) [a connection between two public streets used by the general
public]; or (3) A private drive, a private street, or a permanent access
easement". "A non-public street does not include" the four listed exclusions;
an industrial roadway is excluded by (3) unless the proviso makes it a
non-public street. -/
def nonPublicStreet (x : Land) : Bool :=
  !x.excluded &&
  (if x.industrialRoadway then industrialProviso x else
    (x.soleAccess && !x.isPublicStreet &&
        (2 ≤ x.dwellingUnits || 2 ≤ x.businesses ||
          (1 ≤ x.businesses && 2 ≤ x.dwellingUnits))) ||
    (x.connectsTwoPublic && x.usedByPublicThrough) ||
    x.ch42PrivateWay)

/-! ### § 41-3: fees -/

/-- § 41-3 "Payment of any applicable fees when due is a condition of the
processing of any application, petition or other request under this article." -/
def mayProcess (feeDue feePaid : Bool) : Bool := !feeDue || feePaid

/-! ### § 41-22: street names -/

/-- § 41-22(a)(4)a.–f.: the lists each suffix appears in. -/
def listsOf : Suffix → List SuffixList
  | .circle | .court | .loop => [.a]
  | .boulevard | .crossing | .crossroad | .motorway | .parkway | .speedway | .throughway => [.b]
  | .expressway => [.b, .c]
  | .bypass | .freeway | .highway => [.c]
  | .avenue | .drive | .road | .street => [.d]
  | .bridge | .fork | .lane | .oval | .passage | .path | .place | .trail | .way => [.e]
  | .tunnel => [.f]
  | .other => []

/-- § 41-22(a)(4): the streets each list may designate.
a. "only to designate streets that terminate at a cul-de-sac or are configured as a loop street";
b. "only to designate major thoroughfares, major collector streets, collector streets or other
   streets designed to handle traffic volumes in excess of normal neighborhood traffic generation
   or that are divided streets with at least two lanes of traffic in each direction";
c. "only to designate highways or freeways subject to the jurisdiction of the state department
   of transportation";
d. "only to designate major thoroughfares, major collector streets, collector streets or local
   streets";
e. "only to designate collector streets or local streets";
f. "only to designate streets that provide underground or underwater passage". -/
def listAllows (s : Street) : SuffixList → Bool
  | .a => s.culDeSacOrLoop
  | .b => s.cls == .majorThoroughfare || s.cls == .majorCollector || s.cls == .collector ||
          s.highVolume || s.dividedTwoEachWay
  | .c => s.cls == .stateHighway || s.stateJurisdiction
  | .d => s.cls == .majorThoroughfare || s.cls == .majorCollector || s.cls == .collector ||
          s.cls == .localStreet
  | .e => s.cls == .collector || s.cls == .localStreet
  | .f => s.underground

/-- Reading 1: a suffix in several lists must meet all of them.
**A choice:** a suffix in no list (`other`) is unrestricted. -/
def suffixOkAll (x : Suffix) (s : Street) : Bool := (listsOf x).all (listAllows s)

/-- Reading 2: a suffix in several lists may meet any one of them. -/
def suffixOkAny (x : Suffix) (s : Street) : Bool :=
  (listsOf x).isEmpty || (listsOf x).any (listAllows s)

/-- The facts of a proposed name, for § 41-22(a)(1), (2), (4)g and (6)–(9). -/
structure Naming where
  /-- the street is new -/
  isNew : Bool
  /-- "a direct extension of an existing street" -/
  extendsExisting : Bool
  /-- the existing street is public -/
  existingIsPublic : Bool
  /-- the existing street's name is a duplicate street name -/
  existingIsDuplicate : Bool
  /-- the street is non-public -/
  isNonPublic : Bool
  /-- the proposed name is the existing street's name -/
  sameName : Bool
  /-- (6) contains typographic characters or symbols -/
  hasSymbols : Bool
  /-- (7) an alphabetical or numerical name -/
  alphaNumeric : Bool
  /-- (7) the existing street it extends has a non-duplicative alphabetical or numerical name -/
  extendsAlphaNumericNonDuplicate : Bool
  /-- (8) times it meets the same other street without an intervening name change -/
  timesIntersectingSameStreet : Nat
  /-- (9) "changes direction by approximately 90 degrees" (a judgment) and keeps the name -/
  turnsNinetyKeepingName : Bool
  /-- (4)g. "A street name suffix shall not be used as part of the street name" -/
  suffixInName : Bool
  deriving DecidableEq, Repr

/-- § 41-22(a)(1) "A new street that is a direct extension of an existing street
shall have the same name as the existing street, unless the existing street name
is a duplicate street name." -/
def rule1 (n : Naming) : Bool :=
  !(n.isNew && n.extendsExisting && !n.existingIsDuplicate) || n.sameName

/-- § 41-22(a)(2) "A non-public street that is a direct extension of a public
street or a cul-de-sac shall not have the same name as the public street." -/
def rule2 (n : Naming) : Bool :=
  !(n.isNonPublic && n.extendsExisting && n.existingIsPublic) || !n.sameName

/-- § 41-22(a)(4)g., (6), (7), (8), (9). -/
def otherRules (n : Naming) : Bool :=
  !n.suffixInName && !n.hasSymbols &&
  (!(n.isNew && n.alphaNumeric) || (n.extendsExisting && n.extendsAlphaNumericNonDuplicate)) &&
  n.timesIntersectingSameStreet ≤ 1 && !n.turnsNinetyKeepingName

/-- § 41-22(a)(1), (2), (4)g and (6)–(9), with both (1) and (2) applied as
written. Not the whole of § 41-22(a): the suffix uses of (4)a–f are
`suffixOkAll` and `suffixOkAny`, the figures of (10)–(11) `figureAllowed`, and
(3) and (4)h are not modelled. -/
def nameOkLiteral (n : Naming) : Bool := rule1 n && rule2 n && otherRules n

/-- The same, with (2) controlling (1) where both apply: the specific rule for a
non-public extension of a public street. -/
def nameOkSpecific (n : Naming) : Bool :=
  (if n.isNonPublic && n.extendsExisting && n.existingIsPublic then rule2 n
   else rule1 n && rule2 n) && otherRules n

/-- The items of § 41-22(a) as printed. -/
def printedItems : List Nat := [1, 2, 3, 4, 6, 7, 8, 9, 10, 11]

/-- Whose proper name a street may bear, § 41-22(a)(10)–(11). -/
inductive Figure where
  | deceasedNational | deceasedLocallyElected
  deriving DecidableEq, Repr

/-- § 41-22(a)(10) "The proper name of a deceased national figure may be used as
a street name for a major thoroughfare, a major collector street, a collector
street or a local street." (11) "... of a deceased locally elected figure may be
used ... for a major collector street, a collector street or a local street."
**A choice:** the permission is read as the only one, so a locally elected figure
may not name a major thoroughfare. -/
def figureAllowed : Figure → StreetClass → Bool
  | .deceasedNational, c => c == .majorThoroughfare || c == .majorCollector ||
      c == .collector || c == .localStreet
  | .deceasedLocallyElected, c => c == .majorCollector || c == .collector || c == .localStreet

/-- § 41-22(b) "If a street is served by a local or inter-local 9-1-1 emergency
dispatch system, the director may deny use of a proposed street name if the
street name: (1) Is currently in use; (2) Is duplicative of or so similar ...
that the use could be misleading ...; or (3) Is temporarily reserved". -/
def mayDeny (served911 inUse confusing reserved : Bool) : Bool :=
  served911 && (inUse || confusing || reserved)

/-! ### § 41-23: site addressing -/

inductive Side where
  | left | right
  deriving DecidableEq, Repr

/-- § 41-23(a)(6) "even numbers assigned to the right side of the street and odd
numbers assigned to the left side of the street in the direction of increasing
numbers, unless existing numbering patterns within the area differ." -/
def sideOf (n : Nat) : Side := if n % 2 = 0 then .right else .left

def sideOk (existingPatternDiffers : Bool) (n : Nat) (s : Side) : Bool :=
  existingPatternDiffers || sideOf n == s

/-- § 41-23(a)(3) "A site address shall not be utilized for more than one
building." Assignments as (address, building) pairs. -/
def oneBuildingEach (xs : List (Nat × Nat)) : Bool :=
  xs.all fun p => xs.all fun q => p.1 != q.1 || p.2 == q.2

/-- § 41-23(a)(7) "Fractional numbers shall not be used unless required for: a.
Consistency with existing numbering patterns; or b. ... utility purposes". -/
def fractionOk (fractional consistency utility : Bool) : Bool :=
  !fractional || consistency || utility

/-- Actions § 41-23(d) conditions on a site address. -/
inductive Action where
  | issueBuildingPermit | processPermitOrDevPlat | recordSubdivisionPlat | other
  deriving DecidableEq, Repr

/-- § 41-23(d) "A site address shall be assigned to a parcel before any of the
following actions may occur: (1) The issuance of a building permit; (2) The
processing of an application for a building permit or development plat; or (3)
The recordation of a subdivision plat." -/
def mayAct (a : Action) (addressAssigned : Bool) : Bool :=
  addressAssigned || a == .other

/-! ### § 41-24: site address changes -/

/-- Who may change a site address. -/
inductive Authority where
  | director | buildingOfficial
  deriving DecidableEq, Repr

/-- The parcel's plat status. -/
structure Parcel where
  /-- its subdivision plat has been recorded -/
  platRecorded : Bool
  /-- it lies in a subdivision plat (recorded or not) -/
  inPlat : Bool
  /-- its address was assigned under § 41-23(d)(3) -/
  assignedUnderD3 : Bool
  deriving DecidableEq, Repr

/-- § 41-24: (a) "Prior to the recordation of a subdivision plat, the director
may change a site address that has previously been assigned pursuant to section
41-23(d)(3)" on written request; (b) "After the recordation of a subdivision
plat, the building official may change a site address" on request and fee; (c)
"For property that is not located in a recorded subdivision plat, the building
official may change a site address" on request and fee. Each authority with
whether a fee is due. -/
def mayChange (p : Parcel) : List (Authority × Bool) :=
  (if p.inPlat && !p.platRecorded && p.assignedUnderD3 then [(.director, false)] else []) ++
  (if p.inPlat && p.platRecorded then [(.buildingOfficial, true)] else []) ++
  (if !(p.inPlat && p.platRecorded) then [(.buildingOfficial, true)] else [])

/-! ### § 41-31: markers on non-public streets -/

/-- A street name marker on a non-public street. -/
structure Marker where
  approvedByDirector : Bool
  /-- "'PRIVATE' or 'PVT' shall follow the street name suffix" -/
  showsPrivate : Bool
  /-- background colour equals that of public street markers -/
  publicColour : Bool
  /-- (a) conforms to the Director of Houston Public Works' "standards and
  specifications" -/
  conformsToStandards : Bool
  deriving DecidableEq, Repr

/-- § 41-31(a)–(c): the marker "shall conform to standards and specifications
established by the Director of Houston Public Works and shall not be installed
without the approval of" that Director; it shows 'PRIVATE' or 'PVT' after the
suffix; and "The color of the background ... shall not be the same color as a
street name marker used to identify a public street." -/
def markerOk (m : Marker) : Bool :=
  m.conformsToStandards && m.approvedByDirector && m.showsPrivate && !m.publicColour

/-- § 1-6(a), applied to the § 41-31 duties: "a fine of not exceeding $500.00 ...
Each day any violation ... shall continue shall constitute a separate offense."
That is `Common.generalMaxFine`, in cents. -/
example : generalMaxFine 1 = dollars 500 := rfl

/-! ### §§ 41-36, 41-38, 41-46: petitions -/

/-- `signers` of `owners` is at least `pct` percent. **A choice:** met when
signers × 100 ≥ pct × owners (no rounding). -/
def atLeastPercent (pct signers owners : Nat) : Bool := pct * owners ≤ 100 * signers

/-- § 41-36 "the term 'majority' means 51 percent". -/
def majority41 (signers owners : Nat) : Bool := atLeastPercent 51 signers owners

/-- A majority in the ordinary sense: more than half. -/
def ordinaryMajority (signers owners : Nat) : Bool := owners < 2 * signers

/-- A petition's facts. -/
structure Petition where
  owners : Nat
  signers : Nat
  feePaid : Bool
  titleReport : Bool
  description : Bool
  survey : Bool
  deriving DecidableEq, Repr

/-- § 41-38(a): a petition to name a non-public street "shall be signed by not
less than a majority of the property owners along the non-public street ... and
shall be accompanied by the applicable administrative fee and: (1) A title
report ...; (2) A written metes and bounds description ...; and (3) A boundary
survey map". -/
def namingPetitionOk (p : Petition) : Bool :=
  majority41 p.signers p.owners && p.feePaid && p.titleReport && p.description && p.survey

/-- § 41-46(a): a petition to change a street name "shall be signed by not less
than 75% of the property owners abutting the entire length of a public street or
a majority of the property owners abutting the entire length of a non-public
street", with the fee and a title report. -/
def changePetitionOk (isPublic : Bool) (p : Petition) : Bool :=
  (if isPublic then atLeastPercent 75 p.signers p.owners else majority41 p.signers p.owners) &&
  p.feePaid && p.titleReport

/-- § 41-46(c) "The department shall accept comments ... for a period of not
less than 30 days after providing notice". The first day comments may close. -/
def earliestCommentClose (notice : Day) : Day := periodEndStrict notice 30

/-- § 41-47(a) "the street name change shall take effect 90 days after the date
of approval". § 1-2: the day of approval is not counted. -/
def effectiveDay (approval : Day) : Day := periodEndStrict approval 90

/-- § 41-39 "Notwithstanding any other provision of this division, the director
may change the street name of a non-public street if the director finds that
the change is necessary for the preservation of public safety." The finding is
an input. A petition gives the director no such power: under §§ 41-38 and 41-46
it asks city council to adopt an ordinance. -/
def directorMayRename (safetyFinding : Bool) (_p : Petition) : Bool := safetyFinding

/-- § 41-37 points to "division 2 of this article"; division 2 (§ 41-31) states
only marker rules. The name-related part of division 2 is the 'PRIVATE'
designation of § 41-31(b). -/
def division2NameRequirement (m : Marker) : Bool := m.showsPrivate

/-! ## 3. Statements and proofs -/

/-- § 41-1: in a conflict only chapter 42's rule applies. -/
theorem ch42_controls_conflict : controlling true true true = [42] := by decide

/-- Without a conflict chapter 41's rule still applies beside chapter 42's. -/
theorem no_conflict_both_apply : controlling true true false = [41, 42] := by decide

/-- A cul-de-sac serving two homes is a non-public street; one serving a single
home is not, unless it is a chapter 42 private way. -/
example : nonPublicStreet ⟨false, true, 2, 0, false, false, false, false, false, 0, false⟩ = true := by decide
example : nonPublicStreet ⟨false, true, 1, 0, false, false, false, false, false, 0, false⟩ = false := by decide
/-- A single industry's roadway with entrances on two public streets is a
non-public street unless every entrance is gated, chained or watched. -/
example :
    let x : Land := ⟨false, false, 0, 1, true, false, false, false, true, 2, false⟩
    nonPublicStreet x = true ∧ nonPublicStreet { x with everyEntranceControlled := true } = false ∧
    nonPublicStreet { x with publicStreetEntrances := 1 } = false := by decide

/-- Item [3] (one business and two dwellings) adds nothing: two dwellings already qualify under [1]. -/
theorem item3_redundant (x : Land) :
    (2 ≤ x.dwellingUnits || 2 ≤ x.businesses ||
      (1 ≤ x.businesses && 2 ≤ x.dwellingUnits)) =
    (2 ≤ x.dwellingUnits || 2 ≤ x.businesses) := by
  cases h1 : decide (2 ≤ x.dwellingUnits) <;> cases h2 : decide (2 ≤ x.businesses) <;>
    cases h3 : decide (1 ≤ x.businesses) <;> simp_all

/-- An exclusion always wins. -/
theorem excluded_never_nonpublic (x : Land) (h : x.excluded = true) :
    nonPublicStreet x = false := by simp [nonPublicStreet, h]

/-- Expressway is the only suffix in two lists. -/
theorem only_expressway_is_listed_twice (x : Suffix) :
    2 ≤ (listsOf x).length ↔ x = .expressway := by
  cases x <;> simp [listsOf]

/-- For every suffix in one list (or none), the two readings agree. -/
theorem readings_agree_off_expressway (x : Suffix) (s : Street) (h : x ≠ .expressway) :
    suffixOkAll x s = suffixOkAny x s := by
  cases x <;> simp_all [suffixOkAll, suffixOkAny, listsOf]

/-- A TxDOT freeway that is not a thoroughfare-type street may be called
"Expressway" if either list will do, but not if both must be met; the same
holds for a city major thoroughfare, which meets list b. but not list c. -/
theorem expressway_two_readings :
    let fwy : Street := { cls := .stateHighway }
    let mt : Street := { cls := .majorThoroughfare }
    suffixOkAny .expressway fwy = true ∧ suffixOkAll .expressway fwy = false ∧
    suffixOkAny .expressway mt = true ∧ suffixOkAll .expressway mt = false := by decide

/-- Under the "all lists" reading, Expressway needs a TxDOT highway that also
meets list b., for one by being divided. -/
example : suffixOkAll .expressway { cls := .stateHighway, dividedTwoEachWay := true } = true := by
  decide

/-- A TxDOT highway designated a major thoroughfare meets b., c. and d. -/
example :
    let h : Street := { cls := .majorThoroughfare, stateJurisdiction := true }
    suffixOkAll .expressway h = true ∧ suffixOkAll .highway h = true ∧
    suffixOkAll .road h = true := by decide

/-- "Freeway" may not name a city collector; "Lane" may not name a major thoroughfare. -/
example : suffixOkAny .freeway { cls := .collector } = false := by decide
example : suffixOkAny .lane { cls := .majorThoroughfare } = false := by decide
example : suffixOkAny .lane { cls := .localStreet } = true := by decide

/-- A new non-public street extending a public street, with a non-duplicate
name: (a)(1) requires the same name, (a)(2) forbids it, so no name meets both. -/
theorem extension_rules_conflict (n : Naming) (h1 : n.isNew = true) (h2 : n.extendsExisting = true)
    (h3 : n.existingIsDuplicate = false) (h4 : n.isNonPublic = true)
    (h5 : n.existingIsPublic = true) : nameOkLiteral n = false := by
  cases hs : n.sameName <;> simp [nameOkLiteral, rule1, rule2, h1, h2, h3, h4, h5, hs]

/-- With (2) controlling, such a street can be named: a different name, no symbols. -/
theorem specific_reading_is_satisfiable :
    nameOkSpecific ⟨true, true, true, false, true, false, false, false, false, 1, false, false⟩
      = true := by decide

/-- § 41-22(a) skips item (5). -/
theorem item_five_missing : 5 ∉ printedItems ∧ printedItems.length = 10 := by decide

/-- (8): meeting the same street twice without a name change fails. -/
example : otherRules ⟨true, false, false, false, false, false, false, false, false, 2, false, false⟩
    = false := by decide

/-- A deceased locally elected figure may name a collector but not a major thoroughfare. -/
example : figureAllowed .deceasedLocallyElected .collector = true ∧
    figureAllowed .deceasedLocallyElected .majorThoroughfare = false := by decide

/-- The 9-1-1 grounds apply only to streets the system serves. -/
theorem deny_needs_911 (a b c : Bool) : mayDeny false a b c = false := rfl

/-- Consecutive numbers fall on opposite sides of the street. -/
theorem consecutive_opposite (n : Nat) : sideOf n ≠ sideOf (n + 1) := by
  unfold sideOf
  by_cases h : n % 2 = 0
  · have : (n + 1) % 2 ≠ 0 := by omega
    simp [h, this]
  · have : (n + 1) % 2 = 0 := by omega
    simp [h, this]

example : sideOk false 1202 .right = true ∧ sideOk false 1203 .right = false ∧
    sideOk true 1203 .right = true := by decide

/-- Address 100 on two buildings breaks § 41-23(a)(3). -/
example : oneBuildingEach [(100, 1), (102, 2)] = true ∧
    oneBuildingEach [(100, 1), (100, 2)] = false := by decide

/-- No building permit without a site address. -/
theorem no_permit_without_address : mayAct .issueBuildingPermit false = false := rfl

/-- Before recordation, a parcel in the plat whose address came from
§ 41-23(d)(3) may be re-addressed by the director (no fee stated) or the
building official (fee). -/
theorem two_authorities_before_recordation :
    mayChange ⟨false, true, true⟩ = [(.director, false), (.buildingOfficial, true)] := by decide

/-- After recordation, only the building official, for a fee. -/
example : mayChange ⟨true, true, true⟩ = [(.buildingOfficial, true)] := by decide

/-- Some authority may always change a site address. -/
theorem someone_may_change (p : Parcel) : mayChange p ≠ [] := by
  rcases p with ⟨r, i, d⟩
  cases r <;> cases i <;> cases d <;> decide

/-- A marker in public-street colours fails § 41-31(c); an approved one that
departs from the Director's standards fails (a). -/
example : markerOk ⟨true, true, true, true⟩ = false ∧ markerOk ⟨true, true, false, true⟩ = true ∧
    markerOk ⟨true, true, false, false⟩ = false := by decide

/-- A marker left wrong for 30 days: up to $15,000 under § 1-6. -/
example : generalMaxFine 30 = dollars 15_000 := rfl

/-- Every "51 percent" is a majority in the ordinary sense. -/
theorem fifty_one_implies_majority (s n : Nat) (h : 0 < n) (hm : majority41 s n = true) :
    ordinaryMajority s n = true := by
  simp only [majority41, atLeastPercent, ordinaryMajority, decide_eq_true_eq] at *
  omega

/-- But not the other way: 101 of 200 is more than half, and short of 51 percent. -/
theorem fifty_one_is_not_majority :
    ordinaryMajority 101 200 = true ∧ majority41 101 200 = false := by decide

/-- For three owners, two signers meet both tests. -/
example : majority41 2 3 = true ∧ majority41 1 3 = false := by decide

/-- A 75% petition always meets 51 percent. -/
theorem seventy_five_implies_majority (s n : Nat) (h : atLeastPercent 75 s n = true) :
    majority41 s n = true := by
  simp only [majority41, atLeastPercent, decide_eq_true_eq] at *
  omega

/-- 30 of 40 owners can change a public street's name; 29 cannot. A non-public
street needs only 21 of 40. -/
example : changePetitionOk true ⟨40, 30, true, true, true, true⟩ = true ∧
    changePetitionOk true ⟨40, 29, true, true, true, true⟩ = false ∧
    changePetitionOk false ⟨40, 21, true, true, true, true⟩ = true := by decide

/-- Approval on 15 January 2026 takes effect 15 April 2026. -/
example : effectiveDay (date 2026 1 15) = date 2026 4 15 := by decide

/-- Notice on 2 March 2026: comments run at least to 1 April 2026. -/
example : earliestCommentClose (date 2026 3 2) = date 2026 4 1 := by decide

/-- § 41-39: a public-safety finding needs no petition. -/
theorem safety_override (p : Petition) : directorMayRename true p = true := rfl

/-- And without the finding no petition lets the director change the name. -/
theorem petition_gives_director_no_power (p : Petition) : directorMayRename false p = false := rfl

/-- § 41-37's reference to division 2 adds only the marker designation. -/
theorem division_two_adds_only_marker_rules (m : Marker) :
    division2NameRequirement m = m.showsPrivate := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def expresswayLists : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 41-22(a)(4)b.–c.: 'Expressway' is in two lists, each saying \
    'shall be used only to designate'. Must a street called Expressway meet both lists, \
    or either?"
  assumed := "Both readings are modelled (`suffixOkAll`, `suffixOkAny`); neither is taken \
    as the law."

def extensionConflict : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 41-22(a)(1)–(2): when a new non-public street directly \
    extends a public street, does (a)(1) (keep the name) or (a)(2) (do not) govern?"
  assumed := "(a)(2), the more specific rule, governs (`nameOkSpecific`)."

def majorityIsFiftyOne : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 41-36: is a 'majority' 51 percent of owners exactly as \
    defined (so 101 of 200 falls short), or more than half?"
  assumed := "51 percent, as defined (`majority41`)."

theorem expresswayLists_settled : Settled expresswayLists := sorry
theorem extensionConflict_settled : Settled extensionConflict := sorry
theorem majorityIsFiftyOne_settled : Settled majorityIsFiftyOne := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch41StreetNames
