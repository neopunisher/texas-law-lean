import TxLaw.Entities
import TxLaw.Entities.Cite

/-!
# What Texas law says each stub is

`TxLaw/Entities.lean` declares the things the law names. This file says, for
each one, what the text this project holds makes of it: the provisions, what
each does (creates, constitutes, defines, classifies, names), and the words
quoted from it.

Three standings, and they are not equally good:

* **constituted**: a Texas constitution or charter brings the thing into being:
  the State, the Legislature and its two houses, the Governor, the two high
  courts, the City of Houston.
* **recognized**: Harris County, which the Constitution recognizes as a legal
  subdivision with the other counties and the county's own Code defines. The
  act that organized it is not in the corpus.
* **outside**: everything else. The United States, Congress, the other states,
  the District of Columbia, Mexico and its states exist under law this project
  does not hold. Texas law says only what kind of thing each is (a "state" in
  the sense of Gov't Code § 311.005(7), a party to a compact, a neighbor across
  a boundary), and for many states the statutes never write the name at all.
  The Administrative Code was not searched. `notHere` says what is missing.

The kernel proves every cited provision is in the data (`grounds_exist`). It
does not read them: `tools/entities.py defs` checks that the quoted words occur
in each provision's text, and whether they mean what `says` says is for a
reader. `tools/entities.py refs` then classifies every mention in the corpus
against this file (`results/entities/counts.json`).

Not legal advice.
-/

namespace TxLaw.Entities

/-- How a provision bears on a thing. -/
inductive Role where
  /-- Brings it into being, or vests its power. -/
  | creates
  /-- Sets its membership, terms or organization. -/
  | constitutes
  /-- Gives words for it a meaning. -/
  | defines
  /-- Says what kind of thing it is. -/
  | classifies
  /-- Names it in a way that shows what it is. -/
  | names
  deriving DecidableEq, Repr

/-- One provision and the words relied on. -/
structure Ground where
  role : Role
  cite : Cite
  /-- Copied from the provision (line breaks and runs of spaces aside). -/
  words : String
  deriving Repr

inductive Standing where
  | constituted | recognized | outside
  deriving DecidableEq, Repr

structure Meaning where
  /-- The stub's id. -/
  id : String
  standing : Standing
  /-- What the grounds establish, and no more. -/
  says : String
  grounds : List Ground
  /-- What Texas law leaves to other law. -/
  notHere : String := ""
  deriving Repr

/-! ## The Code Construction Act and the word "state"

§ 311.005 defines words for the codes the Act applies to, "unless the statute
or context in which the word or phrase is used requires a different
definition". It does not speak for the Constitution, the civil statutes,
the county or the city. -/

/-- The provision that makes the Act's § 311.005 reach a code, or `none`.

`none` for the Constitution (CN), Vernon's Civil Statutes (CV), the auxiliary
and uncodified laws (WL, I1) and the Code of Criminal Procedure (CR, enacted by
the 59th Legislature; § 311.002 starts with the 60th). `none` for the Penal
Code: § 1.05(b) applies listed sections of Chapter 311 and § 311.005 is not
among them. **A choice:** that list is read as leaving § 311.005 out, although
§ 311.002(1) alone would reach the code.

BC, ED and FA have no section of their own saying the Act applies; they rest on
§ 311.002(1). IN 30.002, ES 21.002 and TX 1.03 reach parts of their codes
(titles 2 on; with two exceptions; Title 1) and are read here as reaching the
whole. -/
def constructionAct : Code → Option Cite
  | .AG => some (code% AG "1.002")
  | .AL => some (code% AL "1.02")
  | .BC => some (code% GV "311.002")
  | .BO => some (code% BO "1.051")
  | .CP => some (code% CP "1.002")
  | .ED => some (code% GV "311.002")
  | .EL => some (code% EL "1.003")
  | .ES => some (code% ES "21.002")
  | .FA => some (code% GV "311.002")
  | .FI => some (code% FI "1.002")
  | .GV => some (code% GV "1.002")
  | .HR => some (code% HR "1.002")
  | .HS => some (code% HS "1.002")
  | .IN => some (code% IN "30.002")
  | .LA => some (code% LA "1.002")
  | .LG => some (code% LG "1.002")
  | .NR => some (code% NR "1.002")
  | .OC => some (code% OC "1.002")
  | .PR => some (code% PR "1.002")
  | .PW => some (code% PW "1.002")
  | .SD => some (code% SD "1.002")
  | .TN => some (code% TN "1.002")
  | .TX => some (code% TX "1.03")
  | .UT => some (code% UT "1.002")
  | .WA => some (code% WA "1.002")
  | .CN | .CR | .CV | .I1 | .PE | .WL => none

