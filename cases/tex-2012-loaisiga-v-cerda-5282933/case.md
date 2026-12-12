# Loaisiga v. Cerda

- Court: Supreme Court of Texas, 379 S.W.3d 248
- Decided: 31 August 2012
- CourtListener cluster: 5282933
- Blocks: `TxLaw.Rules.CP.AppellateJurisdiction`, `TxLaw.Rules.CP.CommonClaims`

## Facts (from the opinion)

Two women sued Dr. Loaisiga, his professional association and a clinic,
alleging that he groped their breasts while examining them for sinus and flu
symptoms. Within 120 days of filing they served reports by Dr. Kilgore, a
family practitioner, who had reviewed only the petition and stated that if the
allegations were true the acts were not within any appropriate standard of
care, were an assault and harmed the plaintiffs; a supplemental report (3
September 2009) applied the opinions to the association. The defendants
objected and moved to dismiss; the plaintiffs asked, in the alternative, for
30 days to cure. The trial court denied the motions without saying why. The
court of appeals affirmed: these were not health care liability claims. Its
view conflicted with *Vanderwerff v. Beathard* (Dallas 2007), where a claim
that a chiropractor rubbed a patient's genitals during an examination was held
to be one.

## What the court held

The Court had jurisdiction despite § 22.225(b)(3) because of the conflict:

> "We have jurisdiction to resolve this issue."

Claims against a physician based on facts implicating his conduct during care
are presumed to be health care liability claims, and this record did not rebut
the presumption; remanded on that question. The reports

> "make his existing reports inadequate to comply with section 74.351"

but met the minimum of *Scoresby*, so if the statute applies the trial court

> "should consider the plaintiffs’ request for an extension of time to cure"

rather than dismiss.

## Formalization notes

- Governing date: the order denying the motions, date not stated (15 January
  2010 stands in). The filing date, 1 June 2009, is inferred from the report
  served in September 2009; it matters only in being before September 2013
  (120 days from filing) and after September 2003.
- **Not tested: whether these are health care liability claims.** The block's
  `careStandardBears` is the very question the Court sent back, so
  `duringPatientCare := true` with the default `careStandardBears := true` is
  the presumption, taken as a premise for the report claim, which the Court
  also stated conditionally.
- `statesStandard := false`, `explainsCausation := false` encode the Court's
  holding that the report was deficient. The block has no field for the reason
  the Court gave (the expert considered nothing but the pleadings), so
  deficiency is a premise here, not a result. What is tested is the next step:
  a deficient report that meets *Scoresby*'s minimum gets an extension, not
  dismissal.
- `objected` (20 September 2009) is assumed timely; the Court treated the
  objections as preserved.
- `conflict.inconsistent := true` is read from the two holdings, which point
  opposite ways on like facts. The test is that without it the appeal is final
  below and with it the Supreme Court has jurisdiction.
- Not modelled: that the claims against the professional association need a
  report though the petition pleads nothing separate against it.

Claims reported stale read GV 22.001 and 22.225 through dates carried in the
facts. Not legal advice.
