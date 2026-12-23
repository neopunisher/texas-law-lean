# Sample check of `tools/quantities.py`

Rows were drawn at random (`--sample N M --seed S`), each printed with the words
around it, and read against the section text. A quantity row counts as a fault
if its kind, value, unit, comparator, anchor or paragraph is wrong, if the text
states a comparator the row does not have, or if the comparator sits under a
"may not" the row does not note. A definition row counts as a fault if its
term, scope, scope words, paragraph or the extent of the quoted definition is
wrong. The quoted words themselves cannot be wrong: the tool asserts that every
quote is the section text at the recorded offset.

The faults of rounds 1 to 19 were fixed in the parser (one of round 14 a round
late), so each rate is that of the parser as it stood when the round was drawn.
Round 20 was drawn from the parser as it now stands, and none of its faults is
fixed yet.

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
| seed 9 | 200 | 6 | 3.0% | 100 | 0 | 0.0% |
| seed 10 | 200 | 5 | 2.5% | 100 | 3 | 3.0% |
| seed 11 | 200 | 3 | 1.5% | 100 | 3 | 3.0% |
| seed 12 | 200 | 2 | 1.0% | 100 | 0 | 0.0% |
| seed 13 | 200 | 8 | 4.0% | 100 | 2 | 2.0% |
| seed 14 | 200 | 3 | 1.5% | 100 | 1 | 1.0% |
| seed 15 | 200 | 8 | 4.0% | 100 | 0 | 0.0% |
| seed 16 | 200 | 5 | 2.5% | 100 | 1 | 1.0% |
| seed 17 | 200 | 5 | 2.5% | 100 | 1 | 1.0% |
| seed 18 | 200 | 6 | 3.0% | 100 | 0 | 0.0% |
| seed 19 | 200 | 3 | 1.5% | 100 | 0 | 0.0% |
| seed 20 (final parser, nothing fixed after) | 200 | 6 | 3.0% | 100 | 0 | 0.0% |
| all | 3,680 | 118 | 3.2% | 1,840 | 27 | 1.5% |

The rate to quote is not the last round alone. Seed 20 gave **6 of 200 quantity
rows (3.0%; 95% interval 1.4% to 6.4%) and 0 of 100 definition rows (0% to
3.7%)**. The last five rounds gave 5, 5, 6, 3 and 6 faults in 200 quantity rows;
together, 25 of 1,000 (2.5%; 1.7% to 3.7%), and 2 of 500 definition rows (0.4%;
0.1% to 1.4%). Repairs have not moved the quantity figure since round 10. The
verdict on every row of rounds 4 to 20 is in the `verdict` column of the
`sample-quantities-seed*.csv` and `sample-definitions-seed*.csv` files of those
rounds. Rounds 1 to 3 were read the same way; their files are the rows as drawn,
without a verdict column.

These rates are about the rows that exist. A sample of rows cannot show what
was never made into one, and recall is not measured: the seed 16 repairs turned
up 796 definitions that sixteen samples had not (below).

## The final parser: seed 20

The six quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| A comparator the row lacks: "but not exceeding a total of:" above the item is not carried to "120 months" (Health and Safety Code § 755.026) | 1 | 0.5% |
| The same: the second figure of "ending on the 150th day, the 180th day, or the 210th day" (Government Code § 1372.043) | 1 | 0.5% |
| A negation not noted: "If no valid claim has been made to the property within 65 days" (Property Code § 80.004) and "does not exercise the right to purchase salable liquor, containers, or packages ... within 10 days" (Alcoholic Beverage Code § 103.09) | 2 | 1.0% |
| A comparator the text does not state: "a ferry between two counties" is read as the low end of a range (Transportation Code § 342.105) | 1 | 0.5% |
| Anchor: "not to exceed a period of seven days, following the facility's ... determination" is anchored "after" (Code of Criminal Procedure art. 42.039) | 1 | 0.5% |

No definition row is a fault.

