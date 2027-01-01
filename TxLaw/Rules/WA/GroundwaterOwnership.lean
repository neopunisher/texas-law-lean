import TxLaw.Rules.Core

/-!
# Water Code § 36.002: who owns the groundwater

What the section says a landowner has in the water under the land, and what
regulation it leaves in place, on the day asked about. Written from the official
text as downloaded (current through 2025) and, for earlier texts, from the
enrolled bills (H.B. 2423 (2005), S.B. 332 (2011), H.B. 4112 (2015)). The text
of 1 September 1995 is as quoted in footnote 100 of Edwards Aquifer Authority v.
Day, 369 S.W.3d 814 (Tex. 2012).

| Version | From | What the section says |
|---|---|---|
| `v1995` | 1995-09-01 | ownership and rights "recognized", "subject to rules promulgated by a district" |
| `v2001` | 2001-09-01 | "except as those rights may be limited or altered by rules promulgated by a district" |
| `v2005` | 2005-09-01 | adds: a district rule may not discriminate against land in a federal conservation program |
| `v2011` | 2011-09-01 | "a landowner owns the groundwater below the surface ... as real property"; (b)–(e) |
| `v2015` | 2015-06-16 | adds (b)(2), "any other right recognized under common law"; renumbers the limits (b-1) |

Before 2011 the section does not say what kind of ownership it recognizes, so a
question about ownership in place gets `false` from `statesInPlaceOn` (the text
does not say it) and `none` from `protectedByTextOn` (the text alone does not
answer). That is not a finding that there was none: Day holds that ownership in
place is the common law.

One tension in the text is resolved by the case law. Subsection (c) forbids construing "this
code" to grant authority to deprive or divest a landowner of the ownership,
while (e) leaves untouched regulation under three special laws, one of which can
forbid nearly all production. Day reads "deprive" and "divest" not to include a
taking for which compensation is due (`CaseLaw.cAndE_ruling`).

Not modelled: whether any regulation is a taking (Tex. Const. art. I § 17(a)) or
what is owed for one; the Edwards Aquifer Authority Act and its permit amounts;
when water loses its character as groundwater (§§ 11.021, 11.023); the rule of
capture and the defences (b-1)(2) preserves; district rules themselves. This is
a reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.GroundwaterOwnership

/-! ## 1. Types -/

/-- The texts of § 36.002. -/
inductive Version where
  | v1995 | v2001 | v2005 | v2011 | v2015
  deriving DecidableEq, Repr

/-- Who is drilling. (b) names "the landowner, including a landowner's lessees,
heirs, or assigns". -/
inductive Holder where
  | landowner | lessee | heir | assign | stranger
  deriving DecidableEq, Repr

/-- Sources of regulation the section mentions or leaves to others. -/
inductive Regulation where
  /-- A district's "minimum well spacing or tract size requirements". (d)(1) -/
  | spacingOrTractSize
  /-- Production regulated under § 36.113, 36.116, 36.122, otherwise under
  chapter 36, or under a special law governing a district. (d)(2) -/
  | districtProduction
  /-- Chapter 626, Acts of the 73rd Legislature, 1993 (Edwards Aquifer Authority). (e)(1) -/
  | edwardsAquiferAct
  /-- Special District Local Laws Code ch. 8801 (Harris-Galveston). (e)(2) -/
  | harrisGalveston
  /-- Special District Local Laws Code ch. 8834 (Fort Bend). (e)(3) -/
  | fortBend
  /-- A district rule treating land in a federal conservation program worse than
  irrigated land (former § 36.002 (2005); § 36.101(a)(6), (a-1) from 2011). -/
  | conservationLandDiscrimination
  /-- A limit resting on neither chapter 36 nor a special law. -/
  | unauthorized
  deriving DecidableEq, Repr

/-- A well and who is behind it. -/
structure Drilling where
  who : Holder := .landowner
  /-- "causing waste". (b)(1) -/
  causesWaste : Bool := false
  /-- "malicious drainage of other property". (b)(1) -/
  drainsMaliciously : Bool := false
  /-- "negligently causing subsidence". (b)(1) -/
  negligentSubsidence : Bool := false
  /-- A district's spacing or tract size requirement is not met. (d)(1) -/
  failsSpacingRule : Bool := false
  deriving DecidableEq, Repr

