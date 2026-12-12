# In re State of Texas

- Court: Supreme Court of Texas, No. 20-0394, delivered 27 May 2020 (602 S.W.3d 549); Hecht, C.J., for the Court; Guzman, J., concurring; Boyd and Bland, JJ., concurring in the judgment
- Sources: the Court's opinion and concurrences as posted by txcourts.gov; CourtListener opinion 10485019 (Bland, J.)
- Block: `TxLaw.Rules.EL.MailBallotEligibility` (§§ 5 and, for eligibility, 1–4)

It is contested because it decided whether, during the COVID-19 pandemic, lack
of immunity was by itself a "disability" that let a Texas voter under 65 vote by
mail.

## Facts

This was an original mandamus proceeding, so there is no particular voter. The
Texas Democratic Party and voters sued in Travis County; on 17 April 2020 the
district court temporarily enjoined the county from rejecting mail ballots that
claimed a disability due to the presence of COVID-19, stating that "any voters
without established immunity meet the plain language definition of disability".
The State asked the Supreme Court to direct several county clerks and election
administrators not to send mail ballots on that basis. The elections ahead were
the July 2020 primary runoff and the November 2020 general election.

## What the court held (results checked)

1. "We agree with the State that a voter's lack of immunity to COVID-19,
   without more, is not a 'disability' as defined by the Election Code."
2. It is not a "physical condition" under § 82.002(a): "A lack of immunity to
   COVID-19, though certainly physical, is not an abnormal or distinguishing
   condition."
3. "Likelihood" means a probability. The parties agreed that mental or emotional
   states, including generalized fear, are excluded.
4. A voter may consider aspects of health and health history that are physical
   conditions; the decision to apply on a disability is the voter's, subject to
   a correct understanding of the statute.
5. Mandamus was denied: clerks have no duty to look beyond the application, and
   the Court expected officials to follow its reading.
6. Concurring in the judgment, two Justices would have held that lack of
   immunity can be (Boyd) or is (Bland) a physical condition, while requiring a
   likelihood of injury.

## Formalization notes

- Governing date: 14 July 2020. The statute then was the pre-H.B. 3920 text
  (`eligibleOn` picks it): no statement under (c), and former (b) on childbirth.
- The voters are described, not found. `probablyInjured` is a finding of fact
  that the voter makes in the first instance. The Court also said that "a lack of
  immunity alone could not be a likely cause of injury to health from voting in
  person"; a claim resting on that would pass on any reading of "physical
  condition", so the main claim uses `immunityOnly`, which sets the finding true
  (as the trial court did) and leaves the holding about "physical condition" to
  decide it. `noImmunity` leaves it false.
- Under-65 birth date, at home and not in jail, so that only § 82.002 can
  qualify the voter.
- The early voting period is not in the opinion and decides nothing here; the
  runoff is given 30 June through 10 July 2020 (from the 14th through the fourth
  day before election day).
- The report marks every claim stale because `MailBallotEligibility` also heads
  § 84.007, amended on 1 September 2021 (H.B. 3107, only subsection (e), an
  e-mail address the block does not model). The claims use the dated rule for
  § 82.002; `#guard` lines in `Case.lean` and theorems in the block keep them
  tested.
- Not modelled: mandamus, the duty of clerks, the constitutional claims in the
  parallel federal litigation.

## Analysis

The block gives the majority's results. The disagreement in the case is between
the majority and two Justices concurring in the judgment; it is not recorded as a
dispute with the text, because "physical condition" is not defined. Both readings
are stated (`physicalCondition`, `physicalConditionBroad`); the majority's
governs. The
2021 amendment added the last sentences of what is now § 82.002(b) and the (c)
statement, and did not define "physical condition".

This is not legal advice.