def stateDefinition : Ground :=
  ⟨.classifies, code% GV "311.005",
    "\"State,\" when referring to a part of the United States, includes any state, district, commonwealth, territory, and insular possession of the United States and any area subject to the legislative authority of the United States of America."⟩

/-- The kinds of "part of the United States" § 311.005(7) lists. -/
inductive UsPart where
  | state | district | commonwealth | territory | insularPossession | federalArea
  deriving DecidableEq, Repr

/-- What kind of part a `USState` entry is: fifty states and one district. -/
def USState.part : USState → UsPart
  | .DC => .district
  | _ => .state

/-- Does the general law say that "state", in code `c`, takes in a part of this
kind? `some true` where it does; `none` where nothing general says. A chapter's
own definition of "state" comes first and is not consulted here. -/
def stateTakesIn (c : Code) (p : UsPart) : Option Bool :=
  if p = .state || (constructionAct c).isSome then some true else none

/-- Where the Act reaches, "state" takes in the District of Columbia and every
other kind of part. -/
theorem state_takes_in_all (c : Code) (h : (constructionAct c).isSome = true) (p : UsPart) :
    stateTakesIn c p = some true := by
  simp [stateTakesIn, h]

/-- In the Penal Code and the Code of Criminal Procedure the general law does
not say whether "state" takes in the District of Columbia. -/
theorem district_unsaid_in_criminal_codes :
    stateTakesIn .PE USState.DC.part = none ∧ stateTakesIn .CR USState.DC.part = none := by
  decide

/-! ## The United States -/

def federalMeaning : Meaning :=
  { id := "federal", standing := .outside,
    says := "The government of the United States. Texas is subject only to its Constitution; the Governor conducts the State's business with it; where the Code Construction Act reaches, \"United States\" takes in its departments, bureaus and agencies. Some chapters define \"federal government\" or \"federal agency\" for themselves (`wordDefs`).",
    grounds := [
      ⟨.classifies, code% CN "1.1", "subject only to the Constitution of the United States"⟩,
      ⟨.names, code% CN "4.10", "all intercourse and business of the State with other States and with the United States"⟩,
      ⟨.defines, code% GV "311.005", "\"United States\" includes a department, bureau, or other agency of the United States of America."⟩],
    notHere := "Its organization and powers are the U.S. Constitution's and federal statutes'. \"Federal law\" has no Texas definition, and \"federal government\" and \"federal agency\" none that reaches the whole corpus." }

def congressMeaning : Meaning :=
  { id := "us-congress", standing := .outside,
    says := "The legislature of the United States: its members are elected at elections the Governor orders, a member may not hold Texas office, and it calls an Article V convention.",
    grounds := [
      ⟨.names, code% EL "3.003", "members of the United States Congress"⟩,
      ⟨.classifies, code% CN "16.12", "No member of Congress"⟩,
      ⟨.names, code% GV "393.001", "a convention called by the United States Congress under Article V of the United States Constitution"⟩],
    notHere := "Its houses, members and powers are the U.S. Constitution's (Article I), which is not in the corpus." }

/-! ## The states and the District -/

