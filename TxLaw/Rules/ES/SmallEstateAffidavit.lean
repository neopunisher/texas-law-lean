import TxLaw.Rules.Core

/-!
# Estates Code §§ 205.001, 205.002, 205.006, 205.008: the small estate affidavit

Written from the official text as downloaded (current through 2025).

* § 205.001 – when the distributees of an intestate are entitled to the estate
  without a personal representative: (1) 30 days since death, (2) no petition
  for a representative pending or granted, (3) non-exempt assets of $75,000 or
  less on the date of the affidavit, (4) a conforming affidavit filed, (5) the
  judge's approval, (6) copies given under § 205.004; and "to the extent" the
  non-exempt assets exceed the known non-exempt liabilities.
* § 205.002 – who must swear to the affidavit and what it must show and include.
* § 205.006 – title to a homestead that is the only real property; the bona
  fide purchaser; the undisclosed heir's recovery.
* § 205.008 – the chapter does not touch property under a will, and passes title
  to no real property but the homestead.

Read with them: § 205.003 (the judge "may approve"), § 205.004 (copies),
§ 205.005 (the record), § 205.007 (liability; it contemplates an affidavit whose
statements are untrue), § 205.009 ("homestead" and "exempt property" mean only
what could be set aside under § 353.051), § 353.051 (set-aside), § 353.052
(delivery of the homestead), § 101.001 and § 255.152 and § 202.002 (how the
Code uses "dies intestate"), and the definitions in §§ 22.004 ("child"),
22.010, 22.012, 22.013, 22.015, 22.018, 22.022 ("minor"), 22.031 and 22.034,
which § 22.001(a) applies unless the context shows another meaning.

**Modelled.** Eligibility as a Bool, clause by clause; the value tested by the
$75,000 cap and the measure of the entitlement, both with § 205.009 applied;
the requirements of the affidavit; when homestead title may be transferred
under the affidavit; when a buyer takes free of an undisclosed heir; when the
undisclosed heir may recover from the heir who was paid.

**What follows from § 205.009.** "Homestead" and "exempt property" are excluded
from the cap only when they could be set aside under § 353.051, which sets the
homestead aside for a surviving spouse and minor children. With neither, the
house counts toward the $75,000 (`homestead_counts_without_spouse_or_minor`)
and is not a "homestead" whose title § 205.006 can pass
(`homestead_title_needs_spouse_or_minor`).

**Choices**, each marked "**A choice:**" and listed under `CaseLaw` at the end:
who § 353.051 makes "eligible"; whether its "minor children" take the meaning of
"child" in § 22.004, with its presumed father; when "if warranted by the facts" in
§ 205.002(a)(1)(C) applies; whether a partial intestacy counts; when
conditions (1) and (2) are tested; whether "show the existence of the
conditions" in § 205.002(a)(2) means "state" or "truly show", and so whether
homestead title depends on (1)–(3) being true; whether a bona fide purchaser may
rely on a recorded affidavit that states them falsely; whether an heir the
affidavit leaves out, who did not swear to it, defeats that reliance; whether
the "to the extent"
measure reaches the homestead; what else "an affidavit that meets the
requirements of this chapter" in § 205.006(a) requires; whether the last
sentence of § 205.006(b) is the only source of constructive notice.

**Not modelled.** What property is a homestead or exempt (Constitution art. XVI,
Property Code ch. 41–42) or how it is valued; who is "disinterested"; who is an
"adult" child (the Code defines "minor", not "adult", so the two kinds of adult
child in § 353.051(a)(2)(B)–(C) are given as findings); whether Government Code
§ 311.014(b) carries the 30 days of § 205.001(1) past a weekend or holiday; which
court has jurisdiction and venue; § 205.004's list of persons (one flag);
§ 205.005 (keeping the record); § 205.007 (liability of payors and
distributees); creditors' rights beyond the words "remains subject to". This is
a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ES.SmallEstateAffidavit

/-! ## 1. Types -/

/-- What the decedent left by will. § 205.001 ("dies intestate"); § 205.008(a);
§ 22.034 (a "will" includes a codicil and an instrument that only appoints an
executor or guardian, restricts a disposition, or revokes another will). -/
inductive Will where
  /-- No will at all. -/
  | none
  /-- A will that disposes of the whole estate. -/
  | disposesOfAll
  /-- A will that leaves some or all of the estate undisposed of (including an
  instrument under § 22.034(2) that disposes of nothing). -/
  | disposesOfPart
  deriving DecidableEq, Repr

/-- One distributee (§ 22.010), as § 205.002(a)(1)(B)–(C) asks about them. -/
structure Distributee where
  /-- Has legal capacity. § 205.002(a)(1)(B) -/
  hasCapacity : Bool := true
  /-- Swore to the affidavit. § 205.002(a)(1)(B) -/
  swore : Bool := false
  /-- For a minor, the natural guardian or next of kin, or for another
  incapacitated distributee, the guardian, swore to the affidavit.
  § 205.002(a)(1)(C) -/
  representativeSwore : Bool := false
  /-- The affidavit names them. One it leaves out is the "heir who is not
  disclosed in the recorded affidavit" of § 205.006(b)–(c). -/
  disclosed : Bool := true
  deriving DecidableEq, Repr

/-- A child of the decedent, as §§ 22.004 and 22.022 ask about one. -/
structure Child where
  /-- Age in completed years. -/
  age : Nat
  /-- Has a presumed father. § 22.004(b) -/
  hasPresumedFather : Bool := true
  /-- An adopted child, however the adoption occurred. § 22.004(a) -/
  adopted : Bool := false
  /-- Has been married. § 22.022(1) -/
  everMarried : Bool := false
  /-- "has ... had the disabilities of minority removed for general purposes".
  § 22.022(2) -/
  disabilitiesRemoved : Bool := false
  deriving DecidableEq, Repr

