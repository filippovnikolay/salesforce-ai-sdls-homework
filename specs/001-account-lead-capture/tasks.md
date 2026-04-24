---
description: "Task list for Lead capture from Account record"
---

# Tasks: Lead capture from Account record

**Input**: Design documents from `/specs/001-account-lead-capture/`  
**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [data-model.md](./data-model.md), [research.md](./research.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: Required per `.specify/memory/constitution.md` and [plan.md](./plan.md) (Apex ≥90% on `LeadCaptureController`; Jest for `validation.js` / component error path).

**Organization**: Phases follow user story priority (P1 → P2 → P3) after shared metadata and Apex foundation.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no blocking dependency on incomplete tasks in the same wave)
- **[Story]**: `US1`, `US2`, `US3` map to [spec.md](./spec.md) user stories

## Path Conventions

All Salesforce metadata under `force-app/main/default/` per [plan.md](./plan.md).

## Phase 1: Setup (shared)

**Purpose**: Confirm environment and design inputs before metadata work.

- [x] T001 Verify `force-app/main/default/` layout matches [plan.md](./plan.md) project structure at repository root `C:\Salesforce\DevSandboxCursor\DevSandboxOrg`
- [x] T002 [P] Run `npm install` at repository root `C:\Salesforce\DevSandboxCursor\DevSandboxOrg` for LWC Jest
- [x] T003 [P] Confirm imperative Apex contract in `specs/001-account-lead-capture/contracts/apex-lead-capture.json` matches planned `LeadCaptureController` API

---

## Phase 2: Foundational (blocking prerequisites)

**Purpose**: Custom Lead fields, Apex controller, and permission set MUST exist before LWC or flexipage can be exercised end-to-end.

**⚠️ CRITICAL**: No user story UI work should merge before T004–T007 complete (deployable bundle).

- [x] T004 Add Lead lookup field metadata `Source_Account__c` in `force-app/main/default/objects/Lead/fields/Source_Account__c.field-meta.xml` per [data-model.md](./data-model.md)
- [x] T005 [P] Add Lead long text field metadata `Capture_Notes__c` (500) in `force-app/main/default/objects/Lead/fields/Capture_Notes__c.field-meta.xml` per [data-model.md](./data-model.md)
- [x] T006 Implement bulk-safe `LeadCaptureController.cls` and `LeadCaptureController.cls-meta.xml` in `force-app/main/default/classes/` per [research.md](./research.md) and [contracts/apex-lead-capture.json](./contracts/apex-lead-capture.json)
- [x] T007 Add `Lead_Capture_Access.permissionset-meta.xml` in `force-app/main/default/permissionsets/` granting Lead Read/Create, FLS on written fields (including custom fields), and Apex class access for `LeadCaptureController` per [data-model.md](./data-model.md)

**Checkpoint**: Deploy fields + Apex + permission set to a sandbox; assign `Lead_Capture_Access` to a test user before US1 validation.

---

## Phase 3: User Story 1 — Create a lead from the Account page (Priority: P1)

**Goal**: User submits valid data on Account record page → Lead created, success toast with Lead name, form cleared; `Source_Account__c` and `Capture_Notes__c` populated.

**Independent Test**: See [spec.md](./spec.md) User Story 1 — valid submission creates Lead, toast, cleared form, correct Account link.

### Tests for User Story 1 (REQUIRED unless spec/plan documents an approved exception)

- [x] T008 [US1] Create `LeadCaptureControllerTest.cls` and `LeadCaptureControllerTest.cls-meta.xml` in `force-app/main/default/classes/` covering successful single create and bulk list insert (align with [plan.md](./plan.md) constitution check)

### Implementation for User Story 1

- [x] T009 [P] [US1] Add `force-app/main/default/lwc/leadCaptureForm/constants.js` with Lead Source options (Web, Phone Inquiry, Partner Referral, Other) and max notes length constant
- [x] T010 [US1] Add `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.html` with SLDS inputs for all spec fields
- [x] T011 [US1] Add `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.js` using `getRecord` for current Account Name (default Company), imperative Apex call to `LeadCaptureController`, `ShowToastEvent` on success, reset fields after success
- [x] T012 [P] [US1] Add `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.js-meta.xml` targeting `lightning__RecordPage` for `Account`
- [x] T013 [P] [US1] Add `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.css` only if layout/spacing requires custom rules
- [x] T014 [US1] Register `c:leadCaptureForm` (or equivalent API name) on `force-app/main/default/flexipages/Account_Record_Page.flexipage-meta.xml` per [research.md](./research.md)

**Checkpoint**: Manual UAT on Account record: happy path only may still lack full client-side validation until US2.

---

## Phase 4: User Story 2 — Validation before save (Priority: P2)

**Goal**: Block submit when required fields missing, email invalid, or notes >500 characters; show clear inline or component-level guidance without creating a Lead.

**Independent Test**: See [spec.md](./spec.md) User Story 2 — each invalid case blocks submit with visible messaging.

### Tests for User Story 2 (REQUIRED unless spec/plan documents an approved exception)

- [x] T015 [P] [US2] Add Jest tests in `force-app/main/default/lwc/leadCaptureForm/__tests__/validation.test.js` covering required fields, email shape, and notes length

### Implementation for User Story 2

