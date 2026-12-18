# Configuring iOS Universal Links and Android App Links Reliably (Cấu hình iOS Universal Links và Android App Links Ổn định)

> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-deep-links-universal-app-links` | **License:** MIT

- **EN:** Configures and troubleshoots iOS Universal Links, Android App Links, custom URL schemes, and deferred deep-link routing across cold and warm app states.
- **VI:** **Cấu hình iOS Universal Links và Android App Links Ổn định** - Thiết lập và xử lý sự cố iOS Universal Links, Android App Links, custom URL schemes và định tuyến deferred deep-link ở cả trạng thái mở lạnh lẫn nền.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Configuring iOS Universal Links and Android App Links Reliably** (**Cấu hình iOS Universal Links và Android App Links Ổn định**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Setting up apple-app-site-association (AASA) and assetlinks.json for HTTPS deep links.
- Fixing links that open in Safari or Chrome instead of launching the installed app.
- Implementing a single-source-of-truth route parser for cold start and authenticated redirects.

**Sample Prompts (EN / VI):**
- *"Use `mob-deep-links-universal-app-links` to execute Configuring iOS Universal Links and Android App Links Reliably for my current project."*
- *"Áp dụng skill `mob-deep-links-universal-app-links` (Cấu hình iOS Universal Links và Android App Links Ổn định) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Configuring iOS Universal Links and Android App Links Reliably."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Prefer HTTPS Universal Links and Android App Links over custom URL schemes to prevent scheme hijacking.
- Serve AASA and assetlinks.json over HTTPS with HTTP 200, application/json, and zero redirects.
- Persist pending deep links until auth state and navigation trees are fully hydrated.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Domain & Path Matrix** | Canonical domains, subdomains, and URL path patterns to open in-app. |
| **iOS App Identifiers** | Apple Team ID and Bundle Identifier(s) for AASA. |
| **Android App Identifiers** | Package name and SHA-256 signing certificate fingerprints (debug + Play App Signing). |
| **Auth & Fallback Rules** | Behavior when unauthenticated or when a link points to an unsupported route. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Domain & Path Matrix": "<Canonical domains, subdomains, and URL path patt>",
  "iOS App Identifiers": "<Apple Team ID and Bundle Identifier(s) for AASA.>",
  "Android App Identifiers": "<Package name and SHA-256 signing certificate fin>",
  "Auth & Fallback Rules": "<Behavior when unauthenticated or when a link poi>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Publish Verified Domain Association Files
  - Host /.well-known/apple-app-site-association with applinks details and valid TeamID.BundleID.
  - Host /.well-known/assetlinks.json with delegate_permission/common.handle_all_urls and Play App Signing SHA-256.

### Step 2: Configure Native App Entitlements and Manifests
  - Add Associated Domains (applinks:example.com) to iOS entitlements without wildcards unless needed.
  - Add android:autoVerify="true" intent-filters for https schemes in AndroidManifest.xml.

### Step 3: Build Unified Route Parser and Pending Queue
  - Normalize incoming URLs, validate path/query parameters, and map to typed internal routes.
  - Store pending deep links in memory when the user must complete login or onboarding first.

### Step 4: Verify OS Association Caching and Diagnostics
  - Test iOS AASA via Apple CDN check and device sysdiagnose / swcutil.
  - Run adb shell pm get-app-links <package> on Android 12+ to confirm verified state.

### Step 5: Test Edge Cases Across Browsers and Apps
  - Test links clicked from Mail, Messages, Slack, and QR scanners in cold and warm states.
  - Ensure web fallback pages exist for users who do not have the app installed.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- AASA and assetlinks.json must return HTTP 200 directly without 301/302 redirects and Content-Type: application/json.
- Include the Google Play App Signing SHA-256 fingerprint in assetlinks.json, not just the upload key.
- On iOS, clicking a Universal Link on the exact same domain inside Safari intentionally stays in Safari; test from a different origin or Notes.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Forgetting to update assetlinks.json after enabling Google Play App Signing, breaking autoVerify in production.
- [!] Serving AASA behind Cloudflare/CDN bot challenges or redirects, causing Apple's crawler to fail.
- [!] Dropping deep links when the app launches into a splash or login screen before navigation is ready.

### Verification Checklist
- [ ] Valid /.well-known/apple-app-site-association and /.well-known/assetlinks.json files.
- [ ] Configured Xcode Associated Domains and AndroidManifest autoVerify intent-filters.
- [ ] Typed URL parser with auth-gated pending-link replay.
- [ ] Verification logs from adb pm get-app-links and iOS physical device tests.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/mob-deep-links-universal-app-links.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\mob-deep-links-universal-app-links` (Windows) or `~/.gemini/config/plugins/mob-deep-links-universal-app-links` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/mob-deep-links-universal-app-links/` into `.agents/skills/mob-deep-links-universal-app-links` or `.claude/skills/mob-deep-links-universal-app-links`.

### Repository Layout / Cấu trúc tệp
```text
mob-deep-links-universal-app-links/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/mob-deep-links-universal-app-links/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