/-- A provision that writes the state's name, meaning the state. `none`: none
was found in the Constitution, the codes, the civil statutes or the county and
city codes (universities, rivers, counties, tests and people carrying the name
do not count). The Administrative Code, partly fetched, was not searched. -/
def namedBy : USState → Option Ground
  | .AL => some ⟨.names, code% GV "761.001", "states of Alabama, Arkansas"⟩
  | .AR => some ⟨.classifies, code% WA "46.013", "The States of Arkansas, Louisiana, Oklahoma, and Texas"⟩
  | .CA => some ⟨.names, code% NR "90.005", "States of Texas, Oklahoma, California, Kansas and New Mexico"⟩
  | .CO => some ⟨.classifies, code% WA "41.009", "The State of Colorado, the State of New Mexico, and the State of Texas"⟩
  | .DE => some ⟨.names, code% GV "761.001", "states of Alabama, Arkansas, Delaware"⟩
  | .FL => some ⟨.names, code% GV "761.001", "Delaware, Florida, Georgia"⟩
  | .GA => some ⟨.names, code% GV "761.001", "Florida, Georgia, Kentucky"⟩
  | .IL => some ⟨.names, code% CP "15.0181", "Illinois, Kentucky, or Indiana"⟩
  | .IN => some ⟨.names, code% CP "15.0181", "Illinois, Kentucky, or Indiana"⟩
  | .KS => some ⟨.names, code% NR "90.005", "States of Texas, Oklahoma, California, Kansas and New Mexico"⟩
  | .KY => some ⟨.names, code% GV "761.001", "Georgia, Kentucky, Louisiana"⟩
  | .LA => some ⟨.classifies, code% WA "44.010", "The State of Texas and the State of Louisiana"⟩
  | .ME => some ⟨.classifies, code% HS "403.006", "Texas, Maine, and Vermont are initial party states"⟩
  | .MD => some ⟨.names, code% GV "761.001", "Louisiana, Maryland, Mississippi"⟩
  | .MS => some ⟨.names, code% GV "761.001", "Maryland, Mississippi, Missouri"⟩
  | .MO => some ⟨.names, code% GV "761.001", "Mississippi, Missouri, North Carolina"⟩
  | .NM => some ⟨.classifies, code% WA "42.010", "The State of New Mexico and the"⟩
  | .NY => some ⟨.names, code% WA "51.038", "the acts of the State of New York"⟩
  | .NC => some ⟨.names, code% GV "761.001", "Missouri, North Carolina, Oklahoma"⟩
  | .OK => some ⟨.classifies, code% NR "12.002", "states of Texas and Oklahoma"⟩
  | .SC => some ⟨.names, code% GV "761.001", "Oklahoma, South Carolina, Tennessee"⟩
  | .TN => some ⟨.names, code% GV "761.001", "South Carolina, Tennessee, Texas"⟩
  | .UT => some ⟨.names, code% GV "552.115", "under the laws of the State of Utah"⟩
  | .VT => some ⟨.classifies, code% HS "403.006", "Texas, Maine, and Vermont are initial party states"⟩
  | .VA => some ⟨.names, code% GV "761.001", "Texas, Virginia, and West Virginia"⟩
  | .WV => some ⟨.names, code% GV "761.001", "Virginia, and West Virginia"⟩
  | .WI => some ⟨.names, harris% "Equity_Opportunities_And_Resources", "Madison, Wisconsin"⟩
  | _ => none

/-- A provision that speaks of Texas's boundary with a state. -/
def boundaryWith : USState → Option Ground
  | .AR => some ⟨.classifies, code% WA "46.013", "the Texas-Arkansas state boundary"⟩
  | .LA => some ⟨.classifies, code% WA "46.013", "the Texas-Louisiana state boundary"⟩
  | .NM => some ⟨.classifies, code% NR "11.015", "the Texas-New Mexico line"⟩
  | .OK => some ⟨.classifies, code% NR "12.002", "an identifiable boundary between the states of Texas and Oklahoma along the Red River"⟩
  | _ => none

/-- Every state the map puts on Texas's border has a Texas provision that
speaks of the boundary. -/
theorem neighbors_bounded_in_text :
    (neighbors .TX).all (fun s => (boundaryWith s).isSome) = true := by decide

