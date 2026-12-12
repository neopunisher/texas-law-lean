#!/bin/sh
# Build and publish the contributor site to law.cartercole.net.
# Usage: sh tools/site_publish.sh   (run from the project root)
#
# CloudFront serves index.html only for "/". So that "/contribute/" works too,
# each folder's index.html is also stored under the folder key itself
# ("contribute/"), which S3 returns for that path.
set -e
HOST=law.cartercole.net
python3 -I tools/site.py .
python3 ~/.claude/skills/publish-static-site/scripts/publish.py "$HOST" ./site "$@"
cd site
find . -name index.html -not -path ./index.html | sed 's|^\./||; s|index\.html$||' |
  xargs -P 8 -I{} aws s3api put-object --bucket "$HOST" --key "{}" --body "{}index.html" \
    --content-type "text/html; charset=utf-8" --cache-control "no-cache, must-revalidate" --output text --query ETag >/dev/null
DIST=$(aws cloudfront list-distributions --query "DistributionList.Items[?contains(Aliases.Items, '$HOST')].Id" --output text)
aws cloudfront create-invalidation --distribution-id "$DIST" --paths '/*' >/dev/null
echo "folder keys uploaded; invalidation submitted"
