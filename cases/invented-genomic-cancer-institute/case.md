# Invented example: a Texas cancer research institute that complies

**This is an invented example, not a decided case.** No court has held any of
it. The institute and the people do not exist.

## Facts (invented)

A nonprofit research institute does genome sequencing research in Texas. On and
around 1 June 2026:

- its sequencer and analysis software are made by a United States company with
  no tie to any listed country;
- it buys one chemical reagent from a company incorporated and headquartered in
  China;
- patients' sequence data is kept in the United States by a storage company,
  encrypted, access-restricted and logged, and cannot be reached from any listed
  country;
- it publishes a reference dataset from consenting Texans that anyone, in China
  or Russia too, may download; the copy is kept in the United States;
- on 15 December 2025 its attorney certified to the attorney general that it was
  in compliance.

A patient says her data's handling harmed her and claims $1,000.

## Results checked

1. Ch. 174 applies to the institute.
2. No violation of § 174.005: the reagent is neither a genome sequencer nor
   software, although its maker is one of the listed parties.
3. No violation of § 174.007: open data is excepted from (c), and it is stored
   in the United States.
4. The certification satisfies § 174.008 for 2025. The one for 2026 is due by
   31 December 2026 and is not yet asked about.
5. No civil penalty, and no private action under § 174.011.

## Formalization notes

- Block: `HS.GenomicAct`.
- "Inaccessible to any person located within" China and the other listed
  countries is taken as a fact about the patient data; a patient travelling
  there with a working login would change the answer.
- That the security measures are "reasonable" and "best practices" is not
  decided (`CaseLaw.reasonableSecurity`).
- "Open data" is not defined; a set published for anyone is taken to be it.
- Result 5 says nothing about other claims (negligence, contract, HIPAA
  complaints, other privacy statutes), which are not modelled.

Not legal advice.
