# WFAA-TV, Inc. v. McLemore

- Court: Supreme Court of Texas
- Date: 24 September 1998
- CourtListener cluster: 1720954

## Facts (from the opinion)

- A reporter sued WFAA-TV for defamation over its reports about the 1993 raid
  at Mount Carmel.
- The trial court denied WFAA's motion for summary judgment; the court of
  appeals affirmed.

## What the court held (the part checked)

WFAA could bring the interlocutory appeal to the Supreme Court under
§ 22.225(d). On the merits the reporter was a limited-purpose public figure and
took nothing.

> "provides this Court with jurisdiction to hear a petition for review from an interlocutory order denying a media party"

Results checked:

1. The denial was appealable to the court of appeals under § 51.014(6).
2. § 22.225(d) allowed a petition for review.
3. So the court of appeals' judgment was not final.

## Formalization notes

- Block: `CP.AppellateJurisdiction`.
- The suit and signing days are not in the opinion; 1 June 1994 and 1 June 1996
  are placeholders (the broadcasts were in 1993; any days from 1 September 1993
  to 31 August 2003 give the same results).
- No dissent or conflict is relied on: the court relies on (d) alone.
- `supremeCourtHasJurisdiction` is not claimed: the opinion names no ground
  under former § 22.001(a).

## Analysis

Claims 2 and 3 fail. **Suspected block error.** `d_petitionAllowed` allows a
petition for review of an (a)(3) or (a)(6) order only in actions filed from 1
September 2003. Former § 22.225(d) allowed it for media appeals well before:
this opinion (1998) applies it, and *Certain Underwriters v. Celebrity* (Tex.
1998), footnote 2, states the rule: "a writ of error is allowed from this Court
for an appeal from an interlocutory order denying a motion for summary
judgment" by a member of the media on free speech grounds, citing
§ 22.225(d). The section's source note lists Acts 1993, ch. 855 (effective 1
September 1993); the 2003 act (ch. 204, § 1.02) added (a)(3) alongside (6).
The fix would date the (6) route from 1 September 1993 and keep 2003 for (3).

## Block change since the analysis above (December 2026)

`d_petitionAllowed` now allows a petition from an (a)(6) order signed from
1 September 1993, and from an (a)(3) order from 2003. All three claims are
proved; the suspected error described above is fixed.