/-- And no state off the map does, among the provisions recorded here. -/
theorem boundaries_are_neighbors (s : USState) (h : (boundaryWith s).isSome = true) :
    Neighboring .TX s := by
  revert h; cases s <;> decide

def texasStateMeaning : Meaning :=
  { id := USState.TX.stub.id, standing := .constituted,
    says := "A free and independent State, subject only to the Constitution of the United States, whose government has a legislative, an executive and a judicial department.",
    grounds := [
      ⟨.creates, code% CN "1.1", "Texas is a free and independent State"⟩,
      ⟨.constitutes, code% CN "2.1", "The powers of the Government of the State of Texas shall be divided into three distinct departments"⟩,
      ⟨.classifies, code% NR "11.012", "The State of Texas has full sovereignty over the water, the beds and shores"⟩] }

def dcMeaning : Meaning :=
  { id := USState.DC.stub.id, standing := .outside,
    says := "A district of the United States, so a \"state\" where § 311.005(7) reaches; some chapters say so by name.",
    grounds := [stateDefinition,
      ⟨.defines, code% FA "101.030", "the District of Columbia"⟩],
    notHere := "What the District is and how it is governed is federal law." }

def otherStateMeaning (s : USState) : Meaning :=
  { id := s.stub.id, standing := .outside,
    says :=
      if (boundaryWith s).isSome then
        s.name ++ " is a state of the United States across a boundary from Texas."
      else if (namedBy s).isSome then
        "Texas law names " ++ s.name ++ " as a state; as a part of the United States it is a \"state\" under § 311.005(7)."
      else
        "No statute searched calls " ++ s.name ++ " by name as a state; it is reached as one of \"any state\" in § 311.005(7).",
    grounds := stateDefinition :: (namedBy s).toList ++ (boundaryWith s).toList,
    notHere := "Its government, its law and, apart from any boundary with Texas, its territory are outside Texas law." }

def stateMeaning (s : USState) : Meaning :=
  match s with
  | .TX => texasStateMeaning
  | .DC => dcMeaning
  | s => otherStateMeaning s

/-! ## Mexico -/

def mexicoMeaning : Meaning :=
  { id := "MX", standing := .outside,
    says := "A republic that shares a border with Texas, has states and municipalities of its own, and has made treaties with the United States. It is not a part of the United States, so § 311.005(7) does not make its states \"states\".",
    grounds := [
      ⟨.classifies, code% LG "370.001", "the border between this state and the Republic of Mexico"⟩,
      ⟨.names, code% LG "370.001", "a border municipality or state in the Republic of Mexico"⟩,
      ⟨.names, code% GV "2204.301", "concluded by the United States and the United Mexican States"⟩],
    notHere := "Mexico's government and law are its own." }

/-- § 490B.002 names the four Mexican states on the border, in this order. -/
def borderStatesGround : Ground :=
  ⟨.classifies, code% GV "490B.002",
    "Texas and the Mexican border states of Chihuahua, Coahuila, Nuevo Leon, and Tamaulipas"⟩

def mexicanStateMeaning (s : Stub) : Meaning :=
  { id := s.id, standing := .outside,
    says := s.name ++ " is a Mexican state on the border with Texas.",
    grounds := [borderStatesGround,
      ⟨.names, code% GV "490B.004", "Mexican states of Chihuahua, Coahuila, Nuevo Leon, and Tamaulipas"⟩],
    notHere := "Everything else about it is Mexican law." }

/-! ## Texas's government, Harris County and Houston -/

def legislatureMeaning : Meaning :=
  { id := "tx-legislature", standing := .constituted,
    says := "The Senate and House of Representatives together, holding the legislative power of the State; it meets in regular session in January of each odd-numbered year.",
    grounds := [
      ⟨.creates, code% CN "3.1", "The Legislative power of this State shall be vested in a Senate and House of Representatives"⟩,
      ⟨.constitutes, code% CN "3.5", "The Legislature shall meet every two years"⟩,
      ⟨.constitutes, code% GV "301.001", "on the second Tuesday in January of each odd-numbered year"⟩] }