/-- A landowner and a permit: what was asked for and what was allowed, in
acre-feet a year. -/
structure Permit where
  /-- Owns the surface over the water. -/
  ownsSurface : Bool
  askedAcreFeet : Nat
  grantedAcreFeet : Nat
  /-- (b), (c): the applicant's standing under "a landowner, including a
  landowner's lessees, heirs, or assigns", for one who holds the groundwater
  without the surface; `.stranger` (the default) when nothing beyond
  `ownsSurface` is found. -/
  holder : Holder := .stranger
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

def Version.since : Version → Day
  | .v1995 => date 1995 9 1 | .v2001 => date 2001 9 1 | .v2005 => date 2005 9 1
  | .v2011 => date 2011 9 1 | .v2015 => date 2015 6 16

def Version.all : List Version := [.v1995, .v2001, .v2005, .v2011, .v2015]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- § 36.002(a) (from 2011): "The legislature recognizes that a landowner owns
the groundwater below the surface of the landowner's land as real property."
Earlier texts recognize "ownership and rights" without saying of what kind. -/
def s36_002a : Version → Bool
  | .v2011 | .v2015 => true
  | _ => false

/-- § 36.002(b)(1): the right to "drill for and produce the groundwater ...
without causing waste or malicious drainage of other property or negligently
causing subsidence", "subject to Subsection (d)". -/
def s36_002b1 (w : Drilling) : Bool :=
  w.who != .stranger && !w.causesWaste && !w.drainsMaliciously && !w.negligentSubsidence &&
    !w.failsSpacingRule

/-- § 36.002(b)(2) (from 2015): "have any other right recognized under common
law". -/
def s36_002b2 : Version → Bool
  | .v2015 => true
  | _ => false

/-- § 36.002(b-1)(1) (in (b)(1) from 2011): does the ownership entitle the owner
"to the right to capture a specific amount of groundwater"? `some false` from
2011; earlier texts say nothing. -/
def s36_002b_1_1 : Version → Option Bool
  | .v2011 | .v2015 => some false
  | _ => none

/-- § 36.002(d), (e): does the section say it leaves this regulation in place?
Spacing and tract size requirements ((d)(1)), production regulated under
chapter 36 or a special law governing a district ((d)(2)) and the three named
laws ((e)) are. A rule against conservation-program land is not saved from
2005, when the section first forbade it; `d` here stands for the date of the
rule. H.B. 2423 § 6 limits which rules the 2005 change reaches, with exceptions
for one district that reach older rules (`hb2423Reaches`), which the version
chosen by `d` does not show. Before 2011 the section made the rights subject
to district rules and reached only "this code", so the special laws stood
outside it. A limit with no statute behind it is saved by nothing here. -/
def s36_002de : Version → Regulation → Bool
  | _, .spacingOrTractSize => true
  | _, .districtProduction => true
  | _, .edwardsAquiferAct => true
  | _, .harrisGalveston => true
  | _, .fortBend => true
  | v, .conservationLandDiscrimination => v == .v1995 || v == .v2001
  | _, .unauthorized => false

/-- A matter H.B. 2423 (2005) may reach. -/
structure ConservationMatter where
  /-- The day the district adopted the rule: the rule itself, or the one a permit
  was issued or an application filed under. -/
  ruleAdopted : Day
  /-- § 6(b): an application filed with the Hudspeth County Underground Water
  Conservation District No. 1 that was pending on 1 September 2005, or a permit
  decision of that district not final then. -/
  hudspethUndecided : Bool := false
  deriving DecidableEq, Repr

/-- H.B. 2423 § 6: "(a) Except as provided by Section 5 and Subsection (b) of
this section, the changes in law made by this Act apply only to a rule adopted
... on or after the effective date of this Act or to a permit issued or an
application filed pursuant to a rule adopted on or after the effective date",
and "(b) ... apply to" the Hudspeth district's pending applications and
non-final permit decisions. § 7: effective 1 September 2005. Not modelled: § 5,
which also had that district amend, within 90 days, "any rule enacted before the
effective date of this Act that is void" under amended § 36.101(a). -/
def hb2423Reaches (m : ConservationMatter) : Bool :=
  Version.v2005.since ≤ m.ruleAdopted || m.hudspethUndecided

