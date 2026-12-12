# Sample check of `tools/quantities.py`

Rows were drawn at random (`--sample N M --seed S`), each printed with the words
around it, and read against the section text. A quantity row counts as a fault
if its kind, value, unit, comparator, anchor or paragraph is wrong, if the text
states a comparator the row does not have, or if the comparator sits under a
"may not" the row does not note. A definition row counts as a fault if its
term, scope, scope words, paragraph or the extent of the quoted definition is
wrong. The quoted words themselves cannot be wrong: the tool asserts that every
quote is the section text at the recorded offset.

The faults of rounds 1 to 8 were fixed in the parser before the next round was
drawn, so each rate is that of the parser as it stood when the round was drawn.
Round 9 was drawn from the parser as it now stands, and none of its faults was
fixed.

| Round | Quantity rows | Faults | Rate | Definition rows | Faults | Rate |
|---|---|---|---|---|---|---|
| seed 1 | 120 | 7 | 5.8% | 60 | 3 | 5.0% |
| seed 2 | 120 | 4 | 3.3% | 60 | 1 | 1.7% |
| seed 3 | 120 | 5 | 4.2% | 60 | 2 | 3.3% |
| seed 4 | 200 | 8 | 4.0% | 100 | 6 | 6.0% |
| seed 5 | 120 | 8 | 6.7% | 60 | 1 | 1.7% |
| seed 6 | 200 | 15 | 7.5% | 100 | 0 | 0.0% |
| seed 7 | 200 | 4 | 2.0% | 100 | 2 | 2.0% |
| seed 8 | 200 | 7 | 3.5% | 100 | 1 | 1.0% |
| seed 9 (final parser, nothing fixed after) | 200 | 6 | 3.0% | 100 | 0 | 0.0% |
| all | 1,480 | 64 | 4.3% | 740 | 16 | 2.2% |

The rate to quote is the last round, seed 9, drawn from the parser as it
stands and read with nothing fixed afterwards: **6 of 200 quantity rows (3.0%;
95% interval 1.4% to 6.4%) and 0 of 100 definition rows (0%; 0% to 3.7%)**.
Rounds 1 to 8 each measured the parser before that round's repairs. The last
three rounds gave 4, 7 and 6 faults in 200 quantity rows (2.0%, 3.5%, 3.0%),
which do not differ by more than chance allows, and every fault of seeds 7 and
8 was repaired in between. So the rate has stopped falling: each repair mends
one wording, and a new sample meets other wordings as rare as the ones
repaired. The three rounds together, 17 of 600 quantity rows (2.8%; 1.8% to
4.5%) and 3 of 300 definition rows (1.0%; 0.3% to 2.9%), are the steadier
figure, though the first two were read before their faults were repaired. The
verdict on every row of rounds 4 to 9 is in the `verdict` column of the
`sample-quantities-seed*.csv` and `sample-definitions-seed*.csv` files of
those rounds. Rounds 1 to 3 were read the same way; their files are the rows
as drawn, without a verdict column.

## The final parser: seed 9

The six quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| A "not" the row does not note: "if indictment or information be not presented ... on or before the 180th day after"; "does not exceed by more than 20 percent" | 2 | 1.0% |
| A comparator that is not the figure's own: "may not exceed $125 plus: (1) $5 for each unit of capacity" read as `<=` on the $125 alone; "not later than 5 p.m. on the fifth day before" read as `=` from "on" | 2 | 1.0% |
| A comparator in the text that the row lacks: the second figure of "in an amount not less than $1 million or 10 percent of the amount contributed" | 1 | 0.5% |
| Anchor: the first figure of "not earlier than the 10th day or later than the 30th day after the date of the request" has none | 1 | 0.5% |

No row had a wrong value, kind, unit or paragraph. None of the six is a
wording that an earlier round met.

