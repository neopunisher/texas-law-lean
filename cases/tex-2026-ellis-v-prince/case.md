# Ellis v. Prince

Supreme Court of Texas, No. 25-0939, per curiam, December 4, 2026.
Opinion: `data/raw/scotx/2026-12-04/txt/250939pc.txt`.

## Facts

H.D.E., eight, had a toe crushed and partially amputated at a ballet class on
October 18, 2024. Her father, not a lawyer, sued as next friend and sought to
represent her himself. The trial court struck his pleadings and dismissed. The
court of appeals affirmed on August 14, 2025, modifying the dismissal to be
without prejudice. He filed an "Emergency Motion to Vacate Judgment" on
October 9 (denied October 13), a motion for en banc reconsideration on October
14, and a petition for review on October 22. He filed no motion to extend the
time for the petition. The Court granted the petition.

## What was decided

The petition was untimely: motions for rehearing or en banc reconsideration
were due August 29, late motions do not move the 45-day petition deadline even
within the court of appeals' plenary power, and *Hartman* rested on a gap the
2021 amendment of Rule 49.5 filled. Losing the claim does not excuse the
lateness, at least here (dismissal without prejudice, and a minor). The petition
was dismissed as improvidently granted. The question the Court had granted
review to answer (may a parent who is not a lawyer represent his child?) was not
reached.

## Formalization notes

* `TxLaw/CourtRules/PetitionForReview.lean` (TRAP 4.1(a), 49.1, 49.5, 49.9,
  53.7, 56.1(d)) and `TxLaw/Precedent/PetitionDeadline.lean` (*Hartman*,
  *Locke*, both taken from this opinion; neither text is on disk).
* `Rules/CP/CivilLimitations` computes the tolling the opinion cites
  (§§ 16.001, 16.003). The child's birthday is not stated; the earliest 18th
  birthday consistent with her age was used. The block gives October 18, 2026 as
  an adult's last day; that is a Sunday, so § 16.072 would carry it to Monday,
  October 19. Either way it is before the decision.
* "Plenary power through October 13" is 60 days after judgment (TRAP 19.1(a)),
  used only for the *Hartman* comparison. The opinion does not say whether
  *Hartman* would in fact have saved this petition; the computation shows it
  would only if the emergency motion counted as a motion for en banc
  reconsideration.
* Legal holidays: none falls on a day that decides anything here.
* `excusedForLostClaim` states the holding for the two circumstances the Court
  named, so "the late filing is not excused" applies the holding and does not
  derive it. Only whether the claim survives is computed. That a lost claim does
  not excuse lateness is the Court's judgment, entered as a rule.

## Doubts about the opinion

* It says August 29 was the day to file a motion "or to seek an extension of
  time" to do so. Rule 49.9 allows the extension motion up to 15 days **after**
  the last filing date, here September 15, 2025. Nothing turns on it, since
  nothing was filed until October 9.