def senateMeaning : Meaning :=
  { id := "tx-senate", standing := .constituted,
    says := "The house of the Legislature with 31 members serving four-year terms, over which the Lieutenant Governor presides (`texasSenate`).",
    grounds := [
      ⟨.creates, code% CN "3.1", "vested in a Senate and House of Representatives"⟩,
      ⟨.constitutes, code% CN "3.2", "The Senate shall consist of thirty-one members."⟩,
      ⟨.constitutes, code% CN "3.3", "for the term of four years"⟩,
      ⟨.constitutes, code% CN "3.3", "so that one half of the Senators shall be chosen biennially"⟩,
      ⟨.constitutes, code% CN "3.6", "a resident of this State five years next preceding his election, and the last year thereof a resident of the district for which he shall be chosen, and shall have attained the age of twenty-six years"⟩,
      ⟨.constitutes, code% CN "4.16", "President of the Senate"⟩] }

def houseMeaning : Meaning :=
  { id := "tx-house", standing := .constituted,
    says := "The house of the Legislature with 150 members serving two-year terms, which elects a Speaker (`texasHouse`).",
    grounds := [
      ⟨.creates, code% CN "3.1", "vested in a Senate and House of Representatives"⟩,
      ⟨.constitutes, code% CN "3.2", "The House of Representatives shall consist of 150 members."⟩,
      ⟨.constitutes, code% CN "3.4", "for the term of two years"⟩,
      ⟨.constitutes, code% CN "3.7", "a resident of this State two years next preceding his election, the last year thereof a resident of the district for which he shall be chosen, and shall have attained the age of twenty-one years"⟩,
      ⟨.constitutes, code% CN "3.9", "election of a Speaker from its own members"⟩] }

def governorMeaning : Meaning :=
  { id := "tx-governor", standing := .constituted,
    says := "The Chief Executive Officer of the State, elected for four years (`governorOffice`). In extradition and family-support matters the word also takes in whoever performs the Governor's functions.",
    grounds := [
      ⟨.creates, code% CN "4.1", "a Governor, who shall be the Chief Executive Officer of the State"⟩,
      ⟨.constitutes, code% CN "4.2", "shall be elected by the qualified voters of the State"⟩,
      ⟨.constitutes, code% CN "4.4", "for the term of four years"⟩,
      ⟨.constitutes, code% CN "4.4", "at least thirty years of age, a citizen of the United States, and shall have resided in this State at least five years"⟩,
      ⟨.constitutes, code% CN "4.7", "Commander-in-Chief of the military forces of the State"⟩,
      ⟨.defines, code% CR "51.13", "the term \"Governor\" includes any person performing the functions of Governor by authority of the laws of this State"⟩,
      ⟨.defines, code% FA "159.801", "\"governor\" includes an individual performing the functions of governor"⟩] }

def supremeCourtMeaning : Meaning :=
  { id := "tx-supreme", standing := .constituted,
    says := "The court of a Chief Justice and eight Justices, final except in criminal law matters (`supremeCourt`).",
    grounds := [
      ⟨.creates, code% CN "5.1", "shall be vested in one Supreme Court"⟩,
      ⟨.constitutes, code% CN "5.2", "shall consist of the Chief Justice and eight Justices, any five of whom shall constitute a quorum, and the concurrence of five shall be necessary"⟩,
      ⟨.constitutes, code% CN "5.2", "has attained the age of thirty-five years"⟩,
      ⟨.constitutes, code% CN "5.2", "shall hold their offices six years"⟩,
      ⟨.constitutes, code% CN "5.3", "its determinations shall be final except in criminal law matters"⟩,
      ⟨.defines, code% GV "831.001", "\"Supreme court\" means the Supreme Court of Texas."⟩] }

