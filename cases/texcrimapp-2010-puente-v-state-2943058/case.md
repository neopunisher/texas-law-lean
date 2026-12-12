# Puente v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0364-10
- Decided: 22 September 2010
- CourtListener cluster: 2943058
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Indicted for aggravated sexual assault of a child: penetration of the anus of
J.C., "a child younger than six years of age", with a finger. To allow an agreed
21-year sentence, below the 25-year minimum, the parties meant to amend the
indictment, but only the written judicial confession was altered (by striking
"a child younger than six years of age"). The trial court found him guilty and
assessed 21 years. The court of appeals held the amendment reduced the charge to
second-degree sexual assault (20-year maximum), so the sentence was illegal.

## What the court held

Reversed: altering a confession does not amend an indictment. The indictment as
it stood charged a first-degree felony with a 25-year minimum and also
authorized conviction of the unenhanced lesser offense (child under 14).

> "Therefore, the appellant's sentence was authorized"

Results checked:

1. Anal penetration of a child under six: first degree, 25-year minimum.
2. The lesser included allegation (child under 14): first degree, 5-year
   minimum, so 21 years is within range.
3. (Footnote 6) A "child" with no allegation of under 14: second-degree sexual
   assault only.
4. (Footnote 6) With neither child age nor lack of consent alleged: no offense.

## Formalization notes

- Governing date: the offense date is not in the opinion. The plea was in
  October 2008 and the indictment pleaded the under-six minimum, added
  1 September 2007, so 1 January 2008 is used.
- `victimAge := 5` stands for "younger than six". The lesser allegations are
  represented by ages that satisfy only them: 13 for "younger than 14", 16 for
  "a child", 30 for no age alleged. These model what a pleading alleges, not
  J.C.'s real age.
- The holding that decided the case (arts. 28.10 and 28.11: a confession is not
  a charging instrument) is not computed by any block.
- `monthsActorOlder := 120` (an adult, far more than three years older). The
  opinion gives no age for appellant, but he was prosecuted as an adult; with
  the field's default of 0 the age defense of § 22.011(e)(2) would answer the
  footnote 6 charge for a 16-year-old.
- The statement's "with finger" penetration is `penetratedAnus`.
