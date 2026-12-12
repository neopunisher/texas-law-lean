# Zody d/b/a New Millennium Construction Group v. Aran & Franklin Engineering, Inc.

Supreme Court of Texas, No. 25-0374, December 4, 2026. Young, J., for the Court;
Bland, J., dissenting. Opinions: `data/raw/scotx/2026-12-04/txt/250374.txt` and
`250374d.txt`.

## Facts

New Millennium, a general contractor on a roofing project in Rockport, brought
third-party claims against Aran & Franklin, a professional engineering firm that
was the project's appointed qualified windstorm inspector (AQI). After an
earlier dismissal without prejudice, New Millennium filed a second third-party
petition with a certificate of merit by Jason P. Haisler, a Texas professional
engineer since 2008 with windstorm and roofing experience, not an AQI. An
earlier affidavit by Rolando Rubiano, engineer and AQI, was already on file. The
trial court denied dismissal; the court of appeals reversed. After argument the
parties said they had settled the issues on appeal, but not the case, and asked
the Court to dismiss the appeal and leave the court of appeals' judgment.

## What was decided

The appeal is not moot, and the joint motion is denied. Haisler's certificate
complies: the affiant needs the license that brings the defendant within Chapter
150 and must practise in that discipline; an AQI appointment is neither.
Rubiano's affidavit was not decided. Reversed and remanded. The dissent says the
Court answers the question correctly but would vacate the court of appeals'
opinion without deciding the merits.

## Formalization notes

* `Rules/CP/CertificateOfMerit` (§§ 150.001, 150.002, with nodes for Occ. Code
  § 1001.003 and Ins. Code § 2210.254), `TxLaw/Precedent/CertificateOfMerit.lean`
  (*Melden*, *Levinson Alcoser*, *Studio E*),
  `TxLaw/Precedent/MootnessSettlement.lean` and
  `TxLaw/CourtRules/SettledAndMootCases.lean` (TRAP 56.2, 56.3).
* Inputs that are findings, not computed: Haisler's competence, his active
  engagement in engineering, and that he testifies from that practice. His
  competence and that his testimony is based on his expertise were undisputed;
  on his active engagement the Court read his attestations.
* Mootness is mostly input: that the claims are not settled and that the court of
  appeals' judgment bars them are entered as facts, and "not moot" and "dismissal
  leaves the parties unable to proceed" follow directly. The test of *Grassroots*
  (whether any effectual relief is possible) is not itself computed.
* Not computed: the Court's **choice** to decide the merits rather than dismiss
  or vacate without explanation. It is discretion; only what the discretion was
  over is computed (jurisdiction, and what each course would leave behind). The
  dissent's disagreement is wholly inside that discretion.
* Dates not in the opinion (commencement, filing of the second petition) are
  placeholders.
* *Grassroots* and *Young*: *Young* is taken from this opinion's statement.

## Things in the opinion that do not quite fit

* It says Chapter 150 answers the question "including by expressly defining
  three specific 'areas of practice'". § 150.001 defines only **two**, the
  practice of architecture (2) and of engineering (3). Surveying is named in
  § 150.002(b) but not defined.
* Part IV.B says "subsection (b)(3)" and "(b)(2)". § 150.002(b) has no numbered
  subdivisions; (a)(3) and (a)(2) are meant.
* § 150.002(b)'s last sentence names "architecture, engineering, or surveying"
  and not landscape architecture, though a registered landscape architect may
  be an affiant under (a). The opinion's account (the affiant practises in "the
  statutorily identified practice associated with the license") has no third
  item for a landscape architect. Recorded as an open question in the block.
* It quotes *Melden & Hunt*, 520 S.W.3d at 890, against expert-testimony
  scrutiny. In *Melden* those words report what the courts of appeals "have
  generally rejected"; the opinion there does not in so many words adopt it,
  though it goes on to accept the affidavit.
* The dissent states its remedy three ways: vacate the opinion and remand;
  vacate the opinion and judgment; dismiss the petition and vacate the opinion.
  Its footnote 9 cites "Carlson, 712 S.W.3d at 75" without a full citation.
