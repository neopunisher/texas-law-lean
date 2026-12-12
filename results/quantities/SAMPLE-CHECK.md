# Sample check of `tools/quantities.py`

Rows were drawn at random (`--sample N M --seed S`), each printed with the words
around it, and read against the section text. A quantity row counts as a fault
if its kind, value, unit, comparator, anchor or paragraph is wrong, if the text
states a comparator the row does not have, or if the comparator sits under a
"may not" the row does not note. A definition row counts as a fault if its
term, scope, scope words, paragraph or the extent of the quoted definition is
wrong. The quoted words themselves cannot be wrong: the tool asserts that every
quote is the section text at the recorded offset.

The faults of rounds 1 to 5 were fixed in the parser before the next round was
drawn, so each rate is that of the parser as it stood when the round was drawn.
Round 6 was drawn from the parser as committed.

| Round | Quantity rows | Faults | Rate | Definition rows | Faults | Rate |
|---|---|---|---|---|---|---|
| seed 1 | 120 | 7 | 5.8% | 60 | 3 | 5.0% |
| seed 2 | 120 | 4 | 3.3% | 60 | 1 | 1.7% |
| seed 3 | 120 | 5 | 4.2% | 60 | 2 | 3.3% |
| seed 4 | 200 | 8 | 4.0% | 100 | 6 | 6.0% |
| seed 5 | 120 | 8 | 6.7% | 60 | 1 | 1.7% |
| seed 6 (final parser, nothing fixed after) | 200 | 15 | 7.5% | 100 | 0 | 0.0% |
| all | 880 | 47 | 5.3% | 440 | 13 | 3.0% |

The rate to quote is the last round, seed 6, drawn from the parser as
committed and read with nothing fixed afterwards: **15 of 200 quantity rows
(7.5%; 95% interval 4.6% to 12.0%) and 0 of 100 definition rows (95% upper
bound 3.7%)**. Rounds 1 to 5 each measured the parser before that round's
repairs; their last two together gave 16 of 320 quantity rows (5.0%) and 7 of
160 definition rows (4.4%). The verdict on every row of rounds 4, 5 and 6 is in
the `verdict` column of the `sample-quantities-seed*.csv` and
`sample-definitions-seed*.csv` files of those rounds. Rounds 1 to 3 were read
the same way; their files are the rows as drawn, without a verdict column.

## The final parser: seed 6

The 15 quantity faults, by what was wrong:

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

None of the seed 6 faults is repaired; the parser is unchanged since the round
was drawn.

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
| Comparator conflicts: gap at the figure | 100 | 100 | 48, and 2 open | 50 |
| Comparator conflicts: both sides include the figure | 127 | 127 | 10, in 8 sections | 117 |
| Comparator conflicts: same side, inclusive and exclusive | 167 | 167 | 20 | 147, of which 32 worded differently |
| Comparator conflicts: mixed (three or more comparators) | 53 | 53 | 6 | 47, of which 3 worded differently |
| Definitions: one term, two wordings, one scope | 21 | 21 | 19 | 2 |

The "both sides" rows were read in two passes: a random 30 first (4 confirmed;
a later parser fix for "on and after" removed one of the 30 from the report),
then the other 98 (6 confirmed). Of the 117 that are not a fault, 102 set
figures for different things (the fine for a first offense "not more than
$500" and for a second "not less than $500") and 15 are one measure where the
two rules agree at the figure (a due date "not later than the 30th day" and an
alternative date "no earlier than the 30th day").

The "same side" rows pair an inclusive wording with an exclusive one ("not
later than the 30th day" and "before the 30th day"). All 167 and all 53 "mixed"
rows were read, the mixed ones occurrence by occurrence. A row is confirmed
only where the two wordings are two parts of one rule, so that the figure
itself is treated two ways: a deadline "not later than" a day whose
consequence falls on what is not done "before" it (12 rows), a definition and
the rule that uses it (4), bands that leave the figure out (5), and five
others. 35 rows are "worded differently": one measure in two separate rules,
inclusive in one and exclusive in the other (a child "younger than 26" and a
ward "26 years of age or younger"), which is a difference and not shown to be
a conflict. Of the rest, 69 agree at the figure ("may not exceed 75 cents" and
"if less than 75 cents") and 90 set figures for different things.

Reading those rows showed that one earlier verdict was wrong. Utilities Code
§ 34.0104(i) had been confirmed as a gap ("before the third anniversary" and
"after the third anniversary"); the second "after" says when the commission
may act, and a project completed on the anniversary is under (i)(2). The other
48 confirmed gap rows were then read a second time and stand. So of 49
verdicts of "confirmed" re-read, one was wrong (2%).

## What the parser still misses

- Negation at the level of the clause is noted, not applied: "may not charge
  more than $5" is `>` with the note "the clause is negated before the
  comparator" (3,035 rows carry it). "not more than $5" is `<=`.
- Fee schedules and tables: the derived text drops table rows, so their figures
  are not there to find.
- Dates with no year ("March 1"), years alone ("the 2019 tax year"), clock
  times, ranges written with a hyphen ("10-15"), "2 or 3 days".
- Rates other than money per time: "milligrams per liter" is a weight.
- The unit of a count is the next one or two words and sometimes catches an
  adjective ("one or more intermediate holding").
- "X to Y" and "X through Y" carry a note and no comparator; "a population of
  350,001 to 449,999" has neither.
- A comparator on a lead-in line is read only for a short list of wordings;
  "not to exceed the following aggregate principal amounts ..., as follows:" is
  not one (275 amounts in 37 sections of the Education Code), and a negated
  lead-in ("may not ... of more than:") is not noted as negated.
- A population bracket under "a population of:" is a count where two figures
  share a line.
- A comparator after the figure ("500 feet or nearer"), around a noun ("a
  maximum refund of $2,500,000") or on the first of two equivalent figures
  ("at least 7.6 centimeters or three inches").
- A paragraph follows the printed indentation, so a mark the source prints
  flush left pulls the marks after it under it.
- A ladder is found only where two or more two-sided bands share an end, and
  only where both ends are figures the parser reads. Population brackets and
  punishment ranges are left out on purpose.
- Scopes: a subchapter, subtitle or title is not marked in the derived text, so
  a term with such a scope is compared only with the other terms of its own
  section. 743 entries have no stated scope.
- An inline definition is taken to end with its sentence and any "The term
  ..." sentences after it.