/-- § 36.002(d)(3): does the section require a district to give each owner a
share proportional to acreage? No, from 2011. -/
def s36_002d3_requiresProportionalShare : Version → Option Bool
  | .v2011 | .v2015 => some false
  | _ => none

/-! ## 3. The rules on a date -/

/-- Does the section in force on `d` say the landowner owns the water in place,
as real property? -/
def statesInPlaceOn (d : Day) : Option Bool := (versionOn d).map s36_002a

/-- Does the section in force on `d` give an entitlement to a specific amount?
`none`: it says nothing, or did not exist. -/
def specificAmountOn (d : Day) : Option Bool := (versionOn d).bind s36_002b_1_1

/-- Does the section in force on `d` leave this regulation standing? -/
def preservesOn (d : Day) (r : Regulation) : Option Bool := (versionOn d).map (s36_002de · r)

/-- Is the interest "property" by the text's own words, so that Tex. Const. art.
I § 17(a) ("No person's property shall be taken ... without adequate
compensation") speaks to it? From 2011 (a) calls the landowner's ownership real
property, and (b) and (c) give "the groundwater ownership and rights described
by this section" to "a landowner, including a landowner's lessees, heirs, or
assigns", so the surface owner and those three are within the words. `none`
where the statute does not say: before 2011, and for anyone else, whose interest
the section neither calls property nor says is not. Then only the common law can
answer. Whether there **was** a taking is not asked. -/
def protectedByTextOn (d : Day) (p : Permit) : Option Bool :=
  match statesInPlaceOn d with
  | some true => if p.ownsSurface || p.holder != .stranger then some true else none
  | _ => none

/-- Sections the dated rules account for. -/
def versioned : List (Code × String) := [(.WA, "36.002")]

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.WA, "36.002"), (.WA, "36.001"), (.WA, "36.101"), (.WA, "36.113"), (.WA, "36.116"),
   (.WA, "36.122"), (.CN, "1.17")]

#guard citesExist cites

/-! ## 4. Statements and proofs -/