def ccaMeaning : Meaning :=
  { id := "tx-cca", standing := .constituted,
    says := "The court of a Presiding Judge and eight Judges with final appellate jurisdiction in criminal cases (`courtOfCriminalAppeals`).",
    grounds := [
      ⟨.creates, code% CN "5.1", "in one Court of Criminal Appeals"⟩,
      ⟨.constitutes, code% CN "5.4", "shall consist of eight Judges and one Presiding Judge"⟩,
      ⟨.constitutes, code% CN "5.4", "The Judges shall have the same qualifications"⟩,
      ⟨.constitutes, code% CN "5.4", "shall hold their offices for a term of six years"⟩,
      ⟨.constitutes, code% CN "5.4", "may sit in panels of three Judges"⟩,
      ⟨.constitutes, code% CN "5.4", "two Judges shall constitute a quorum and the concurrence of two Judges shall be necessary"⟩,
      ⟨.constitutes, code% CN "5.4", "five Judges shall constitute a quorum and the concurrence of five Judges shall be necessary"⟩,
      ⟨.constitutes, code% CN "5.5", "in all criminal cases of whatever grade"⟩] }

def harrisMeaning : Meaning :=
  { id := "harris", standing := .recognized,
    says := "A county: a legal subdivision of the State, a corporate and political body, governed through its Commissioners Court of the County Judge and four Commissioners.",
    grounds := [
      ⟨.classifies, code% CN "11.1", "The several Counties of this State are hereby recognized as legal subdivisions of the State."⟩,
      ⟨.classifies, code% LG "71.001", "A county is a corporate and political body."⟩,
      ⟨.constitutes, code% CN "5.18", "with the County Judge as presiding officer, shall compose the County Commissioners Court"⟩,
      ⟨.names, code% GV "24.112", "The 11th Judicial District is composed of Harris County."⟩,
      ⟨.defines, harris% "Sec_2_Definitions_And_Rules_Of_Construction", "Harris County means and refers to Harris County, a political subdivision of the state of Texas."⟩],
    notHere := "The act that organized the county, and its boundary, are not in the corpus." }

def houstonMeaning : Meaning :=
  { id := "houston", standing := .constituted,
    says := "The body politic of the inhabitants of the City of Houston, incorporated by its Charter; the city's own ordinances call it a home-rule city under art. XI § 5.",
    grounds := [
      ⟨.creates, charter% "I§1", "shall be a body politic, incorporated under, and to be known by the name and style of the City of Houston"⟩,
      ⟨.constitutes, charter% "II§1", "shall have perpetual succession"⟩,
      ⟨.defines, hou% "1-2", "shall mean the City of Houston, in the State of Texas."⟩,
      ⟨.classifies, hou% "47-803", "as a home rule city pursuant to Article XI, Section 5 of the Texas Constitution"⟩,
      ⟨.classifies, code% LG "5.004", "A municipality is a home-rule municipality if it operates under a municipal charter that has been adopted or amended as authorized by Article XI, Section 5"⟩],
    notHere := "The city's boundaries: Charter art. I § 2 prints \"[Text omitted]\"." }

/-- One meaning for each stub, in the order of `stubs`. -/
def meanings : List Meaning :=
  [federalMeaning, congressMeaning] ++ USState.all.map stateMeaning ++ [mexicoMeaning]
    ++ texasMexicanBorder.map mexicanStateMeaning
    ++ [legislatureMeaning, senateMeaning, houseMeaning, governorMeaning, supremeCourtMeaning,
        ccaMeaning, harrisMeaning, houstonMeaning]

-- Every stub has a meaning, and there is no meaning without a stub.
#guard meanings.map (·.id) == stubs.map (·.id)
-- No stub is left without a provision, and no quotation is empty.
#guard meanings.all fun m => !m.grounds.isEmpty && m.grounds.all (!·.words.isEmpty)
-- What is constituted has a provision that creates it.
#guard meanings.all fun m => m.standing != .constituted || m.grounds.any (·.role == .creates)
-- Eight things are constituted, one recognized, the rest outside.
#guard (meanings.filter (·.standing == .constituted)).length == 8
#guard (meanings.filter (·.standing == .recognized)).length == 1
#guard (meanings.filter (·.standing == .outside)).length == meanings.length - 9
-- 27 of the other 49 states are named as states; with Texas, 28 of 50.
#guard (USState.all.filter fun s => (namedBy s).isSome).length == 27
-- The four Mexican states are the ones § 490B.002 names.
#guard texasMexicanBorder.map (·.id) == ["MX-CHH", "MX-COA", "MX-NLE", "MX-TAM"]

