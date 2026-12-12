# Plyler v. Doe

- Court: Supreme Court of the United States (appeals from the Fifth Circuit)
- Citation: 457 U.S. 202 (1982); Nos. 80-1538, 80-1934
- Date: 15 June 1982
- Text read: https://www.law.cornell.edu/supremecourt/text/457/202
- Why it is contested: it decides whether a State must give free public
  schooling to children who are not lawfully in the country.

## Facts

From the opinion (Brennan, J.) and its footnotes.

- A 1975 amendment to Education Code § 21.031 limited state school funds, and
  the statutory right to attend and be admitted free, to "citizens of the
  United States or legally admitted aliens". Footnote 1 quotes the section.
- The Tyler Independent School District enrolled undocumented children free
  until 1977-78. "In July 1977, it adopted a policy requiring undocumented
  children to pay a "full tuition fee" in order to enroll."
- A class action was filed in September 1977 for school-age children of Mexican
  origin in Smith County who could not establish that they had been legally
  admitted. The State of Texas intervened as a defendant.

## What the court held (results checked)

"If the State is to deny a discrete group of innocent children the free public
education that it offers to other children residing within its borders, that
denial must be justified by a showing that it furthers some substantial state
interest. No such showing was made here." Affirmed, 5 to 4. Footnote 22:
"Apart from the alienage limitation, § 21.031(b) requires a school district to
provide education only to resident children."

- The words withheld funds and did not require free admission. Hold.
- The child must be admitted free, and funds may not be withheld on account of
  status. Hold.
- The district's position is rejected. Agrees.
- Residence may still be required. Holds.

## Formalization notes

- Block: `ED.PublicSchoolAdmission`, new for this case: the text of former
  § 21.031 as quoted in the opinion, today's § 25.001, and an `Invalidation` for
  the alienage limitation.
- Two definitions are kept apart: what the words required (`textMustAdmitOn`)
  and what could be enforced (`mustAdmitOn`).
- `age := 10` stands for a member of the class; one claim runs ages 5 to 20.
- The former text is read only for July 1977 to 15 June 1982, the period the
  opinion shows. Its history before and after is not on hand, including whether
  the words were changed before the 1995 recodification.
- Today's § 25.001 has no condition of citizenship or immigration status
  (`today_ignores_status`).
- Not modelled: the preemption claim, the level of equal-protection scrutiny,
  the Houston consolidated litigation's separate findings.

## Analysis

Every claim agrees with the rules as read. Points about the text:

- Former (a) reached children "under the age of 21 years"; (b) and (c) reached
  those "not over the age of 21 years" / "not over 21". On the block's count of
  ages (whole years completed), a 21-year-old was to be admitted without the
  funding entitlement; "not over 21" could also be read to stop at the
  twenty-first birthday (`CaseLaw.overFive`).
- The statute did not define "legally admitted alien". The district supplied a
  definition that included persons in the process of securing documentation.
- Today's § 21.031 is an unrelated section (the State Board for Educator
  Certification), so the `Invalidation` is filed under "21.031 (former)".