Four quantity rows are borderline and were passed: two counts whose unit stops
short of the noun ("one or more title insurance companies", "1,000 client
contact hours") and two bounds said with "until". One row carries a false
negation note. Counting all five gives 11 of 200 (5.5%; 3.1% to 9.6%). The
second walk up the indentation differed from the parser on 3 of the 300
paragraphs, all history lines that rightly have no paragraph.

## Seed 19 and its repairs

The three quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| A negation not noted: "may not make any communication to or appearance before a director ... before the second anniversary" (Education Code § 66.08(l)) | 1 | 0.5% |
| Anchor and negation: "will not cause the amortization period ... to exceed 25 years, after taking into account the impact" is anchored "after", and the "will not" is not noted (Civil Statutes art. 6243a-1, Sec. 6.022) | 1 | 0.5% |
| Paragraph: an item of subsection (d-1a) is recorded as "(2)"; the mark "(d-1a)" is not read (Water Code § 36.108) | 1 | 0.5% |

No definition row is a fault. Five rows were borderline and were passed, and one
carried a false negation note.

All three are repaired, and the false note. A "may not" now reaches past a
series ("a director, officer, or employee"), "will not cause ... to exceed" is
noted, a period is not anchored on "after taking into account" (nor on ", after
which", ", after notice and", ", from money" or ", from the sum of"), and marks
like "(d-1a)", "(10-a-1)" and "(11-A)" are read. A "do not" no longer reaches
past "and require approval of". Rows changed: 19 new negation notes and 1
dropped, 8 anchors dropped, 8 paragraphs, and the paragraphs of 4 definitions.
The changed rows were read.

## Seed 18 and its repairs

The six quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| A comparator the row lacks: "may not be held more often than every two years" (Transportation Code § 252.301) and "may not be conducted more frequently than every 60 days" (Labor Code § 408.0041) | 2 | 1.0% |
| The same: "may not hold more than an average daily population of 500 inmates" (Government Code § 495.001) | 1 | 0.5% |
| The same: "not to exceed $35 ... for each semester of the regular term or $17.50 for each term", on the second figure (Education Code § 54.5222) | 1 | 0.5% |
| A negation not noted: "a releasing agency that does not receive a letter under Section 828.005, 828.006, or 828.007 before ..." (Health and Safety Code § 828.008) | 1 | 0.5% |
| Kind: "not less than ... (3,850) and not more than ... (3,900) population" recorded as a count (Civil Statutes art. 2700d-4) | 1 | 0.5% |

No definition row is a fault. Four rows were borderline and were passed, counts
whose unit stops short of the noun, and two carried a false negation note.

All six are repaired. A period between occurrences now has a comparator: "more
often than every two years" is `<`, "at least once every five years" and "at
least every 90 days" are `<=`, "once every four years or more often" is `<=`,
and "not less often than every two years" is `<=`; each carries the note "a
bound on the time between occurrences". "an average daily population of" no
longer hides the comparator, "not more than ... (3,900) population" is a
population, a cap goes to "$17.50 for each term", and a "not" reaches past a
list of section numbers. Rows changed: 287 comparators (some 270 of them
periods of this kind), 17 counts now populations, and the notes on new negations.
The changed rows of each kind were read; the periods by sample.

## Seed 17 and its repairs

The five quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| Unit: "25 cents per acre-foot" recorded as dollars per acre (Special District Local Laws Code § 8865.151) | 1 | 0.5% |
| Value: "the 2015 through 2025 tax years" read as a period of 2,025 years (Government Code § 403.702) | 1 | 0.5% |
| Kind: "not less than one-sixteenth (1/16) of an inch" recorded as a bare fraction, not a length (Civil Statutes art. 8606) | 1 | 0.5% |
| A comparator the row lacks: "If after the 90th day fewer than eight initial directors have been appointed", where "fewer than" is taken to bound the day and "after" is dropped (Special District Local Laws Code § 8855.021) | 1 | 0.5% |
| The same: "not later than the date the affidavit is filed or the 10th day after ..., whichever is later", on the day (Property Code § 53.106) | 1 | 0.5% |

The definition fault is a scope recorded as unstated where the text said "In
Sections 142.0013, 142.0015, and 142.0017, "work cycle" means" (Local
Government Code § 142.001(a)).

Seven quantity rows were borderline and were passed: three counts whose unit
takes in the word after the noun ("two or more occasions denied", "one or more
ditches cut", "one or more banks inside"), two whose unit stops short of it
("one or more preferred provider", "one or more dual credit") and two bounds
said with a verb ("at least once every seven days", "before the insured reaches
10 years of age"). One row carries a false negation note. Counting all eight
gives 13 of 200 (6.5%; 3.8% to 10.8%). The second walk up the indentation differed
from the parser on 3 of the 300 paragraphs: two are history lines that rightly
have no paragraph and one is the walk's own slip.

All six are repaired. "per acre-foot" is a unit of its own, and "per day-care
center" is no longer read as per day. "the 2015 through 2025 tax years" are
calendar years, not a period. "one-sixteenth (1/16) of an inch" is a length. A
day keeps "after" where "fewer than" opens the next clause. "not later than the
date the affidavit is filed or the 10th day after" bounds the day. A scope may
name a list of sections. Rows changed: 31 units, 26 comparators, 3 years
dropped, 2 fractions now lengths, 5 scopes. The changed rows were read.

## Seed 16 and its repairs

The five quantity faults:

| What | Rows | Of 200 |
|---|---|---|
| A comparator the row lacks: "at least 8.5 inches by 11 inches" (Health and Safety Code § 241.252), on the second dimension | 1 | 0.5% |
| The same: "the $500 maximum for contributions and expenditures" (Election Code § 254.182) | 1 | 0.5% |
| The same: "nor more than seven per cent (7%)" (Civil Statutes art. 6243j), on the figure restated in brackets | 1 | 0.5% |
| Value: "less than one-half of one mile" read as one mile, with no comparator (Water Code § 26.302) | 1 | 0.5% |
| Unit: "within 25 nautical miles" recorded in miles (Tax Code § 312.0021) | 1 | 0.5% |

The definition fault is a scope recorded as unstated where the text said "In
Subsection (c) and this subsection ...:" (Business Organizations Code §
21.459(d)).

Five quantity rows were borderline and were passed: three counts whose unit stops
short of the noun ("two mental health experts" is counted in "mental health")
and two bounds said with "until". One row carries a false negation note.
Counting all six gives 11 of 200 (5.5%; 3.1% to 9.6%). The second walk up the
indentation differed from the parser on 4 of the 300 paragraphs: three are
history lines that rightly have no paragraph and one is a label it writes
differently.

All six are repaired. "nautical miles" and "air miles" are units of their own,
and "one-half of one mile" is half a mile. "the $500 maximum" is a bound; a
figure restated in brackets ("seven per cent (7%)") is one row, not two; a
distance after "by" takes the comparator of the first; and "equal to 10 percent
or more" is a floor, not an equality. "In Subsection (c) and this subsection"
states a scope.

Reading the lists of definitions for these showed a larger miss that no sample
had: an entry that names two or three terms with the commas inside the quotes
("A," "B," or "C" means) was not read at all. There are 796 of them. Rows with a
comparator went from 62,995 to 63,025, quantity rows from 88,714 to 88,659
(the restatements) and definitions from 31,923 to 32,719. The changed
quantity rows were read, and 30 of the new definitions.

## Seed 15 and its repairs

The eight quantity faults of seed 15:

| What | Rows | Of 200 |
|---|---|---|
| A negation not noted: "an association may not submit a petition ... before the second anniversary" (Local Government Code § 146.015). The "not" stands more than 90 characters back | 1 | 0.5% |
| The same: "may not cultivate, process, or otherwise produce hemp ... before the fifth anniversary" (Agriculture Code § 122.403). A list of verbs stands between | 1 | 0.5% |
| A floor the row lacks, said after the alternative: "$20 or an amount set by the commission, whichever amount is more" (Parks and Wildlife Code § 76.006); "$100 or double the amount of the fines ..., whichever is greater" (Government Code § 30.00015) | 2 | 1.0% |
| A comparator the row lacks: "not later than, as applicable: (1) the 30th day after" (Insurance Code § 1271.155) | 1 | 0.5% |
| The same: "due within the final two years" (Business and Commerce Code § 9.406) | 1 | 0.5% |
| No paragraph: a flush-left continuation of subsection (a) (Constitution art. 9, § 5) and a fee schedule of subsection (c) set flush left (Natural Resources Code § 120.003) | 2 | 1.0% |

Seven quantity rows of seed 15 are borderline and were passed: a voltage recorded as a
count of volts, a unit that takes in the word after the noun ("20 degrees
determined", "more than one offense listed", "500 or more students enrolled"), a
date that describes what a board may not require, and two bounds said with
"until". Counting them gives 15 of 200 (7.5%; 4.6% to 12.0%). The second walk up
the indentation differed from the parser on 6 of the 300 paragraphs; reading
them, four are history lines or the walk's own slip and two are the faults above.

All eight are repaired, and so is the figure two levels down that seed 14 left
(Natural Resources Code § 40.203). A "may not" further back, or before a list of
verbs, is noted. "$20 or an amount set by the commission, whichever amount is
more" is a floor, and under "may not exceed" both figures are caps (83 rows carry
a "whichever" note). A lead-in that ends ", as applicable:" is read, "the" may
open its items, and a cap on "the following" reaches the terms of "the greater
of" below it. "within the final two years" is a bound. A schedule or a second
paragraph set flush left stays in its subsection where the line above ends in a
colon, and in the Constitution, whose history note closes it. Every changed row
was read. That reading found three slips in the first repairs, fixed before the
sample: a percentage that defines an amount ("or the amount of tax received ...
at the rate of one percent") was given the cap of the other alternative; "for
2011 or for the year 2012, whichever is greater" and a fee followed by another
sentence's "whichever" were given floors; and the text of an interstate compact
set flush left was put under the lettered paragraph before it.

## Seed 14 and its repairs

The three quantity faults of seed 14:

| What | Rows | Of 200 |
|---|---|---|
| A comparator the row lacked, after a bare "or": "200 acres for a family or 100 acres for a single, adult person" under "The Land does not exceed:" (Property Code § 52.0012). The paragraph also lacked the (f) whose form this is | 1 | 0.5% |
| The same, a figure two levels under "shall not exceed the following:" and "the greater of:" (Natural Resources Code § 40.203) | 1 | 0.5% |
| The same, the third figure of a list: "not to exceed $8 a semester ..., $6 ..., or $4 a six-week summer session" (Education Code § 54.536) | 1 | 0.5% |

The definition fault was a scope recorded as unstated where the text said "the
following words and phrases have the meanings assigned by this section" (Civil
Statutes art. 6243n-1, Sec. 1.02).

Two of the three quantity faults and the definition fault are repaired; the
figure two levels down (Natural Resources Code § 40.203) is not. A second figure
in a parallel phrase takes the cap of the lead-in line across "or"; a cap on the
first of a list of amounts goes to the rest where each has its own measure (13
rows); a form printed flush left under "... the following form:" stays in its
subsection (26 rows); "the meanings assigned by this section" is a scope, a
scope said in one entry of a list is not given to the next, and a term defined
in two sentences keeps its scope (149 rows). A count's unit no longer takes in
"into", "could", "appointed", "own" and like words (183 rows). The note "the
clause is negated" is no longer put on a figure that describes what a rule "does
not apply to" (276 rows); "may not apply to" and "shall not apply to more than
one" keep it. Every changed row was read. Four quantity rows of seed 14 were
borderline and three carried a false negation note; counting them gives 10 of
200.

## Seed 13 and its repairs

The eight quantity faults of seed 13:

| What | Rows | Of 200 |
|---|---|---|
| A comparator the row lacked: "not later than 5 p.m. of the 45th day before" (Water Code § 55.103). Only "p.m. on the" was read | 1 | 0.5% |
| The same: "not later than the earlier of the 20th school day or ..." (Education Code § 28.0063). "the" after "the earlier of" hid it | 1 | 0.5% |
| The same: "up to and including 30 years" (Local Government Code § 152.906) | 1 | 0.5% |
| The same, a figure after a bare "or": "within three years after dishonor ... or 10 years after the date" (Business and Commerce Code § 3.118); "not exceed a total of $100,000 for a single organization or $100,000 for each member" (Occupations Code § 2001.451) | 2 | 1.0% |
| The wrong comparator: "at least equal to 120 percent" recorded as `=` (Estates Code § 1161.202) | 1 | 0.5% |
| A comparator that does not hold: "$300, if the largest building ..., plus $25 for each additional building" was given `<=` from the lead-in (Occupations Code § 2154.2025) | 1 | 0.5% |
| Kind: a "standard industrial classification code between 20 and 39" read as a count (Health and Safety Code § 370.003) | 1 | 0.5% |

The two definition faults were scopes that are stated and were recorded as unstated:
"The term \"certificates,\" as used in this section, includes ..." (Education
Code § 45.111(a)) and "For purposes of the application of Sections 2001.457(a)
and (b) to a unit under this section:" (Occupations Code § 2001.436(c)).

All ten are repaired. "5 p.m. of the" day is read as "on the" is (59 rows);
"at least equal to" is a floor (29 rows); "up to and including" is read (5 rows);
"the" may follow "the earlier of" and "the later of", and the second term takes
the comparator too (86 rows in all); a comparator carries across "or" between parallel
phrases and between two periods counted from the same kind of point (35 rows); a
classification code is not a count. A scope said after the term ("as used in this
section") or as "For purposes of ..." on the line above is now recorded (33
rows). Every changed row was read. That reading found four slips in the first
repairs, fixed before the sample: "the higher of the three-year average" was
given a bound; a "plus" term with a comma in its "if" clause kept its cap; a
second term lost the negation of the first; and lead-in rows under "the lesser
of:" did not all say so. One quantity row of seed 13 was borderline and one
carried a false negation note; counting them gives 10 of 200.

## Seed 12 and its repairs

The two quantity faults of seed 12:

| What | Rows | Of 200 |
|---|---|---|
| A negation not noted: "may not, before the 10th anniversary of the date of the conviction" (Agriculture Code § 122.102). One comma after "not" hid it | 1 | 0.5% |
| Kind: "a pressure exceeding 15 pounds per square inch" (Health and Safety Code § 755.001) read as a weight | 1 | 0.5% |

Both are repaired. A physical figure "per" a unit (a pressure, a concentration,
a flow) is now the kind `rate`, which also lets a comparator after it be read
("45 micrograms per deciliter or more"); 163 rows. Every changed row was read.
The 100 definition rows were right. Three quantity rows are borderline and were
passed ("at least once every two years", "at least once every three months",
"the later of the 10th day after ... or"); counting them gives 5 of 200 (2.5%;
1.1% to 5.7%). The paragraph of every sampled row was recomputed by the second
walk up the indentation, and all 300 agreed.

## Seed 11 and its repairs

The three quantity faults of seed 11:

| What | Rows | Of 200 |
|---|---|---|
| A comparator in the text that the row lacks: "a term that expires after the expiration of two years" (Special District Local Laws Code § 21.102). Seed 5 passed the same wording once (Estates Code § 356.552), which was too lenient; about 200 rows have it | 1 | 0.5% |
| Kind: "the local population of the housing finance corporation is ... less than 300,000" read as a count | 1 | 0.5% |
| A comparator that is not the figure's own: "not later than six months after the child's 18th birthday" puts `>` on the birthday, which is only what the six months run from. The seed 10 repair for possessives made this visible; 33 anniversaries and birthdays are read the same way | 1 | 0.5% |

The three definition faults: "securities" in Government Code § 855.301 goes on,
"An interest in a limited partnership or investment contract is considered a
security"; "housing development costs" in § 2306.271 goes on, "The costs may
include: ..."; and "qualified project" in Tax Code § 351.1015(j-1) states its
scope as "With respect to a local government corporation to which this
subsection applies" and is recorded as unstated. The other 97 rows were right.

Three quantity rows are borderline and were passed ("at least every five
years", "at least once every five years", "reached two years of cumulative
service"); counting them gives 6 of 200 (3.0%; 1.4% to 6.4%). The paragraph of
every sampled row was recomputed by the second walk up the indentation: 296 of
300 agreed, and each of the four that differ was looked at and is the second
walk's own case (history lines of the Constitution, a flush-left subdivision,
and a sentence that the walk leaves without a subsection).

All six faults of seed 11 were then repaired, and each sampled row was looked up
again and is right. The repairs changed 228 of the 88,709 quantity rows and added
4, for 88,713, and 5 definition rows. By repair:

| Repair | Rows it changed |
|---|---|
| "the expiration of", "the end of" and "the lapse of" may stand between a comparator and a period or a day. "before the expiration of 30 days" is `<=`, since the 30th day is still in time | 193 rows gain a comparator |
| A date or birthday that a period runs from ("six months after the child's 18th birthday") takes no comparator from the period | 21 rows |
| A population said as "the population of the district is more than 1,000" is a population | 14 counts become populations, 4 rows added |
| "prior to or after" is not read as "after" | with the above |
| A definition goes on with "The costs may include:" or "An interest in ... is considered a security" | 4 definitions |
| "With respect to a ... to which this subsection applies, the term" states the scope | 1 definition |

Every row that gained, lost or changed a comparator or kind was read before seed
12 was drawn. That reading found two slips in the first repairs, fixed before
the sample: a comma let "within 12 months, after the first anniversary" count as
a period running from the anniversary; and "before the expiration of" was first
given `<`, which the new comparator conflicts showed to be wrong. The repairs
added seven comparator conflicts and removed three (below), all read and none
newly confirmed, and changed no other report.

## Seed 10 and its repairs

The five quantity faults of seed 10:

| What | Rows | Of 200 |
|---|---|---|
| A "not" the row does not note: "No lease may be extended under this section for more than 390 days after" (the "No" that opens the sentence is not seen); "may not be less than the amount of money equal to the value of the consideration received or more than three times the amount" (the first bound has no figure for the "not" to be carried from) | 2 | 1.0% |
| A comparator in the text that the row lacks: "before the young adult's 21st birthday" | 1 | 0.5% |
| A comparator that is not the figure's own: "equal to the greater of $1,100 a month or $500 a month adjusted" read as `=`, where the benefit is at least the figure; the row does carry the note "the greater of" | 1 | 0.5% |
| Kind: "nor more than seven thousand, five hundred and ninety (7,590) according to the last preceding Federal Census" read as a count with the unit "according"; the first figure of the bracket is printed "not less then" and is not read, so there is no population to pair it with | 1 | 0.5% |

No row had a wrong value, anchor or paragraph. None of the five is a row an
earlier round met, though two have relations that were repaired: a population
"nor more than ... according to" (after seed 6, where the first figure is
read) and a term of "the greater of" (after seed 8, on a lead-in line). Three
of the wordings are not rare. 94 birthdays stand after "before", "after" or
"until" and a possessive and have no comparator; 30 rows are `=` on a term of
"equal to the greater of" or "the lesser of" within one line; and 64 rows
with a comparator and no negation note stand in a sentence that opens "No ...
may" or "No ... shall", some of them rightly ("No land may qualify ... unless
for at least three (3) successive years").

Two rows are borderline and were passed, as their like was in seeds 6 to 9:
"may not accept employment with that school district until the first
anniversary" is a bound said with "until" and has no comparator, and "after
becoming 18 years of age" is a bound said with a verb. Counting both as
faults would give 7 of 200 (3.5%; 1.7% to 7.0%); the same count for seed 9
was 8 of 200. Three rows carry a negation note that is a false alarm, and
were passed as their like was in seed 7: "will not complete more than one
action ... before the 10th anniversary" (the "not" goes with the count of
actions), "may not recommend ... a fee that existed on September 1, 1993", and
"This subsection does not apply to property acquired ... after January 1,
1997".

Of the 200 rows, 153 carry a comparator, three of them from a lead-in line,
ten with the negation note and two with a "not" carried from the bound before.
The paragraph of every sampled row was recomputed by the second walk up the
indentation: 297 of 300 agreed. Of the three that differ, one is a history
line at the foot of a section of the Constitution, which the parser rightly
puts in no paragraph, and two are the second walk's own mistakes: a line that
opens with two marks ("(b)(1)") and a subdivision set flush left in an article
of the Civil Statutes.

The three definition faults:

| What | Rows | Of 100 |
|---|---|---|
| Scope too narrow: Occupations Code § 551.003 opens "In Chapters 551-566:" and its entries are recorded under chapter 551 alone (the words are kept; all 54 entries of the section) | 1 | 1.0% |
| Scope not found: Transportation Code § 703.002 states it on the line above the list, "(a) In the Nonresident Violator Compact, the following words have the meaning indicated", and the entry is recorded as unstated | 1 | 1.0% |
| Extent: "obligor" in Finance Code § 343.204 goes on, "If more than one person is obligated to pay a loan, the term refers to those persons collectively", and the row stops at the first sentence | 1 | 1.0% |

The other 97 rows were right in term, scope, scope words, paragraph and
extent. The 100 are 83 "means", 8 "has the meaning", 4 "includes", 4 "does
not include" and 1 "have the meanings".

All eight faults of seed 10 were then repaired, and each sampled row was looked
up again and is right; none of the other rows of the seed 10 sample changed.
The repairs changed 266 of the 88,706 quantity rows and added 3, for 88,709,
and 66 definition rows. By repair:

| Repair | Rows it changed |
|---|---|
| A sentence that opens "No ... may" or "No ... shall" notes the negation, on the line and on a lead-in | about 100 rows gain the note |
| A possessive between the comparator and an ordinal ("before the young adult's 21st birthday") | about 100 birthdays and anniversaries gain a comparator |
| A term of "equal to the greater of" or "the lesser of" within one line is `>=` or `<=`; a figure multiplied by something, or a measure such as "five years of assessments", has none | about 50 rows |
| "not be less than the amount ... or more than three times" carries the "not" though the first bound has no figure | 11 rows |
| A misprinted "less then" or "more then" is a comparator, so the population bracket pairs | 3 rows added, 2 counts became populations |
| "In Chapters 551-566:" is recorded as the range, not chapter 551 | 54 definitions |
| "In the Nonresident Violator Compact, the following words have the meaning indicated" states the scope | 11 definitions |
| A definition goes on with "If ..., the term ..." | 1 definition |

Every row that gained or changed a comparator or note was read before seed 11
was drawn. That reading found three slips in the first repairs, fixed before the
sample: the lead-in terms of "the lesser of" lost their note; a possessive
phrase swallowed "an individual after the individual's"; and "$110 multiplied
by the number of years" was given `>=`. The repairs added nine rows to the
comparator conflicts (below), all read and none a fault, and changed no other
report.

## Seed 9 and its repairs

The six quantity faults of seed 9:

| What | Rows | Of 200 |
|---|---|---|
| A "not" the row does not note: "if indictment or information be not presented ... on or before the 180th day after"; "does not exceed by more than 20 percent" | 2 | 1.0% |
| A comparator that is not the figure's own: "may not exceed $125 plus: (1) $5 for each unit of capacity" read as `<=` on the $125 alone; "not later than 5 p.m. on the fifth day before" read as `=` from "on" | 2 | 1.0% |
| A comparator in the text that the row lacks: the second figure of "in an amount not less than $1 million or 10 percent of the amount contributed" | 1 | 0.5% |
| Anchor: the first figure of "not earlier than the 10th day or later than the 30th day after the date of the request" has none | 1 | 0.5% |

No row had a wrong value, kind, unit or paragraph. None of the six was a
wording that an earlier round met.

Two rows were borderline and were passed: "before completing 10 years of
cumulative service" is a bound said with a verb and has no comparator, as its
like had in seeds 6 to 8, and "an alcohol concentration of 0.04 or greater" is
recorded as a count with no unit, the parser having no kind for a
concentration. Counting both as faults would give 8 of 200 (4.0%; 2.0% to
7.7%); the same count for seed 8 was 9 of 200.

Of the 200 rows, 146 carried a comparator, two of them from a lead-in line and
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

One slip of the seed 8 repairs was
found after the round was drawn, while the repairs were being counted, and was
mended: five definitions of the compact in Insurance Code § 5002.001, each a
quoted entry set flush left, had moved from "Sec. 1" into the "(c)" above
them. Mending it changed those five rows and nothing else; none is in the
sample, the quantity rows and reports are byte for byte the same, and the same
seed draws the same 300 rows.

All six faults were then repaired, and each sampled row was looked up again
and is right; none of the other 294 rows of the seed 9 sample changed. The
repairs changed 259 of the 88,695 quantity rows and added 11, for 88,706. No
definition changed. By repair:

| Repair | Rows it changed |
|---|---|
| An "after" or "before" shared by two bounds goes to the first as well ("not earlier than the 10th day or later than the 30th day after", "at least 10 days but not more than 180 days before", "on or after the 46th day and before the 91st day after") | 192 rows |
| The first day of such a pair is read where it is written in words ("not earlier than the fifth day or later than the 30th day after"), and the "not" is then carried to the second | 11 new rows; 5 second bounds that were `>` or `=` are `<=` |
| A figure that is a term of a sum has no comparator ("may not exceed $125 plus: (1) $5 for each unit", "not to exceed $2,500, plus the cost of collateralization") | 24 rows, all `<=`, `<` or `=` before |
| "does not exceed by more than 20 percent" carries the negation note, and so does a comparator said twice under one "not" ("be not presented ... on or before the last day ... or on or before the 180th day after") | 23 rows (12 and 11) |
| A comparator before a clock time bounds the day ("not later than 5 p.m. on the fifth day before", "before noon on the first business day") | 12 rows, all `=` from "on" before |
| A comparator is carried across "or" from an amount to a percentage of something ("not less than $1 million or 10 percent of the amount contributed") | 5 rows |

The changed rows were read before seed 10 was drawn: every row that gained,
lost or changed a comparator or a note (67 rows) and the 11 new ones, and the
192 anchors by the words that join the two bounds (50 wordings, each looked
at) with 45 of the rows read in full. That reading found three things the
first repairs got wrong, fixed before the sample: the note for a comparator
said twice was put where the first comparator has its own "not" ("not more
than two years ... or more than seven"); a cap followed by a second head of
recovery lost its comparator ("a fine not to exceed $250, plus any
administrative fees"), so the rule is kept to a sum of amounts; and "not
earlier than 4 p.m. on the sixth day or later than 4 p.m. on the 10th day
after" came out `>=` on the 10th day, the sixth day not being read. One false
alarm of the new note is left: Local Government Code § 118.052, "Filing a
document not listed under this paragraph after the filing ... or after the
120th day after". Four of the five second bounds that turned to `<=` had been
wrong before and were in no sample ("not earlier than the fifth day or later
than the 30th day after" read as `>` on the 30th day). The repairs added two
rows to the comparator conflicts (below) and changed no other report.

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
| Comparator conflicts: gap at the figure | 105 | 105 | 48, and 2 open | 55 |
| Comparator conflicts: both sides include the figure | 148 | 148 | 15, in 10 sections | 133 |
| Comparator conflicts: same side, inclusive and exclusive | 177 | 177 | 19 | 158, of which 36 worded differently |
| Comparator conflicts: mixed (three or more comparators) | 62 | 62 | 8 | 54, of which 4 worded differently |
| Definitions: one term, two wordings, one scope | 24 | 24 | 20 | 4 |

The "both sides" rows were read in two passes: a random 30 first (4 confirmed;
a later parser fix for "on and after" removed one of the 30 from the report),
then the other 98 (6 confirmed), then the six the seed 6 repairs added (5
confirmed, below), the one the seed 7 repairs added, the four the seed 8
repairs added, the two the seed 9 repairs added, the three the seed 10 repairs
added, the one the seed 11 repairs added, the one the seed 13 repairs added, the
one the seed 15 repairs added and the three the seed 18 repairs added. Of the
133 that are not a fault, 118 set
figures for different things (the fine for a first offense "not more than
$500" and for a second "not less than $500") and 15 are one measure where the
two rules agree at the figure (a due date "not later than the 30th day" and an
alternative date "no earlier than the 30th day").

The "same side" rows pair an inclusive wording with an exclusive one ("not
later than the 30th day" and "before the 30th day"). All 177 and all 62 "mixed"
rows were read, the mixed ones occurrence by occurrence. A row is confirmed
only where the two wordings are two parts of one rule, so that the figure
itself is treated two ways: a deadline "not later than" a day whose
consequence falls on what is not done "before" it (12 rows), a definition and
the rule that uses it (4), bands that leave the figure out (6), and five
others. 40 rows are "worded differently": one measure in two separate rules,
inclusive in one and exclusive in the other (a child "younger than 26" and a
ward "26 years of age or younger"), which is a difference and not shown to be
a conflict. Of the rest, 74 agree at the figure ("may not exceed 75 cents" and
"if less than 75 cents"), 97 set figures for different things and 1 is one rule
worded the same way.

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

The seed 9 repairs added two rows, and neither is a fault. Each is a day that
gained the "before" or "after" of the second bound of its pair and now meets
another deadline at the same figure: Election Code § 254.154 (a reporting
period "through the 10th day before" election day in (c), a runoff report
"not earlier than the 10th day" before runoff election day in (e)) and Civil
Statutes art. 6243g-4 (a special election "not earlier than the 20th" day
after a declaration, an actuary hired "not later than the 20th day after" a
list is received). A third row, Insurance Code § 443.053, now quotes other
occurrences of its "10 days"; its verdict stands.

Reading those rows showed that one earlier verdict was wrong. Utilities Code
§ 34.0104(i) had been confirmed as a gap ("before the third anniversary" and
"after the third anniversary"); the second "after" says when the commission
may act, and a project completed on the anniversary is under (i)(2). The other
48 confirmed gap rows were then read a second time and stand. So of 49
verdicts of "confirmed" re-read, one was wrong (2%).

The seed 12 repairs added three rows and took two away. The two Red River
flows of Water Code § 46.013 moved from volume to rate: 1,000 cubic feet per
second stays confirmed, and 3,000, whose "or more" is now read, is a "mixed"
row where the rules agree at the figure. Special District Local Laws Code
§ 8870.102 (10,000 gallons per day) is new and not a fault.

The seed 13 repairs added one comparator conflict, which is not a fault: under
Election Code § 172.054(b) a filing is due "not later than 6 p.m. of the fifth
day" and a mailed one is late if received "later than 5 p.m." that day. They
also added one definition clash (Water Code § 26.131), an exclusion whose scope
is now read; it is not one of the kinds reviewed.

The seed 16 repairs moved one row from the "same side" report to "mixed"
(Natural Resources Code § 91.402, still confirmed) and added a gap row that is
not a fault (Water Code § 26.302) and a clash in one scope that is confirmed
(Natural Resources Code § 85.001, "pool"). The other ten clashes they added are
pointers or extensions, which are not reviewed.

The seed 18 repairs added six rows, and none is a fault: each is a period
between occurrences, now read ("at least once every five years"), meeting the
same figure elsewhere in the section. Two "mixed" rows gained that wording among
their examples; their verdicts stand.

## Table rows, after the merge into main

The 20 rounds above were drawn while the derived text dropped fee schedule rows
and HTML tables. `main` keeps them, and the parser run on that text (2026-12-16)
gives 89,170 quantities where it gave 88,656: every one of the 88,656 is still
there with the same kind, value, comparator and quote, and 514 are new, in 47
sections, all from schedule rows and table cells (money 216, percent 168,
counts 73, years 30, others 27). The candidate reports did not change, except
that 109 ladders are checked where 105 were and the "mixed" row for
Vernon's Civil Statutes art. 6243n-1 (10 years) gains a fourth wording from a
table in Sec. 12.01(f), which measures something else; its verdict stands.

One repair came with the new text. Natural Resources Code § 91.402(d) sets out a
division order "in substantially the following form and content:", and the
form's table now has a line "(Date)", which ended subsection (d) for the seven
quantities after it. "form and content:" and "form and substance:" now open a
form as "form:" does. Those seven rows have their "(d)" again and no other row
changed.

40 of the 514 new rows were drawn at random (Python `random.seed(7)`, not the
tool's `--sample`) and read against the text: `sample-table-rows.csv`. In all
40 the value and the comparator are what the text prints. 5 are faults by the
rule at the top of this file, all of one kind: the row is a count where the
column heading gives the unit (pounds overweight in Transportation Code
§§ 621.506 and 623.019, age at retirement in Government Code §§ 834.102 and
839.102). 3 more are percentages under "may not receive less than the
following percentages", read as `<` with the negation noted, as everywhere
else. This is one sample of 40 from the new rows only; it is not a twenty-first
round and is not in the table above.

## The Lean records, checked again (2026-12-22)

The Lean data dropped the unit, the paragraph, the anchor and the notes, so
"10 feet" and "10 miles" were the same record and "more than $5" under "may
not" read as a floor. Each record now carries them, with how the number is used
(an amount, a position counted from an event, a place on the calendar), and
`TxLaw/Quantities/Check.lean` checks more: a date is a day the calendar has, a
day of the month is 1 to 31, a position is a whole number from 1, and only a
row with a comparator is marked negated. That last check failed on 3 rows:
Government Code § 552.262(a) and Insurance Code § 1153.105(c) ("more than 30
percent higher ... than the presumptive rate", where the comparator had been
withdrawn because it bounds another amount) and Parks and Wildlife Code
§ 62.004 ("between one-half hour after sunset and ..."). The negation note was
left behind on a row with nothing to negate; it is now dropped there. No other
row of `quantities.csv` changed.

## What the parser still misses

- Negation at the level of the clause is noted, not applied: "may not charge
  more than $5" is `>` with the note "the clause is negated before the
  comparator" (3,886 rows carry it; the Lean data carries it as `negated`). "not more than $5" is `<=`. The note is
  sometimes a false alarm: "abated without a court order beginning on the 11th
  day after", "property ... not improved ... ceases ... on the third
  anniversary", and a description after a "No ... may". It can be missed where
  the "not" stands far back with another verb or a "who" clause between.
- Fee schedules and tables: a cell's figure is read, but a unit printed only in
  the column heading is not, so "less than 2,500" under "Pounds Overweight" and
  "less than 61" under "age at retirement" are counts (see "Table rows" above).
- Dates with no year ("March 1"), years alone ("the 2019 tax year"), clock
  times, ranges written with a hyphen ("10-15"), "2 or 3 days".
- A figure "per" a resident, a dosage unit, a flush or a lot stays an amount,
  and "10 barrels of oil or less per day" a volume.
- The second dimension of "at least 8.5 inches by 11 inches" has no
  comparator, nor has "the $500 maximum" or a figure restated in brackets
  ("seven per cent (7%)"). "one-half of one mile" is read as one mile, and
  nautical miles are recorded as miles.
- "whichever is greater" gives a floor, and "whichever is less" a cap, only to
  figures that are the one figure of an alternative in the same sentence.
- The unit of a count is the next one or two words: it can stop short of the
  noun ("two mental health experts"), and sometimes catches an
  adjective, a verb or a preposition ("one or more intermediate holding", "more
  than one inmate could").
- "X to Y" and "X through Y" carry a note and no comparator, except a
  population ("a population of 350,001 to 449,999"), where both ends are read.
- A comparator on a lead-in line is read where the figure opens its line or
  the lead-in says "the following amounts", "sums", "fees", "percentages" or
  "rates"; other lists under a comparator are not. A term of "the lesser of:"
  or "the greater of:" is `<=` or `>=` with a note; a term that goes on with
  "plus", "less", "multiplied by", "divided by" or "for each", and a list
  under "the sum of:" or "the total of:", has no comparator. On one line, a
  figure followed by "plus" and another amount has none either (24 rows); a
  cap followed by a second head of recovery keeps its own ("a fine not to
  exceed $250, plus any administrative fees").
- A comparator shared by two figures is carried across "and" or "or" where the
  second stands in a parallel phrase ("$100,000 for a single organization or
  $100,000 for each member"), across "(i) ... or (ii) ...", across "or" between
  two periods counted the same way ("within three years after dishonor or 10
  years after the date"), and from an amount to a percentage of something. It is
  A cap on the first of a list of amounts goes to the rest where each has its
  own measure; it is not carried down other lists. An "after" or "before" shared by two bounds goes to both
  where they are joined by "or", "and", "nor" or "but" ("not earlier than the
  10th day or later than the 30th day after the date of the request"; 192 rows),
  and not otherwise.
- Comparators said with other words are read one by one as they are met
  ("beyond", "in a greater percentage than", "a longer term than"); others
  will be out there. A deadline with a clock time, "not later than 5 p.m. on the fifth day before",
  takes the comparator before the hour (72 rows).
  "a maximum refund of $2,500,000" and "The minimum passing grade is 95
  percent" are read; "a maximum debt coverage ratio of 1.50 or higher" comes
  out `<=` with a note of the "or higher".
- A bare number is a count with no unit, whatever it measures ("an alcohol
  concentration of 0.04 or greater").
- A negation is not noted where "no" stands in a condition ("If no valid claim
  has been made ... within 65 days") or where a list of nouns follows a "does
  not" ("salable liquor, containers, or packages").
- "between two counties" is read as the low end of a range.
- "not to exceed a period of seven days, following the ... determination" is
  anchored "after".
- A comparator does not go down a list of days ("ending on the 150th day, the
  180th day, or the 210th day"), nor from "but not exceeding a total of:" to the
  items under it.
- Recall is not measured, for figures or for definitions.
- A bound said with a verb or with "until": "before reaching 18 years of
  age", "four years have not elapsed", "is limited to",
  "beginning 18 months after", "may not accept employment ... until the first
  anniversary".
- A number in words split by a comma is joined only where a bracketed figure
  after it agrees ("Four Thousand, Two Hundred Dollars ($4,200)"); without the
  figure it is read from the comma on.
- A paragraph follows the printed indentation. A mark printed flush left is
  placed by its sequence where the mark before it shows where it belongs (202
  rows in 27 sections). A flush-left line with no mark stays in the entry above
  it where that line ends in a colon, in a section of the Constitution, after
  "... the following form:" (or "form and content:", "form and substance:"), on a "where ..." line and when it opens with a
  quotation mark and is not a definition; elsewhere it ends the entry, so a
  continuation paragraph can lose its subsection.
- A ladder is found only where two or more two-sided bands share an end, and
  only where both ends are figures the parser reads. Population brackets and
  punishment ranges are left out on purpose.
- Scopes: a subchapter, subtitle or title is not marked in the derived text, so
  a term with such a scope is compared only with the other terms of its own
  section. 518 entries have no stated scope. A scope said as a purpose ("For
  purposes of the imposition of a hotel occupancy tax under this chapter,
  Chapter 351 or 352, or other law") is recorded as "purpose" with its words
  (45 entries) and is compared with nothing. A scope stated in other words than
  these is recorded as unstated.
- An inline definition is taken to end with its sentence and any "The term
  ..." or "If ..., the term ..." sentences after it, and with "The <term> may
  include" and "... is considered a <term>"; a sentence that goes on in other
  words is left out.
- The definition column holds the first 2,000 characters; 54 definitions are
  longer.
