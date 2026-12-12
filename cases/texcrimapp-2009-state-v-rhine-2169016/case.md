# State v. Rhine

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0912-08
- Decided: 23 September 2009 (297 S.W.3d 301)
- CourtListener cluster: 2169016
- Also in the sample as clusters 2941549 and 2941551 (the same decision)
- Block: `TxLaw.Rules.WA.CleanAirActOffenses`

## Facts (from the opinion)

Rhine admitted to a county fire marshal that he started a fire on 8 July 2005 in
Northlake, Texas. The material burned included crossties, fiberglass, tires and
PVC pipe. An information filed 12 December 2006 alleged that he intentionally or
knowingly caused or allowed outdoor burning of domestic and non-domestic waste,
in violation of a rule adopted under Health and Safety Code ch. 382 (30 TAC
§ 111.201), not authorized by the commission or by an exception. The trial court
quashed the information as resting on an unconstitutional delegation; the court
of appeals reversed.

## What the court decided

Affirmed: Health and Safety Code § 382.018(a) is a constitutional delegation. On
the way it classified the offense under Water Code § 7.177(a)(5): punishable by
up to 180 days in jail under § 7.187(2)(C), so a Class B misdemeanor under Penal
Code § 12.41, and therefore a penal statute.

> "§ 7.177(a)(5), it is a Class B misdemeanor."

Results checked:

1. The alleged conduct is an offense under § 7.177(a)(5).
2. An individual is punishable by up to 180 days in jail.
3. The fine is $1,000 to $50,000.

## Formalization notes

- Governing date: the fire, 8 July 2005.
- The case came up on a motion to quash. `alleged` is the conduct as the
  information pleads it (`mental := .knowing`, `violatesListed := true`), not a
  finding. Claim 1 therefore tests only that such conduct is what § 7.177(a)
  reaches. Claims 2 and 3 test which paragraphs of § 7.187 the section picks.
- No prior conviction is mentioned, so § 7.188 doubling is not applied.
- The court's last step, Class B under Penal Code § 12.41(2) (confinement in jail
  affixed to an offense outside the code), is not computed by this block and is
  not claimed.
- The constitutional question (separation of powers) is not modelled.
- Text in force: in 2005 § 7.187 had no subsections (a) and (b); the opinion
  quotes it as "(1) a fine ... (2) confinement". The block reads today's text.
  Its source note shows amendments in 2009 (H.B. 857, effective 1 September
  2009) and 2017. The fine and confinement paragraphs used here are the same as
  the opinion quotes.
- Today's § 7.187(b) grades outdoor burning under Health and Safety Code
  § 382.018 by itself: `burningGrade { now := { list2 := true } }` is Class C for
  a first violation involving treated lumber, plastics or rubber. That is not the
  law the court applied to a 2005 fire, and the block has no dated version of
  § 7.187, so the burning rules are not claimed here.
- The checker does not mark these claims stale: `results/section-amendments.csv`
  has one row for WA 7.187, dated 1 September 1997 (with H.B. 857 attached), and
  none for the 2009 or 2017 amendments.
