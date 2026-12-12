# Invented example: a mail-in DNA kit company

**This is an invented example, not a decided case.** No court has held any of
it. The company and the people do not exist.

## Facts (invented)

A company sells saliva kits online to the public, including Texas residents,
and reports ancestry and health results. In March 2025:

- it gives a customer's test results to a police department that served a
  warrant; the customer was not asked;
- it gives another customer's genetic data to a life insurer on the customer's
  spoken "yes";
- it lets an advertising partner market to customers on the strength of their
  genetic data;
- its privacy notice and access and deletion tools are in place, but there is
  no way to have the saliva sample destroyed.

A second business takes the same kind of samples only when a physician orders
the test.

## Results checked

1. The company is a direct-to-consumer genetic testing company and ch. 503A
   applies to it; it does not apply to testing offered through a health care
   provider.
2. The disclosure on a warrant is not prohibited by § 503A.007(a), although
   § 503A.003 read alone forbids it (no express consent).
3. The disclosure to the life insurer without a writing is prohibited.
4. The missing destruction process violates § 503A.005(c)(3).
5. Three violations carry a civil penalty of at most $7,500.

## Formalization notes

- Block: `BC.GeneticTesting`.
- Result 2 rests on `CaseLaw.specificPermissionControls`, which no court has
  decided. The block states both answers.
- The advertising partner: § 503A.006(a)(3) does not name third-party marketing
  on the genetic data. If the company *transfers* the data to the partner it
  needs separate express consent under (a)(1)(A). The facts do not say whether
  it transfers anything.
- "Each violation" is counted as three here (the insurer, the missing process,
  and one assumed further violation); how violations are counted is not
  decided by the text.
- Not modelled: HIPAA, federal research rules, ch. 541.

## Plain-words duties (a direct-to-consumer DNA company with Texas customers)

- Treat the sample and the results as the customer's property; keep results
  confidential.
- Publish a short privacy overview and a full privacy notice; tell each person
  before collecting how the data is used, who sees results and how it is shared.
- Offer access, deletion of account and data, and destruction of the sample.
- Get separate express consent before giving data to anyone but vendors, using
  it for another purpose, or keeping the sample; informed consent too for
  research; express consent before marketing on it.
- Give police data only on express written consent, a warrant or other valid
  legal process. Never give it to an insurer or employer without written consent.
- Keep deidentified data deidentified, say so publicly, and bind recipients.
- The attorney general can recover up to $2,500 a violation, with fees.

Not legal advice.
