#!/usr/bin/env bash
set -euo pipefail

# Automatically imports all 18 bundled Tanghulu tvOS `.imagestack` icons into a host tvOS project's
# Assets.xcassets and configures the host target for alternate App Icons + App Store Connect validation.
#
# Usage:
#   bash /path/to/THLTVTopShelf/Scripts/install_app_icons.sh [--project YourApp.xcodeproj] [--xcassets path/to/Assets.xcassets] [--target YourApp]
#
# CocoaPods Podfile hook example:
#   post_install do |installer|
#     system("bash Pods/THLTVTopShelf/Scripts/install_app_icons.sh")
#   end

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_ICONS_DIR="${FRAMEWORK_ROOT}/AppIcons"

HOST_ROOT="${SRCROOT:-$(pwd)}"
PROJECT_PATH=""
XCASSETS_PATH=""
TARGET_NAME="${TARGET_NAME:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      PROJECT_PATH="$2"
      shift 2
      ;;
    --xcassets)
      XCASSETS_PATH="$2"
      shift 2
      ;;
    --target)
      TARGET_NAME="$2"
      shift 2
      ;;
    -h|--help)
      sed -n '3,14p' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ! -d "${SOURCE_ICONS_DIR}" ]]; then
  echo "[THLTVTopShelf] Error: AppIcons directory not found at ${SOURCE_ICONS_DIR}" >&2
  exit 1
fi

if [[ -z "${XCASSETS_PATH}" ]]; then
  XCASSETS_PATH=$(/usr/bin/python3 - "${HOST_ROOT}" <<'PY'
import os, sys
root = sys.argv[1]
skip = {"Pods", "DerivedData", ".build", ".git", "Carthage"}
candidates = []
for cur, dirs, _ in os.walk(root):
    dirs[:] = [d for d in dirs if d not in skip and not d.startswith(".")]
    for d in dirs:
        if d.endswith(".xcassets"):
            full = os.path.join(cur, d)
            sub = os.listdir(full)
            score = 0
            if any("AppIcon" in s or "App Icon" in s for s in sub):
                score += 10
            if "Extension" in cur or "TopShelf" in cur:
                score -= 5
            candidates.append((score, full))
candidates.sort(key=lambda x: (-x[0], len(x[1])))
print(candidates[0][1] if candidates else "")
PY
)
fi

if [[ -z "${XCASSETS_PATH}" || ! -d "${XCASSETS_PATH}" ]]; then
  echo "[THLTVTopShelf] Error: Could not auto-detect Assets.xcassets under ${HOST_ROOT}. Pass --xcassets <path>." >&2
  exit 1
fi

echo "[THLTVTopShelf] Syncing 18 .imagestack App Icons into: ${XCASSETS_PATH}"
copied=0
for stack in "${SOURCE_ICONS_DIR}"/*.imagestack; do
  [[ -d "${stack}" ]] || continue
  name="$(basename "${stack}")"
  rm -rf "${XCASSETS_PATH}/${name}"
  cp -R "${stack}" "${XCASSETS_PATH}/${name}"
  copied=$((copied + 1))
done
echo "[THLTVTopShelf] Synced ${copied} alternate App Icon stacks."

if [[ -z "${PROJECT_PATH}" ]]; then
  PROJECT_PATH=$(/usr/bin/python3 - "${HOST_ROOT}" <<'PY'
import os, sys
root = sys.argv[1]
skip = {"Pods", "DerivedData", ".build", ".git", "Carthage"}
found = []
for cur, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in skip and not d.startswith(".")]
    for d in dirs:
        if d.endswith(".xcodeproj") and d != "Pods.xcodeproj":
            found.append(os.path.join(cur, d))
found.sort(key=lambda p: len(p))
print(found[0] if found else "")
PY
)
fi

if [[ -z "${PROJECT_PATH}" || ! -f "${PROJECT_PATH}/project.pbxproj" ]]; then
  echo "[THLTVTopShelf] Warning: No host .xcodeproj found; skipped pbxproj configuration."
  exit 0
fi

/usr/bin/python3 - "${PROJECT_PATH}/project.pbxproj" "${TARGET_NAME}" <<'PY'
import re, sys, uuid

pbx_path = sys.argv[1]
requested_target = sys.argv[2].strip()

with open(pbx_path, "r", encoding="utf-8") as f:
    text = f.read()

# 1. Locate application PBXNativeTarget (parse individual blocks cleanly without crossing targets)
native_section_m = re.search(r"/\* Begin PBXNativeTarget section \*/(.*?)/\* End PBXNativeTarget section \*/", text, re.S)
section_text = native_section_m.group(1) if native_section_m else text
section_offset = native_section_m.start(1) if native_section_m else 0

target_pattern = re.compile(
    r"([A-F0-9]{24})\s*(?:/\*[^*]*\*/)?\s*=\s*\{\s*"
    r"isa\s*=\s*PBXNativeTarget;(.*?)\n\t\t\};",
    re.S
)

app_targets = []
for m in target_pattern.finditer(section_text):
    block = m.group(0)
    if 'productType = "com.apple.product-type.application";' not in block:
        continue
    name_m = re.search(r"name\s*=\s*\"?([^;\"]+)\"?;", block)
    t_name = name_m.group(1) if name_m else ""
    app_targets.append((m, t_name))

if not app_targets:
    print("[THLTVTopShelf] Warning: No application PBXNativeTarget found in pbxproj.")
    sys.exit(0)

chosen = None
for m, t_name in app_targets:
    if requested_target and t_name == requested_target:
        chosen = (m, t_name)
        break
    if chosen is None:
        chosen = (m, t_name)

