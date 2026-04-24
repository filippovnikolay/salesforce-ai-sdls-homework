# Quickstart: Lead capture from Account record

## Prerequisites

- Salesforce CLI (`sf`) authenticated to a Dev Hub or sandbox with Lead and Account
  available.
- Node.js for LWC Jest (`npm install` at repo root).

## Deploy metadata

From repository root (adjust target org alias):

```text
sf project deploy start --source-dir force-app/main/default --target-org <your-alias>
```

Deploy at minimum: Lead field metadata, permission set, Apex classes, LWC bundle, updated
`Account_Record_Page` flexipage.

## Assign access

Assign permission set **Lead Capture Access** (`Lead_Capture_Access`) to your test user.

## Apex tests and coverage

Run controller tests (names may match implementation):

```text
sf apex run test --tests LeadCaptureControllerTest --result-format human --code-coverage --wait 10
```

Confirm **≥90%** class coverage on `LeadCaptureController` and zero failures. If the org
requires running all local tests, use org-appropriate flags and still verify controller
coverage in the output.

## LWC unit tests

```text
npm run test:unit
```

## Manual UAT

1. Open an Account record on Lightning.
2. Use the capture form: submit valid data → success toast, form clears, Lead created with
   Source Account populated.
3. Omit required fields → inline errors, no save.
4. Trigger a server error (e.g. validation rule) → error toast, values retained.