- [x] T016 [US2] Implement validation helpers in `force-app/main/default/lwc/leadCaptureForm/validation.js` (pure functions for testability)
- [x] T017 [US2] Integrate `validation.js` into submit handler in `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.js` so invalid submits never call Apex
- [x] T018 [US2] Update `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.html` to display field-level validity / help text consistent with SLDS

**Checkpoint**: All client-side invalid combinations from spec blocked with feedback.

---

## Phase 5: User Story 3 — Clear feedback when save cannot complete (Priority: P3)

**Goal**: Server-side failure returns actionable message; error toast; form values retained for retry.

**Independent Test**: See [spec.md](./spec.md) User Story 3 — simulate DML or permission failure; toast shows reason; inputs unchanged.

### Tests for User Story 3 (REQUIRED unless spec/plan documents an approved exception)

- [x] T019 [P] [US3] Extend `force-app/main/default/classes/LeadCaptureControllerTest.cls` with negative cases (e.g. invalid Account Id, DML exception path, bulk partial failure if supported by controller contract)

### Implementation for User Story 3

- [x] T020 [US3] Ensure `force-app/main/default/classes/LeadCaptureController.cls` maps DML and guard failures into structured results per [contracts/apex-lead-capture.json](./contracts/apex-lead-capture.json)
- [x] T021 [US3] Update `force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.js` to show error `ShowToastEvent` with server `message` and skip field reset on failure
- [x] T022 [P] [US3] Add or extend Jest in `force-app/main/default/lwc/leadCaptureForm/__tests__/leadCaptureForm.test.js` mocking Apex to assert error toast + retained state

**Checkpoint**: Error path matches spec without clearing user input.

---

## Phase 6: Polish & cross-cutting concerns

**Purpose**: Coverage gate, Jest stability, formatting.

- [x] T023 Run `sf apex run test --tests LeadCaptureControllerTest --result-format human --code-coverage --wait 10` from `C:\Salesforce\DevSandboxCursor\DevSandboxOrg` and iterate until `LeadCaptureController` coverage is ≥90% with zero failures (see [quickstart.md](./quickstart.md))
- [x] T024 [P] Run `npm run test:unit` from `C:\Salesforce\DevSandboxCursor\DevSandboxOrg` and fix failing LWC Jest tests
- [x] T025 [P] Run `npm run prettier:verify` from `C:\Salesforce\DevSandboxCursor\DevSandboxOrg` on changed metadata and fix formatting if needed

---

## Dependencies & execution order

### Phase dependencies

- **Phase 1** → no prerequisites.
- **Phase 2** → depends on Phase 1; **blocks** all user-story phases (fields + Apex + perm set).
- **Phase 3 (US1)** → depends on Phase 2; delivers MVP (create + toast + flexipage).
- **Phase 4 (US2)** → depends on Phase 3 baseline LWC existing (extends same bundle).
- **Phase 5 (US3)** → depends on Phase 3 Apex/LWC existing (extends controller + component).
- **Phase 6** → depends on Phases 3–5 for meaningful coverage and Jest suite.

### User story dependencies

- **US1**: First vertical slice after Phase 2.
- **US2**: Touches same LWC files as US1; complete US1 happy path first to avoid rework conflicts.
- **US3**: Touches same Apex/LWC files; complete after US2 or in parallel with US2 only on non-overlapping commits if team coordinates.

### Within each user story

- Apex test class (T008) follows controller (T006) from Phase 2 — T008 is first task in US1 phase after foundation.
- LWC HTML/JS interdependent; constants file parallel where possible.

### Parallel opportunities

- T002 ∥ T003; T005 ∥ T004 after T004 started (different field files) — actually T004 and T005 fully parallel.
- T009 ∥ T012 ∥ T013 after T010 started; T015 ∥ T019 ∥ T022 when their story’s main files exist.
- T024 ∥ T025 in Phase 6 after T023 passes.

---

## Parallel example: User Story 1

```bash
# After T010 started, parallel-friendly tasks:
Task: "Add force-app/main/default/lwc/leadCaptureForm/constants.js ..."
Task: "Add force-app/main/default/lwc/leadCaptureForm/leadCaptureForm.js-meta.xml ..."
```

---

## Implementation strategy

### MVP first (User Story 1)

1. Complete Phase 1–2 (metadata + Apex + permission set).
2. Complete Phase 3 (US1) including flexipage.
3. **STOP and VALIDATE**: Deploy; assign permission set; run UAT for User Story 1; run `sf apex run test` for baseline coverage.

### Incremental delivery

1. Add Phase 4 (US2) → client validation + Jest.
2. Add Phase 5 (US3) → server error contract + UI handling + negative Apex tests.
3. Phase 6 → coverage ≥90%, full Jest green, prettier.

### Parallel team strategy

- Developer A: Phase 2 Apex + permission set.
- Developer B: Phase 3 LWC shell after T006 interface agreed (contract in repo).
- Merge before flexipage if single branch; flexipage (T014) last among US1 tasks to avoid partial page deploy.

---

## Notes

- Task IDs are sequential T001–T025; `[P]` only where dependencies allow.
- `[US#]` labels map to [spec.md](./spec.md) priorities.
- Exact Apex/LWC filenames MUST match [plan.md](./plan.md) (`LeadCaptureController`, `leadCaptureForm`).
- Commit after each task or logical group; use `sf project deploy start` per [quickstart.md](./quickstart.md).
