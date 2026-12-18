import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