/-- § 22.004(a): "'Child' includes an adopted child". (b): "The term 'child'
does not include a child who does not have a presumed father unless a provision
of this code expressly states that a child who does not have a presumed father
is included." Neither § 353.051 nor chapter 205 says so.
**A choice:** (b) is applied as written to the "minor children" of § 353.051: the
context does not make a different meaning "otherwise apparent" (§ 22.001(a)).
The words reach a mother's child as well as a father's.
**A choice:** an adopted child is a child under (a) with or without a presumed
father. -/
def Child.isChild (c : Child) : Bool := c.hasPresumedFather || c.adopted

/-- § 22.022: "'Minor' means a person younger than 18 years of age who: (1) has
never been married; and (2) has not had the disabilities of minority removed
for general purposes." -/
def Child.isMinor (c : Child) : Bool := c.age < 18 && !c.everMarried && !c.disabilitiesRemoved

/-- An unmarried 17-year-old is a minor; at 18, or once married, or with the
disabilities of minority removed, not. -/
example : Child.isMinor { age := 17 } = true ∧ Child.isMinor { age := 18 } = false ∧
    Child.isMinor { age := 17, everMarried := true } = false ∧
    Child.isMinor { age := 16, disabilitiesRemoved := true } = false := by decide

/-- Where a petition for the appointment of a personal representative (§ 22.031)
stands. § 205.001(2) -/
inductive Petition where
  | noneFiled
  /-- "is pending" -/
  | pending
  /-- "has been granted" -/
  | granted
  /-- Denied, dismissed or withdrawn: neither pending nor granted. -/
  | ended
  deriving DecidableEq, Repr

/-- The estate, the family, the affidavit and the proceedings. Money in cents.
Every fact is taken as of the date of the affidavit (see `s001_1`). -/
structure Facts where
  /-- § 205.001 opening words; § 205.008(a). -/
  will : Will := .none
  /-- "the date of the decedent's death". § 205.001(1) -/
  died : Day
  /-- "the date of the affidavit". § 205.001(3) -/
  affidavitDate : Day
  /-- § 205.001(2) -/
  petition : Petition := .noneFiled
  /-- A surviving spouse. § 353.051(a)(1), (a)(2)(A), via § 205.009 -/
  survivingSpouse : Bool := false
  /-- The decedent's children, so far as their minority is in question.
  § 353.051(a)(1), (a)(2)(A) set property aside for "minor children", via
  § 205.009; § 22.022 says who is one. -/
  children : List Child := []
  /-- An unmarried adult child remaining with the decedent's family, a "child"
  in the sense of § 22.004 (see `Child.isChild`). § 353.051(a)(2)(B), via § 205.009 -/
  unmarriedAdultChildAtHome : Bool := false
  /-- An adult child who is incapacitated, a "child" in the sense of § 22.004.
  § 353.051(a)(2)(C), via § 205.009 -/
  incapacitatedAdultChild : Bool := false
  /-- Value of the decedent's homestead, if there is one. §§ 205.001(3), 205.006(a) -/
  homestead : Option Cents := none
  /-- Value of other exempt property, of the kind § 353.051(a)(2) sets aside
  (Property Code § 42.002(a)). §§ 205.001(3), 205.009 -/
  exemptPersonal : Cents := 0
  /-- Value of every other estate asset. § 205.001(3) -/
  otherAssets : Cents := 0
  /-- The estate holds real property other than the homestead. § 205.006(a) -/
  otherRealProperty : Bool := false
  /-- Known liabilities secured by the homestead. § 205.001 opening words -/
  debtsOnHomestead : Cents := 0
  /-- Known liabilities secured by other exempt property. § 205.001 opening words -/
  debtsOnExempt : Cents := 0
  /-- Every other known liability. § 205.001 opening words -/
  otherDebts : Cents := 0
  /-- Disinterested witnesses who swore to the affidavit. § 205.002(a)(1)(A) -/
  disinterestedWitnesses : Nat := 0
  /-- § 205.002(a)(1)(B)–(C), (a)(3)(B) -/
  distributees : List Distributee := []
  /-- The affidavit states that the conditions of § 205.001(1)–(3) exist. § 205.002(a)(2) -/
  statesConditions : Bool := false
  /-- It lists all known estate assets and liabilities. § 205.002(a)(3)(A) -/
  listsAssetsAndLiabilities : Bool := false
  /-- The asset list marks which assets are claimed exempt. § 205.002(b) -/
  marksClaimedExempt : Bool := false
  /-- It gives each distributee's name and address. § 205.002(a)(3)(B) -/
  namesAndAddresses : Bool := false
  /-- It states the family history facts concerning heirship. § 205.002(a)(3)(C) -/
  familyHistory : Bool := false
  /-- Filed with the clerk of the court with jurisdiction and venue. § 205.001(4) -/
  filedWithProperClerk : Bool := false
  /-- The judge approved it. §§ 205.001(5), 205.003 -/
  judgeApproved : Bool := false
  /-- The distributees gave a certified copy to each person § 205.004 lists. § 205.001(6) -/
  copiesGiven : Bool := false
  /-- Recorded in the deed records of a county where the homestead is. § 205.006(a) -/
  recordedWhereHomesteadIs : Bool := false
  deriving Repr

