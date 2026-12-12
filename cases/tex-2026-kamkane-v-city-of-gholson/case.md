# KamKane Enterprises, LLC v. City of Gholson

Supreme Court of Texas, No. 26-0391, per curiam, December 4, 2026 (Devine, J.,
not participating). Opinion: `data/raw/scotx/2026-12-04/txt/260391pc.txt`.

## Facts

KamKane sued the City and its officials over an ordinance it calls a zoning
regulation, invalid for want of a comprehensive zoning plan; the City calls it a
non-zoning exercise of home-rule authority. Both sides moved for summary
judgment on the characterization; the trial court denied both. On an agreed
motion it permitted an appeal, identifying that question and finding a
substantial ground for difference of opinion and material advancement. The
court of appeals refused the appeal on April 2, 2026: the trial court had made
no substantive ruling on the question.

## What was decided

§ 51.014(d)(1) asks for an order that "involves" a controlling question of law,
not one that decides it. An unexplained denial of summary judgment sought on the
question involves it. The court of appeals was directed to accept the appeal.

## Formalization notes

* The "involves" rule is `involves` in `TxLaw/Precedent/PermissiveAppeal.lean`;
  it is the step this opinion takes. It returns no answer for an order that
  neither states a position nor denies summary judgment sought on the question.
* `Rules/CP/AppellateJurisdiction` computes the rest. Its `d1` needs one of
  three particular grounds (courts disagree, the ruling is at odds with binding
  precedent, first impression). The opinion records only the trial court's
  finding, agreed by the parties, so the claim is made under each of the three.
  A finding resting on some other ground would not be reproduced by the block:
  the statute says only "substantial ground for difference of opinion".
* The trial court's and application's dates are not in the opinion;
  placeholders are used.
* Whether the court of appeals in the permissive appeal stays or does anything
  else is not at issue. TRCP 168 is not claimed: the opinion does not say whether
  the permission was in the order appealed or a separate order, and no one raised it.

## Doubts about the opinion

* The introduction says "we reverse"; the decretal paragraph says the court of
  appeals' opinion is "vacated".
* § 51.014(f) says an appellate court "**may** accept" a permitted appeal, and
  § 51.014(h) says the Supreme Court "may" direct acceptance. The Court directs
  it without discussing the court of appeals' discretion. The computation shows
  only that the Court was permitted to, not that it had to.
