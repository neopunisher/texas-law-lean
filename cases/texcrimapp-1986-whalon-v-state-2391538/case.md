# Whalon v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 19 February 1986 (725 S.W.2d 181); rehearing denied 8 October 1986
- CourtListener cluster: 2391538
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Whalon was arrested on 16 December 1979 and convicted by a jury of felony theft
of property worth $200 or more but less than $10,000. The indictment alleged one
prior felony, a 1968 robbery by assault with a firearm, to which he pleaded
true. The jury assessed 20 years.

## What the court held

Affirmed; rehearing overruled. The speedy trial complaints failed. On
rehearing, answering a complaint about a misdemeanor theft judgment admitted at
punishment, the court found any error harmless in part because the robbery plea
set the range by itself:

> "This alone authorized his punishment for a second-degree felony."

Results checked:

1. Third degree theft with one prior felony is punished as a second degree
   felony (§ 12.42(a)).
2. The 20 years assessed fit that range and not the unenhanced one.

## Formalization notes

- Governing date: the offense; the arrest day, 16 December 1979, stands in.
- `grade := .third` is not stated in this opinion. It is the grade former
  § 31.03 gave theft of $200 or more but less than $10,000 (*Ex parte
  Gonzales*, 707 S.W.2d 570, says the same of a 1978 indictment). The Theft
  block has no text before 1994 to compute it.
- The dated rule `punishmentOn` gives nothing before 1 September 1994, so the
  claims read `punishment` (today's text). In 1979 § 12.42(a) spoke of a third
  degree felony with a prior felony conviction and gave a second degree
  felony, the same result. The checker marks all three claims stale for this
  reason.
- The speedy trial questions (former art. 32A.02) are not computed by any block.

Not legal advice.