/-! ## Words some provisions define for themselves -/

/-- How far a definition reaches, as its lead-in says ("In this chapter"). -/
inductive Scope where
  | chapters (code : Code) (chapters : List String)
  /-- One section, or the run of sections from `first` to `last` of a chapter. -/
  | sections (code : Code) (labels : List String)
  /-- The Harris County Code as a whole. -/
  | harrisCode
  deriving Repr

structure WordDef where
  /-- The stub whose words these are. -/
  stub : String
  /-- The words defined, lower case. -/
  phrase : String
  scope : Scope
  ground : Ground
  /-- `false`: within this scope the words mean something else. -/
  sameThing : Bool := true
  deriving Repr

def wordDefs : List WordDef :=
  [ ⟨"federal", "federal government", .chapters .GV ["2306"],
      ⟨.defines, code% GV "2306.004", "\"Federal government\" means the United States of America"⟩, true⟩,
    ⟨"federal", "federal government", .chapters .LG ["374"],
      ⟨.defines, code% LG "374.003", "\"Federal government\" means the United States"⟩, true⟩,
    ⟨"federal", "federal government", .chapters .LG ["392"],
      ⟨.defines, code% LG "392.002", "\"Federal government\" includes the United States"⟩, true⟩,
    ⟨"federal", "federal government", .chapters .LG ["393"],
      ⟨.defines, code% LG "393.003", "\"Federal government\" includes the United States"⟩, true⟩,
    ⟨"federal", "federal agency", .chapters .AG ["201"],
      ⟨.defines, code% AG "201.002", "\"Federal agency\" includes the Soil Conservation Service"⟩, true⟩,
    ⟨"federal", "federal agency", .chapters .LG ["601"],
      ⟨.defines, code% LG "601.021", "\"Federal agency\" means the United States, the president of the United States"⟩, true⟩,
    ⟨"federal", "federal agency", .sections .WA ["12.051"],
      ⟨.defines, code% WA "12.051", "\"Federal agency\" means the Corps of Engineers of the United States Army"⟩, true⟩,
    ⟨"federal", "federal agency", .chapters .WA ["15"],
      ⟨.defines, code% WA "15.001", "\"Federal agency\" means any federal agency, including the United States Secretary of State"⟩, true⟩,
    ⟨"federal", "federal agency", .chapters .FI ["201", "202", "203", "204"],
      ⟨.defines, code% FI "201.002", "\"Federal agency\" means an agency of a foreign bank"⟩, false⟩,
    ⟨"federal", "united states government", .sections .TX ["171.1011"],
      ⟨.defines, code% TX "171.1011", "\"United States government\" means any department or ministry of the federal government"⟩, true⟩,
    ⟨"tx-governor", "the governor", .sections .CR ["51.13"],
      ⟨.defines, code% CR "51.13", "the term \"Governor\" includes any person performing the functions of Governor"⟩, true⟩,
    ⟨"tx-supreme", "supreme court", .chapters .GV ["831"],
      ⟨.defines, code% GV "831.001", "\"Supreme court\" means the Supreme Court of Texas."⟩, true⟩,
    ⟨"tx-supreme", "supreme court", .chapters .GV ["836"],
      ⟨.defines, code% GV "836.001", "\"Supreme court\" means the Supreme Court of Texas."⟩, true⟩,
    ⟨"harris", "harris county", .harrisCode,
      ⟨.defines, harris% "Sec_2_Definitions_And_Rules_Of_Construction",
        "Harris County means and refers to Harris County, a political subdivision of the state of Texas."⟩, true⟩ ]

