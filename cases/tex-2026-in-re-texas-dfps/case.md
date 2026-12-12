# In re Texas Department of Family and Protective Services

- Court: Supreme Court of Texas (original proceeding, mandamus); Justice Busby;
  Justice Devine not participating
- Docket: 25-0663
- Date: 4 December 2026 (argued 4 November 2026)
- Opinion: `data/raw/scotx/2026-12-04/txt/250663.txt`

## Facts

Kincaid, a trustee, sued Sarah Denny and Doc's Drive-In Theatre over loans; Denny
pleaded limitations and subpoenaed nonparty DFPS about the 2017 and 2018 Adult
Protective Services investigations of reports that Denny and others were taking
advantage of the former trustee, Dr. Seaton. DFPS produced some
redacted records of the second and said the first had been purged. In 2024 Denny
moved to compel production for in camera review under Hum. Res. Code § 48.101,
and at the hearing also asked to depose DFPS employees. The trial court itself
raised a third-party forensic examiner and ordered DFPS to let that person
search APS files, produce records for in camera review and make employees
available. A DFPS witness testified that the records were not in the IMPACT
system and that a user's access cannot be limited. Copies of second-investigation
documents found in a legal assistant's email were produced again. The court of
appeals stayed the order, then denied relief without analysis.

## What the Court held

Mandamus conditionally granted as to the examiner's access, on three independent
grounds: (1) no party asked for a forensic examination; (2) it violated
§ 48.101(c); (3) the record met none of Weekley Homes, which applies to
nonparties too. No adequate appeal: DFPS is a nonparty, and the harm of
revealing the information cannot be undone.

## Formalization notes

- New block `HR.ApsConfidentiality` (§ 48.101(a)-(c)); court rules
  `ElectronicDiscovery` (Rules 171, 192.4, 196.4); precedent
  `ForensicDiscovery` (Brown, Weekley Homes, Shipman, Berry).
- The examiner is an arm of the court only if appointed master under Rule 171.
  That a court or master searching the records would not violate § 48.101 is
  assumed by the block; the Court assumed it "for the sake of argument" and did
  not decide it (footnote 2).
- Judgments taken as inputs: that nothing offered was a concrete failure to
  search or produce; that the information is sensitive; that depositions were a
  less intrusive means. The claims about unrequested discovery, the examiner's
  status and the two reasons appeal is inadequate restate those inputs through
  one-line rules.
- That Weekley Homes applies to a nonparty (rejecting Denny's contrary argument)
  is built in: `ForensicDiscovery.mayOrder` does not ask who owns the system.
- `mayOrder` tests the showings Weekley Homes requires. They are necessary, not
  sufficient: the benefit-and-burden balance of Rules 192.4 and 196.4 is not
  modeled.
- Tafel, cited for the mandamus standard, restates Walker and Prudential and
  adds no rule here.
- The day of the order is not stated; 1 January 2024 stands for 2024.

## Findings and doubts

- Recorded as `#disputed`: the opinion says a court may order disclosure of only
  the investigation files of § 48.101(a)(3), and that reports and reporter
  identities "may not be disclosed at all". Subsection (c) by its words reaches
  "confidential information", which (a) defines to include all three; the phrase
  "except as provided by this section" appears only in (a)(3), which is
  presumably the Court's reason (it describes (a)(3) as subject to "certain
  exceptions"). The point is not needed for the result, since no in camera review
  had been held.
- Berry, cited at 182 for a nonparty's lack of an appeal, is a court of appeals
  decision whose sentence concerns a nonparty witness, not a nonparty relator;
  it relies on City of Houston v. Chambers, which did concern a nonparty relator.