target_match, target_name = chosen
target_block = target_match.group(0)
target_start = section_offset + target_match.start()
print(f"[THLTVTopShelf] Configuring Xcode target: {target_name}")

# 2. Ensure ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES in target buildConfigurations
bcl_m = re.search(r"buildConfigurationList\s*=\s*([A-F0-9]{24})", target_block)
if bcl_m:
    bcl_id = bcl_m.group(1)
    list_m = re.search(
        rf"{bcl_id}\s*(?:/\*[^*]*\*/)?\s*=\s*\{{\s*isa\s*=\s*XCConfigurationList;.*?buildConfigurations\s*=\s*\((.*?)\);",
        text, re.S
    )
    if list_m:
        cfg_ids = re.findall(r"([A-F0-9]{24})", list_m.group(1))
        for cid in cfg_ids:
            cfg_re = re.compile(
                rf"({cid}\s*(?:/\*[^*]*\*/)?\s*=\s*\{{\s*isa\s*=\s*XCBuildConfiguration;\s*buildSettings\s*=\s*\{{)(.*?)(\}};)",
                re.S
            )
            cm = cfg_re.search(text)
            if cm:
                settings_body = cm.group(2)
                if "ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS" in settings_body:
                    new_body = re.sub(
                        r"ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS\s*=\s*[^;]+;",
                        "ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;",
                        settings_body
                    )
                else:
                    new_body = settings_body.rstrip() + "\n\t\t\t\tASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;\n\t\t\t"
                text = text[:cm.start(2)] + new_body + text[cm.end(2):]

# 3. Ensure Normalize tvOS CFBundleAlternateIcons PBXShellScriptBuildPhase exists
phase_name = "Normalize tvOS CFBundleAlternateIcons"
if phase_name not in text:
    phase_id = uuid.uuid4().hex[:24].upper()
    while phase_id in text:
        phase_id = uuid.uuid4().hex[:24].upper()

    script_lines = (
        'PLIST_PATH=\\"${TARGET_BUILD_DIR}/${INFOPLIST_PATH}\\"\\n'
        'if [ -f \\"${PLIST_PATH}\\" ]; then\\n'
        '  /usr/bin/python3 - \\"${PLIST_PATH}\\" <<\'PY\'\\n'
        'import plistlib, sys\\n'
        'p = sys.argv[1]\\n'
        'with open(p, \\"rb\\") as f:\\n'
        '    pl = plistlib.load(f)\\n'
        'alt = (pl.get(\\"CFBundleIcons\\") or {}).get(\\"CFBundleAlternateIcons\\")\\n'
        'if isinstance(alt, dict) and alt:\\n'
        '    pl[\\"CFBundleIcons\\"][\\"CFBundleAlternateIcons\\"] = sorted(alt.keys())\\n'
        '    with open(p, \\"wb\\") as f:\\n'
        '        plistlib.dump(pl, f)\\n'
        'PY\\n'
        'fi\\n'
    )

    phase_entry = (
        f"\t\t{phase_id} /* {phase_name} */ = {{\n"
        f"\t\t\tisa = PBXShellScriptBuildPhase;\n"
        f"\t\t\talwaysOutOfDate = 1;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n"
        f"\t\t\t);\n"
        f"\t\t\tinputFileListPaths = (\n"
        f"\t\t\t);\n"
        f"\t\t\tinputPaths = (\n"
        f"\t\t\t);\n"
        f"\t\t\tname = \"{phase_name}\";\n"
        f"\t\t\toutputFileListPaths = (\n"
        f"\t\t\t);\n"
        f"\t\t\toutputPaths = (\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t\tshellPath = /bin/sh;\n"
        f"\t\t\tshellScript = \"{script_lines}\";\n"
        f"\t\t}};\n"
    )

    anchor = "/* Begin PBXShellScriptBuildPhase section */"
    if anchor in text:
        text = text.replace(anchor, anchor + "\n" + phase_entry, 1)
    else:
        pbx_anchor = "/* End PBXResourcesBuildPhase section */"
        section = f"\n/* Begin PBXShellScriptBuildPhase section */\n{phase_entry}/* End PBXShellScriptBuildPhase section */\n"
        text = text.replace(pbx_anchor, pbx_anchor + section, 1)

    # Re-locate updated target block to append buildPhase
    native_section_m = re.search(r"/\* Begin PBXNativeTarget section \*/(.*?)/\* End PBXNativeTarget section \*/", text, re.S)
    section_text = native_section_m.group(1) if native_section_m else text
    section_offset = native_section_m.start(1) if native_section_m else 0
    for m in target_pattern.finditer(section_text):
        if 'productType = "com.apple.product-type.application";' not in m.group(0):
            continue
        name_m = re.search(r"name\s*=\s*\"?([^;\"]+)\"?;", m.group(0))
        if (name_m.group(1) if name_m else "") == target_name:
            target_match = m
            target_start = section_offset + m.start()
            break

    bp_m = re.search(r"(buildPhases\s*=\s*\()(.*?)(\);)", target_match.group(0), re.S)
    if bp_m:
        abs_end = target_start + bp_m.end(2)
        insertion = f"\n\t\t\t\t{phase_id} /* {phase_name} */,"
        text = text[:abs_end] + insertion + text[abs_end:]
        print(f"[THLTVTopShelf] Added build phase: {phase_name}")
else:
    print(f"[THLTVTopShelf] Build phase '{phase_name}' already present.")

with open(pbx_path, "w", encoding="utf-8") as f:
    f.write(text)
print("[THLTVTopShelf] Host Xcode project updated successfully.")
PY
