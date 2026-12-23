# Reed v. Goertz

Supreme Court of the United States. 598 U.S. 230 (2023), No. 21-442, argued October 11, 2022, decided April 19, 2023. Opinion: Kavanaugh, J., for six Justices; Thomas, J., and Alito, J. (joined by Gorsuch, J.) dissenting. Text read from Cornell LII (`law.cornell.edu/supremecourt/text/21-442`).

## Facts

From the opinion.

- A Texas jury found Rodney Reed guilty of the 1996 murder of Stacey Stites; the Court of Criminal Appeals affirmed the conviction and death sentence.
- In 2014 Reed moved in state court under Tex. Code Crim. Proc. arts. 64.01–64.05 for DNA testing of more than 40 items, including the belt used to strangle Stites. The prosecutor, Bryan Goertz, agreed to test some items and opposed the rest.
- The trial court denied the motion, in part because many items, the belt among them, lacked an adequate chain of custody, and because Reed did not show he would have been acquitted on exculpatory results.
- The Court of Criminal Appeals affirmed and later denied rehearing.
- Reed then sued under 42 U.S.C. § 1983 claiming Texas's DNA testing law denied procedural due process. The Western District of Texas dismissed; the Fifth Circuit affirmed because the suit came more than two years after the trial court's denial.
- The parties agreed the limitations period is two years (Texas's personal-injury period, borrowed for § 1983).

## What the court held (results checked)

1. The § 1983 limitations period is two years (agreed by the parties; the Texas period in CPRC § 16.003(a)).
2. The period began when the state litigation ended, at the Court of Criminal Appeals' denial of rehearing, not at the trial court's denial; the Fifth Circuit was reversed.
3. Counted from the trial court's denial the suit would have been late (the Fifth Circuit's premise), counted from the rehearing denial it was timely.

## Formalization notes

- **Dates.** The opinion gives no dates for the denial, the appeal, the rehearing or the federal filing, only the order of events and that the federal suit came "more than two years" after the trial court's denial. The dates in `Case.lean` are **stand-ins** that respect that order: they are not the real dates, and nothing here depends on them beyond "more than two years after the first, less than two years after the second".
- Block: `CP.CivilLimitations` for the two-year period. The § 1983 claim is entered as a personal injury action (§ 16.003(a)); whether a federal accrual rule governs is federal law and not modelled: the accrual days are inputs, as the Court chose them.
- The merits of Reed's due process claim, standing, sovereign immunity and Rooker-Feldman were decided for Reed on threshold grounds and are not modelled. `CR.DnaTesting` (art. 64) was looked at and not used: the Court did not decide whether the state courts applied art. 64 rightly.
- Not legal advice.
