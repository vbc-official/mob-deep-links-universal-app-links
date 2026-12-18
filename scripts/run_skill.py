#!/usr/bin/env python3
"""Python runner and input validator for mob-deep-links-universal-app-links."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "085",
  "slug": "mob-deep-links-universal-app-links",
  "title": "Configuring iOS Universal Links and Android App Links Reliably",
  "description": "Configures and troubleshoots iOS Universal Links, Android App Links, custom URL schemes, and deferred deep-link routing across cold and warm app states.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Domain & Path Matrix",
      "detail": "Canonical domains, subdomains, and URL path patterns to open in-app."
    },
    {
      "field": "iOS App Identifiers",
      "detail": "Apple Team ID and Bundle Identifier(s) for AASA."
    },
    {
      "field": "Android App Identifiers",
      "detail": "Package name and SHA-256 signing certificate fingerprints (debug + Play App Signing)."
    },
    {
      "field": "Auth & Fallback Rules",
      "detail": "Behavior when unauthenticated or when a link points to an unsupported route."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Publish Verified Domain Association Files",
      "actions": [
        "Host /.well-known/apple-app-site-association with applinks details and valid TeamID.BundleID.",
        "Host /.well-known/assetlinks.json with delegate_permission/common.handle_all_urls and Play App Signing SHA-256."
      ]
    },
    {
      "stepTitle": "Configure Native App Entitlements and Manifests",
      "actions": [
        "Add Associated Domains (applinks:example.com) to iOS entitlements without wildcards unless needed.",
        "Add android:autoVerify=\"true\" intent-filters for https schemes in AndroidManifest.xml."
      ]
    },
    {
      "stepTitle": "Build Unified Route Parser and Pending Queue",
      "actions": [
        "Normalize incoming URLs, validate path/query parameters, and map to typed internal routes.",
        "Store pending deep links in memory when the user must complete login or onboarding first."
      ]
    },
    {
      "stepTitle": "Verify OS Association Caching and Diagnostics",
      "actions": [
        "Test iOS AASA via Apple CDN check and device sysdiagnose / swcutil.",
        "Run adb shell pm get-app-links <package> on Android 12+ to confirm verified state."
      ]
    },
    {
      "stepTitle": "Test Edge Cases Across Browsers and Apps",
      "actions": [
        "Test links clicked from Mail, Messages, Slack, and QR scanners in cold and warm states.",
        "Ensure web fallback pages exist for users who do not have the app installed."
      ]
    }
  ],
  "rules": [
    "AASA and assetlinks.json must return HTTP 200 directly without 301/302 redirects and Content-Type: application/json.",
    "Include the Google Play App Signing SHA-256 fingerprint in assetlinks.json, not just the upload key.",
    "On iOS, clicking a Universal Link on the exact same domain inside Safari intentionally stays in Safari; test from a different origin or Notes."
  ],
  "pitfalls": [
    "Forgetting to update assetlinks.json after enabling Google Play App Signing, breaking autoVerify in production.",
    "Serving AASA behind Cloudflare/CDN bot challenges or redirects, causing Apple's crawler to fail.",
    "Dropping deep links when the app launches into a splash or login screen before navigation is ready."
  ],
  "checklist": [
    "Valid /.well-known/apple-app-site-association and /.well-known/assetlinks.json files.",
    "Configured Xcode Associated Domains and AndroidManifest autoVerify intent-filters.",
    "Typed URL parser with auth-gated pending-link replay.",
    "Verification logs from adb pm get-app-links and iOS physical device tests."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
