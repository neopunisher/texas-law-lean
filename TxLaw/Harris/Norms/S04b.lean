import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.BoardsCulturalHeritage
import TxLaw.Harris.Rules.BoardsCJCC
import TxLaw.Harris.Rules.BoardsEssentialWorkers

/-!
# Norms of shard S04b

Second half of shard S04 (Chapter 3, Boards, Committees, Commissions): the
bylaws of the African American Cultural Heritage Commission (established
January 28, 2020; bylaws adopted September 28, 2021), the bylaws of the Harris
County Criminal Justice Coordinating Council (created July 14, 2009; bylaws
adopted March 26, 2019, amended April 9, 2019) with the Appendix on data for
regular reporting, and the bylaws of the Harris County Essential Workers Board
(Order of 11-30-2021). The first half is `S04a`.

Findings recorded as `issues`:
* Cultural Heritage Commission (AACHC) Art. I: the list of matters lacks
  commas ("identification of recognition of, preservation of education
  about").
* AACHC Art. II qualifications apply "whenever possible" only
  (`unqualified_member_allowed`); the quorum is fixed at the call to order
  and issues are decided by a majority of those present
  (`lone_member_can_decide`); no officer term or election date is set.
* AACHC Art. III(6): rules "reviewed and approved by the county commission":
  no such body; read as Commissioners Court.
* AACHC Art. IV cites "Subtitle 5 of Title A" of the Government Code
  (inverted: Title 5, Subtitle A).
* AACHC Art. V lets the Commission amend its bylaws at any time without the
  Court; Ch 3 Sec 18.1 makes bylaw changes subject to Court approval
  (`amendment_readings_differ`).
* Criminal Justice Coordinating Council (CJCC): 30 listed seats, 34 voting
  members (`voting_seats`); "Fifty percent plus one" is more than a majority
  for an odd membership (`fifty_plus_one_vs_majority`); several unasterisked
  seats have no named appointer (`unappointed_seats`); the resignation rule
  for a financial interest is printed as a "Note" and binds ex officio
  members who hold their seat by office.
* CJCC officers are nominated at the first January meeting and elected at the
  following meeting, yet terms "begin in January"
  (`term_starts_before_election`).
* CJCC special meetings on 72 hours' notice cannot meet the 7-day item and
  3-business-day materials deadlines (`special_meeting_breaks_item_clock`).
* CJCC "Procedure" says Robert's Rules govern "the Committee"; the Appendix
  speaks of "the Committee's identified eight key decision points"; the
  committee chair is appointed by a majority "of the Council as a whole"
  (`committee_chair_stricter`); the workgroup-notice rule names the "Budget
  Management Department's Criminal Justice Group" (stale since 8-10-2021).
* CJCC "*Member Duties", "*Alternates" and two Council Staff duties differ
  from the Public Defender Board text (clusters D006, D007, D080, D081) only
  in the body named.
* Essential Workers Board (HCEWB): the bylaws cite "Sections" 9, 10, 15-22,
  17, 18-22, 24, 25 that the printed text does not number; counting the
  bylaws' paragraphs in order resolves the cites to Sections 9, 10, 15-22,
  17, 18-22 and 25 to the matching clauses, but "Section 24" lands on the
  full-time-employee clause (Art. IV line 23) rather than the staggered
  terms; that resolution is used (with an `.ambiguous` issue).
* HCEWB articles run I-IV, VII-X: no Articles V and VI (`no_articles_v_vi`).
* HCEWB Art. IV: the five members "appointed by Commissioners Court" are
  appointed one each by the County Judge and each Commissioner
  (`selection_committee_individually_appointed`); "consecutively or as
  life-terms" is unexplained.
* HCEWB Art. VII: the meetings are said not to be subject to the Open
  Meetings Act, yet notice follows GV 551.041; the quorum "at least 50
  percent plus one (seven (7) members)" is 8 read literally
  (`literal_quorum_is_eight`); public comment time is set by "the Chair and
  Co-Chair", an office the bylaws do not create (`no_co_chair`); Art. VII
  line 6 differs from AACHC Art. IV line 2 (cluster D083).
* HCEWB Art. VIII lets the Secretary recommend removal after missing a
  majority of meetings in a year; Ch 3 Sec 14.2 allows forfeiture below 75%
  attendance (`policy_stricter_than_bylaws`).
-/

namespace TxLaw.Harris.Norms.S04b

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The second part of shard S04's provisions (`python3 -I tools/harris_shards.py
. lean S04`, items 81 to 123, in order); do not edit. -/
def items : List (Nat × String) := [
  (3, "ARTICLE_I_PURPOSE_AND_POWERS"),
  (3, "ARTICLE_II_COMPOSITION_OF_BOARD"),
  (3, "ARTICLE_III_SPECIFIC_DUTIES"),
  (3, "ARTICLE_IV_MEETINGS_AND_RECORDS"),
  (3, "ARTICLE_V_BYLAWS"),
  (3, "Name,_Authority,_And_Purpose"),
  (3, "*Membership"),
  (3, "Voting_Members"),
  (3, "Non-Voting_Members"),
  (3, "Member_Nomination_Procedures"),
  (3, "*Member_Duties"),
  (3, "*Alternates"),
  (3, "*Officers"),
  (3, "Officers_Powers_And_Duties"),
  (3, "Officers_Nomination_Procedures"),
  (3, "Officers_Election,_Term_Of_Office"),
  (3, "Officers_Vacancies"),
  (3, "Procedure"),
  (3, "*Regular_Meetings"),
  (3, "*Special_Meetings"),
  (3, "*Meeting_Agendas"),
  (3, "*Quorum"),
  (3, "*Council_Decisions"),
  (3, "Open_Meetings"),
  (3, "Annual_Report_And_Evaluation"),
  (3, "Regular_Reporting"),
  (3, "Member_Agency_Participation"),
  (3, "*Establishment"),
  (3, "Committee_Membership"),
  (3, "Committee_Officers_Nomination"),
  (3, "Committee_Officers_Powers_And_Duties"),
  (3, "Council_Staff"),
  (3, "Modification_Of_Bylaws"),
  (3, "Appendix:_Data_For_Regular_Reporting"),
  (3, "HARRIS_COUNTY_ESSENTIAL_WORKERS_BOARD_BYLAWS"),
  (3, "ARTICLE_I_NAME_AND_MAILING_ADDRESS"),
  (3, "ARTICLE_II_DEFINITIONS"),
  (3, "ARTICLE_III_PURPOSE,_OBJECTIVES,_AND_RESPONSIBILITIES"),
  (3, "*ARTICLE_IV_MEMBERSHIP"),
  (3, "ARTICLE_VII_MEETINGS"),
  (3, "ARTICLE_VIII_OFFICERS"),
  (3, "ARTICLE_IX_COUNTY_ATTORNEY"),
  (3, "ARTICLE_X_AMENDMENTS_TO_BYLAWS")]

/-- A chapter 3 source. -/
def s3 (a : String) (l : List Nat) : Src := src 3 a l

/-! ## African American Cultural Heritage Commission -/

def ach : Party := .body "African American Cultural Heritage Commission"
def achMember : Party := .member ach
def ach1 : String := "ARTICLE_I_PURPOSE_AND_POWERS"
def ach2 : String := "ARTICLE_II_COMPOSITION_OF_BOARD"
def ach3 : String := "ARTICLE_III_SPECIFIC_DUTIES"
def ach4 : String := "ARTICLE_IV_MEETINGS_AND_RECORDS"
def ach5 : String := "ARTICLE_V_BYLAWS"
def achOrder : Ref := .ext "Order adopted by Harris County commissioners court on January 28, 2020"

def heritage : List Norm := [
  { id := "3.ach.I.established", src := s3 ach1 [1], kind := .establishment, who := ach,
    act := "the Harris County commissioners court established the African American Cultural Heritage Commission (\"Commission\") to act as an advisory board to commissioners court in matters regarding identification of, recognition of, preservation of, education about, designation of, rehabilitation, community outreach regarding, and funding opportunities for, culturally and historically significant landmarks and structures in Harris County, and related issues",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.advisoryOnly],
    issues := [.typo "commas are missing in \"identification of recognition of, preservation of education about\""] },
  { id := "3.ach.I.powers", src := s3 ach1 [2], kind := .power, who := ach,
    act := "in fulfillment of its purpose, the Commission is governed by, and has all the powers set forth in, the Order adopted by Harris County commissioners court on January 28, 2020",
    refs := [achOrder],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.Powers],
    issues := [.gap "the Order of January 28, 2020 is not in the text"] },
  { id := "3.ach.II.size", src := s3 ach2 [1], kind := .composition, who := ach,
    act := "the commission consists of five members, appointed by commissioners court",
    vals := [⟨"members", .eq (qty 5 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.memberCount, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.commission] },
  { id := "3.ach.II.qualifications", src := s3 ach2 (lns 1 7), kind := .eligibility, who := achMember,
    act := "members shall, whenever possible, meet one or more of the qualifications",
    cond := [.any [.fact "have a demonstrated knowledge of the history of Harris County",
                   .fact "be a resident of Harris County",
                   .fact "have a demonstrated educational or employment background in history, African American studies, community development, architecture and or related field",
                   .fact "have a demonstrated interest in the preservation of local history",
                   .fact "have experience serving on a historic preservation commission",
                   .fact "have a demonstrated interest in serving the community"]],
    except := [.fact "meeting a qualification is not possible"],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.Qualifications, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.eligible,
              ``TxLaw.Harris.Rules.BoardsCulturalHeritage.unqualified_member_allowed] },
  { id := "3.ach.II.noComp", src := s3 ach2 [8], kind := .composition, who := achMember,
    act := "Commission members serve without compensation",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.compensated] },
  { id := "3.ach.II.term", src := s3 ach2 [9], kind := .composition, who := achMember,
    act := "Commission members serve for a two year term",
    timing := [.lasting (qty 2 .year)],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.termYears] },
  { id := "3.ach.II.places", src := s3 ach2 [9], kind := .composition, who := achMember,
    act := "members are initially appointed to Places One through Five, odd numbered places serving for two years and even numbered places for one year",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.initialTerm, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.places,
              ``TxLaw.Harris.Rules.BoardsCulturalHeritage.expirations_alternate] },
  { id := "3.ach.II.reappoint", src := s3 ach2 [9], kind := .procedure, who := .commissionersCourt,
    act := "upon expiration of a term, appoint new members or reappoint members to the specific place vacant" },
  { id := "3.ach.II.remove", src := s3 ach2 [10], kind := .power, who := .commissionersCourt, whom := some achMember,
    act := "remove Commission members; only commissioners court may do so",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.mayRemove] },
  { id := "3.ach.II.vacancy", src := s3 ach2 [11], kind := .power, who := .commissionersCourt,
    act := "fill vacancies on the Commission; only commissioners court may do so",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.mayFillVacancy] },
  { id := "3.ach.II.holdover", src := s3 ach2 [11], kind := .composition, who := achMember,
    act := "Commission members whose terms have expired remain in Place until a successor is appointed",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.stillServing, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.holdover_serves] },
  { id := "3.ach.II.officers", src := s3 ach2 [12], kind := .procedure, who := ach,
    act := "elect the chair and vice-chair of the commission by and from the members of the commission",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.officerEligible],
    issues := [.gap "no officer term or election date is set"] },
  { id := "3.ach.II.meet", src := s3 ach2 [13], kind := .obligation, who := ach,
    act := "meet at least monthly",
    vals := [⟨"meeting frequency", .ge (.per (qty 1 .count) .month)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.meetingFrequencyOk] },
  { id := "3.ach.II.quorum", src := s3 ach2 [14], kind := .composition, who := ach,
    act := "a quorum for the transaction of business consists of a simple majority of the appointed membership",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.quorumAtCall, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.quorum_of_full_commission,
              ``TxLaw.Harris.Rules.BoardsCulturalHeritage.quorum_with_vacancies] },
  { id := "3.ach.II.quorumWhen", src := s3 ach2 [14], kind := .construction, who := ach,
    act := "for purposes of the quorum rule, a quorum is determined at the time the chair (or the chair's designee) calls the meeting to order",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.quorumAtCall] },
  { id := "3.ach.II.vote", src := s3 ach2 [15], kind := .composition, who := ach,
    act := "all issues are decided by a simple majority vote of the commission members present",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.decides, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.lone_member_can_decide],
    issues := [.ambiguous "with the quorum fixed at the call to order, a vote may be taken after members leave; a single remaining member could decide (BoardsCulturalHeritage.lone_member_can_decide)"] },
  { id := "3.ach.III.recommend", src := s3 ach3 [1, 2, 9, 10, 11], kind := .obligation, who := ach, whom := some .commissionersCourt,
    act := "recommend to commissioners court: a countywide Historic Preservation Plan specific to the protection of African American historical and cultural resources in Harris County; a formal process of commendation and/or recognition upon the owners of historic landmarks or properties within Harris County; methods to increase public awareness of the value of African American historic and cultural resources; public education programs",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.Duty, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties] },
  { id := "3.ach.III.inventory", src := s3 ach3 [1, 3], kind := .obligation, who := ach,
    act := "develop an annual inventory of endangered cultural and historical resources that represent valued assets reflective of African American heritage in Harris County",
    timing := [.every (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.inventoryCurrent] },
  { id := "3.ach.III.advise", src := s3 ach3 [1, 4], kind := .obligation, who := ach, whom := some .commissionersCourt,
    act := "advise commissioners court in the establishment of landmarks, historic/heritage districts, etc. within the county",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties] },
  { id := "3.ach.III.grants", src := s3 ach3 [1, 5], kind := .obligation, who := ach,
    act := "assist in applying for preservation, rehabilitation and other grants by making recommendations to commissioners court concerning the utilization of state, federal or private funds to promote the preservation of historic landmarks and historic districts within the county",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties] },
  { id := "3.ach.III.rules", src := s3 ach3 [1, 6], kind := .obligation, who := ach,
    act := "prepare rules and procedures as necessary to carry out the business of the commission, to be reviewed and approved by the county commission",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.rulesEffective],
    issues := [.dangling "\"the county commission\" names no existing body; read as commissioners court"] },
  { id := "3.ach.III.committees", src := s3 ach3 [1, 7], kind := .obligation, who := ach,
    act := "create committees from among its membership and delegate to these committees responsibilities to carry out the purposes of the Commission",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties] },
  { id := "3.ach.III.minutes", src := s3 ach3 [1, 8], kind := .obligation, who := ach,
    act := "maintain written minutes that record all actions taken by the commission and the reasons for taking such actions",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.minutesOk] },
  { id := "3.ach.III.survey", src := s3 ach3 [1, 12], kind := .obligation, who := ach,
    act := "survey and maintain an inventory of significant historic, architectural and cultural landmarks located in Harris County",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties] },
  { id := "3.ach.III.reports", src := s3 ach3 [1, 13], kind := .obligation, who := ach, whom := some .commissionersCourt,
    act := "prepare and submit reports to commissioners court summarizing the work of the Commission",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.duties],
    issues := [.gap "no frequency or date is set for the reports"] },
  { id := "3.ach.IV.open", src := s3 ach4 [1], kind := .obligation, who := ach,
    act := "the meetings, records and activities of the Commission shall be open to the public and in compliance with Subtitle 5 of Title A of the Tex. Gov't Code Ann., to the fullest extent allowable under law and/or as otherwise ordered by commissioners court",
    refs := [.ext "Subtitle 5 of Title A of the Tex. Gov't Code Ann."],
    issues := [.typo "\"Subtitle 5 of Title A\" appears inverted (Title 5, Subtitle A); the corpus gives no Title/Subtitle headings to confirm, so the cite is kept as printed"] },
  { id := "3.ach.IV.notice", src := s3 ach4 [2], kind := .obligation, who := ach,
    act := "give written notice of the date, hour, place and subject of each of its meetings in accordance with Tex. Gov't Code Ann. § 551.041",
    refs := [.state .GV "551.041"],
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.Notice, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.noticeOk] },
  { id := "3.ach.IV.ca", src := s3 ach4 [3], kind := .obligation, who := ach, whom := some .countyAttorney,
    act := "provide notice of all meetings to the Harris County Attorney",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.noticeOk] },
  { id := "3.ach.IV.caAdvice", src := s3 ach4 [3], kind := .obligation, who := .countyAttorney, whom := some ach,
    act := "provide legal advice and services to the Commission, as ordered by commissioners court" },
  { id := "3.ach.V.commission", src := s3 ach5 [1], kind := .power, who := ach,
    act := "amend these bylaws in writing, at any time",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.amendmentEffectiveBylaws, ``TxLaw.Harris.Rules.BoardsCulturalHeritage.amendment_readings_differ],
    issues := [.conflict (.county 3 "Sec_18_Establishment_Of_Bylaws" [1]) "the uniform policy makes bylaws and any changes subject to approval by Commissioners Court; the bylaws let the Commission amend at any time without it"] },
  { id := "3.ach.V.court", src := s3 ach5 [1], kind := .power, who := .commissionersCourt, whom := some ach,
    act := "in its sole discretion, at any time, by order, amend these bylaws",
    model := [``TxLaw.Harris.Rules.BoardsCulturalHeritage.amendmentEffectiveBylaws] }]

def heritageAsides : List Aside := [
  { src := s3 ach5 [2], kind := .editorNote, gloss := "State Law Reference",
    refs := [.state .LG "201.002", .stateCh .LG "301", .stateCh .LG "316", .stateCh .LG "318", .stateCh .LG "331",
             .stateCh .LG "337", .stateCh .LG "391"] },
  { src := s3 ach5 [3], kind := .history, gloss := "Established January 28, 2020. Bylaws adopted September 28, 2021." }]

/-! ## Harris County Criminal Justice Coordinating Council -/

def cjcc : Party := .body "Harris County Criminal Justice Coordinating Council"
def cjccMember : Party := .member cjcc
def cjccChair : Party := .official "Chair of the Criminal Justice Coordinating Council"
def cjccVice : Party := .official "Vice Chair of the Criminal Justice Coordinating Council"
def cjccStaff : Party := .role "Council staff (Criminal Justice Coordinating Council)"
def cjccCommitteeChair : Party := .official "Committee Chair (Criminal Justice Coordinating Council)"
def ocjc : Party := .dept "Office of Criminal Justice Coordination"
def reportAnchor : String := "Annual_Report_And_Evaluation"
def appendix : String := "Appendix:_Data_For_Regular_Reporting"

/-- A decision point of the Appendix. -/
def dataPoint (id : String) (lines : List Nat) (act : String) : Norm :=
  { id := id, src := s3 appendix ([2] ++ lines), kind := .standard, who := cjcc, act := act,
    model := [``TxLaw.Harris.Rules.BoardsCJCC.analysisDimensions, ``TxLaw.Harris.Rules.BoardsCJCC.DecisionPoint],
    gloss := "data requested for regular reporting by the Council, which \"includes, but is not limited to\" this" }

def cjccNorms : List Norm := [
  { id := "3.cjcc.created", src := s3 "Name,_Authority,_And_Purpose" [1], kind := .establishment, who := cjcc,
    act := "the Harris County Criminal Justice Coordinating Council (HCCJCC or Council) was created by Order of Harris County Commissioners Court dated July 14, 2009",
    timing := [.on (date 2009 7 14)],
    refs := [.ext "Order of Harris County Commissioners Court dated July 14, 2009"] },
  { id := "3.cjcc.purpose", src := s3 "Name,_Authority,_And_Purpose" [2], kind := .purpose, who := cjcc,
    act := "the Council works collectively to manage systemic challenges facing Harris County's criminal justice system and strengthen the well-being of communities by developing and recommending policies and practices that improve public safety, promote fairness, equity and accountability, and reduce unnecessary incarceration and criminal justice involvement; it collects and evaluates local criminal justice data to identify systemic issues and facilitates collaboration between agencies, experts and community service providers in accordance with best practices",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.functions] },
  { id := "3.cjcc.commitment", src := s3 "*Membership" [1], kind := .obligation, who := cjccMember,
    act := "all voting and nonvoting members approach the Council with a commitment to best practices in criminal justice and a commitment to racial and gender equity",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.memberCommitmentMet] },
  { id := "3.cjcc.voting", src := s3 "Voting_Members" (lns 1 31), kind := .composition, who := cjcc,
    issues := [.typo "\"Presiding Judge of the 16 Justice Peace Courts\" (Justice of the Peace); the \"*\" marks on four seats are explained only at Member_Nomination_Procedures"],
    act := "the HCCJCC is composed of: District Attorney; County Attorney; Sheriff; District Clerk; Administrative Judge of the District Courts; Administrative Judge of the Criminal Trial Division of the District Courts; Judge of the Juvenile Division of the District Courts; Presiding Judge of the County Criminal Courts; Administrative Judge of the Statutory County Courts; Presiding Judge of the 16 Justice Peace Courts; five members of Commissioners Court; Mayor of the City of Houston; Representative of Harris County Mayors' and Councils' Association; Houston Police Department Chief of Police; Chief Public Defender; Director of the Community Supervision & Corrections Department; Executive Director of the Juvenile Probation Department; Director of Pretrial Services; Criminal Defense Bar Representative; Director, Harris Center; Director, Harris Public Health Department; Director of Department of Community Services, or an appointee, as determined by that Director, from the Coalition for the Homeless or other community services entity; Victim Rights (trauma-informed) Expert*; Immigration Expert*; University professor with extensive research experience in the field of criminal justice; Director, Houston Sobering Center or other substance use treatment expert*; Member of a non-profit criminal justice research and policy organization; Member of a non-profit, member based, community organization that does substantial work in the field of criminal justice; Representative of the impacted community*; Constable to represent the 8 Constables",
    vals := [⟨"members of Commissioners Court", .eq (qty 5 .count)⟩, ⟨"Justice of the Peace courts represented", .eq (qty 16 .count)⟩,
             ⟨"Constables represented", .eq (qty 8 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.allSeats, ``TxLaw.Harris.Rules.BoardsCJCC.seatCount, ``TxLaw.Harris.Rules.BoardsCJCC.council,
              ``TxLaw.Harris.Rules.BoardsCJCC.voting_seats] },
  { id := "3.cjcc.resign", src := s3 "Voting_Members" [32], kind := .obligation, who := cjccMember,
    act := "resign effective immediately",
    cond := [.fact "the member has a possible personal financial interest over which the Council may have oversight"],
    timing := [.upon "the possible personal financial interest arises"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.mustResign],
    issues := [.ambiguous "printed as a \"Note\"; it binds ex officio members (District Attorney, Sheriff, ...) who hold their seat by office, so what resignation means for them is not said"] },
  { id := "3.cjcc.nonvoting", src := s3 "Non-Voting_Members" [1, 2], kind := .composition, who := cjcc,
    act := "the HCCJCC includes as a non-voting member the Director of the Houston Health Department",
    vals := [⟨"non-voting members", .eq (qty 1 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.nonVotingCount] },
  { id := "3.cjcc.appoint", src := s3 "Member_Nomination_Procedures" [1], kind := .power, who := .commissionersCourt, whom := some cjccMember,
    act := "appoint, by majority, the members whose appointment is otherwise not stipulated in the bylaws (denoted by an asterisk)",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.asterisked, ``TxLaw.Harris.Rules.BoardsCJCC.appointer, ``TxLaw.Harris.Rules.BoardsCJCC.unappointed_seats],
    issues := [.gap "the Criminal Defense Bar, Mayors' and Councils' Association, professor, non-profit and Constable seats carry no asterisk and no named appointer"] },
  { id := "3.cjcc.duty", src := s3 "*Member_Duties" [1], kind := .obligation, who := cjccMember,
    act := "perform his or her duties, including the duties as a member of any committee on which the member serves, with care and in good faith, supporting the purpose of the Council",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.dutyMet],
    issues := [.differs (.county 3 "Member_Duties" [1]) "D006" "\"Council member\" and \"the purpose of the Council\" for \"PD Board member\" and \"the Purpose of the Board\""] },
  { id := "3.cjcc.alternate", src := s3 "*Alternates" [1], kind := .permission, who := cjccMember,
    act := "send a knowledgeable alternate who can represent the member's interests and provide information and input for the Council",
    cond := [.fact "the member must miss a Council meeting"],
    issues := [.differs (.county 3 "Alternates" [1]) "D007" "\"Council meeting\" and \"the Council\" for \"a meeting\" and \"the Board\""] },
  { id := "3.cjcc.altNoVote", src := s3 "*Alternates" [1], kind := .prohibition, who := .role "alternate of a Council member",
    act := "vote on matters that come before the Council",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.alternateMayVote],
    issues := [.differs (.county 3 "Alternates" [1]) "D007" "\"the Council\" for \"the Board\""] },
  { id := "3.cjcc.officers", src := s3 "*Officers" [1], kind := .composition, who := cjcc,
    act := "the Officers of the HCCJCC consist of a Chair and Vice-Chair" },
  { id := "3.cjcc.chair", src := s3 "Officers_Powers_And_Duties" [1, 2, 3, 4], kind := .obligation, who := cjccChair,
    act := "preside at each of the meetings of the Council; keep Council members informed of matters pertinent to their responsibility; set the agenda for all Council meetings",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.presiding] },
  { id := "3.cjcc.vice", src := s3 "Officers_Powers_And_Duties" [5, 6, 7], kind := .obligation, who := cjccVice,
    act := "carry out all duties of the Chair in the Chair's absence; in the event of a vacancy in the position of Chair, preside as Chair until a new Chair is elected",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.presiding] },
  { id := "3.cjcc.nominate", src := s3 "Officers_Nomination_Procedures" [1], kind := .permission, who := cjccMember,
    act := "nominate any member of the Council for Office",
    hence := ["3.cjcc.elect"] },
  { id := "3.cjcc.nominateWhen", src := s3 "Officers_Nomination_Procedures" [1], kind := .procedure, who := cjcc,
    act := "nominations occur at the first full meeting of the Council in January of every year, and may also occur any time the majority of the body of the whole calls for consideration of nominations",
    timing := [.every (qty 1 .year), .during "the first full meeting of the Council in January"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.nominationsOpen] },
  { id := "3.cjcc.elect", src := s3 "Officers_Election,_Term_Of_Office" [1], kind := .procedure, who := cjcc,
    act := "elect officers by majority vote of the Council members present at the meeting following the meeting at which nominations are made",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.electionValid] },
  { id := "3.cjcc.term", src := s3 "Officers_Election,_Term_Of_Office" [1], kind := .composition, who := cjcc,
    act := "officers' terms of office are one year in length and begin in January of each year",
    timing := [.lasting (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.termMonths, ``TxLaw.Harris.Rules.BoardsCJCC.term_starts_before_election],
    issues := [.ambiguous "nominations are made at the first January meeting and the election at the following meeting, so unless January has two meetings the term begins before the election"] },
  { id := "3.cjcc.reelect", src := s3 "Officers_Election,_Term_Of_Office" [1], kind := .eligibility, who := .official "officer of the Criminal Justice Coordinating Council",
    act := "may be re-elected to serve an unlimited number of additional terms",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.termLimit] },
  { id := "3.cjcc.officerVacancy", src := s3 "Officers_Vacancies" [1], kind := .procedure, who := cjcc,
    act := "fill a vacancy of an Officer because of death, resignation, removal, disqualification or other reason according to the nomination and election procedures above, with nominations taken at the Council Meeting next following the vacancy",
    refs := [.norm "3.cjcc.nominateWhen", .norm "3.cjcc.elect"] },
  { id := "3.cjcc.officerRemainder", src := s3 "Officers_Vacancies" [1], kind := .composition, who := .official "newly elected officer of the Criminal Justice Coordinating Council",
    act := "serves the remainder of the term for the vacant position",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.successorTermMonths] },
  { id := "3.cjcc.roberts", src := s3 "Procedure" [1], kind := .adoption, who := cjcc,
    act := "the rules in the current edition of Robert's Rules of Order govern the Committee in all cases to which they are applicable and in which they are not inconsistent with these bylaws and any special rules of order the Committee may adopt",
    refs := [.ext "Robert's Rules of Order, current edition"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.robertsRulesGovern],
    issues := [.typo "\"the Committee\": the bylaws are the Council's; read as the Council"] },
  { id := "3.cjcc.regular", src := s3 "*Regular_Meetings" [1], kind := .obligation, who := cjcc,
    act := "meet regularly",
    within := ["3.cjcc.schedule"],
    issues := [.gap "no minimum frequency is set"] },
  { id := "3.cjcc.schedule", src := s3 "*Regular_Meetings" [1], kind := .deadline, who := cjcc,
    act := "schedule the locations and times of meetings",
    timing := [.before (qty 10 .day) "the meeting"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.regularScheduledOk] },
  { id := "3.cjcc.special", src := s3 "*Special_Meetings" [1], kind := .power, who := .anyOf [cjccChair, .role "the Council members, by majority vote"],
    act := "call special meetings of the Council with at least 72 hours advance notice",
    vals := [⟨"advance notice", .ge (qty 72 .hour)⟩],
    timing := [.before (qty 72 .hour) "the special meeting"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.specialCallOk, ``TxLaw.Harris.Rules.BoardsCJCC.special_meeting_breaks_item_clock],
    issues := [.ambiguous "72 hours' notice cannot meet the 7-day item deadline or the 3-business-day materials deadline for special meetings"] },
  { id := "3.cjcc.agendaSet", src := s3 "*Meeting_Agendas" [1], kind := .obligation, who := cjccChair,
    act := "set the agenda" },
  { id := "3.cjcc.agendaSubmit", src := s3 "*Meeting_Agendas" [1], kind := .permission, who := cjccMember,
    act := "submit items for inclusion on an agenda",
    within := ["3.cjcc.items"] },
  { id := "3.cjcc.items", src := s3 "*Meeting_Agendas" [2], kind := .deadline, who := .role "person submitting an agenda item", whom := some cjccChair,
    act := "submit items to be included on a Council meeting agenda to the Chair, with a copy to the Office of Criminal Justice Coordination",
    timing := [.before (qty 7 .day) "the Council meeting"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.itemTimely] },
  { id := "3.cjcc.materials", src := s3 "*Meeting_Agendas" [3], kind := .deadline, who := .unspecified, whom := some cjccMember,
    act := "distribute agendas and all related materials to Council members",
    timing := [.before (qty 3 .businessDay) "a scheduled regular or special meeting"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.materialsTimely],
    issues := [.gap "who distributes is not said (Council Staff serve notice under \"Council Staff\")"] },
  { id := "3.cjcc.quorum", src := s3 "*Quorum" [1], kind := .composition, who := cjcc,
    act := "fifty percent plus one of the Council's voting members constitutes a quorum for the transaction of business",
    vals := [⟨"voting members present", .ge (.sum [.pctOf ⟨50, 0⟩ (.var "the Council's voting members"), qty 1 .count])⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.quorumLiteral, ``TxLaw.Harris.Rules.BoardsCJCC.fifty_plus_one_vs_majority],
    issues := [.ambiguous "\"fifty percent plus one\" is a majority for an even membership (34) but more than a majority for an odd one"] },
  { id := "3.cjcc.decisions", src := s3 "*Council_Decisions" [1], kind := .composition, who := cjcc,
    act := "decisions are made by majority vote of Council members present at a publicly noticed scheduled Council meeting",
    except := [.fact "otherwise stipulated in the bylaws"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.decides] },
  { id := "3.cjcc.open", src := s3 "Open_Meetings" [1], kind := .scope, who := cjcc,
    act := "all meetings of the full Council are open to the public and subject to the Texas Open Meetings Act",
    refs := [.stateCh .GV "551"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.openMeetingsActApplies] },
  { id := "3.cjcc.reportNote", src := s3 reportAnchor [1], kind := .recommendation, who := cjcc,
    act := "the evaluation language reflects the budget process and cycle as of January 2019; if and when the budget process and cycle changes, this process should be updated" },
  { id := "3.cjcc.annualReport", src := s3 reportAnchor [2], kind := .obligation, who := cjcc,
    act := "produce an annual report that includes summaries of the Council's accomplishments to date, an overview of its ongoing efforts, all Council and service annual evaluations, and any data pertaining to the goals developed by the Council",
    timing := [.every (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.AnnualReport, ``TxLaw.Harris.Rules.BoardsCJCC.annualReportComplete] },
  { id := "3.cjcc.reportPlan", src := s3 reportAnchor [2], kind := .obligation, who := cjcc,
    act := "the annual report shall identify data-informed priority issues and lay out a strategic plan to accomplish identified goals and reforms",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.annualReportComplete] },
  { id := "3.cjcc.evaluation", src := s3 reportAnchor [3], kind := .obligation, who := cjcc,
    act := "undergo every year an annual evaluation conducted in September by the Council's staff, or by an independent contractor subject to approval of funding by the Commissioners Court",
    timing := [.every (qty 1 .year), .during "September"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.evaluationMonth, ``TxLaw.Harris.Rules.BoardsCJCC.evaluatorOk] },
  { id := "3.cjcc.evalSurvey", src := s3 reportAnchor [3], kind := .standard, who := cjcc,
    act := "the evaluation comprises a confidential opinion survey of all voting and nonvoting Council members and all voting and nonvoting committee and workgroup members" },
  { id := "3.cjcc.evalResults", src := s3 reportAnchor [3], kind := .obligation, who := cjccStaff,
    act := "compile the survey results, present them to the Council in October of each year, add them to the Council's annual report, and present them at the Commissioners Court mid-year budget hearings",
    timing := [.every (qty 1 .year), .during "October"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.evaluationPresentedMonth, ``TxLaw.Harris.Rules.BoardsCJCC.evaluation_before_presentation] },
  { id := "3.cjcc.serviceEval", src := s3 reportAnchor [4], kind := .obligation, who := cjcc,
    act := "conduct a county-wide survey of the community to gather information about the County's criminal justice system, included in the Council's annual report of the same year",
    timing := [.every (qty 2 .year), .from_ (.date 20200101)],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.serviceEvalYear, ``TxLaw.Harris.Rules.BoardsCJCC.service_eval_years],
    gloss := "\"Every other year starting in 2020\"" },
  { id := "3.cjcc.serviceSample", src := s3 reportAnchor [4], kind := .standard, who := cjcc,
    act := "obtain data from a representative sample of households across the County regarding aspects of the criminal and youth justice system, including but not limited to their frequency of interaction with the County's justice systems, the causes and consequences of that interaction, whether they feel safe in their community, whether they have experienced victimization, and their ability to access community-based services and supports" },
  { id := "3.cjcc.servicePurpose", src := s3 reportAnchor [4], kind := .purpose, who := cjcc,
    act := "the purpose of the comprehensive community evaluation is to help guide the policy priorities of the Council; its results are also included in the Council's annual report" },
  { id := "3.cjcc.publicReports", src := s3 "Regular_Reporting" [1], kind := .obligation, who := cjcc, whom := some .publicMember,
    act := "make available to the public reports on key criminal and youth justice data every other month, if not more often",
    timing := [.every (qty 2 .month)],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.publicReportsOk] },
  { id := "3.cjcc.website", src := s3 "Regular_Reporting" [2], kind := .obligation, who := cjcc,
    act := "maintain a website on which it posts key data on a monthly basis (see the Appendix)",
    timing := [.every (qty 1 .month)],
    refs := [.county 3 appendix],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.websiteOk, ``TxLaw.Harris.Rules.BoardsCJCC.monthly_satisfies_bimonthly] },
  { id := "3.cjcc.allPublic", src := s3 "Regular_Reporting" [3], kind := .obligation, who := cjcc, whom := some .publicMember,
    act := "make all reports available to the public",
    gloss := "printed as a \"Note\"" },
  { id := "3.cjcc.agencies", src := s3 "Member_Agency_Participation" [1], kind := .obligation, who := .role "member public offices of the Council",
    act := "commit to supporting the efforts of the Council, when practicable, providing Council members and staff access to information and data the Council and its staff may need to accomplish the goals of the Council",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.mustProvideData] },
  { id := "3.cjcc.committees", src := s3 "*Establishment" [1], kind := .power, who := cjcc,
    act := "establish committees to serve the purpose and special interests of the Council",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.committeeEstablishedBy] },
  { id := "3.cjcc.committeeRecommend", src := s3 "*Establishment" [1], kind := .permission, who := .role "any interested party", whom := some cjcc,
    act := "make recommendations for committees to the Council" },
  { id := "3.cjcc.standing", src := s3 "*Establishment" [2], kind := .composition, who := cjcc,
    act := "the Standing Committees of the CJCC include the grant-mandated committees as of January 2019, and then any additional committees the Council deems necessary",
    issues := [.gap "the grant-mandated committees are not named"] },
  { id := "3.cjcc.committeeNominate", src := s3 "Committee_Membership" [1], kind := .permission, who := cjccMember,
    act := "nominate members to each committee",
    vals := [⟨"nominees per Council member per committee", .le (qty 2 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.nominationsOk] },
  { id := "3.cjcc.committeeChair", src := s3 "Committee_Officers_Nomination" [1], kind := .procedure, who := cjcc, whom := some cjccCommitteeChair,
    act := "appoint a Committee Chair by a majority vote of the Council as a whole",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.committeeChairElected, ``TxLaw.Harris.Rules.BoardsCJCC.committee_chair_stricter],
    issues := [.ambiguous "\"the Council as a whole\" is read as all voting members, stricter than the majority-of-present rule for other decisions"] },
  { id := "3.cjcc.workgroups", src := s3 "Committee_Officers_Powers_And_Duties" [1, 3], kind := .obligation, who := cjccCommitteeChair,
    act := "establish workgroups to complete tasks or prepare analysis required for effective decision making by the committee, including appointing workgroup leaders and setting deadlines for workgroups" },
  { id := "3.cjcc.workgroupNotice", src := s3 "Committee_Officers_Powers_And_Duties" [3], kind := .obligation, who := .inferred cjccCommitteeChair,
    whom := some (.dept "Budget Management Department's Criminal Justice Group"),
    act := "notify the Budget Management Department's Criminal Justice Group in advance of all workgroup meetings",
    timing := [.priorTo "each workgroup meeting"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.workgroupMeetingOk],
    issues := [.gap "who notifies is not said (passive voice: \"is to be notified\"); the sentence sits in the Committee Chair's list of responsibilities, so the Committee Chair is the inferred actor",
               .stale "Ch 2 (Order of 8-10-2021, Office_Of_Management_And_Budget) recommends that the Budget Management Department be renamed the Office of Management and Budget, so the name may be out of date"] },
  { id := "3.cjcc.committeeReport", src := s3 "Committee_Officers_Powers_And_Duties" [1, 4], kind := .obligation, who := cjccCommitteeChair, whom := some cjcc,
    act := "report committee and related workgroup activities, progress, outcomes and issues to the Council at each Council meeting" },
  { id := "3.cjcc.proposals", src := s3 "Committee_Officers_Powers_And_Duties" [1, 5], kind := .obligation, who := cjccCommitteeChair,
    act := "ensure that any proposal of the committee includes a statement of the budget impact to all stakeholders, facilities needed and/or any grants that may be available to support the proposal",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.Proposal, ``TxLaw.Harris.Rules.BoardsCJCC.proposalOk] },
  { id := "3.cjcc.staffRole", src := s3 "Council_Staff" [1], kind := .obligation, who := cjccStaff, whom := some cjcc,
    act := "provide strategic planning, policy development, research and staffing support to the Council" },
  { id := "3.cjcc.staffDuties", src := s3 "Council_Staff" (lns 1 10), kind := .obligation, who := cjccStaff,
    act := "duties include but are not limited to: work with the Chair to set agendas for Council meetings; keep schedules and serve notice of all Council, committee and workgroup meetings to Council members; attend all regular and special meetings of the Council, and attend committee and workgroup meetings when possible; take minutes at regular and special meetings and distribute them to Council members; prepare and maintain Council and committee goals, objectives and action plans; maintain membership rosters of the Council, committees and workgroups; coordinate with the Council, committees and officials and their staffs for preparation of reports; maintain files of any documents deemed important to the Council; prepare Commissioners Court agenda items as requested by the Council or the Chair",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.StaffDuty, ``TxLaw.Harris.Rules.BoardsCJCC.staffDuties] },
  { id := "3.cjcc.staffResearch", src := s3 "Council_Staff" [1, 11], kind := .obligation, who := cjccStaff,
    act := "conduct research and prepare reports or other information in response to the interests and established plan of the Council, including best practices, legislative matters and emerging issues",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.staffDuties],
    issues := [.differs (.county 3 "Chief_Public_Defender" [8]) "D080" "a duty of Council staff for the Council rather than of the Chief Public Defender for the Board"] },
  { id := "3.cjcc.staffTraining", src := s3 "Council_Staff" [1, 12], kind := .obligation, who := cjccStaff,
    act := "develop training and educational materials related to the interests of the Council for governmental agencies and the public",
    model := [``TxLaw.Harris.Rules.BoardsCJCC.staffDuties],
    issues := [.differs (.county 3 "Chief_Public_Defender" [9]) "D081" "a duty of Council staff for the Council rather than of the Chief Public Defender for the Board"] },
  { id := "3.cjcc.consider", src := s3 "Modification_Of_Bylaws" [1], kind := .permission, who := cjcc,
    act := "consider modifications to the bylaws at any point" },
  { id := "3.cjcc.modify", src := s3 "Modification_Of_Bylaws" [1], kind := .procedure, who := cjcc,
    act := "modify these Bylaws at any regular meeting of the Council by agreement of at least 60 percent of the Council's voting members",
    cond := [.fact "the modification was previously submitted in writing to all Council members"],
    vals := [⟨"voting members agreeing", .ge (qty 60 .percent)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.modificationAdopted, ``TxLaw.Harris.Rules.BoardsCJCC.modification_threshold] },
  { id := "3.cjcc.modifyCourt", src := s3 "Modification_Of_Bylaws" [2], kind := .procedure, who := .commissionersCourt, whom := some cjcc,
    act := "approve, at the next convening of the Court, any modification of the bylaws approved by vote of the Council, before it takes effect",
    timing := [.during "the next convening of the Court"],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.modificationEffective] },
  { id := "3.cjcc.appendixPurpose", src := s3 appendix [1], kind := .purpose, who := cjcc,
    act := "identifying racial and ethnic disparities in the criminal justice system requires collecting and analyzing relevant data at eight key decision points (pre-arrest, arrest, charge, assignment of counsel, pretrial release, case processing, disposition/sentencing, and post-conviction process/supervision) and sharing that data and analyses with decision-makers, stakeholders and the public",
    vals := [⟨"key decision points", .eq (qty 8 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsCJCC.decisionPoints, ``TxLaw.Harris.Rules.BoardsCJCC.eight_points],
    issues := [.typo "\"the Committee's identified eight key decision points\": the Appendix belongs to the Council's bylaws"] },
  dataPoint "3.cjcc.data.prearrest" [3] "at pre-arrest: collect identifiers (including stops, results of stops, etc.) for patrol frequency in communities, analyze them in terms of demographic identifiers (race, ethnicity, age, population density) for the patrolled communities, and a breakdown of those directed to pre-arrest diversion programs",
  dataPoint "3.cjcc.data.arrest" [4] "at arrest: collect demographic and other identifying data (race, ethnicity, gender, age, system person number/state identification number, booking number, etc.) and analyze it in terms of offense level (felony, misdemeanor), defendant zip code and arresting agency",
  dataPoint "3.cjcc.data.charge" [5] "at charge: collect demographic and other identifying data and analyze it in terms of offense, offense level, arresting agency and initial bond amount",
  dataPoint "3.cjcc.data.counsel" [6] "at assignment of counsel: collect demographic and other identifying data and analyze it in terms of type of counsel (public defender, private, etc.) and term of appointment for counsel (if available)",
  dataPoint "3.cjcc.data.pretrial" [7, 8] "at pretrial release: collect demographic and other identifying data and analyze it in terms of risk assessment recommendation, the factors used to calculate it (risk assessment date and time; current violent offense indicator; current violent offense and 20 years old or younger indicator; pending charge at time of offense indicator; prior misdemeanor, prior felony conviction and prior violent conviction indicators; prior failure to appear in the past two years and older than two years indicators; prior sentence to incarceration indicator; new violent criminal activity, new criminal activity and failure to appear total scores and scales), case status, name of the judicial officer reviewing the case, whether the District Attorney's Office filed a high bond request, whether the case was flagged for early presentment, and date of pretrial release (if applicable)",
  dataPoint "3.cjcc.data.processing" [9, 10] "at case processing: collect demographic and other identifying data and analyze it in terms of the defendant's case timeline (e.g. time from arrest to last case setting), name of the reviewing judicial officer, the judicial decision on pretrial release or detention (early presentment decision, conditions of pretrial release, final bond amount, PC 15.17 hearing indicator, PC 15.17 bond type, amount and conditions, each if applicable), form of bond payment (if applicable) and number of case settings",
  dataPoint "3.cjcc.data.disposition" [11, 12] "at disposition/sentencing: collect demographic and other identifying data and analyze it in terms of the name of the judicial officer deciding the case, the risk assessment indicators collected and analyzed pretrial (new violent criminal activity, new criminal activity and failure to appear total scores and scales, case status, DA high bond request indicator, early presentment indicator), the defendant's final charge, case disposition outcome (e.g. 12.44 indicator), length of sentence and probation requirements (if applicable)",
  dataPoint "3.cjcc.data.postconviction" [13] "at post-conviction process/supervision: collect demographic and other identifying data and analyze it in terms of date of release and any post-conviction violation indicator"]

def cjccAsides : List Aside := [
  { src := s3 "Modification_Of_Bylaws" [3, 4], kind := .caption, gloss := "Revision History: Date / Summary of Changes" },
  { src := s3 "Modification_Of_Bylaws" (lns 5 22), kind := .history,
    gloss := "revisions of 10/14/2009, 2/11/2014, 4/12/2016, 07/20/2016, 05/10/2017, 3/26/2019 and 4/9/2019" },
  { src := s3 appendix [14, 15], kind := .history, gloss := "Council created July 14, 2009; bylaws adopted March 26, 2019, amended April 9, 2019" }]

def cjccSameAs : List SameAs := [
  { src := s3 "Committee_Officers_Powers_And_Duties" [2], canon := s3 "Committee_Chair's_Powers_And_Duties" [4], cluster := "D079" }]

/-! ## Harris County Essential Workers Board -/

def ewb : Party := .body "Harris County Essential Workers Board (HCEWB)"
def ewbMember : Party := .member ewb
def deeo : Party := .dept "Department of Economic Equity and Opportunity (DEEO)"
def hcbco : Party := .dept "Harris County Boards and Commissions Office (HCBCO)"
def ewbChair : Party := .official "Chair of the HCEWB"
def ewbVice : Party := .official "Vice Chair of the HCEWB"
def ewbSecretary : Party := .official "Secretary of the HCEWB"
def ewPre : String := "HARRIS_COUNTY_ESSENTIAL_WORKERS_BOARD_BYLAWS"
def ew1 : String := "ARTICLE_I_NAME_AND_MAILING_ADDRESS"
def ew2 : String := "ARTICLE_II_DEFINITIONS"
def ew3 : String := "ARTICLE_III_PURPOSE,_OBJECTIVES,_AND_RESPONSIBILITIES"
def ew4 : String := "*ARTICLE_IV_MEMBERSHIP"
def ew7 : String := "ARTICLE_VII_MEETINGS"
def ew8 : String := "ARTICLE_VIII_OFFICERS"
def ew9 : String := "ARTICLE_IX_COUNTY_ATTORNEY"
def ew10 : String := "ARTICLE_X_AMENDMENTS_TO_BYLAWS"

/-- The bylaws' unnumbered "Sections", resolved by counting paragraphs. -/
def sec9 : Ref := .county 3 ew3 [1, 2, 3, 4]
def sec10 : Ref := .county 3 ew3 (lns 5 9)
def sec15to22 : Ref := .county 3 ew4 ([4, 5, 6] ++ lns 8 23)
def sec17 : Ref := .county 3 ew4 [6]
def sec18to22 : Ref := .county 3 ew4 (lns 8 23)
def sec24and25 : Ref := .county 3 ew4 ([23, 25] ++ lns 26 29)
def sec25 : Ref := .county 3 ew4 (lns 27 29)
def sectionsInferred : Issue :=
  .ambiguous "the printed bylaws do not number their Sections; the cite is resolved by counting the bylaws' paragraphs in order (Art. II definitions 3-8, purpose 9, objectives 10, responsibilities 11-13, Art. IV 14-25), which lands the cites to Sections 9, 10, 15-22, 17, 18-22 and 25 on the matching clauses; \"Section 24\" lands on the full-time-employee clause (Art. IV line 23), not on the staggered terms, so the cite to Sections 24 and 25 is only approximately resolved"

def uniformPolicy : Ref :=
  .ext "Harris County's Uniform Policies and Procedures for Associated Appointment Processes and Oversight of County Boards and Commissions (HCBCO Policy), Order of 4-27-2021"

def ewbNorms : List Norm := [
  { id := "3.ewb.established", src := s3 ewPre [1], kind := .establishment, who := ewb,
    act := "as of November 30, 2021, the Harris County Essential Workers Board (HCEWB) is established, with the Bylaws that follow",
    timing := [.on (date 2021 11 30)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.establishedOn] },
  { id := "3.ewb.I.name", src := s3 ew1 [1], kind := .record, who := ewb,
    act := "the name of this organization is the Harris County Essential Workers Board",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.name] },
  { id := "3.ewb.I.address", src := s3 ew1 [2], kind := .record, who := ewb,
    act := "the mailing address of the HCEWB is: ATTN: Harris County Essential Workers Board, Harris County Department of Economic Equity and Opportunity, 1301 Franklin St., First Floor, Houston, Texas, 77002",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.mailingAddress] },
  { id := "3.ewb.II.scope", src := s3 ew2 [1], kind := .construction, who := ewb,
    act := "the terms of Article II are defined as stated for purposes of the Harris County Essential Workers Board Bylaws (\"Bylaws\")" },
  { id := "3.ewb.II.industries", src := s3 ew2 [2], kind := .definition, term := "Essential Industries",
    act := "the industries listed in the Cybersecurity and Infrastructure Security Agency (CISA)'s \"Advisory Memorandum on Ensuring Essential Critical Infrastructure Workers' Ability to Work During the COVID-19 Response\" issued on August 10, 2021",
    refs := [.ext "CISA, Advisory Memorandum on Ensuring Essential Critical Infrastructure Workers' Ability to Work During the COVID-19 Response (August 10, 2021)"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.CisaList] },
  { id := "3.ewb.II.workers", src := s3 ew2 [4], kind := .definition, term := "Essential Workers",
    act := "categories of workers that Harris County residents depend on for their survival and well-being, defined by the CISA as \"workers who conduct a range of operations and services that are typically essential to continued critical infrastructure viability\" and \"workers who support crucial supply chains and enable functions for critical infrastructure\"; includes, but is not limited to, healthcare, home care, childcare and education, domestic, grocery and drug store, production and food processing, farm, warehouse, food service, hospitality and service, public and private transportation, janitorial and environmental services, construction and retail workers, delivery drivers, and federal, state and municipal employees",
    refs := [.ext "CISA, Advisory Memorandum on Ensuring Essential Critical Infrastructure Workers' Ability to Work During the COVID-19 Response (August 10, 2021)"] },
  { id := "3.ewb.II.language", src := s3 ew2 [8], kind := .definition, term := "Language Access",
    act := "accessible methods of communication for all, including ensuring that all methods of communication are accessible regardless of language, race, ethnicity, socioeconomic status, literacy and disability" },
  { id := "3.ewb.II.lowIncome", src := s3 ew2 [9], kind := .definition, term := "Low-income Workers",
    act := "workers earning at or below 80% of the area median income for Harris County, as set by the United States Department of Housing and Urban Development",
    vals := [⟨"earnings as a share of the HUD area median income for Harris County", .le (qty 80 .percent)⟩],
    refs := [.ext "area median income for Harris County set by the United States Department of Housing and Urban Development"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.lowIncome] },
  { id := "3.ewb.II.emergency", src := s3 ew2 [10], kind := .definition, term := "Public Health Emergencies",
    act := "situations that elevate the health and safety risks faced by Essential Workers, identified by situations in which the Harris County Judge declares a local disaster, the Texas Governor declares a state of disaster, or the United States Secretary of Health and Human Services declares a public health emergency; includes, but is not limited to, extreme weather events, natural or manmade disasters, widespread outbreak of infectious disease, and public health emergencies",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.Declaration, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.isPublicHealthEmergency] },
  { id := "3.ewb.II.rights", src := s3 ew2 [11], kind := .definition, term := "Workers' Rights",
    act := "protections on the job, including fair wages and benefits and occupational safety and health for all Essential Workers" },
  -- Article III
  { id := "3.ewb.III.purpose", src := s3 ew3 [1, 2, 3, 4], kind := .purpose, who := ewb,
    act := "to provide feedback and recommendations to the DEEO and other relevant Harris County Departments and, where appropriate, serve in an advisory capacity to Commissioners Court on County programs and policies that recognize and support Essential Workers, including to encourage and support programs and policies that: protect communities, workers and businesses during public health emergencies and other occupational safety and health hazards; support equitable, cooperative, multi-benefit and worker-led solutions to achieving protections on the job, including fair wages and benefits and occupational safety and health for all Essential Workers; and take into account the needs and priorities of Harris County residents and promote safe and healthy workplaces",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.advises] },
  { id := "3.ewb.III.planning", src := s3 ew3 [5, 6], kind := .obligation, who := ewb, whom := some deeo,
    act := "work with the DEEO to provide ongoing evaluation, feedback and worker expertise on Harris County's overall approach to protecting Essential Workers' Rights (Overall Approach and Planning)" },
  { id := "3.ewb.III.programs", src := s3 ew3 [5, 7], kind := .obligation, who := ewb, whom := some deeo,
    act := "work with the DEEO to encourage transparency, evaluate and provide feedback on existing and future development and implementation of programs and policies that address Essential Workers' Rights, to help ensure they meet the purposes stated in Section 9; programs and policies include, but are not limited to, purchasing and contracting policies, workforce development programs, tax abatement and incentive policies, community benefits agreements, distribution of federal COVID-19 relief and recovery funds, disaster preparedness and recovery programs, OSHA trainings, independent monitoring of local, state and federal public health and labor laws, and inclusive economic development planning",
    refs := [sec9], issues := [sectionsInferred] },
  { id := "3.ewb.III.insights", src := s3 ew3 [5, 8], kind := .obligation, who := ewb, whom := some deeo,
    act := "share information, insights and lived experiences of essential work to assist Harris County in generating reports based on mixed-method, participatory action research to (i) identify areas of concern and (ii) advise and develop recommendations to maximize Essential Workers' Rights" },
  { id := "3.ewb.III.forum", src := s3 ew3 [5, 9], kind := .obligation, who := ewb,
    act := "serve as a public forum for the discussion and exploration of Essential Workers' Rights and community engagement efforts (Civic Engagement)" },
  { id := "3.ewb.III.goals", src := s3 ew3 [10, 11], kind := .obligation, who := ewb,
    act := "develop short- and long-term goals to achieve the HCEWB's purpose and objectives" },
  { id := "3.ewb.III.report", src := s3 ew3 [10, 12, 13, 14], kind := .obligation, who := ewb, whom := some .commissionersCourt,
    act := "prepare and submit an annual report to Commissioners Court that summarizes the goals, purpose and objectives of the HCEWB and any findings and recommendations related to them",
    timing := [.every (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.AnnualReport, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.reportComplies] },
  { id := "3.ewb.III.rules", src := s3 ew3 [10, 15], kind := .power, who := ewb,
    act := "establish other rules and procedures, consistent with the Bylaws, as necessary, to carry out the purpose and objectives of the HCEWB" },
  { id := "3.ewb.III.policy", src := s3 ew3 [16], kind := .purpose, who := .county,
    act := "Harris County is committed to a strong economic climate and has policies to that effect, but this specific Board is dedicated to Essential Workers" },
  { id := "3.ewb.III.notIndustry", src := s3 ew3 [16], kind := .recommendation, who := ewb,
    act := "not be used to promote industry or employer interests that are inconsistent with the rights of Essential Workers and the purposes and objectives provided in Sections 9 and 10",
    refs := [sec9, sec10],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.permittedUse],
    issues := [sectionsInferred] },
  { id := "3.ewb.III.consult", src := s3 ew3 [17], kind := .recommendation, who := ewb,
    act := "inform and obtain feedback from a diversity of residents and communities working in or impacted by Essential Industries across Harris County, and consult respected technical, scientific and advocacy experts (including occupational health and safety specialists, economists, legal experts and advocates) as part of its process for advising on Essential Workers' Rights" },
  -- Article IV
  { id := "3.ewb.IV.administer", src := s3 ew4 [2], kind := .obligation, who := hcbco,
    act := "administer the membership application and selection process for the HCEWB, in accordance with the HCBCO Policy and as described under Sections 15-22",
    refs := [uniformPolicy, .county 3 "Sec_1_Purpose_And_Scope", sec15to22],
    issues := [sectionsInferred] },
  { id := "3.ewb.IV.appoint", src := s3 ew4 [4], kind := .obligation, who := .eachOf [.countyJudge, .commissioner], whom := some hcbco,
    act := "coordinate with the HCBCO to appoint one member each to the HCEWB in accordance with the criteria in Sections 18-22",
    vals := [⟨"members appointed by each", .eq (qty 1 .count)⟩],
    refs := [sec18to22], issues := [sectionsInferred],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.body] },
  { id := "3.ewb.IV.selection", src := s3 ew4 [5], kind := .procedure, who := .body "HCEWB Selection Committee",
    whom := some .commissionersCourt,
    act := "the five members appointed by Commissioners Court serve as the HCEWB Selection Committee and make recommendations, by majority vote, to the HCBCO and Commissioners Court for the remaining eight members, in accordance with the criteria in Sections 18-22",
    vals := [⟨"Selection Committee members", .eq (qty 5 .count)⟩, ⟨"members recommended", .eq (qty 8 .count)⟩],
    refs := [sec18to22],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.selectionCommitteeSize, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.recommends,
              ``TxLaw.Harris.Rules.BoardsEssentialWorkers.selection_committee_individually_appointed],
    issues := [sectionsInferred,
               .ambiguous "the five are said to be \"appointed by Commissioners Court\" but line 4 has the County Judge and each Commissioner appoint one each"] },
  { id := "3.ewb.IV.vacancies", src := s3 ew4 [6], kind := .obligation, who := hcbco,
    act := "fill vacancies in accordance with Harris County's Uniform Policies and Procedures for Associated Appointment Processes and Oversight of County Boards and Commissions",
    refs := [uniformPolicy, .county 3 "Sec_11_Mid-Term_Appointments" [1]] },
  { id := "3.ewb.IV.size", src := s3 ew4 [8], kind := .composition, who := ewb,
    act := "the HCEWB consists of thirteen members who serve in an advisory capacity to the DEEO, other relevant Harris County Departments and, where appropriate, Commissioners Court",
    vals := [⟨"members", .eq (qty 13 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.members, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.seats_total] },
  { id := "3.ewb.IV.qualities", src := s3 ew4 [8], kind := .eligibility, who := ewbMember,
    act := "members represent the geographic, gender, age, racial and ethnic diversity of Essential Workers in Harris County; are residents of Harris County; have a demonstrated interest in and commitment to serving the community; and are able to contribute meaningful time and effort to achieving the purpose and objectives of the HCEWB",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.Member, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.eligible] },
  { id := "3.ewb.IV.preferred", src := s3 ew4 [8, 9, 10], kind := .eligibility, who := ewbMember,
    act := "where possible, members meet one or more of the qualifications",
    cond := [.any [.fact "a demonstrated knowledge of or interest in advocating for protections on the job, including fair wages and benefits and workplace occupational safety and health for Essential Workers",
                   .fact "a demonstrated knowledge of or interest in equitable and inclusive approaches to economic development and the socioeconomic, demographic and environmental factors that affect the quality of life outcomes of Essential Workers"]],
    except := [.fact "meeting a qualification is not possible"] },
  { id := "3.ewb.IV.lowIncome", src := s3 ew4 [11], kind := .eligibility, who := ewbMember,
    act := "all HCEWB members must be low-income Essential Workers in Harris County, or have previous experience as a low-income Essential Worker",
    cond := [.any [.fact "is a low-income Essential Worker in Harris County",
                   .cmp "previous experience as a low-income Essential Worker" (.ge (qty 12 .month))]],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.eligible, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.eligibility_by_experience] },
  { id := "3.ewb.IV.industries", src := s3 ew4 (lns 12 21), kind := .composition, who := ewb,
    act := "the HCEWB includes at least one member from each of the affected Essential Industries: Airport or Transportation; Construction; Domestic Work or Home Care; Education or Childcare; Grocery, Convenience, or Drug Store; Healthcare or Public Health; Janitorial; Food Services, Hospitality, or Leisure Services; Retail",
    vals := [⟨"members from each listed industry", .ge (qty 1 .count)⟩, ⟨"listed industries", .eq (qty 9 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.requiredIndustries, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.industriesCovered,
              ``TxLaw.Harris.Rules.BoardsEssentialWorkers.industries_fit] },
  { id := "3.ewb.IV.inclusive", src := s3 ew4 [22], kind := .composition, who := ewb,
    act := "the HCEWB shall be inclusive of different religions, disabilities, backgrounds and identities",
    issues := [.gap "no measure of inclusiveness is given"] },
  { id := "3.ewb.IV.notEmployees", src := s3 ew4 [23], kind := .recommendation, who := ewbMember,
    act := "not be full time employees of Harris County",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.preferredNotCountyEmployee] },
  { id := "3.ewb.IV.term", src := s3 ew4 [25], kind := .composition, who := ewbMember,
    act := "appointment to the HCEWB is for three-year terms; to provide continuity and stability, the initial terms are staggered as stated in Sections 24 and 25",
    timing := [.lasting (qty 3 .year)],
    refs := [sec24and25], issues := [sectionsInferred],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.termYears, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.stagger_possible] },
  { id := "3.ewb.IV.first5", src := s3 ew4 [26], kind := .composition, who := ewbMember,
    act := "the five members appointed directly by Commissioners Court all serve three-year first terms",
    vals := [⟨"members", .eq (qty 5 .count)⟩],
    timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.firstTermYears] },
  { id := "3.ewb.IV.first6to9", src := s3 ew4 [27, 28], kind := .composition, who := ewbMember,
    act := "of the remaining eight members, positions 6 through 9 serve a two-year first term",
    timing := [.lasting (qty 2 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.firstTermYears, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.initial_expirations] },
  { id := "3.ewb.IV.first10to13", src := s3 ew4 [27, 29], kind := .composition, who := ewbMember,
    act := "of the remaining eight members, positions 10 through 13 serve a one-year first term",
    timing := [.lasting (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.firstTermYears, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.initial_expirations] },
  { id := "3.ewb.IV.holdover", src := s3 ew4 [30], kind := .composition, who := ewbMember,
    act := "if, for any reason, the reappointment of a member whose term is expiring or the appointment of a replacement is delayed, the existing member continues to serve until a reappointment is made",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.servesAfterExpiry] },
  { id := "3.ewb.IV.maxTerms", src := s3 ew4 [31], kind := .composition, who := ewbMember,
    act := "members may serve a maximum of three terms, consecutively or as life-terms; the initial one-year and two-year terms in Section 25 each count as a full term",
    vals := [⟨"terms", .le (qty 3 .count)⟩],
    refs := [sec25],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.maxTerms, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.maxServiceYears,
              ``TxLaw.Harris.Rules.BoardsEssentialWorkers.max_service_by_position],
    issues := [sectionsInferred, .ambiguous "\"consecutively or as life-terms\" is unexplained; read as consecutive or not"] },
  { id := "3.ewb.IV.interim", src := s3 ew4 [32], kind := .procedure, who := hcbco,
    act := "in the event a member is no longer able to serve, fill the interim vacancy in accordance with Section 17",
    refs := [sec17, .norm "3.ewb.IV.vacancies"], issues := [sectionsInferred] },
  -- Article VII
  { id := "3.ewb.VII.oma", src := s3 ew7 [2], kind := .scope, who := ewb,
    act := "the HCEWB meetings are not subject to the Open Meetings Act (Op. Tex. Att'y Gen. No. GA-0504 (2007))",
    refs := [.stateCh .GV "551", .ext "Op. Tex. Att'y Gen. No. GA-0504 (2007)"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.subjectToOpenMeetingsAct] },
  { id := "3.ewb.VII.open", src := s3 ew7 [2], kind := .obligation, who := ewb,
    act := "the meetings, records and activities of the HCEWB shall be open and accessible to the public",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.openToPublic] },
  { id := "3.ewb.VII.language", src := s3 ew7 [3], kind := .obligation, who := ewb,
    act := "incorporate language access into its meeting practices to ensure full participation of all HCEWB members and any additional participants or speakers" },
  { id := "3.ewb.VII.virtual", src := s3 ew7 [4], kind := .permission, who := ewb,
    act := "hold meetings virtually" },
  { id := "3.ewb.VII.inPerson", src := s3 ew7 [4], kind := .obligation, who := ewb,
    act := "hold any in-person meetings in locations that are convenient and accessible to the community and to persons with disabilities" },
  { id := "3.ewb.VII.frequency", src := s3 ew7 [5], kind := .obligation, who := ewb,
    act := "hold meetings at least once every other month, for a total of at least six meetings per year, and more frequently if circumstances dictate",
    vals := [⟨"meetings per year", .ge (qty 6 .count)⟩],
    timing := [.every (qty 2 .month)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.meetingScheduleOk] },
  { id := "3.ewb.VII.notice", src := s3 ew7 [5, 6], kind := .obligation, who := ewb,
    act := "give written notice of the date, time, location and subject of each of its meetings in accordance with Tex. Gov't Code Ann. § 551.041",
    refs := [.state .GV "551.041"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.Notice, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.noticeOk],
    issues := [.differs (.county 3 ach4 [2]) "D083" "binds the HCEWB rather than the Commission and says \"time, location\" for \"hour, place\"",
               .ambiguous "line 2 says the HCEWB is not subject to the Open Meetings Act, yet notice follows its § 551.041"] },
  { id := "3.ewb.VII.changes", src := s3 ew7 [5, 7], kind := .obligation, who := ewb,
    act := "post changes to the regularly scheduled meetings online on a website developed specifically for the HCEWB with support from the Harris County Universal Services Department" },
  { id := "3.ewb.VII.comment", src := s3 ew7 [5, 8], kind := .obligation, who := ewb,
    act := "provide a set amount of time during each meeting for public comment, as determined by the Chair and Co-Chair",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.no_co_chair],
    issues := [.dangling "Art. VIII creates a Chair, Vice-Chair and Secretary, but no Co-Chair"] },
  { id := "3.ewb.VII.attendance", src := s3 ew7 [9], kind := .obligation, who := ewbSecretary,
    act := "maintain attendance records documenting member absences",
    refs := [.county 3 ew8] },
  { id := "3.ewb.VII.absence", src := s3 ew7 [9], kind := .deadline, who := ewbMember, whom := some ewbSecretary,
    act := "provide notification to the Secretary if unable to attend a scheduled meeting",
    timing := [.before (qty 2 .day) "the meeting"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.absenceNoticeDays, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.absenceNoticeOk] },
  { id := "3.ewb.VII.quorum", src := s3 ew7 [10], kind := .composition, who := ewb,
    act := "a quorum is required to conduct business and make decisions at meetings, defined as representation from at least 50 percent plus one (seven members)",
    vals := [⟨"members represented", .ge (.sum [.pctOf ⟨50, 0⟩ (.var "HCEWB members"), qty 1 .count])⟩,
             ⟨"quorum as stated in parentheses (members)", .eq (qty 7 .count)⟩],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.quorum, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.stated_quorum_is_majority,
              ``TxLaw.Harris.Rules.BoardsEssentialWorkers.literal_quorum_is_eight],
    issues := [.ambiguous "50 percent of 13 plus one is 7.5, so read literally the quorum is eight; the text states seven"] },
  { id := "3.ewb.VII.testimony", src := s3 ew7 [10], kind := .exemption, who := ewb,
    act := "a quorum is not necessary for collecting testimony or public input from workers and the community",
    refs := [.norm "3.ewb.VII.quorum"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.mayAct, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.testimony_without_quorum] },
  { id := "3.ewb.VII.chairAgenda", src := s3 ew7 [12], kind := .obligation, who := ewbChair,
    act := "conduct meetings and populate and distribute agendas with the support of the Vice Chair, Secretary and the DEEO" },
  { id := "3.ewb.VII.submit", src := s3 ew7 [12], kind := .permission, who := .eachOf [ewbMember, .role "DEEO personnel"],
    act := "submit items for discussion for inclusion on the agenda" },
  { id := "3.ewb.VII.distribute", src := s3 ew7 [13], kind := .deadline, who := deeo, whom := some ewbMember,
    act := "distribute agenda items, with a copy to the Harris County Attorney",
    timing := [.before (qty 7 .day) "the HCEWB meeting"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.agendaLeadDays, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.agendaTimely] },
  { id := "3.ewb.VII.request", src := s3 ew7 [14], kind := .permission, who := ewb, whom := some (.dept "relevant County Departments"),
    act := "request public information (data, reports, policy memos and other documents intended to facilitate the HCEWB's ability to prepare reports and provide meaningful feedback and input on the County's efforts to improve Essential Workers' Rights) from relevant Departments",
    hence := ["3.ewb.VII.coordinate"] },
  { id := "3.ewb.VII.coordinate", src := s3 ew7 [14], kind := .obligation, who := deeo,
    act := "coordinate the HCEWB's requests for public information" },
  { id := "3.ewb.VII.notFurnish", src := s3 ew7 [15], kind := .exemption, who := .dept "relevant County Departments",
    act := "need not furnish or provide to HCEWB members informational materials that are not discoverable by the general public under state and federal law, or that would otherwise violate it",
    refs := [.norm "3.ewb.VII.request"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.mustFurnish],
    gloss := "printed as footnote 6" },
  { id := "3.ewb.VII.redact", src := s3 ew7 [15], kind := .permission, who := .dept "relevant County Departments",
    act := "redact personal identifying information, as necessary, to protect individuals' privacy and ensure compliance with state and federal law" },
  { id := "3.ewb.VII.backup", src := s3 ew7 [16], kind := .obligation, who := deeo,
    act := "include informational materials, as available or requested, as backup to any agenda items regarding Essential Workers' Rights issues, to allow the HCEWB to evaluate and provide feedback and recommendations to Harris County" },
  { id := "3.ewb.VII.representative", src := s3 ew7 [17], kind := .permission, who := ewb, whom := some (.dept "relevant County Departments"),
    act := "request that a representative from relevant County Departments involved with an agenda item for an upcoming HCEWB meeting attend and be prepared to discuss it" },
  { id := "3.ewb.VII.offAgenda", src := s3 ew7 [18], kind := .permission, who := ewb,
    act := "discuss items that do not make it onto the HCEWB agenda" },
  { id := "3.ewb.VII.advance", src := s3 ew7 [18], kind := .recommendation, who := ewb,
    act := "whenever possible, provide the public with advance notice of discussion items by including them on the agenda" },
  { id := "3.ewb.VII.consensus", src := s3 ew7 [20], kind := .procedure, who := ewb,
    act := "for purposes of providing input or otherwise transmitting information to Commissioners Court, work by consensus, a method of making decisions through which a group strives to reach substantial, though not necessarily unanimous, agreement on matters of overall direction and policy",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.Outcome, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.decide] },
  { id := "3.ewb.VII.majority", src := s3 ew7 [21], kind := .procedure, who := ewb,
    act := "allow a majority vote to provide the basis for a decision",
    cond := [.fact "following a reasonable amount of time for discussion, the Chair determines that consensus is not possible"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.decide, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.vote_needs_chair_finding] },
  { id := "3.ewb.VII.recordVote", src := s3 ew7 [21], kind := .obligation, who := ewb,
    act := "when a vote is taken, record each member's vote in writing, even when votes are made by verbal assent" },
  { id := "3.ewb.VII.minority", src := s3 ew7 [21], kind := .obligation, who := ewb,
    act := "in the case of a majority vote, provide an opportunity for minority reports to be submitted and included in meeting notes" },
  { id := "3.ewb.VII.ownRules", src := s3 ew7 [22], kind := .power, who := ewb,
    act := "establish its own rules and operating procedures consistent with the Bylaws, as appropriate" },
  { id := "3.ewb.VII.committees", src := s3 ew7 [24], kind := .power, who := ewb,
    act := "create ad hoc or standing committees or working groups as it deems appropriate for the furtherance of its purpose and objectives (e.g., a technical advisory committee)" },
  { id := "3.ewb.VII.committeeMembers", src := s3 ew7 [25], kind := .composition, who := .body "HCEWB committees and working groups",
    act := "committees or working groups may consist of HCEWB members and/or nonmembers to assist the HCEWB in its work" },
  { id := "3.ewb.VII.committeeConduct", src := s3 ew7 [26], kind := .obligation, who := .body "HCEWB committees and working groups",
    act := "follow, in the conduct of business (including voting and documentation of decisions), the same procedures that apply to the HCEWB as a whole" },
  { id := "3.ewb.VII.committeeChair", src := s3 ew7 [27], kind := .obligation, who := .member (.body "HCEWB committees and working groups"),
    act := "assign a Chairperson or Co-chairpersons, who are responsible for scheduling and facilitating meetings, creating agendas and taking minutes, with support from the DEEO as needed" },
  { id := "3.ewb.VII.committeeFinal", src := s3 ew7 [28], kind := .obligation, who := .body "HCEWB committees and working groups", whom := some ewb,
    act := "bring final decisions and recommendations that have implications for the work of County Departments and Offices to the full HCEWB for approval",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.committeeDecisionFinal] },
  -- Article VIII
  { id := "3.ewb.VIII.elect", src := s3 ew8 [1], kind := .procedure, who := ewb,
    act := "elect the Chair, the Vice-Chair and the Secretary from among its thirteen members at the first meeting of each year, for a one-year term",
    vals := [⟨"members", .eq (qty 13 .count)⟩],
    timing := [.every (qty 1 .year), .lasting (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.officers, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.officerTermYears] },
  { id := "3.ewb.VIII.executive", src := s3 ew8 [1], kind := .composition, who := .body "HCEWB Executive Committee",
    act := "the elected officers constitute the Executive Committee",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.executiveCommittee] },
  { id := "3.ewb.VIII.executiveMeet", src := s3 ew8 [2], kind := .obligation, who := .body "HCEWB Executive Committee",
    act := "meet as often as necessary to carry out the duties outlined in Article VIII" },
  { id := "3.ewb.VIII.procedures", src := s3 ew8 [3], kind := .obligation, who := .allOf [ewbChair, ewbSecretary],
    act := "ensure that operating procedures are followed at each meeting" },
  { id := "3.ewb.VIII.preside", src := s3 ew8 [3], kind := .composition, who := ewbChair,
    act := "the Chair is the principal officer of the HCEWB and presides at all meetings with support, as needed, from the DEEO; in the absence of the Chair, the Vice-Chair presides",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.presiding] },
  { id := "3.ewb.VIII.proTem", src := s3 ew8 [4], kind := .power, who := ewb,
    act := "appoint a Chair pro tempore by consensus or, if consensus cannot be achieved, by a majority vote",
    cond := [.fact "the Chair and the Vice-Chair are both absent or unable to perform their duties"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.presiding] },
  { id := "3.ewb.VIII.chair", src := s3 ew8 [5, 6, 7], kind := .obligation, who := ewbChair,
    act := "oversee the activities of any working groups or committees established by the HCEWB; present the input of the HCEWB to Commissioners Court" },
  { id := "3.ewb.VIII.vice", src := s3 ew8 [8, 9], kind := .obligation, who := ewbVice,
    act := "support the Chair as needed and requested, including in carrying out the duties outlined in Article VIII" },
  { id := "3.ewb.VIII.minutes", src := s3 ew8 [10, 11], kind := .obligation, who := ewbSecretary,
    act := "maintain written minutes that record all actions taken by the HCEWB and the reasons for taking them, and present the minutes from the previous meeting to the HCEWB for approval by majority vote at the beginning of each meeting",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.minutesApproved] },
  { id := "3.ewb.VIII.roll", src := s3 ew8 [10, 12], kind := .obligation, who := ewbSecretary,
    act := "call roll at HCEWB meetings and keep track of attendance" },
  { id := "3.ewb.VIII.excuse", src := s3 ew8 [12], kind := .power, who := ewbSecretary, whom := some ewbMember,
    act := "excuse absences of members in case of emergencies" },
  { id := "3.ewb.VIII.removal", src := s3 ew8 [12], kind := .power, who := ewbSecretary, whom := some hcbco,
    act := "make recommendations to the HCBCO for removal of a member",
    cond := [.fact "the member has missed a majority of HCEWB meetings in the previous year for non-emergency reasons"],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.removalRecommendable, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.policy_stricter_than_bylaws],
    issues := [.conflict (.county 3 "Sec_14_Meeting_Attendance" [2]) "the uniform policy lets a member forfeit below 75% attendance in a 12-month period; the bylaws reach only a member who missed a majority of meetings"] },
  { id := "3.ewb.VIII.inventory", src := s3 ew8 [10, 13], kind := .obligation, who := ewbSecretary,
    act := "maintain an inventory of all committees and working groups, all standing and special rules, and copies of the Bylaws" },
  { id := "3.ewb.VIII.resign", src := s3 ew8 [14], kind := .permission, who := .anyOf [ewbChair, ewbVice, ewbSecretary],
    whom := some (.anyOf [ewbChair, ewbSecretary]),
    act := "resign at any time by giving written notice to the Chair or the Secretary",
    hence := ["3.ewb.VIII.vacancy"] },
  { id := "3.ewb.VIII.vacancy", src := s3 ew8 [14], kind := .procedure, who := ewb,
    act := "fill an officer vacancy by election of a member of the HCEWB for the unexpired portion of the elected term, at the first regular meeting after the vacancy occurs",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.vacancyElectionMeeting] },
  -- Article IX
  { id := "3.ewb.IX.attorney", src := s3 ew9 [1], kind := .composition, who := .dept "Harris County Attorney's Office (CAO)", whom := some ewb,
    act := "the Harris County Attorney's Office is the attorney for the HCEWB" },
  { id := "3.ewb.IX.attend", src := s3 ew9 [1], kind := .permission, who := .anyOf [ewb, deeo], whom := some (.anyOf [.countyAttorney, .agentOf .countyAttorney]),
    act := "request, if necessary, that the Harris County Attorney or a designee be present at any regularly scheduled HCEWB meeting",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.countyAttorneyAttends] },
  -- Article X
  { id := "3.ewb.X.amend", src := s3 ew10 [1], kind := .procedure, who := ewb, whom := some .commissionersCourt,
    act := "request amendments to the HCEWB Bylaws by a majority vote of the HCEWB members, to be ratified by a majority vote of Commissioners Court",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.amendmentAdopted, ``TxLaw.Harris.Rules.BoardsEssentialWorkers.amendment_thresholds] },
  { id := "3.ewb.X.review", src := s3 ew10 [1], kind := .obligation, who := .dept "Harris County Attorney's Office (CAO)",
    act := "review any amendments to these Bylaws",
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.amendmentAdopted] },
  { id := "3.ewb.X.fiveYear", src := s3 ew10 [2], kind := .obligation, who := deeo, whom := some .commissionersCourt,
    act := "review the HCEWB Bylaws, with public comment, to make recommendations to Commissioners Court on improving the HCEWB and/or amending its Bylaws",
    timing := [.every (qty 5 .year)],
    model := [``TxLaw.Harris.Rules.BoardsEssentialWorkers.reviewIntervalYears] }]

def ewbAsides : List Aside := [
  { src := s3 ew2 [3], kind := .editorNote, gloss := "footnote 1: citation of the CISA memorandum and of the Harris County Stay Home, Work Safe Order of 24 Mar. 2020",
    refs := [.ext "CISA, Advisory Memorandum (10 Aug. 2021)", .ext "Harris County Stay Home, Work Safe Order, 24 Mar. 2020"] },
  { src := s3 ew2 [5], kind := .editorNote, gloss := "footnote 2: citation of the CISA memorandum",
    refs := [.ext "CISA, Advisory Memorandum (10 Aug. 2021)"] },
  { src := s3 ew2 [6], kind := .editorNote, gloss := "footnote 3: Texas Workforce Commission, Domestic Employment",
    refs := [.ext "Texas Workforce Commission, Domestic Employment (29 Nov. 2016)"] },
  { src := s3 ew2 [7], kind := .editorNote, gloss := "footnote 4: citation of the CISA memorandum and the Stay Home, Work Safe Order",
    refs := [.ext "CISA, Advisory Memorandum (10 Aug. 2021)", .ext "Harris County Stay Home, Work Safe Order, 24 Mar. 2020"] },
  { src := s3 ew4 [1, 7, 24], kind := .caption, gloss := "Appointment and Selection Process; Composition and Qualifications; Membership Terms" },
  { src := s3 ew4 [3], kind := .editorNote, gloss := "footnote 5: citation of the Uniform Policies (Order of 27 Apr. 2021)",
    refs := [uniformPolicy] },
  { src := s3 ew7 [1, 11, 19, 23], kind := .caption, gloss := "Meeting Protocols; Meeting Agendas; Deliberation Processes; Committees and Working Groups" },
  { src := s3 ew10 [3, 5], kind := .history },
  { src := s3 ew10 [4], kind := .editorNote, gloss := "State Law Reference: (empty)" }]

/-! ## The shard -/

def norms : List Norm := heritage ++ cjccNorms ++ ewbNorms
def sameAs : List SameAs := cjccSameAs
def asides : List Aside := heritageAsides ++ cjccAsides ++ ewbAsides

def shard : Shard := { id := "S04b", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S04b