Two rows are borderline and were passed: "before completing 10 years of
cumulative service" is a bound said with a verb and has no comparator, as its
like had in seeds 6 to 8, and "an alcohol concentration of 0.04 or greater" is
recorded as a count with no unit, the parser having no kind for a
concentration. Counting both as faults would give 8 of 200 (4.0%; 2.0% to
7.7%); the same count for seed 8 was 9 of 200.

Of the 200 rows, 146 carry a comparator, two of them from a lead-in line and
three with the negation note. "$70.50 per thousand" and "$10 for each
additional license" are plain dollars, as their like was in earlier rounds.
The paragraph of every sampled row was recomputed by the second walk up the
indentation: 298 of 300 agreed, and the two that differ are history lines at
the foot of two sections of the Constitution, which the parser rightly puts in
no paragraph.

All 100 definition rows were right in term, scope, scope words, paragraph and
extent. One is longer than the column: the definition of "retiree" in
Insurance Code § 1575.004 runs to about 2,900 characters and the column holds
the first 2,000, as it does for 53 definitions. The 100 are 85 "means" or
"mean", 8 "has the meaning", 4 "includes", 2 "have the meanings" and 1 "does
not include".

None of the seed 9 faults is repaired. One slip of the seed 8 repairs was
found after the round was drawn, while the repairs were being counted, and was
mended: five definitions of the compact in Insurance Code § 5002.001, each a
quoted entry set flush left, had moved from "Sec. 1" into the "(c)" above
them. Mending it changed those five rows and nothing else; none is in the
sample, the quantity rows and reports are byte for byte the same, and the same
seed draws the same 300 rows from the final output.

## Seed 8 and its repairs

The seven quantity faults of seed 8:

| What | Rows | Of 200 |
|---|---|---|
| The comparator of a term of "the lesser of:" on a lead-in line: under "is equal to the lesser of:", "$9,500" read as `=`, where the fee is at most the figure | 1 | 0.5% |
| A "not" the row does not note: the lead-in "may not adopt a moratorium under this subchapter:" above "that exceeds an aggregate of 180 days"; "did not bill the ... carrier, as provided by Section 408.027, before the 95th day after" | 2 | 1.0% |
| Paragraph: a quoted form set flush left under "(b) The disclosure statement must read ... the following:" recorded in no paragraph | 1 | 0.5% |
| A comparator in the text that the row lacks | 3 | 1.5% |

No row had a wrong value, kind or unit. The three missing comparators were
"extends beyond 60 days", "in a greater percentage than five percent", and the
second figure of "rejected within (i) one hour after that time, or (ii) one
hour after the opening of the next business day".

Two rows were borderline and were passed, as their like was in seeds 6 and 7:
"beginning 18 months after" is a start said with a verb and has no comparator,
and "If the creation of the district is not confirmed at a confirmation
election held under Section 8126.023 before September 1, 2007" was `<` with no
negation note, where the "before" may be read with "held" or with "not
confirmed". Counting both as faults would give 9 of 200 (4.5%; 2.4% to 8.3%).

Of the 200 rows, 136 carried a comparator, four of them from a lead-in line
and three with the negation note. The paragraph of every sampled row was
recomputed by the second walk up the indentation: 295 of 300 agreed. Of the
five that differ, three are the second walk's own mistake on a line that opens
with two marks ("(l)(1)"), and two are the faults counted (the quoted form
above, and the definition below).

The one definition fault was a paragraph. In Civil Statutes art. 6243n, Sec. 2,
the entry "(2A) "Actuarial accrued liability"" was recorded at "Sec. 2" and
not "Sec. 2 (2A)": a mark of a number and a capital letter was not read. The
other 99 rows were right in term, scope, scope words, paragraph and extent.

All eight were then repaired, and each sampled row was looked up again and is
right; of the other 292 rows of the seed 8 sample only the confirmation
election row changed (it now carries the negation note). The repairs changed
971 of the 88,693 quantity rows and the paragraph of 30 of the 31,923
definitions, and added two rows, for 88,695. By repair:

| Repair | Rows it changed |
|---|---|
| A term of "the lesser of:" or "the greater of:" on a lead-in line is `<=` or `>=` with the note "a term of 'the lesser of': the result is at most this figure" ("is equal to the lesser of: (1) $9,500", "the greater of: (A) $100,000") | 183 rows: 76 had been `=`, 107 had none |
| A term of such a list that goes on, or is itself a choice, has no comparator ("$10 for each unlawful message", "$2,200 a month divided by 20", "$2,000 or 20 percent of the amount of the principal, whichever is less") | 8 rows, all `=` before |
| "beyond" is `>` ("extends beyond 60 days", "may not be extended beyond one year", "beyond December 31, 2030") | 39 rows |
| "in a greater percentage than", "a longer time than", "a longer term than", "longer duration than", "a less area than", "less often than" | 9 rows, and 2 new |
| A comparator before "(i)" bounds the figure after the mark, and is carried to the figure after "or (ii)" ("within (i) one hour after that time, or (ii) one hour after the opening") | 2 rows, both in Business and Commerce Code § 4A.209 |
| A "not" on a lead-in line is noted on the comparators of the list under it ("may not adopt a moratorium ...: (1) that exceeds an aggregate of 180 days"; "may not issue a license to a person who: (1) is younger than 15") | 478 rows |
| A period inside a section number does not end the clause ("is not confirmed at a confirmation election held under Section 8126.023 before September 1, 2007"), nor does a clause between commas that opens "as provided by" | 89 rows, 63 of them that sentence in the Special District Local Laws Code |
| A quoted form set flush left under the subsection that prescribes it is in that subsection (Property Code § 53.255(b)) | 148 rows in 42 sections |
| A mark of a number and a capital letter, "(2A)", "(23A)" | 15 rows and 30 definitions, all in art. 6243n |

