# Invented example: a Texas sequencing lab with an offshore backup

**This is an invented example, not a decided case.** No court has held any of
it. The company and the people do not exist.

## Facts (invented)

A for-profit company, formed and headquartered in the United States, runs a
genome sequencing laboratory in Texas. On and around 1 June 2026:

- it sequences patients' samples on a sequencer made by a company that is
  incorporated, headquartered, run and owned in China;
- its analysis software was written for it by a United States company that the
  Chinese company owns and controls;
- its main copy of the sequence data is in the United States; a storage company
  keeps a backup copy in Hong Kong, encrypted, access-restricted and logged,
  which the storage company's Hong Kong staff can open;
- it filed under Chapter 11 on 2 March 2026, and its plan sells the Texans'
  sequence data to that United States subsidiary;
- it filed no compliance certification with the attorney general in 2025.

A Texas patient whose sample went through the sequencer and whose data is in
the backup and in the sale says she was harmed: $8,000 actual damages. The
factfinder would fix $12,000 statutory damages; costs and fees are $5,000. A
second person, who only bought a test kit, complains of the same things.

## Results checked

1. Ch. 174 applies to the lab.
2. Using the sequencer and the software violates § 174.005 (the software's
   producer is reached only by item (4)).
3. The Hong Kong backup violates § 174.007(a) and (c), not (b).
4. The plan sale violates § 174.006.
5. The missing 2025 certification violates § 174.008.
6. Six violations: $60,000 civil penalty, before expenses (§ 174.010).
7. The patient may sue and obtains $17,000; the kit buyer may not (§ 174.011).

## Formalization notes

- Block: `HS.GenomicAct`. Looked at and left out: `BC.GeneticTesting` (ch. 503A
  governs direct-to-consumer testing companies and could also bear on the kit
  buyer; the facts do not say the lab is one).
- Governing date: 1 June 2026, after the Act took effect (1 September 2025); the
  bankruptcy filing of 2 March 2026 is after it too (Act § 2(b)).
- Hong Kong is within China on the list in 15 C.F.R. § 791.4(a)(1).
- The count of six assumes one violation for each product, each duty broken for
  each dataset, each sale and each missed year (`CaseLaw.countingViolations`).
  "Each violation" could as well mean each resident, record or day, which would
  give a far larger figure.
- Result 3 counts the security measures present as enough for (b); whether they
  are "reasonable" and "best practices" is open (`CaseLaw.reasonableSecurity`).
- The patient's count of four includes the bankruptcy sale, on the assumption
  that it is a "use" of her data (`CaseLaw.transferIsUse`). Without it the
  ceiling is $15,000; the $12,000 found is still under it.
- The amount of statutory damages (up to the ceiling) is the factfinder's; the
  chapter gives no factors. $12,000 is an invented input.
- That she was "harmed", and that the harm came from these acts, is assumed.
- Not modelled: whether federal bankruptcy law displaces § 174.006; HIPAA;
  other Texas privacy statutes; limitations.

Not legal advice.
