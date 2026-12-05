from pathlib import Path
import re

manifest = Path("android/app/src/main/AndroidManifest.xml")
if not manifest.is_file():
    raise SystemExit("AndroidManifest.xml missing after flutter create")

source = manifest.read_text(encoding="utf-8")
if "android.permission.INTERNET" not in source:
    source = re.sub(
        r"(<manifest\b[^>]*>)",
        r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
        source,
        count=1,
    )

app_match = re.search(r"<application\b[^>]*>", source, flags=re.DOTALL)
if app_match is None:
    raise SystemExit("application element not found in AndroidManifest.xml")
app_tag = app_match.group(0)
if re.search(r'android:hardwareAccelerated\s*=', app_tag):
    app_tag = re.sub(
        r'android:hardwareAccelerated\s*=\s*"[^"]*"',
        'android:hardwareAccelerated="true"',
        app_tag,
        count=1,
    )
else:
    app_tag = app_tag[:-1] + ' android:hardwareAccelerated="true">'
if re.search(r'android:usesCleartextTraffic\\s*=', app_tag):
    app_tag = re.sub(r'android:usesCleartextTraffic\\s*=\\s*"[^"]*"', 'android:usesCleartextTraffic="true"', app_tag, count=1)
else:
    app_tag = app_tag[:-1] + ' android:usesCleartextTraffic="true">'
source = source[:app_match.start()] + app_tag + source[app_match.end():]

activity_matches = list(re.finditer(r"<activity\b[^>]*>", source, flags=re.DOTALL))
if not activity_matches:
    raise SystemExit("No activity element found in AndroidManifest.xml")
main_activity = next(
    (m for m in activity_matches
     if "MainActivity" in m.group(0) or "FlutterActivity" in m.group(0)),
    activity_matches[0],
)
activity_tag = main_activity.group(0)
if re.search(r'android:screenOrientation\s*=', activity_tag):
    activity_tag = re.sub(
        r'android:screenOrientation\s*=\s*"[^"]*"',
        'android:screenOrientation="fullSensor"',
        activity_tag,
        count=1,
    )
else:
    activity_tag = activity_tag[:-1] + ' android:screenOrientation="fullSensor">'
source = source[:main_activity.start()] + activity_tag + source[main_activity.end():]
manifest.write_text(source, encoding="utf-8")

gradle_candidates = [Path("android/app/build.gradle.kts"), Path("android/app/build.gradle")]
gradle = next((p for p in gradle_candidates if p.is_file()), None)
if gradle is None:
    raise SystemExit("Generated Android app Gradle file not found")
gradle_source = gradle.read_text(encoding="utf-8")
patterns = [
    (r"(\bminSdk\s*=\s*)(?:flutter\.minSdkVersion|\d+)", r"\g<1>23"),
    (r"(\bminSdkVersion\s+)(?:flutter\.minSdkVersion|\d+)", r"\g<1>23"),
]
total = 0
for pattern, replacement in patterns:
    gradle_source, count = re.subn(pattern, replacement, gradle_source)
    total += count
if total != 1:
    raise SystemExit(f"Expected one minSdk setting, found {total} in {gradle}")
if not re.search(r"\bmultiDexEnabled\b", gradle_source):
    if gradle.name.endswith(".kts"):
        gradle_source, count = re.subn(
            r"(defaultConfig\s*\{)",
            r"\1\n        multiDexEnabled = true",
            gradle_source,
            count=1,
        )
    else:
        gradle_source, count = re.subn(
            r"(defaultConfig\s*\{)",
            r"\1\n        multiDexEnabled true",
            gradle_source,
            count=1,
        )
    if count != 1:
        raise SystemExit(f"Could not add multiDexEnabled to {gradle}")
gradle.write_text(gradle_source, encoding="utf-8")

check_manifest = manifest.read_text(encoding="utf-8")
if 'android:hardwareAccelerated="true"' not in check_manifest:
    raise SystemExit("hardwareAccelerated=true was not applied")
if 'android:usesCleartextTraffic="true"' not in check_manifest:
    raise SystemExit("usesCleartextTraffic=true was not applied")
if 'android:screenOrientation="fullSensor"' not in check_manifest:
    raise SystemExit("fullSensor was not applied")
if "android.permission.INTERNET" not in check_manifest:
    raise SystemExit("INTERNET permission was not applied")
if not re.search(r"\bmultiDexEnabled\s*(?:=\s*)?true", gradle.read_text(encoding="utf-8")):
    raise SystemExit("multiDexEnabled=true was not applied")
print(f"Android configured: minSdk=23, hardware acceleration=true, fullSensor ({gradle})")
