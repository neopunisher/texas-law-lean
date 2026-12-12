# Texas Commission on Environmental Quality v. Paxton

- Court: Supreme Court of Texas
- Docket: 23-0244
- Decided: 17 April 2026
- CourtListener cluster: 10844543
- Block: `TxLaw.Rules.GV.PublicInformationDeadlines`

## Facts (from the opinion)

TCEQ received Sierra Club's written Public Information Act request on Monday
1 July 2019. On 2 July TCEQ asked by email whether Sierra Club sought
confidential information; Sierra Club answered within minutes that it did.
4 July was a holiday; TCEQ was also closed on Friday 5 July. TCEQ asked the
Attorney General for a decision in a letter dated 17 July. Affidavits showed it
was deposited in the interagency mail on 17 July; the Attorney General received
it on 18 July. The Attorney General ruled it two days late (deadline 16 July).

## What the court decided

The court of appeals held the request for a decision untimely. The Supreme
Court reversed: the ten business days ran from 2 July (a good-faith narrowing
inquiry, *City of Dallas v. Abbott*), and the interagency-mail evidence made
the 17 July deposit count. It did not decide whether 5 July was a business day.

> "Because TCEQ didn’t blow the ten-business-day deadline, we
> reverse and remand for further proceedings."

Results checked:

1. OAG's count gives 16 July.
2. From 2 July with 5 July a business day, the deadline is 17 July.
3. The letter deposited on 17 July is timely (§ 552.308(b)).
4. The court of appeals' "untimely" is wrong.
5. Footnote 2: any two of TCEQ's three points suffice, no one alone does, and
   all three give one day to spare.

## Formalization notes

- **The restart on 2 July is an input.** The block does not model § 552.222 or
  *City of Dallas*, so the day the clock starts is given to it (`july2`). The
  claims test the counting and the mail rule, not the narrowing holding. The
  claims that start on 1 July show what the other side of that question gives.
- **5 July is an input** (the calendar). The court left it open, so both
  calendars are used.
- Day numbers: the block takes `n % 7 = 0` as Monday; `d2019` adds 2 to the
  harness day number to match, checked by an `example`.
- `interagencyMail`, `interagencyDeposit` come from the affidavits. `mustEfile`
  is false: nothing says § 552.3031 then required electronic filing.
- The block has no dated text for §§ 552.301 or 552.308, so claims about 2019
  events read today's sections and may be reported stale. § 552.0031 (2023),
  which now defines "business day", enters only through the calendar.
- Not modelled: § 552.302's presumption, § 552.301(f) reconsideration (the
  court read it as not barring TCEQ's request for correction).

Not legal advice.