/-! ## What the text states about the bodies -/

/-- A house of the Legislature: art. III §§ 2–4, 6, 7. -/
structure Chamber where
  members : Nat
  termYears : Nat
  minAge : Nat
  /-- Years of residence in the State, and in the district, before election. -/
  stateYears : Nat
  districtYears : Nat
  deriving DecidableEq, Repr

def texasSenate : Chamber := ⟨31, 4, 26, 5, 1⟩
def texasHouse : Chamber := ⟨150, 2, 21, 2, 1⟩

/-- A court of one presiding member and others, sitting together. -/
structure Bench where
  others : Nat
  termYears : Nat
  minAge : Nat
  quorum : Nat
  concurrence : Nat
  deriving DecidableEq, Repr

def Bench.size (b : Bench) : Nat := b.others + 1

/-- Art. V § 2. -/
def supremeCourt : Bench := ⟨8, 6, 35, 5, 5⟩
/-- Art. V § 4, sitting en banc; the judges have the qualifications of the
Justices of the Supreme Court, hence the age. -/
def courtOfCriminalAppeals : Bench := ⟨8, 6, 35, 5, 5⟩
/-- Art. V § 4(b): a panel's judges, quorum and concurrence. -/
def ccaPanel : Nat × Nat × Nat := (3, 2, 2)

/-- The Governor: art. IV § 4. -/
structure Office where
  termYears : Nat
  minAge : Nat
  stateYears : Nat
  deriving DecidableEq, Repr

def governorOffice : Office := ⟨4, 30, 5⟩

/-- 181 legislators. -/
theorem legislature_size : texasSenate.members + texasHouse.members = 181 := by decide

/-- Each high court has nine members, and needs a majority of all nine both to
sit and to decide. -/
theorem high_courts_nine_majority :
    ∀ b ∈ [supremeCourt, courtOfCriminalAppeals],
      b.size = 9 ∧ b.quorum = b.size / 2 + 1 ∧ b.concurrence = b.size / 2 + 1 := by
  decide

/-- A panel of the Court of Criminal Appeals needs a majority of its three. -/
theorem panel_majority : 2 * ccaPanel.2.1 > ccaPanel.1 ∧ 2 * ccaPanel.2.2 > ccaPanel.1 := by
  decide

/-- Art. III § 3 has "one half of the Senators" chosen every two years. There
are 31, so no split into two equal halves exists. -/
theorem senate_has_no_half : ¬ ∃ n, n + n = texasSenate.members := by
  intro ⟨n, h⟩
  change n + n = 31 at h
  omega

/-! ## Every citation is in the data -/

def allCodesCited : List Code :=
  [.CN, .AG, .AL, .WL, .BC, .BO, .CP, .CR, .ED, .EL, .ES, .FA, .FI, .GV, .HS, .HR, .IN, .I1, .LA,
   .LG, .NR, .OC, .PW, .PE, .PR, .SD, .TX, .TN, .UT, .WA, .CV]

/-- Every provision this file relies on. -/
def allCites : List Cite :=
  meanings.flatMap (fun m => m.grounds.map (·.cite))
    ++ wordDefs.map (·.ground.cite)
    ++ allCodesCited.filterMap constructionAct

theorem grounds_checked : allCites.all Cite.ok = true := by decide +kernel

/-- Every provision cited for any stub, definition or rule of construction is in
the state codes, the Houston Charter and Code or the Harris County Code. -/
theorem grounds_exist : ∀ c ∈ allCites, c.Present := fun c hc =>
  Cite.present_of_ok (List.all_eq_true.1 grounds_checked c hc)

/-- What a reference to a stub resolves to. -/
def meaningOf (id : String) : Option Meaning := meanings.find? (·.id == id)

/-- "Any neighboring state": the meanings of the four states. -/
def neighborMeaningsOfTexas : List Meaning := (neighbors .TX).map stateMeaning

#guard neighborMeaningsOfTexas.map (·.id) == ["AR", "LA", "NM", "OK"]

end TxLaw.Entities
