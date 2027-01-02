"""Writes the Firebase config used by the Android build.

With GOOGLE_SERVICES_JSON set (repository secret) the real config is used and
lib/firebase_options.dart gets the same values. Without it a dummy config is
written, which is enough to compile the app but not to run it.
"""
import json
import os
import re

PACKAGE = "com.urbaneye.app"
raw = os.environ.get("GOOGLE_SERVICES_JSON", "").strip()
if raw:
    # never print the value itself: the log of a public repository is public
    try:
        config = json.loads(raw.lstrip("\ufeff"))
        names = [c["client_info"]["android_client_info"]["package_name"]
                 for c in config["client"]]
    except (ValueError, KeyError, TypeError):
        raise SystemExit("::error::GOOGLE_SERVICES_JSON is not a complete google-services.json. "
                         "Paste the whole text of the file, from the first { to the last }.")
    if PACKAGE not in names:
        raise SystemExit(f"::error::GOOGLE_SERVICES_JSON has no Android app {PACKAGE}.")
else:
    config = {
        "project_info": {"project_number": "1", "project_id": "ci-build",
                         "storage_bucket": "ci-build.appspot.com"},
        "client": [{
            "client_info": {"mobilesdk_app_id": "1:1:android:1",
                            "android_client_info": {"package_name": PACKAGE}},
            "api_key": [{"current_key": "ci-build"}],
        }],
        "configuration_version": "1",
    }

with open("android/app/google-services.json", "w", encoding="utf-8") as f:
    json.dump(config, f)

if raw:
    client = next(c for c in config["client"]
                  if c["client_info"]["android_client_info"]["package_name"] == PACKAGE)
    info = config["project_info"]
    values = {
        "apiKey": client["api_key"][0]["current_key"],
        "appId": client["client_info"]["mobilesdk_app_id"],
        "messagingSenderId": info["project_number"],
        "projectId": info["project_id"],
        "storageBucket": info["storage_bucket"],
    }
    path = "lib/firebase_options.dart"
    with open(path, encoding="utf-8") as f:
        text = f.read()
    start = text.index("FirebaseOptions android = ")
    end = text.index(");", start)
    block = text[start:end]
    for key, value in values.items():
        block = re.sub(rf"{key}: '[^']*'", f"{key}: '{value}'", block)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text[:start] + block + text[end:])
print("Firebase config:", "real" if raw else "dummy (compile only)")
