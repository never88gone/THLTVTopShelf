#!/usr/bin/env bash
set -euo pipefail

# One-click tvOS Demo build, sign, upload, and TestFlight public group release script.
# Version stays fixed at 1.0.1; Build Number is generated dynamically as YYYYMMDDHHMMSS.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

MARKETING_VERSION="1.0.1"
BUILD_NUMBER="$(date +%Y%m%d%H%M%S)"
ARCHIVE_PATH="/tmp/THLTVTopShelfDemo_${BUILD_NUMBER}.xcarchive"
EXPORT_PATH="/tmp/THLTVTopShelfDemoExport_${BUILD_NUMBER}"
EXPORT_PLIST="/tmp/THLTVTopShelfExportOptions_${BUILD_NUMBER}.plist"

KEY_ID="${ASC_KEY_ID:-FK497QS295}"
ISSUER_ID="${ASC_ISSUER_ID:-eea5ec99-6a0a-44be-a598-5c2fd016b10c}"
P8_PATH="${ASC_P8_PATH:-/Volumes/MacintoshData/Work/MY/Project/publicinfo/apple/AuthKey_FK497QS295.p8}"
APP_ID="6847404975"
BETA_GROUP_ID="d89c87b5-8a85-4248-ba3a-e3181e217b17"

echo "=========================================="
echo "THLTVTopShelfDemo TestFlight Release"
echo "Version     : ${MARKETING_VERSION}"
echo "Build Number: ${BUILD_NUMBER}"
echo "=========================================="

cd "${DEMO_DIR}"
xcodegen generate

cat > "${EXPORT_PLIST}" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>signingStyle</key>
	<string>manual</string>
	<key>teamID</key>
	<string>876385K952</string>
	<key>signingCertificate</key>
	<string>Apple Distribution</string>
	<key>provisioningProfiles</key>
	<dict>
		<key>com.never88gone.thltopshelf</key>
		<string>thltopshelf_tvOS_dis</string>
		<key>com.never88gone.thltopshelf.TopShelf</key>
		<string>thltopshelf_TopShelf_tvOS_dis</string>
	</dict>
	<key>uploadSymbols</key>
	<true/>
	<key>stripSwiftSymbols</key>
	<true/>
</dict>
</plist>
EOF

xcodebuild archive \
  -project THLTVTopShelfDemo.xcodeproj \
  -scheme THLTVTopShelfDemo \
  -configuration Release \
  -destination 'generic/platform=tvOS' \
  -archivePath "${ARCHIVE_PATH}" \
  MARKETING_VERSION="${MARKETING_VERSION}" \
  CURRENT_PROJECT_VERSION="${BUILD_NUMBER}" \
  -quiet

xcodebuild -exportArchive \
  -archivePath "${ARCHIVE_PATH}" \
  -exportOptionsPlist "${EXPORT_PLIST}" \
  -exportPath "${EXPORT_PATH}" \
  -quiet

IPA_PATH="${EXPORT_PATH}/THLTVTopShelfDemo.ipa"
echo "Exported IPA: ${IPA_PATH}"

xcrun altool --upload-app \
  -f "${IPA_PATH}" \
  -t appletvos \
  --apiKey "${KEY_ID}" \
  --apiIssuer "${ISSUER_ID}"

python3 - <<PY
import time, json, subprocess, jwt

with open("${P8_PATH}", "r") as f:
    private_key = f.read()

def make_token():
    now = int(time.time())
    return jwt.encode(
        {"iss": "${ISSUER_ID}", "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        private_key,
        algorithm="ES256",
        headers={"kid": "${KEY_ID}", "typ": "JWT"},
    )

def asc_req(method, path, payload=None):
    token = make_token()
    cmd = ["curl", "-g", "-sS", "-w", "\n%{http_code}", "-X", method,
           "-H", f"Authorization: Bearer {token}",
           "-H", "Content-Type: application/json",
           "https://api.appstoreconnect.apple.com" + path]
    if payload is not None:
        cmd += ["-d", json.dumps(payload)]
    out = subprocess.check_output(cmd, text=True)
    body, _, status_str = out.rpartition("\n")
    status = int(status_str) if status_str.isdigit() else 0
    parsed = json.loads(body) if body.strip() else {}
    if status >= 400:
        raise SystemExit(f"ASC API {method} {path} failed HTTP {status}: {parsed}")
    return parsed

build_id = None
for attempt in range(70):
    res = asc_req("GET", f"/v1/builds?filter[app]=${APP_ID}&filter[version]=${BUILD_NUMBER}&limit=5")
    items = res.get("data", [])
    if items:
        b = items[0]
        state = b["attributes"].get("processingState")
        print(f"[{attempt+1}] Build {b['id']} state={state}", flush=True)
        if state == "VALID":
            build_id = b["id"]
            break
        elif state in ("FAILED", "INVALID"):
            raise SystemExit(f"Build processing failed: {b}")
    else:
        print(f"[{attempt+1}] Waiting for build ${BUILD_NUMBER}...", flush=True)
    time.sleep(10)

if not build_id:
    raise SystemExit("Timed out waiting for build processing.")

whats_new = "v${MARKETING_VERSION} (${BUILD_NUMBER}) 测试构建：内置 20 套糖葫芦 Top Shelf 原图，支持「使用 App 原版 Top Shelf」与免改描述文件的 Keychain 同步。"
b_locs = asc_req("GET", f"/v1/builds/{build_id}/betaBuildLocalizations").get("data", [])
zh_bloc = next((l for l in b_locs if l["attributes"].get("locale") == "zh-Hans"), None)
if zh_bloc:
    asc_req("PATCH", f"/v1/betaBuildLocalizations/{zh_bloc['id']}", {
        "data": {"type": "betaBuildLocalizations", "id": zh_bloc["id"], "attributes": {"whatsNew": whats_new}}
    })
else:
    asc_req("POST", "/v1/betaBuildLocalizations", {
        "data": {
            "type": "betaBuildLocalizations",
            "attributes": {"locale": "zh-Hans", "whatsNew": whats_new},
            "relationships": {"build": {"data": {"type": "builds", "id": build_id}}}
        }
    })

# Remove older builds from the public beta group before attaching the newest build
old_group_builds = asc_req("GET", f"/v1/betaGroups/${BETA_GROUP_ID}/relationships/builds?limit=50").get("data", [])
old_ids = [b for b in old_group_builds if b.get("id") != build_id]
if old_ids:
    asc_req("DELETE", f"/v1/betaGroups/${BETA_GROUP_ID}/relationships/builds", {"data": old_ids})

asc_req("POST", f"/v1/betaGroups/${BETA_GROUP_ID}/relationships/builds", {
    "data": [{"type": "builds", "id": build_id}]
})

# Expire any older non-expired builds in the app so the newest build can submit cleanly
existing_builds = asc_req("GET", f"/v1/builds?filter[app]=${APP_ID}&filter[expired]=false&limit=20").get("data", [])
for old_b in existing_builds:
    if old_b["id"] != build_id:
        asc_req("PATCH", f"/v1/builds/{old_b['id']}", {
            "data": {"type": "builds", "id": old_b["id"], "attributes": {"expired": True}}
        })

submit = asc_req("POST", "/v1/betaAppReviewSubmissions", {
    "data": {
        "type": "betaAppReviewSubmissions",
        "relationships": {"build": {"data": {"type": "builds", "id": build_id}}}
    }
})
print("Published build ${MARKETING_VERSION} (${BUILD_NUMBER}) to TestFlight public group:", json.dumps(submit, ensure_ascii=False))
PY
