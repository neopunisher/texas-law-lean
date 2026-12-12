# Roe v. Wade

- Court: Supreme Court of the United States
- Citation: 410 U.S. 113 (No. 70-18)
- Decided: 22 January 1973
- Text read: https://www.law.cornell.edu/supremecourt/text/410/113
- Block: `TxLaw.Rules.HS.Abortion` (arts. 4512.1-4512.6, then Penal Code arts. 1191-1196)

The case is contested because it held that the Texas abortion articles violated
a federal constitutional right that *Dobbs v. Jackson Women's Health
Organization* (2022) later held does not exist.

## Facts

From Part II of the opinion. Jane Roe, a single woman residing in Dallas County,
sued the district attorney in March 1970. She alleged that she was unmarried and
pregnant, that she wished to end the pregnancy by an abortion performed by a
licensed physician, and that she could not get a legal abortion in Texas
"because her life did not appear to be threatened by the continuation of her
pregnancy". James Hubert Hallford, a physician facing two prosecutions,
intervened; John and Mary Doe filed a companion complaint. The three-judge
district court declared the statutes void and refused an injunction.

## What the court held (results checked)

1. The articles by their words reach the abortion Roe sought: art. 1196 excepted
   only one "procured or attempted by medical advice for the purpose of saving
   the life of the mother".
2. Held: the statute "sweeps too broadly" and "cannot survive the constitutional
   attack made upon it here".
3. "the Texas abortion statutes, as a unit, must fall"; the exception of art.
   1196 "cannot be struck down separately".
4. Art. 1195 was "not attacked here".
5. A life-saving abortion on medical advice is within the exception.
6. *Dobbs*, decided 24 June 2022: "We hold that Roe and Casey must be overruled."
   (slip opinion, No. 19-1392,
   https://www.supremecourt.gov/opinions/21pdf/19-1392_6j37.pdf).

## Formalization notes

- Governing date: March 1970, the month Roe sued (the opinion gives no day; 1
  March stands in). The article numbers in force then were Penal Code arts.
  1191-1196; they were moved to Vernon's Civil Statutes arts. 4512.1-4512.6 on 1
  January 1974, and the block and its `Invalidation`s use the present numbers.
- `onMedicalAdvice := true`: the opinion says only that Roe wanted a licensed
  physician. Setting it makes the exception turn on the purpose ("saving the
  life of the mother"), which her own allegation answers.
- The 1970 text of art. 1196 is quoted in the opinion's footnote 1 and struck
  through in S.B. 31 (2025) s. 14, which replaced it.
- The claims that the statute cannot be applied, that the articles fall as a
  unit, and that art. 1195 is not struck restate the recorded holding. They check
  the block's `Invalidation`s, not the statute's words. The claims about what the
  words reach are the tests of the text.
- Art. 4512.5 is recorded as not barred. Whether it could be applied to anything
  today is not considered.
- Not modelled: Hallford's and the Does' standing and abstention; the trimester
  and viability framework of Part XI (no Texas text states it); *Doe v. Bolton*;
  *Planned Parenthood v. Casey* (1992).
- *Dobbs* removes *Roe*'s bar. Whether the articles are otherwise in force after
  2022 (repeal by implication) is the block's open question `q4512InForce`; no
  claim here rests on it. *McCorvey v. Hill*, 385 F.3d 846 (5th Cir. 2004),
  Roe's own later motion, was dismissed as moot with the statement that the
  articles "have, at least, been repealed by implication"; the Legislature found
  the opposite in 2021 (S.B. 8 s. 2, H.B. 1280 s. 4).

## Analysis

All claims follow from the text of the 1925 articles and the recorded holding.
The text and the court agree on what the words reach; the block keeps that apart
from whether it could be punished. *Roe*'s holding answers that no, and the
block treats the bar as covering conduct before 24 June 2022.
