# Wages v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 15 November 1978 (docket number not in the text held)
- CourtListener cluster: 1773842
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders` (§ 12.42(a))

## Facts (from the opinion)

On 10 March 1977 Wages pleaded guilty to felony theft. The indictment alleged
three takings of cash on 11, 12 and 13 June 1976, each over $20 and under $200,
in one scheme and continuing course of conduct, aggregated under § 31.09 to over
$200 and under $10,000. It alleged a 1963 burglary conviction and a 1971 heroin
possession conviction; the State abandoned the second, and he pleaded true to
one prior. Punishment: fifteen years and one day.

## What the court held

Affirmed. The three misdemeanor amounts were properly aggregated into a third
degree felony, and enhancing that felony under § 12.42(a) was not cruel and
unusual punishment.

> "the enhancement of that conviction did not constitute cruel and unusual punishment"

Result checked: a third degree felony with one prior felony conviction is
punished as a second degree felony, whose range takes in fifteen years and a
day. The severance, effective-assistance and ten-days-to-prepare grounds are not
computed by a block.

## Formalization notes

- `grade := .third` is the grade of the aggregated theft as charged and admitted:
  three takings totalling at least $200 and under $10,000 (1974 § 31.03(d)(4)(A)).
  It is an input, not a result tested here. The theft block has no 1974 value
  bands, and the single amounts are not stated, so neither the aggregation
  (`Theft.aggregate`) nor the grade is claimed.
- One prior, the 1963 burglary, a felony other than a state jail felony (a
  category that did not then exist). The second allegation was abandoned and is
  left out.
- The prior's dates do not matter to § 12.42(a) and are left at their defaults.
- The claims read today's § 12.42(a); the dated rules start at 1 September 1994,
  so they are reported as stale.
