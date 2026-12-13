#!/bin/sh
# Download the latest HowTheyVote.eu open data release into raw/eu
set -e
cd "$(dirname "$0")/.."
mkdir -p raw/eu
# Use a token when one is set: anonymous GitHub API calls from shared CI runners hit the rate limit.
TOKEN=${GH_TOKEN:-$GITHUB_TOKEN}
API=https://api.github.com/repos/HowTheyVote/data/releases/latest
if [ -n "$TOKEN" ]; then RESP=$(curl -s -H "Authorization: Bearer $TOKEN" $API); else RESP=$(curl -s $API); fi
TAG=$(printf '%s' "$RESP" | python3 -I -c "import json,sys;print(json.load(sys.stdin).get('tag_name',''))")
if [ -z "$TAG" ]; then
  echo "ERROR: could not read the latest HowTheyVote release. GitHub API said:"
  printf '%s\n' "$RESP" | head -c 400; echo
  exit 1
fi
B=https://github.com/HowTheyVote/data/releases/download/$TAG
for f in members votes member_votes groups group_memberships countries national_parties national_party_memberships geo_areas geo_area_votes; do curl -sL -o raw/eu/$f.csv.gz $B/$f.csv.gz; done
curl -sL -o raw/eu/last_updated.txt $B/last_updated.txt
echo "HowTheyVote data $TAG"