The changed rows were read by kind before seed 9 was drawn: every row whose
paragraph changed, by the line of the form that holds it; every row that
gained or lost a comparator other than the terms of "the lesser of" (58 rows,
and the two new ones);
a random 45 of those terms; and two random samples of 50 of the rows that
gained the negation note. That reading found three things the first repairs
got wrong, fixed before the sample: a term that is itself a choice or goes on
with "divided by" was given `>=`; the note was put on lists whose lead-in ends
in its own comparator ("The fee may not exceed: ... (2) $50"), where the
comparator already carries the "not"; and on items that are their own clause
("If ... is not confirmed ...: (1) the district is dissolved on September 1,
2009"). The note from a lead-in follows the same rule as the note within a
line, so it is also on a description under "does not apply to:" ("outdoor
lighting in existence on January 1, 2012"; 15 rows with `=`), where the "not"
does not turn the comparator round. The repairs added seven rows to the
comparator conflicts (below) and changed no other report.

## Seed 7 and its repairs

The four quantity faults of seed 7:

| What | Rows | Of 200 |
|---|---|---|
| Value: "not more than Four Thousand, Two Hundred Dollars ($4,200)" read as $200, the comma splitting the number | 1 | 0.5% |
| A comparator in the text that the row lacks | 3 | 1.5% |

The three missing comparators are "by the end of the seventh day after", "The
minimum passing grade ... is 95 percent", and the second figure of "may not
excuse ... more than two days during the student's junior year and two days
during the student's senior year". The last two say it less directly; without
them the count is 2 of 200 (1.0%; 0.3% to 3.6%).

Seven rows are borderline and were passed, as their like was in seed 6. Two
carry the negation note where no "not" governs the day ("abated without a court
order beginning on the 11th day after"; property "not improved and occupied by
the bank ceases to be a bank facility on the third anniversary"). Five bound
the figure with no comparator recorded ("at least once every five years", "not
to exceed once every five years", "four years have not elapsed since", "before
reaching 18 years of age", "at least until the third anniversary"). Counting
all seven as faults would give 11 of 200 (5.5%; 3.1% to 9.6%); the same count
for seed 6 was 19 of 200 (9.5%).

Of the 200 rows, 137 carry a comparator, three of them from a lead-in line and
seven with the negation note. One amount ("$1 for each $5 of the cash advance")
is plain dollars, as in earlier rounds. The paragraph of every sampled row was
recomputed by the second walk up the indentation: 299 of 300 agreed, and the
one that differs is a history line at the foot of a section of the
Constitution, which the parser rightly puts in no paragraph.

The two definition faults are both the scope. Tax Code § 156.001(b) states
its scope in words the parser does not read ("For purposes of the imposition
of a hotel occupancy tax under this chapter, Chapter 351 or 352, or other
law") and is recorded as unstated. In Civil Statutes art. 6243a-1, Sec.
2.01(22), "Department" is given the scope "this definition", taken from the
flush-left sentences that close entry (21); its scope is the article. The
same fault is on entry (23); both stood before this round's repairs. The other
98 rows were right in term, scope, scope words, paragraph and extent. The 100
are 81 "means" or "mean", 11 "has the meaning", 5 "includes" and 3 "does not
include".

All six were then repaired, and each sampled row was looked up again and is
right; no other row of the seed 7 sample changed. The repairs changed 144 of
the 88,712 quantity rows and 69 of the 31,923 definitions, and no row lost a
comparator. The total fell by 19 to 88,693, each a number in words that had
been two rows. By repair:

| Repair | Rows it changed |
|---|---|
| A number in words that goes on after a comma, where the bracketed figure after it agrees ("Four Thousand, Two Hundred Dollars ($4,200)") | 24 amounts in 10 articles of the Civil Statutes |
| "by the end of the seventh day after", "not later than the close of the first business day following", "before the end of the 12th month after" (`<=`); "after the end of" (`>`); "until the end of" has its words and no direction | 39 rows |
| A noun with "maximum" or "minimum" and "is": "The minimum passing grade ... is 95 percent", "the maximum reimbursement amount is $400" | 63 rows |
| A comparator carried across "and" to a second figure of the same measure in a parallel phrase ("more than two days during the junior year and two days during the senior year") | 18 rows |
| A scope said as a purpose ("For purposes of the imposition of a hotel occupancy tax under this chapter, Chapter 351 or 352, or other law") is the new scope "purpose", with its words | 29 definitions (25 had no scope, 4 the chapter's); 1 more now a subsection |
| Running text set flush left that closes one entry is not the lead-in of the next | 38 entries of art. 6243a-1, Sec. 2.01, from "this definition" to the article |

All 144 changed quantity rows and all 69 changed definitions were read before
seed 8 was drawn. That reading found four things the first repairs got wrong,
fixed before the sample: "The rate of interest allowed on a maximum prior
service credit is three percent" (the "maximum" is not the rate's), "The
maximum amount of security ... is the greater of $100,000 or ..." (the figure
is a floor), "between the end of the ninth day before election day and the
closing of the polls", and "For purposes of Article XV, Section 6, of the
Texas Constitution" taken as the scope "article". The repairs added one row to
the comparator conflicts (below) and changed no other report.

## Seed 6 and its repairs

The 15 quantity faults of seed 6, by what was wrong:

| What | Rows | Of 200 |
|---|---|---|
| Kind: a population read as a count (a bracket under "a population of:" with two figures on a line; "nor more than 13,938 according to the last preceding Federal Census") | 3 | 1.5% |
| Unit: "costs $2 or more each day" kept as dollars | 1 | 0.5% |
| Paragraph: (4)(A) recorded as (3)(4)(A), where the source prints "(3)" flush left | 1 | 0.5% |
| A lead-in "may not ... of more than:" or "may not ... in excess of:" read as `>` with no note of the negation | 2 | 1.0% |
| A comparator in the text that the row lacks | 8 | 4.0% |

No row had a wrong value. The eight missing comparators are: "500 feet or
nearer"; "with a maximum refund of $2,500,000"; a lead-in "not to exceed the
following aggregate principal amounts for the projects specified, as follows:"
above a list of bond amounts (2 rows); and four said less directly, "at least
7.6 centimeters or three inches" (the second figure), "dated not earlier than
the date one year before", "a population of 350,001 to 449,999" and "limited to
an amount equal to the lesser of ... or $2 million". Without those four the
count is 11 of 200 (5.5%; 3.1% to 9.6%).

Two of the patterns repeat. The bond lead-in is the wording of the tuition
revenue bond sections of the Education Code: 275 amounts in 37 sections
(§§ 55.1713 to 55.17991, and § 61.538) stand under a line "not to exceed the
following ...:" with no comparator. A unitless count of 1,000 or more stands
under a line ending "population of:" in 27 rows, and after the word
"population" within 200 characters in 57 more; those 84 are the most that
share the population fault.

Passed with a remark: three amounts ("per trip", "per megawatt", "for each
regular semester") are plain dollars, as in earlier rounds, because the parser
reads a rate only for a fixed list of units. Four more rows are borderline and
were passed: one carries the negation note where the "not" does not govern the
day ("still is not in compliance ... on the 90th day after"), and three bound
the figure with no comparator recorded ("disabled before earning five years",
"at least once every five years" twice). Counting those four as faults would
give 19 of 200 (9.5%).

The paragraph of every sampled row was also recomputed by a second, separate
walk up the indentation; all 300 agreed. That walk shares the parser's trust in
the printed indentation, which is the one paragraph fault found.

All 100 definition rows were right in term, scope, scope words, paragraph and
extent: 85 "means", 9 "includes", 5 "has the meaning", 1 "does not include".

All 15 were then repaired, and each sampled row was looked up again and is
right. The repairs changed 1,089 of the 88,639 rows and added 73; no row lost
a comparator except one that was a term of a difference. By repair:

| Repair | Rows it changed |
|---|---|
| A comparator on a lead-in line further up, or before "the following amounts ...:" (279 bond amounts in 38 sections of the Education Code among them) | 308 more rows with a lead-in comparator (1,073 to 1,381) |
| A negated lead-in ("may not ... of more than:") is noted | 103 rows |
| "a maximum refund of $2,500,000", "a minimum term of confinement of 15 years" | 158 rows |
| A term of "the lesser of ... or N" is `<=`, of "the greater of" `>=`; "may not exceed the lesser of" keeps its own comparator | 105 rows |
| "may not exceed an amount equal to 10 percent" is `<=`, not `=` | 79 rows |
| A population bracket under "a population of:", "nor more than 13,938 according to", and "a population of 350,001 to 449,999" (both ends) | 102 more population rows (3,188 to 3,290) |
| A paragraph mark printed flush left is placed by its sequence, not its indentation | 202 rows in 27 sections, and 71 definitions |
| "$2 or more each day", "$50 million or more a year" | 13 rows |
| Centimeters and millimeters as units | 16 rows |
| "not earlier than the date one year before" | 9 rows |
| "500 feet or nearer"; "at least 7.6 centimeters or three inches" | 1 row; 6 rows |

The changed rows were read by kind before seed 7 was drawn: every lead-in line
that gained a negation note (53 lines), the rows whose comparator changed for
another reason, and samples of the rest (26 of the terms of "the lesser of",
34 of the "maximum" and "minimum" rows, 30 of the unit and kind changes, 26 of
the new rows, and the paragraph of six of the 27 sections line by line). That
reading found seven more patterns the first repairs got wrong, fixed before
the sample: "the following fees in excess of:", the first of two "the
following" on one line, a list under a heading line, terms joined by "plus" or
"less" under "equal to:", "the greater of one month's rent or $500", a "does
not" in the subject before "shall pay ... equal to:", and a flush-left "(1)"
five levels deep in Health and Safety Code § 382.003.

## Rounds 4 and 5

The 16 quantity faults of rounds 4 and 5, by what was wrong:

| What | Rows | Of 320 |
|---|---|---|
| Value or kind ("two feet six inches" as 6 inches; a population as a count; "November 2 of one year" as a period) | 3 | 0.9% |
| Unit ("milligrams per liter" kept as a weight) | 1 | 0.3% |
| Anchor ("10 years of experience" given the anchor "of") | 3 | 0.9% |
| A "may not ... more than" with no note of the negation | 5 | 1.6% |
| A comparator in the text that the row lacks | 4 | 1.3% |

Fourteen of the 16 were repaired before seed 6 was drawn, and all 7
definition faults were. Two were not: "from November 2 of one year to July 31"
is still read as one year, and a rate such as "milligrams per liter" is still
recorded as a weight. Two of the last repairs were read on their own rows:

- The comparator taken from a lead-in line ("not more than:" above a list of
  figures) now gives 1,073 rows a comparator. Of 14 read, 12 were right; the two
  wrong patterns ("the sum of:", "the difference between:") were then excluded.
- A definition given in running text now ends with its sentence. Of 16 changed
  definitions read, 13 lost a rule that was not part of the definition and 3
  lost a further sentence that was.

## Faults found and fixed, by round

Round 1: a word number with a bracketed figure after it; "one-eighth of one
percent" read twice; "not to exceed the aggregate principal amount of";
"within an 18-month period" given <=; "on the 31st day after"; scope "In
Subsection (c)(2),"; scope lost under a flush-left line; a definition cut short
by a term defined inside it.

Round 2: "not larger than"; "in no event later than"; "between two adjacent
lots"; the path of a second paragraph mark on one line; a scope taken from a
sibling entry's "For purposes of this definition".

Round 3: "the first birthday occurring after" read as age 1; "a population of:"
above a list; the second figure of "the lesser of X or Y"; "not earlier than
the 60th or later than the 30th day before"; "the 2019 tax year"; a scope taken
from "payable under this article"; "In Chapters 551-566:".

Round 4: paragraph marks such as (9-a); sections inside an article of the
Civil Statutes ("Sec. 1D") as part of the paragraph and of the scope; "of" as
an anchor; negation across a comma or with a bare "not"; "between <date>, and
<date>"; "before age 65"; feet and inches; lettered entries of a compact; a
definition running into the next entry's lead-in or into the next subdivision.

Round 5: relative clauses and "without" under a negation; "nor more than N
inhabitants"; a comparator on the lead-in line; an inline definition running
into the rule after it.

Reading the candidates of the three reports turned up more: "at or below",
"on and after", "from and after", "before, on, or after", "equalled or
exceeded", "over five years or more", the open ends of a ladder measured in
time, and ladders mixing two sections of one article.

## The candidates, read against the text

Every verdict is in `reviewed-candidates.csv`.

| Report | Rows | Read | Confirmed on the text | Not a fault |
|---|---|---|---|---|
| Ladder faults | 12 | 12 | 8, in 4 sections | 4 |
| Impossible ranges | 1 | 1 | 0 | 1 |
| Comparator conflicts: gap at the figure | 101 | 101 | 48, and 2 open | 51 |
| Comparator conflicts: both sides include the figure | 138 | 138 | 15, in 10 sections | 123 |
| Comparator conflicts: same side, inclusive and exclusive | 170 | 170 | 20 | 150, of which 32 worded differently |
| Comparator conflicts: mixed (three or more comparators) | 54 | 54 | 7 | 47, of which 3 worded differently |
| Definitions: one term, two wordings, one scope | 21 | 21 | 19 | 2 |

The "both sides" rows were read in two passes: a random 30 first (4 confirmed;
a later parser fix for "on and after" removed one of the 30 from the report),
then the other 98 (6 confirmed), then the six the seed 6 repairs added (5
confirmed, below), the one the seed 7 repairs added and the four the seed 8
repairs added. Of the 123 that are not a fault, 108 set
figures for different things (the fine for a first offense "not more than
$500" and for a second "not less than $500") and 15 are one measure where the
two rules agree at the figure (a due date "not later than the 30th day" and an
alternative date "no earlier than the 30th day").

The "same side" rows pair an inclusive wording with an exclusive one ("not
later than the 30th day" and "before the 30th day"). All 170 and all 54 "mixed"
rows were read, the mixed ones occurrence by occurrence. A row is confirmed
only where the two wordings are two parts of one rule, so that the figure
itself is treated two ways: a deadline "not later than" a day whose
consequence falls on what is not done "before" it (12 rows), a definition and
the rule that uses it (4), bands that leave the figure out (6), and five
others. 35 rows are "worded differently": one measure in two separate rules,
inclusive in one and exclusive in the other (a child "younger than 26" and a
ward "26 years of age or younger"), which is a difference and not shown to be
a conflict. Of the rest, 69 agree at the figure ("may not exceed 75 cents" and
"if less than 75 cents") and 93 set figures for different things.

The seed 6 repairs added eight rows to the report and took none away; the
other reports did not change. All eight were read. Six are confirmed, all
population brackets that the parser had not read as brackets:

- Health and Safety Code § 711.008(a) bars a cemetery within one mile of a
  municipality of "5,000 to 25,000", two miles of "25,000 to 50,000", three of
  "50,000 to 100,000", four of "100,000 to 200,000" and five of "at least
  200,000". A municipality of exactly 25,000, 50,000, 100,000 or 200,000 is in
  two bands (four rows). Both are prohibitions, so the wider one governs.
- Health and Safety Code § 712.003(b): minimum capital is $30,000 where the
  cemetery serves a municipality of "15,000 to 25,000" and $50,000 for "at
  least 25,000". Exactly 25,000 is in both.
- Health and Safety Code § 314A.002(2): the chapter applies in a county of
  "less than 100,000" under (A) and of "more than 100,000 and less than
  150,000" under (B). A county of exactly 100,000 is in neither. The row is in
  the "mixed" report because the neighbouring county's population is a third
  wording.

Two are not faults: the two "two years" of Code of Criminal Procedure art.
42A.702(f) are a term of "the lesser of" in one subdivision and of "the
greater of" in the next, and the two "three years" of Civil Statutes art.
6243e.2(1) bound different things.

The seed 7 repairs added one row, which was read and is not a fault. Civil
Statutes art. 2700d-27 sets a salary of "not less than the sum of Two Thousand,
Eight Hundred Dollars ($2,800)" in Sec. 2 and "not more than Twenty-eight
Hundred Dollars ($2800)" in Sec. 3, for counties of different populations. The
first had been read as $800.

The seed 8 repairs added seven rows, and none is a fault. In six, a figure
that is now read as a term of "the greater of" (`>=`) meets the same figure as
a cap or a term somewhere else in the section: Labor Code § 201.091 (two rows,
$5 and 25 percent, in the tests of total and of partial unemployment),
Occupations Code § 2028.2041 ($50 million, a deposit target and a cap on the
balance), Special District Local Laws Code § 8801.204 ($5,000 for each
violation, for two kinds of person), and Civil Statutes arts. 6243e.2(1) and
6243h (two pensions each). The seventh is Penal Code § 49.09(h), where "before
the first anniversary" of the end of a suspension meets a payment schedule
"not to extend beyond the first anniversary" of an installation. One "mixed"
row (art. 6243a-1, 20 years) now quotes "beyond 20 years" among its examples;
its verdict stands.

Reading those rows showed that one earlier verdict was wrong. Utilities Code
§ 34.0104(i) had been confirmed as a gap ("before the third anniversary" and
"after the third anniversary"); the second "after" says when the commission
may act, and a project completed on the anniversary is under (i)(2). The other
48 confirmed gap rows were then read a second time and stand. So of 49
verdicts of "confirmed" re-read, one was wrong (2%).

## What the parser still misses

- Negation at the level of the clause is noted, not applied: "may not charge
  more than $5" is `>` with the note "the clause is negated before the
  comparator" (3,732 rows carry it). "not more than $5" is `<=`. The note is
  sometimes a false alarm: "abated without a court order beginning on the 11th
  day after", "property ... not improved ... ceases ... on the third
  anniversary", and a description under "does not apply to:" ("outdoor
  lighting in existence on January 1, 2012"). It is sometimes missing: "if
  indictment or information be not presented ... on or before the 180th day
  after" (the "not" stands a clause and more than 90 characters back), "does
  not exceed by more than 20 percent" (the "not exceed" is taken for a
  comparator of its own).
- Fee schedules and tables: the derived text drops table rows, so their figures
  are not there to find.
- Dates with no year ("March 1"), years alone ("the 2019 tax year"), clock
  times, ranges written with a hyphen ("10-15"), "2 or 3 days".
- Rates other than money per time: "milligrams per liter" is a weight.
- The unit of a count is the next one or two words and sometimes catches an
  adjective ("one or more intermediate holding").
- "X to Y" and "X through Y" carry a note and no comparator, except a
  population ("a population of 350,001 to 449,999"), where both ends are read.
- A comparator on a lead-in line is read where the figure opens its line or
  the lead-in says "the following amounts", "sums", "fees", "percentages" or
  "rates"; other lists under a comparator are not. A term of "the lesser of:"
  or "the greater of:" is `<=` or `>=` with a note; a term that goes on with
  "plus", "less", "multiplied by", "divided by" or "for each", and a list
  under "the sum of:" or "the total of:", has no comparator. On one line the
  same care is not taken: "may not exceed $125 plus: (1) $5 for each unit" is
  `<=` on the $125.
- A comparator shared by two figures is carried across "and" only where the
  second stands in a parallel phrase ("more than two days during the junior
  year and two days during the senior year") and across "(i) ... or (ii)
  ..."; it is not carried across a bare "or" ("not less than $1 million or 10
  percent of the amount contributed"). An "after" or "before" shared by two
  days goes to the second only: in "not earlier than the 10th day or later
  than the 30th day after the date of the request" the 10th day has no anchor
  (149 rows).
- Comparators said with other words are read one by one as they are met
  ("beyond", "in a greater percentage than", "a longer term than"); others
  will be out there. A deadline with a clock time, "not later than 5 p.m. on
  the fifth day before", is read from the "on" and comes out `=` (12 places).
  "a maximum refund of $2,500,000" and "The minimum passing grade is 95
  percent" are read; "a maximum debt coverage ratio of 1.50 or higher" comes
  out `<=` with a note of the "or higher".
- A bare number is a count with no unit, whatever it measures ("an alcohol
  concentration of 0.04 or greater").
- A bound said with a verb: "before reaching 18 years of age", "four years
  have not elapsed", "at least once every five years", "beginning 18 months
  after".
- A number in words split by a comma is joined only where a bracketed figure
  after it agrees ("Four Thousand, Two Hundred Dollars ($4,200)"); without the
  figure it is read from the comma on.
- A paragraph follows the printed indentation. A mark printed flush left is
  placed by its sequence where the mark before it shows where it belongs (202
  rows in 27 sections); a flush-left line with no mark ends the entry above
  it, except a line that opens with a quotation mark and is not a definition,
  which is taken for a form prescribed by the subsection above it (148 rows
  in 42 sections).
- A ladder is found only where two or more two-sided bands share an end, and
  only where both ends are figures the parser reads. Population brackets and
  punishment ranges are left out on purpose.
- Scopes: a subchapter, subtitle or title is not marked in the derived text, so
  a term with such a scope is compared only with the other terms of its own
  section. 706 entries have no stated scope. A scope said as a purpose ("For
  purposes of the imposition of a hotel occupancy tax under this chapter,
  Chapter 351 or 352, or other law") is recorded as "purpose" with its words
  (29 entries) and is compared with nothing.
- An inline definition is taken to end with its sentence and any "The term
  ..." sentences after it.
- The definition column holds the first 2,000 characters; 53 definitions are
  longer.
