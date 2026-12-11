#!/bin/sh
# Fetch the official Texas statute HTML and the site's live chapter lists.
# Usage: tools/fetch.sh   (run from the project root; about 42 MB)
# Each zip is unpacked into its own folder under data/raw/html/.
set -e
UA="statute-corpus-fetch/0.1"
BASE="https://tcss.legis.texas.gov"
mkdir -p data/raw/zips data/raw/html data/raw/chapter-lists
# abbreviation:site code id, from the site's assets/StatuteCodeDownloads.json
for p in CN:5 AG:1 AL:2 WL:31 BC:4 BO:32 CP:6 CR:7 ED:9 EL:10 ES:35 FA:11 FI:12 GV:13 \
         HS:15 HR:14 IN:17 I1:16 LA:18 LG:19 NR:21 OC:22 PW:26 PE:24 PR:25 SD:33 TX:28 \
         TN:27 UT:29 WA:30 CV:8; do
  c=${p%%:*}; id=${p##*:}
  curl -sS --fail -A "$UA" -o "data/raw/zips/$c.htm.zip" "$BASE/resources/Zips/$c.htm.zip"
  curl -sS --fail -A "$UA" -o "data/raw/chapter-lists/$c.json" "$BASE/api/QuickSearch/PopulateChapterList/$id/CH"
  rm -rf "data/raw/html/$c"; mkdir -p "data/raw/html/$c"
  unzip -q -o "data/raw/zips/$c.htm.zip" -d "data/raw/html/$c"
  sleep 0.5
done
