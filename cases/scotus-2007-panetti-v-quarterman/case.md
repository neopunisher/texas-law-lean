# Panetti v. Quarterman

Supreme Court of the United States. 551 U.S. 930 (June 28, 2007), No. 06-6407.

The case is contested because it asks whether a person with a documented
delusional illness, who can state the reason the State gives for executing him,
understands that reason enough to be executed.

## Facts

From the Court's opinion, and the orders of the Court of Criminal Appeals.

- In 1992 the petitioner shot and killed his estranged wife's parents. He was
  convicted of capital murder and sentenced to death in 1995.
- On October 31, 2003 the trial court set execution for February 5, 2004. On
  December 10, 2003 counsel moved under art. 46.05, claiming incompetency. The
  motion was denied without a hearing; the Court of Criminal Appeals dismissed
  the appeal for lack of jurisdiction (*Ex parte Panetti*, No. 74,868, Jan. 28,
  2004).
- Proceedings followed in which two experts were appointed and the state court
  found him competent.
- The federal District Court found that he was aware he committed the murders,
  that he would be executed, and that the State's stated reason was the murders.
  Expert testimony was that he believed the stated reason was a sham and the
  State wanted to stop him from preaching. The Fifth Circuit held the findings of
  awareness enough.
- In 2014, with execution set for December 3, counsel filed on November 14 a
  "renewed motion" for a stay, counsel and funds. The Court of Criminal Appeals
  dismissed the appeal for lack of jurisdiction (*Panetti v. State*, No.
  AP-77,049, Nov. 25, 2014).

## What the court held (results checked)

The Fifth Circuit's standard was "too restrictive" under the Eighth Amendment:
awareness of the State's reason is not the same as a rational understanding of
it. The judgment was reversed and remanded. The Court did not itself decide
whether he was competent; it also held the state court's procedures inadequate.

Later history, not from an opinion and not checked: in September 2023 a federal
district court found him not competent to be executed, and he died on May 26,
2025 (https://deathpenaltyinfo.org/scott-panetti-prisoner-in-landmark-competency-case-dies-on-texas-death-row-of-natural-causes).

## Formalization notes

- `rationalUnderstanding` is left open (both values are checked): the District
  Court "refrained from making definitive findings of fact" on how the claimed
  delusions affected it.
- The findings do not mention that the execution is imminent; (h)(1) is entered
  as met.
- The Court declined to "set down a rule governing all competency
  determinations". The block's reading that (h)(2) asks for a rational
  understanding goes no further than rejecting awareness as sufficient.
- The 2014 renewed motion was held not to be an art. 46.05 motion. That is the
  court's legal conclusion, so no claim is made from it; only the (l-1) date
  arithmetic is checked.
- That two experts were appointed (February 2004) is consistent with art.
  46.05(f); it follows from a finding of a substantial showing, which is not a
  fact a claim can test.
- The offense was in 1992. `PE.CapitalMurder` starts at 1 September 1994, so no
  claim is made about the grade of the offense.
- The 2014 order of the Court of Criminal Appeals gives the first execution date
  as February 2, 2004; the Supreme Court's opinion gives February 5. February 5
  is used; the results are the same.
- What due process requires of the hearing is not modelled: no Texas article
  states it.

## Analysis

All claims are proved, and the result the Court rejected does not follow from the
rules. Article 46.05(h) says "understand" and nothing about rational
understanding; the block's main reading follows the Court's rejection of
awareness alone, and the awareness reading is kept beside it
(`rationalUnderstandingRequired`). The words "does not
understand: (1) … and (2) …" can also be read two ways (`either_or_neither`).

The 2004 dismissal follows from the text then in force: before 1 September 2007
the record went to the Court of Criminal Appeals only on a finding of
incompetency. Today a party may have a denial reviewed, unless the motion was
filed on or after the 20th day before the execution date.