theorem versionOn_boundaries :
    ([.v1995, .v2001, .v2005, .v2011, .v2015] : List Version).all (fun v =>
        versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
      versionOn ⟨Version.v1995.since.n - 1⟩ = none := by decide

/-- **The words "as real property" date from 1 September 2011.** -/
theorem in_place_from_2011 :
    statesInPlaceOn (date 2011 8 31) = some false ∧ statesInPlaceOn (date 2011 9 1) = some true := by
  decide

/-- Owning the water in place and having no right to any particular amount of
it are both in the current text. -/
theorem owns_but_no_fixed_amount :
    s36_002a .v2015 = true ∧ s36_002b_1_1 .v2015 = some false := by decide

/-- Waste, malicious drainage or negligent subsidence each take a well outside
the right to drill, for the owner as for a lessee. -/
theorem waste_is_outside (w : Drilling) (h : w.causesWaste = true) : s36_002b1 w = false := by
  simp [s36_002b1, h]

example : s36_002b1 {} = true ∧ s36_002b1 { who := .lessee } = true ∧
    s36_002b1 { who := .stranger } = false ∧ s36_002b1 { failsSpacingRule := true } = false := by
  decide
-- The section saves Edwards Aquifer regulation, and not a limit with no statute behind it.
example : preservesOn (date 2012 2 24) .edwardsAquiferAct = some true ∧
    preservesOn (date 2012 2 24) .unauthorized = some false ∧
    preservesOn (date 2004 1 1) .conservationLandDiscrimination = some true ∧
    preservesOn (date 2006 1 1) .conservationLandDiscrimination = some false := by decide
-- § 6: a 2004 rule is outside the 2005 change, except on a Hudspeth County matter
-- still undecided on 1 September 2005 (§ 5's order to that district to amend its
-- void rules is not modelled).
#guard !hb2423Reaches { ruleAdopted := date 2004 1 1 }
#guard hb2423Reaches { ruleAdopted := date 2004 1 1, hudspethUndecided := true }
#guard hb2423Reaches { ruleAdopted := date 2005 9 1 }
/-- A surface owner allowed 14 of the 700 acre-feet asked for (Day's figures). -/
def fourteenOfSevenHundred : Permit :=
  { ownsSurface := true, askedAcreFeet := 700, grantedAcreFeet := 14 }

-- The owner's interest is property; the text fixes no amount.
example : protectedByTextOn (date 2012 2 24) fourteenOfSevenHundred = some true := by decide
-- On the day of a 1996 application the statute alone does not say.
example : protectedByTextOn (date 1996 12 30) fourteenOfSevenHundred = none := by decide
-- A city that took an assignment of the groundwater without the surface is
-- within (b) and (c); of a stranger to the land the section says nothing.
#guard protectedByTextOn (date 2012 2 24)
  { ownsSurface := false, askedAcreFeet := 700, grantedAcreFeet := 14, holder := .assign }
    == some true
#guard protectedByTextOn (date 2012 2 24)
  { ownsSurface := false, askedAcreFeet := 700, grantedAcreFeet := 14 } == none

namespace CaseLaw

/-- `protectedByTextOn` before 2011, where it answers `none`. -/
def inPlaceAtCommonLaw : OpenQuestion where
  sections := [(.WA, "36.002"), (.CN, "1.17")]
  question := "Apart from the 2011 words, does a landowner own groundwater in place, as property \
    that art. I § 17(a) protects?"
  assumed := "Yes (Day). The definitions do not compute it: before 2011 they return `none`."

/-- `s36_002de` for the special laws, and (c). -/
def cAndE : OpenQuestion where
  sections := [(.WA, "36.002")]
  question := "Can regulation that § 36.002(e) preserves forbid production so far that it would \
    'deprive or divest' the owner under § 36.002(c)?"
  assumed := "No conflict: (c) does not speak to a taking for which compensation is due, so the \
    regulation stands and any compensation is a separate question (Day)."

def inPlaceAtCommonLaw_ruling : Ruling inPlaceAtCommonLaw where
  citation := "Edwards Aquifer Authority v. Day, 369 S.W.3d 814 (Tex. 2012)"
  opinion := 895390
  court := .highest
  words := "We decide in this case whether land ownership includes an interest in groundwater in \
    place that cannot be taken for public use without adequate compensation guaranteed by article \
    I, section 17(a) of the Texas Constitution ... We hold that it does ... We now hold that \
    this correctly states the common law regarding the ownership of groundwater in place."
  holding := "Yes. At common law a landowner owns the groundwater in place, by the rule stated \
    for oil and gas in Elliff, and that interest cannot be taken for public use without adequate \
    compensation under art. I, § 17(a). `protectedByTextOn` answers from the statute's words \
    alone and so stays `none` before 2011; the answer for those days is this ruling."
  changed := false
  currency := "H.B. 4112 (2015) amended § 36.002 after the opinion, adding in (b)(2) 'any other \
    right recognized under common law' and moving the two limits to (b-1); it takes nothing from \
    the common-law ownership Day held. Art. I, § 17 was last amended in 2009, before the opinion."

def cAndE_ruling : Ruling cAndE where
  citation := "Edwards Aquifer Authority v. Day, 369 S.W.3d 814 (Tex. 2012)"
  opinion := 895390
  court := .highest
  words := "If prohibiting all groundwater use except for domestic and livestock purposes does \
    not divest a landowner of groundwater ownership, then either the groundwater rights \
    recognized by section 36.002 are extremely limited, or else by “deprive” and “divest” \
    subsection (c) does not include a taking of property rights for which adequate compensation \
    is constitutionally guaranteed. We think the latter is true."
  holding := "No conflict. Subsection (c) does not reach a taking for which the constitution \
    guarantees compensation, so regulation that (e) preserves stands even where it confines an \
    owner to domestic and livestock use; whether it takes property is a separate question under \
    art. I, § 17(a)."
  changed := false
  currency := "H.B. 4112 (2015) amended § 36.002 after the opinion, in (b) and new (b-1). \
    Subsection (c) reads as Day quoted it, and (e) still saves regulation under the same three \
    special laws."


end CaseLaw

end TxLaw.Rules.WA.GroundwaterOwnership