/-- A sale of the homestead after title passed under the affidavit. § 205.006(b)–(c) -/
structure Purchase where
  /-- "bona fide purchaser" § 205.006(b) -/
  bonaFide : Bool := true
  /-- "for value" § 205.006(b)–(c) -/
  forValue : Bool := true
  /-- Actual notice of the undisclosed heir. § 205.006(b) -/
  actualNotice : Bool := false
  /-- An affidavit, judgment of heirship, or title transaction in the chain of
  title in the deed records identifies the heir as the decedent's heir. An
  instrument that only names the person does not count. § 205.006(b), last
  sentence -/
  heirInChainOfTitle : Bool := false
  /-- Constructive notice from any other source. § 205.006(b) says when a buyer
  "has constructive notice", with "if", not "only if" (see `constructiveNotice`). -/
  otherConstructiveNotice : Bool := false
  /-- The seller is an heir who received the consideration. § 205.006(c) -/
  sellerHeirPaid : Bool := true
  deriving DecidableEq, Repr

/-- Real property, as § 205.008(b) divides it. -/
inductive Parcel where
  | homestead | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "minor children", § 353.051(a)(1), (a)(2)(A): the decedent left a child
(§ 22.004) who is a minor under § 22.022. -/
def minorChildren (f : Facts) : Bool := f.children.any fun c => c.isChild && c.isMinor

/-- § 205.009 with § 353.051(a)(1): the homestead is set aside "for the use
and benefit of the decedent's surviving spouse and minor children".
**A choice:** with neither, the homestead is not "eligible to be set aside".
Support: § 353.051(a)(1) names only those persons; § 353.051(b)(1) lets only
the spouse or a person acting for minor children apply for the homestead
((b)(2) excludes it for adult children); § 353.052(e) delivers the homestead
only to "the decedent's surviving spouse" or "the guardian of the decedent's
minor children". (§ 205.009 also excludes property that is merely claimed as
homestead but would not be set aside; that is not modelled.) -/
def homesteadFamily (f : Facts) : Bool := f.survivingSpouse || minorChildren f

/-- § 205.009 with § 353.051(a)(2): other exempt property is set aside for the
spouse, minor children, unmarried adult children remaining with the family, and
incapacitated adult children. **A choice**, as for `homesteadFamily`. -/
def exemptFamily (f : Facts) : Bool :=
  f.survivingSpouse || minorChildren f || f.unmarriedAdultChildAtHome || f.incapacitatedAdultChild

/-- § 205.009: the estate has a "homestead" in the sense of this chapter. -/
def s009Homestead (f : Facts) : Bool := f.homestead.isSome && homesteadFamily f

/-- What the homestead adds to the assets that count: nothing if § 205.009
lets it be excluded, its value otherwise. -/
def countedHomestead (f : Facts) : Cents :=
  if homesteadFamily f then 0 else f.homestead.getD 0

/-- What other exempt property adds to the assets that count. -/
def countedExempt (f : Facts) : Cents := if exemptFamily f then 0 else f.exemptPersonal

/-- "the estate assets, excluding homestead and exempt property". § 205.001(3) -/
def nonExemptAssets (f : Facts) : Cents := f.otherAssets + countedHomestead f + countedExempt f

/-- "the known liabilities of the estate, excluding any liabilities secured by
homestead and exempt property". § 205.001 opening words, with § 205.009. -/
def countedDebts (f : Facts) : Cents :=
  f.otherDebts + (if homesteadFamily f then 0 else f.debtsOnHomestead)
    + (if exemptFamily f then 0 else f.debtsOnExempt)

/-- § 205.001 opening words: "a decedent who dies intestate".
**A choice:** a decedent who left no will; a will that leaves part of the
estate undisposed of does not make the decedent one "who dies intestate".
The Code's own usage supports this: § 101.001(a) treats a person who "dies
leaving a lawful will" (whose undevised estate goes to heirs under (a)(3))
apart from (b), "a person who dies intestate"; § 255.152(c) has a failed
residue pass "as if the testator had died intestate"; § 202.002(1) and
(2)(A) draw the same line. § 205.008(a) keeps property under a will out of the
chapter in any case. -/
def intestate (f : Facts) : Bool := f.will == .none

/-- § 205.001(1): "30 days have elapsed since the date of the decedent's death".
The day of death is not counted (Government Code § 311.014(a), which § 21.002
applies to this code), so the 30th day is `died.plus 30`.
**A choice:** (1) and (2) carry no date of their own; they are tested, as (3)
is, on the date of the affidavit, which § 205.002(a)(2) requires to show them. -/
def s001_1 (f : Facts) : Bool := f.died.plus 30 ≤ f.affidavitDate

/-- § 205.001(2): "no petition for the appointment of a personal representative
is pending or has been granted" -/
def s001_2 (f : Facts) : Bool := f.petition != .pending && f.petition != .granted

/-- § 205.001(3): the value of the estate assets on the date of the affidavit,
"excluding homestead and exempt property, does not exceed $75,000" -/
def s001_3 (f : Facts) : Bool := nonExemptAssets f ≤ 75_000_00

/-- § 205.002(a)(1)(A): sworn to by "two disinterested witnesses" -/
def s002a1A (f : Facts) : Bool := 2 ≤ f.disinterestedWitnesses

/-- § 205.002(a)(1)(B): sworn to by "each distributee of the estate who has
legal capacity" -/
def s002a1B (f : Facts) : Bool := f.distributees.all fun d => !d.hasCapacity || d.swore

