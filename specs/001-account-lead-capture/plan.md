# Implementation Plan: Lead capture from Account record

**Branch**: `[001-account-lead-capture]` | **Date**: 2026-04-24 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/001-account-lead-capture/spec.md` plus technical direction: Apex controller (bulk-safe Lead create, error handling), `leadCaptureForm` LWC with modular structure, Apex tests targeting ≥90% controller coverage with `sf apex run test`, Account flexipage hosting the component.

**Note**: This file is produced by `/speckit.plan`. Execution sequencing lives in `/speckit.tasks` (not generated here).

## Summary

Deliver an Account–embedded lead capture experience: users submit a small form that creates
one Lead per action, links it to the current Account (`Source_Account__c`), stores optional
notes (`Capture_Notes__c`), and surfaces success or failure via Lightning toasts. Server
logic lives in a dedicated Apex controller (bulkified insert pattern, structured errors);
the UI is `leadCaptureForm` (SLDS, client validation, `lightning/toast`). Metadata includes
custom Lead fields, `Lead_Capture_Access` permission set, and an update to
`Account_Record_Page` flexipage to host the component. Verification includes Apex tests
(meeting ≥90% coverage on the controller) run with `sf apex run test`, plus LWC Jest where
logic warrants.

## Technical Context

**Language/Version**: Apex (API 66.0 per `sfdx-project.json`), JavaScript (LWC ES modules)  
**Primary Dependencies**: Salesforce DX (`sf`), Lightning Base Components, `@salesforce/apex`, `lightning/navigation` (optional for deep-link to Lead)  
**Storage**: Salesforce Lead standard object + custom fields `Source_Account__c` (Lookup Account), `Capture_Notes__c` (Long Text Area 500)  
**Testing**: `sf apex run test` (named tests on controller test class); `npm run test:unit` / `sfdx-lwc-jest` for LWC modules with validation logic  
**Target Platform**: Lightning Experience, Account record flexipage (desktop-first per spec)  
**Project Type**: Salesforce DX metadata (`force-app/main/default`)  
**Performance Goals**: One Lead insert per user submit; round-trip under ~3s in normal sandbox load; single-row DML and minimal SOQL (none required beyond optional future enrichment)  
**Constraints**: Governor-safe Apex (no SOQL/DML in loops); client notes max 500 chars; email format validated client-side and trust platform for server-side email field type  
**Scale/Scope**: Single-record UX; controller accepts list-shaped input so bulk tests and future batch use stay safe

## Constitution Check

_GATE: Passed before Phase 0. Re-checked after Phase 1 design._

Verify alignment with `.specify/memory/constitution.md`:

- **Code quality**: Scoped to `force-app` metadata for this feature; Apex uses `with sharing`,
  explicit CRUD/FLS checks (or `Security.stripInaccessible`) before insert; LWC follows
  eslint/prettier project scripts.
- **Testing**: `LeadCaptureControllerTest` covers success, DML failure messaging, bulk
  insert of multiple leads in one call, and permission-denied or invalid-input paths where
  testable; LWC Jest for validation helpers / submit flow mocks.
- **UX consistency**: SLDS form layout, `lightning-input`/`lightning-combobox`/`lightning-textarea`,
  loading state on submit, `ShowToastEvent` for success/error; retain field values on error
  per spec.
- **Performance**: One `insert` per request for typical UI; bulk test uses single DML on
  list; no SOQL in loops; documented CPU/query budget as low for this feature.

_Post–Phase 1: No violations; Complexity Tracking not required._

## Project Structure

### Documentation (this feature)

```text
specs/001-account-lead-capture/
├── plan.md              # This file
├── research.md          # Phase 0
├── data-model.md        # Phase 1
├── quickstart.md        # Phase 1
├── contracts/           # Phase 1 (Apex wire contract)
├── spec.md
└── tasks.md             # Created by /speckit.tasks (separate command)
```

### Source Code (repository root)

```text
force-app/main/default/
├── classes/
│   ├── LeadCaptureController.cls
│   ├── LeadCaptureController.cls-meta.xml
│   ├── LeadCaptureControllerTest.cls
│   └── LeadCaptureControllerTest.cls-meta.xml
├── lwc/
│   └── leadCaptureForm/
│       ├── leadCaptureForm.js
│       ├── leadCaptureForm.html
│       ├── leadCaptureForm.css
│       ├── leadCaptureForm.js-meta.xml
│       ├── validation.js          # email, required set, notes length
│       └── constants.js           # max notes length, lead source options
├── objects/Lead/fields/
│   ├── Source_Account__c.field-meta.xml
│   └── Capture_Notes__c.field-meta.xml
├── permissionsets/
│   └── Lead_Capture_Access.permissionset-meta.xml
└── flexipages/
    └── Account_Record_Page.flexipage-meta.xml
```

**Structure Decision**: Standard Salesforce DX layout under `force-app/main/default`. LWC
logic is split into `validation.js` and `constants.js` to keep the main component readable
and testable with Jest. Apex test class is co-located with the controller.

## Complexity Tracking

No constitution violations required justification for this design.

## Phase 0 & 1 outputs (references)

| Artifact   | Path                             | Purpose                                           |
| ---------- | -------------------------------- | ------------------------------------------------- |
| Research   | [research.md](./research.md)     | Sharing, errors, Lead Source, flexipage placement |
| Data model | [data-model.md](./data-model.md) | Fields, relationships, validation rules           |
| Contracts  | [contracts/](./contracts/)       | Imperative Apex request/response shape            |
| Quickstart | [quickstart.md](./quickstart.md) | Deploy, tests, UAT on Account page                |

## Verification (from planning input)

1. After implementation: run targeted Apex tests, e.g.  
   `sf apex run test --tests LeadCaptureControllerTest --result-format human --code-coverage --wait 10`  
   (adjust flags to org defaults). Coverage on `LeadCaptureController` MUST be ≥90%.
2. Fix any failures before merge; capture command output in PR or release notes if required
   by team process.
3. Run `npm run test:unit` for `leadCaptureForm` when Jest tests are added.