/-- § 205.002(a)(1)(C): "if warranted by the facts", the natural guardian or
next of kin of a minor distributee or the guardian of another incapacitated one.
**A choice:** the facts warrant it whenever a distributee lacks capacity.
Consequence: an incapacitated adult distributee who has no guardian leaves no
one who can swear for them, so (C), and with it the whole procedure, fails
(`no_guardian_blocks_affidavit`); "if warranted by the facts" could instead be
read to excuse exactly that case. `Distributee` does not tell a minor ("natural
guardian or next of kin") from another incapacitated person ("the guardian"). -/
def s002a1C (f : Facts) : Bool :=
  f.distributees.all fun d => d.hasCapacity || d.representativeSwore

/-- § 205.002(a)(2): "show the existence of the conditions prescribed by
Sections 205.001(1), (2), and (3)".
**A choice:** "show" is read as "state": the affidavit meets (a)(2) when it
states that (1)–(3) exist, true or not. § 205.007(a)(2) (a payor need not
"inquire into the truth of any statement in the affidavit"), (c) (the persons
who executed it are liable for loss from reliance on it) and (d) ("on proof of
the facts required to be stated in the affidavit") all contemplate an affidavit
whose statements may be untrue. `entitled` still requires (1)–(3) to be true,
because § 205.001 lists them as conditions of their own; `s006a` requires it
too, a second choice (see `CaseLaw.truthOfConditionsForTitle`). The purchaser
who relies on the recorded affidavit does not (`s006bRely`). -/
def s002a2 (f : Facts) : Bool := f.statesConditions

/-- § 205.002(a)(3)(A): "a list of all known estate assets and liabilities" -/
def s002a3A (f : Facts) : Bool := f.listsAssetsAndLiabilities

/-- § 205.002(a)(3)(B): "the name and address of each distributee" -/
def s002a3B (f : Facts) : Bool := f.namesAndAddresses

/-- § 205.002(a)(3)(C): "the relevant family history facts concerning heirship" -/
def s002a3C (f : Facts) : Bool := f.familyHistory

/-- § 205.002(b): the asset list "must indicate which assets the applicant
claims are exempt" -/
def s002b (f : Facts) : Bool := f.marksClaimedExempt

/-- An affidavit "that meets the requirements of Section 205.002". -/
def s002 (f : Facts) : Bool :=
  s002a1A f && s002a1B f && s002a1C f && s002a2 f && s002a3A f && s002a3B f && s002a3C f && s002b f

/-- § 205.001(4): such an affidavit "is filed with the clerk of the court that
has jurisdiction and venue of the estate" -/
def s001_4 (f : Facts) : Bool := s002 f && f.filedWithProperClerk

/-- § 205.001(5): "the judge approves the affidavit as provided by Section
205.003". § 205.003: the judge "may approve" it, so approval is a fact, not a
consequence of conformity. -/
def s001_5 (f : Facts) : Bool := f.judgeApproved

/-- § 205.001(6): "the distributees comply with Section 205.004" -/
def s001_6 (f : Facts) : Bool := f.copiesGiven

/-- § 205.001: the distributees are entitled to the estate without waiting for
a personal representative. -/
def entitled (f : Facts) : Bool :=
  intestate f && s001_1 f && s001_2 f && s001_3 f && s001_4 f && s001_5 f && s001_6 f

/-- § 205.001 opening words: entitled "to the extent the estate assets,
excluding homestead and exempt property, exceed the known liabilities", the
latter excluding debts secured by homestead and exempt property.
**A choice:** this measures the non-exempt assets only; it does not limit what
§ 205.006 passes (see `homestead_passes_beyond_the_measure`). -/
def extent (f : Facts) : Cents := if entitled f then nonExemptAssets f - countedDebts f else 0

/-- § 205.006(a): "If a decedent's homestead is the only real property in the
decedent's estate, title to the homestead may be transferred under an affidavit
that meets the requirements of this chapter", recorded in the deed records of a
county where the homestead is. § 205.008(a) keeps a will's property out.
**A choice:** "meets the requirements of this chapter" is read as §§ 205.002,
205.001(4) and 205.003: conforming, filed and approved; § 205.001(6), which is
the distributees' conduct, not the affidavit's, is not required.
**A choice:** the conditions of § 205.001(1)–(3) must in fact exist, not merely
be stated (`s002a2` reads "show" as "state"); `s006aStatedOnly` is the other
reading, and `readings_of_show_differ` shows they come apart.
**A choice:** this means title *may be* transferred under the recorded
affidavit, as § 205.006(a) says; it is not a finding that title has passed. -/
def s006a (f : Facts) : Bool :=
  intestate f && s009Homestead f && !f.otherRealProperty && s001_1 f && s001_2 f && s001_3 f
    && s002 f && f.filedWithProperClerk && f.judgeApproved && f.recordedWhereHomesteadIs

/-- The other reading of § 205.006(a) with § 205.002(a)(2): the affidavit need
only state that (1)–(3) exist. It is compared with `s006a`, and it is the
"affidavit recorded under this section" of § 205.006(b)–(c): see `s006bRely`. -/
def s006aStatedOnly (f : Facts) : Bool :=
  intestate f && s009Homestead f && !f.otherRealProperty
    && s002 f && f.filedWithProperClerk && f.judgeApproved && f.recordedWhereHomesteadIs

/-- § 205.006(b), last sentence: "A purchaser has constructive notice of an heir
who is not disclosed in the recorded affidavit if an affidavit, judgment of
heirship, or title transaction in the chain of title in the deed records
identifies that heir as the decedent's heir."
**A choice:** "if" is read as "if", not "only if": constructive notice from
another source (`otherConstructiveNotice`) also counts. -/
def constructiveNotice (p : Purchase) : Bool := p.heirInChainOfTitle || p.otherConstructiveNotice

/-- The affidavit as a buyer finds it on record: its own distributees only.
**A choice:** for § 205.006(b)–(c), § 205.002(a)(1) is tested on the
distributees the affidavit discloses. An heir it leaves out has not sworn to it
as (a)(1)(B) asks; if that defeated reliance, (b) would not protect a buyer
against an undisclosed heir who has legal capacity. `entitled` and `s006a` ask
"each distributee of the estate". -/
def asRecorded (f : Facts) : Facts := { f with distributees := f.distributees.filter (·.disclosed) }

/-- § 205.006(b), first sentence: "A bona fide purchaser for value may rely on
an affidavit recorded under this section."
**A choice:** the purchaser may rely on an affidavit that states the conditions
of § 205.001(1)–(3), was filed, approved and recorded, though a statement of
them was false (`s006aStatedOnly`, not `s006a`). Intestacy, a § 205.009
homestead and no other real property are still required in fact. -/
def s006bRely (f : Facts) (p : Purchase) : Bool :=
  s006aStatedOnly (asRecorded f) && p.bonaFide && p.forValue

/-- § 205.006(b): "A bona fide purchaser for value without actual or
constructive notice of an heir who is not disclosed in the recorded affidavit
acquires title to a homestead free of the interests of the undisclosed heir"
(but "remains subject to any claim a creditor of the decedent has by law"). -/
def s006b (f : Facts) (p : Purchase) : Bool :=
  s006bRely f p && !p.actualNotice && !constructiveNotice p

/-- § 205.006(c): the undisclosed heir "may recover from an heir who receives
consideration from a purchaser in a transfer for value". The affidavit is the
one "recorded under this section", read as in `s006bRely` (**a choice**). -/
def s006c (f : Facts) (p : Purchase) : Bool :=
  s006aStatedOnly (asRecorded f) && p.forValue && p.sellerHeirPaid

/-- § 205.008(b): "Except as provided by Section 205.006, this chapter does not
transfer title to real property." True means title to the parcel *may be
transferred* under the recorded affidavit (§ 205.006(a), "may be transferred"),
not that it has passed. -/
def titleTransferable (f : Facts) : Parcel → Bool
  | .homestead => s006a f
  | .other => false

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ES, "205.001"), (.ES, "205.002"), (.ES, "205.003"), (.ES, "205.004"), (.ES, "205.005"),
   (.ES, "205.006"), (.ES, "205.007"), (.ES, "205.008"), (.ES, "205.009"), (.ES, "353.051"),
   (.ES, "353.052"), (.ES, "101.001"), (.ES, "255.152"), (.ES, "202.002"),
   (.ES, "22.010"), (.ES, "22.012"), (.ES, "22.013"), (.ES, "22.015"), (.ES, "22.018"),
   (.ES, "22.022"), (.ES, "22.001"), (.ES, "22.004"), (.ES, "22.031"), (.ES, "22.034"),
   (.ES, "21.002"),
   (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A widow's estate that meets every condition: $20,000 in the bank and a
$180,000 house; two distributees of full capacity, both of whom swore; the
affidavit dated 45 days after the death. -/
def base : Facts where
  died := date 2025 3 3
  affidavitDate := date 2025 4 17
  survivingSpouse := true
  homestead := some 180_000_00
  otherAssets := 20_000_00
  disinterestedWitnesses := 2
  distributees := [{ swore := true }, { swore := true }]
  statesConditions := true
  listsAssetsAndLiabilities := true
  marksClaimedExempt := true
  namesAndAddresses := true
  familyHistory := true
  filedWithProperClerk := true
  judgeApproved := true
  copiesGiven := true
  recordedWhereHomesteadIs := true

example : entitled base = true ∧ titleTransferable base .homestead = true := by decide

/-- **The homestead is outside the cap** when § 205.009 lets it be: with a
surviving spouse or minor child, its value does not affect § 205.001(3). -/
theorem homestead_outside_cap (f : Facts) (h : homesteadFamily f = true) (v : Cents) :
    s001_3 { f with homestead := some v } = s001_3 f := by
  have h' : homesteadFamily { f with homestead := some v } = true := h
  simp only [s001_3, nonExemptAssets, countedHomestead, countedExempt, h, h']
  rfl

/-- **Without a surviving spouse or minor child, the house counts.** The same
$180,000 house and $20,000 in the bank, left to two adult children: § 205.009
takes the house out of "homestead", so § 205.001(3) fails and § 205.006 passes
no title. -/
theorem homestead_counts_without_spouse_or_minor :
    entitled { base with survivingSpouse := false } = false ∧
    titleTransferable { base with survivingSpouse := false } .homestead = false := by decide

/-- § 205.006 can pass title only to a homestead of a surviving spouse or minor
child, whatever else is true. -/
theorem homestead_title_needs_spouse_or_minor (f : Facts)
    (h : titleTransferable f .homestead = true) :
    f.survivingSpouse = true ∨ minorChildren f = true := by
  simp [titleTransferable, s006a, s009Homestead, homesteadFamily] at h
  simp_all

/-- A surviving spouse never makes the cap harder to meet: what (3) counts can
only fall when there is someone to set property aside for. -/
theorem spouse_never_hurts_cap (f : Facts) (h : s001_3 f = true) :
    s001_3 { f with survivingSpouse := true } = true := by
  simp only [s001_3, nonExemptAssets, countedHomestead, countedExempt, homesteadFamily,
    exemptFamily] at *
  have h' := of_decide_eq_true h
  apply decide_eq_true
  simp only [Bool.true_or, ite_true, Nat.add_zero]
  exact Nat.le_trans (Nat.le_trans (Nat.le_add_right _ _) (Nat.le_add_right _ _)) h'

/-- **The $75,000 boundary.** § 205.001(3) says "does not exceed": exactly
$75,000 of non-exempt assets qualifies, one cent more does not. -/
theorem cap_boundary :
    entitled { base with otherAssets := 75_000_00 } = true ∧
    entitled { base with otherAssets := 75_000_01 } = false := by decide

/-- **The cap is on gross assets, not net.** $80,000 of non-exempt assets
against $80,000 of debts fails (3), though the estate is worth nothing net;
$75,000 against the same debts qualifies, and the measure is zero. -/
theorem cap_is_on_gross_assets :
    entitled { base with otherAssets := 80_000_00, otherDebts := 80_000_00 } = false ∧
    entitled { base with otherAssets := 75_000_00, otherDebts := 80_000_00 } = true ∧
    extent { base with otherAssets := 75_000_00, otherDebts := 80_000_00 } = 0 := by decide

/-- **A will that disposes of the whole estate keeps the estate out**, whatever
else is true: the decedent did not die "intestate" (§ 205.001), and
§ 205.008(a) leaves the will's dispositions alone. Neither § 205.001 nor
§ 205.006 applies. -/
theorem full_will_never_qualifies (f : Facts) (h : f.will = .disposesOfAll) (p : Parcel) :
    entitled f = false ∧ titleTransferable f p = false := by
  have hi : intestate f = false := by simp [intestate, h]
  cases p <;> simp [entitled, titleTransferable, s006a, hi]

/-- A will that leaves part of the estate undisposed of: the widow's estate of
`base` fails only because of the marked choice in `intestate` (supported by
§§ 101.001, 255.152(c), 202.002). Without the will it qualifies. -/
example : entitled { base with will := .disposesOfPart } = false ∧
    titleTransferable { base with will := .disposesOfPart } .homestead = false ∧
    entitled base = true := by decide

/-- **Two readings of "show the existence of the conditions".** If an affidavit
need only *state* that § 205.001(1)–(3) exist (`s006aStatedOnly`), a widow whose
non-exempt assets are $90,000, over the cap, but whose affidavit says they are
under it, has an affidavit under which the homestead may be transferred; if the
conditions must be true (`s006a`), she does not. -/
theorem readings_of_show_differ :
    let f := { base with otherAssets := 90_000_00 }
    s001_3 f = false ∧ s002 f = true ∧ s006aStatedOnly f = true ∧ s006a f = false := by
  decide

/-- The two readings agree whenever the stated conditions are true. -/
theorem readings_agree_when_true (f : Facts)
    (h : s001_1 f = true ∧ s001_2 f = true ∧ s001_3 f = true) :
    s006a f = s006aStatedOnly f := by
  obtain ⟨h1, h2, h3⟩ := h
  simp [s006a, s006aStatedOnly, h1, h2, h3]

/-- A conforming, filed affidavit is not enough: § 205.003 says the judge "may"
approve, and (5) needs the approval. -/
theorem approval_is_not_automatic :
    s001_4 { base with judgeApproved := false } = true ∧
    entitled { base with judgeApproved := false } = false := by decide

/-- **Any other real property blocks the homestead transfer.** Add a vacant lot
worth $5,000: the distributees are still entitled under § 205.001, but the
homestead is no longer "the only real property", so § 205.006 does not apply,
and § 205.008(b) passes title to neither parcel. -/
theorem other_lot_blocks_homestead :
    let f := { base with otherRealProperty := true, otherAssets := 25_000_00 }
    entitled f = true ∧ titleTransferable f .homestead = false ∧ titleTransferable f .other = false := by
  decide

/-- **The measure of § 205.001 and the reach of § 205.006 come apart.** A
widow's $180,000 house with no other assets and $1,000 of unsecured debt: the
"extent" of § 205.001 is zero, yet § 205.006 passes title to the house. The
definitions read the measure as limiting non-exempt assets only (a choice). -/
theorem homestead_passes_beyond_the_measure :
    let f := { base with otherAssets := 0, otherDebts := 1_000_00 }
    extent f = 0 ∧ titleTransferable f .homestead = true := by decide

/-- Debts secured by an excluded homestead do not reduce the measure: the
widow's $150,000 mortgage leaves her $20,000 of non-exempt assets whole. -/
example : extent { base with debtsOnHomestead := 150_000_00 } = 20_000_00 := by decide
/-- With no one to set the homestead aside for, the same mortgage counts. -/
example : countedDebts { base with survivingSpouse := false, debtsOnHomestead := 150_000_00 }
    = 150_000_00 := by decide

/-- **The heir's remedy under § 205.006(c) does not turn on the buyer's good
faith or notice.** A buyer for value who knew of the undisclosed heir takes
subject to that heir's interest under (b), and the heir may still recover from
the heir who was paid under (c): (c) asks only for "a transfer for value". -/
theorem heir_remedy_does_not_need_bfp :
    let p : Purchase := { bonaFide := false, actualNotice := true }
    s006b base p = false ∧ s006c base p = true := by decide

/-- An affidavit or judgment of heirship in the chain of title identifying the
person as the decedent's heir is constructive notice, and the buyer takes subject
to that heir's interest. -/
example : s006b base { heirInChainOfTitle := true } = false ∧ s006b base {} = true := by decide

/-- **A false statement does not defeat the purchaser.** The widow's affidavit
says her non-exempt assets are within the cap; they are $90,000. Title may not be
transferred under it (`s006a`), but a bona fide purchaser may rely on it once it
is approved and recorded, takes free of an undisclosed heir he had no notice of,
and that heir may recover from the heir who was paid. Without the judge's
approval or the recording there is nothing to rely on. -/
theorem purchaser_may_rely_on_false_statement :
    let f := { base with otherAssets := 90_000_00 }
    s006a f = false ∧ s006bRely f {} = true ∧ s006b f {} = true ∧ s006c f {} = true ∧
    s006b { f with judgeApproved := false } {} = false ∧
    s006b { f with recordedWhereHomesteadIs := false } {} = false := by decide

/-- **The heir left out does not defeat the purchaser.** A third distributee,
not named in the widow's affidavit and so not sworn to it: the estate is not
entitled and title may not be transferred under it (`s002a1B`), yet a buyer
without notice takes free of that heir, who may recover from the heir who was
paid. A buyer with actual notice does not take free. -/
theorem undisclosed_heir_does_not_defeat_purchaser :
    let f := { base with distributees := base.distributees ++ [{ disclosed := false }] }
    s002a1B f = false ∧ entitled f = false ∧ titleTransferable f .homestead = false ∧
    s006b f {} = true ∧ s006c f {} = true ∧ s006b f { actualNotice := true } = false := by decide

/-- A distributee without capacity needs a guardian or next of kin to swear (on
the reading of `s002a1C`); their own oath is not asked for. -/
example : entitled { base with distributees :=
      [{ swore := true }, { hasCapacity := false, representativeSwore := true }] } = true := by decide

/-- **An incapacitated adult with no guardian blocks the affidavit** under the
choice in `s002a1C`: no one can swear for them, so the estate is not entitled
and no homestead title may be transferred, though everything else is in order. -/
theorem no_guardian_blocks_affidavit :
    let f := { base with distributees := [{ swore := true }, { hasCapacity := false }] }
    s002a1C f = false ∧ entitled f = false ∧ titleTransferable f .homestead = false := by decide

-- The death was on 3 March 2025. An affidavit dated 1 April, 29 days after, is
-- too soon; one dated 2 April, the 30th day, is not.
example : daysBetween base.died (date 2025 4 1) = 29 ∧
    entitled { base with affidavitDate := date 2025 4 1 } = false ∧
    entitled { base with affidavitDate := date 2025 4 2 } = true := by decide

/-- **"Minor children" is the definition of § 22.022, not a finding.** The
$180,000 house left to no spouse and one child: with an unmarried child of 17
it is a homestead outside the cap and its title may pass; with a child of 18,
or a married child of 17, it counts toward the $75,000 and nothing passes. -/
example :
    let f (c : Child) : Facts := { base with survivingSpouse := false, children := [c] }
    entitled (f { age := 17 }) = true ∧ titleTransferable (f { age := 17 }) .homestead = true ∧
    entitled (f { age := 18 }) = false ∧
    entitled (f { age := 17, everMarried := true }) = false ∧
    titleTransferable (f { age := 17, everMarried := true }) .homestead = false := by decide

/-- **A minor without a presumed father is not a "child"** (§ 22.004(b)). The same
house left to no spouse and a child of 10 with no presumed father: it counts
toward the $75,000 and nothing passes. An adopted child of 10 is a child under
§ 22.004(a). -/
example :
    let f (c : Child) : Facts := { base with survivingSpouse := false, children := [c] }
    minorChildren (f { age := 10, hasPresumedFather := false }) = false ∧
    entitled (f { age := 10, hasPresumedFather := false }) = false ∧
    titleTransferable (f { age := 10, hasPresumedFather := false }) .homestead = false ∧
    entitled (f { age := 10 }) = true ∧
    entitled (f { age := 10, hasPresumedFather := false, adopted := true }) = true := by decide

/-- § 205.001(2): a petition that is pending or was granted bars the affidavit;
one that was denied or withdrawn is neither. -/
example : entitled { base with petition := .pending } = false ∧
    entitled { base with petition := .granted } = false ∧
    entitled { base with petition := .ended } = true := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `homesteadFamily`, `exemptFamily`, and through them `homestead_counts_without_spouse_or_minor`
and `homestead_title_needs_spouse_or_minor`. -/
def whoMakesPropertyEligible : OpenQuestion where
  sections := [(.ES, "205.009"), (.ES, "353.051")]
  question := "Under § 205.009, is a homestead (or other exempt property) 'eligible to be set \
    aside under Section 353.051' when the decedent leaves none of the persons § 353.051(a) \
    names: for the homestead, no surviving spouse or minor child?"
  assumed := "No: with none of those persons, the property counts toward the $75,000 cap of \
    § 205.001(3) and is not a homestead § 205.006 can pass (`homesteadFamily`, `exemptFamily`)."

/-- `Child.isChild`, and through it `minorChildren`. -/
def childWithoutPresumedFather : OpenQuestion where
  sections := [(.ES, "22.001"), (.ES, "22.004"), (.ES, "353.051"), (.ES, "205.009")]
  question := "Are the 'minor children' of § 353.051(a), as § 205.009 applies it, limited by \
    § 22.004(b), so that a minor child without a presumed father (a mother's child as well as a \
    father's) is not one; or is a different meaning of 'child' apparent from the context \
    (§ 22.001(a))? And is an adopted child without a presumed father a child (§ 22.004(a))?"
  assumed := "§ 22.004(b) applies as written: a child without a presumed father does not count, \
    unless adopted (`Child.isChild`)."

/-- `s002a1C`, and through it `no_guardian_blocks_affidavit`. -/
def whenRepresentativeMustSwear : OpenQuestion where
  sections := [(.ES, "205.002")]
  question := "When is it 'warranted by the facts' under § 205.002(a)(1)(C) that the natural \
    guardian or next of kin of a minor distributee, or the guardian of an incapacitated one, \
    swear to the affidavit? In particular, does 'if warranted by the facts' excuse the oath \
    for an incapacitated adult distributee who has no guardian?"
  assumed := "Whenever a distributee lacks legal capacity (`s002a1C`); so an incapacitated \
    adult distributee with no guardian makes (a)(1)(C), and the procedure, fail \
    (`no_guardian_blocks_affidavit`)."

/-- `intestate`, and through it `entitled` and `s006a` for a will of `.disposesOfPart`. -/
def partialIntestacy : OpenQuestion where
  sections := [(.ES, "205.001"), (.ES, "205.008"), (.ES, "22.034"), (.ES, "101.001"),
    (.ES, "255.152"), (.ES, "202.002")]
  question := "Is a decedent who leaves a will that does not dispose of the whole estate (or an \
    instrument under § 22.034(2) that disposes of nothing) 'a decedent who dies intestate' \
    under § 205.001, as to the undisposed property?"
  assumed := "No: only a decedent who left no will qualifies (`intestate`), following the \
    Code's contrast between dying 'leaving a lawful will' and dying 'intestate' in \
    § 101.001(a)-(b), § 255.152(c) and § 202.002(1)-(2)."

/-- `s001_1`, `s001_2`. -/
def whenConditionsAreTested : OpenQuestion where
  sections := [(.ES, "205.001"), (.ES, "205.002")]
  question := "Are § 205.001(1) and (2) tested on the date of the affidavit, as (3) is, or also \
    when the distributees later claim the property (for example, after a petition for a \
    representative is filed following approval)?"
  assumed := "On the date of the affidavit only (`s001_1`, `s001_2`)."

/-- `extent` and `homestead_passes_beyond_the_measure`. -/
def measureAndHomestead : OpenQuestion where
  sections := [(.ES, "205.001"), (.ES, "205.006")]
  question := "Does the § 205.001 entitlement 'to the extent the estate assets, excluding \
    homestead and exempt property, exceed the known liabilities' limit what passes under the \
    affidavit as a whole, or only the non-exempt assets, leaving the homestead to § 205.006 \
    and exempt property outside the measure?"
  assumed := "Only the non-exempt assets (`extent`); homestead title passes under § 205.006 \
    whatever the measure (`s006a`)."

/-- `s002a2`, `s006a`, and through them `readings_of_show_differ`. -/
def truthOfConditionsForTitle : OpenQuestion where
  sections := [(.ES, "205.002"), (.ES, "205.006"), (.ES, "205.007")]
  question := "Does an affidavit 'show the existence of the conditions' of § 205.001(1)-(3) \
    under § 205.002(a)(2) by stating them, or only if they are true; and may homestead title be \
    transferred under § 205.006(a) by an affidavit that states them falsely (for example, \
    non-exempt assets over $75,000 stated as under it), given that § 205.007(a)(2), (c) and (d) \
    contemplate untrue statements?"
  assumed := "Stating them meets § 205.002(a)(2) (`s002a2`), but § 205.006(a) requires the \
    conditions to be true in fact (`s006a`, not `s006aStatedOnly`)."

/-- `asRecorded`, `s006bRely`, `s006b`, `s006c`, and through them
`purchaser_may_rely_on_false_statement` and `undisclosed_heir_does_not_defeat_purchaser`. -/
def relianceOnFalseStatement : OpenQuestion where
  sections := [(.ES, "205.006"), (.ES, "205.007")]
  question := "May a bona fide purchaser for value rely under § 205.006(b) on an approved and \
    recorded affidavit whose statement that the conditions of § 205.001(1)-(3) exist is false, \
    and may an undisclosed heir then recover under § 205.006(c) from the heir who was paid? May \
    the purchaser rely although an heir the affidavit leaves out did not swear to it, as \
    § 205.002(a)(1)(B) asks of each distributee with capacity?"
  assumed := "Yes to all: the affidavit need only state the conditions, and be sworn to as to the \
    distributees it discloses, to be one the purchaser may rely on (`s006bRely`, `s006c`, \
    `asRecorded`)."

/-- `constructiveNotice`, `s006b`. -/
def otherConstructiveNotice : OpenQuestion where
  sections := [(.ES, "205.006")]
  question := "Is the last sentence of § 205.006(b) ('has constructive notice ... if' the chain \
    of title identifies the heir as the decedent's heir) the only way a purchaser has \
    constructive notice of an undisclosed heir, or may constructive notice arise from other \
    sources too?"
  assumed := "Other sources count too: 'if' is not 'only if' (`constructiveNotice`, \
    `Purchase.otherConstructiveNotice`)."

/-- `s006a`, `titleTransferable`. -/
def chapterRequirementsForTitle : OpenQuestion where
  sections := [(.ES, "205.006"), (.ES, "205.001")]
  question := "Does 'an affidavit that meets the requirements of this chapter' in § 205.006(a) \
    require every condition of § 205.001, including the distributees' delivery of copies \
    under § 205.001(6) and § 205.004?"
  assumed := "No: a conforming affidavit (§ 205.002), filed (§ 205.001(4)) and approved \
    (§ 205.003), recorded as § 205.006(a) says (`s006a`)."

theorem whoMakesPropertyEligible_settled : Settled whoMakesPropertyEligible := sorry
theorem childWithoutPresumedFather_settled : Settled childWithoutPresumedFather := sorry
theorem whenRepresentativeMustSwear_settled : Settled whenRepresentativeMustSwear := sorry
theorem partialIntestacy_settled : Settled partialIntestacy := sorry
theorem whenConditionsAreTested_settled : Settled whenConditionsAreTested := sorry
theorem measureAndHomestead_settled : Settled measureAndHomestead := sorry
theorem truthOfConditionsForTitle_settled : Settled truthOfConditionsForTitle := sorry
theorem relianceOnFalseStatement_settled : Settled relianceOnFalseStatement := sorry
theorem otherConstructiveNotice_settled : Settled otherConstructiveNotice := sorry
theorem chapterRequirementsForTitle_settled : Settled chapterRequirementsForTitle := sorry

end CaseLaw

end TxLaw.Rules.ES.SmallEstateAffidavit
