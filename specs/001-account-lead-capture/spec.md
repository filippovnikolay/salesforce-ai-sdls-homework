# Feature Specification: Lead capture from Account record

**Feature Branch**: `[001-account-lead-capture]`  
**Created**: 2026-04-24  
**Status**: Draft  
**Input**: User description: build a record-page capture experience that creates Leads from an Account with validation, toasts, custom Lead fields, and a dedicated permission set for access.

## User Scenarios & Testing _(mandatory)_

### User Story 1 - Create a lead from the Account page (Priority: P1)

A sales or marketing user viewing an Account record opens the capture area on that page,
enters the required lead details (and optional details where offered), and submits. A new
Lead is created using that information, the user sees confirmation that names the new
Lead, and the capture area resets so another entry can be made without leaving the page.

**Why this priority**: This is the core outcome: fast lead entry in context of the Account
that sourced the interest.

**Independent Test**: From a single Account record, complete one valid submission and
confirm a new Lead exists with the entered values, correct link back to the Account, and
that the capture area is empty again with a success confirmation shown.

**Acceptance Scenarios**:

1. **Given** the user is on an Account record page with the capture experience visible,
   **When** they complete all required fields with valid values and submit,
   **Then** a Lead is created, a success confirmation appears including the new Lead’s
   name, and all capture fields return to their initial empty/default state.
2. **Given** the user has entered valid data including optional fields,
   **When** they submit,
   **Then** optional values are stored on the Lead and the two custom linkage fields
   (source Account and capture notes) reflect the Account context and notes entered.

---

### User Story 2 - Validation before save (Priority: P2)

The user must fix missing or invalid input before any create attempt is sent. Required
fields, email format, and notes length are enforced in the capture experience so the user
understands what to correct without relying on a failed save.

**Why this priority**: Prevents bad data and avoids unnecessary server work; reduces user
confusion.

**Independent Test**: Omit each required field in turn and attempt submit; enter an
invalid email; enter notes over the maximum length—each case blocks submit and surfaces a
clear message without creating a Lead.

**Acceptance Scenarios**:

1. **Given** one or more required fields are empty or Lead Source is unset,
   **When** the user tries to submit,
   **Then** submission is blocked and the user sees which requirements are not met.
2. **Given** email is present but not a valid email shape,
   **When** the user tries to submit,
   **Then** submission is blocked and the user is prompted to fix the email format.
3. **Given** notes exceed five hundred characters,
   **When** the user tries to submit,
   **Then** submission is blocked and the user is informed of the length limit.

---

### User Story 3 - Clear feedback when save cannot complete (Priority: P3)

When the create action fails after valid input (for example validation or access rules on
the server, or a temporary fault), the user sees an error confirmation that explains the
failure in plain language and the form retains their entries so they can adjust and retry
unless a full reset is more appropriate for security—here entries SHOULD remain for retry
after errors.

**Why this priority**: Trust and recoverability when something goes wrong outside the
user’s control.

**Independent Test**: Simulate or trigger a failing create while input is valid; confirm
an error confirmation with a readable reason and that the user can correct and resubmit
without re-navigating away from the Account.

**Acceptance Scenarios**:

1. **Given** all client-side checks pass,
   **When** the create action returns a failure,
   **Then** the user sees an error confirmation that includes the failure reason supplied by
   the system and the form still holds the submitted values for correction or retry.

---

### Edge Cases

- Parent Account has no name: Company cannot be defaulted; user must still satisfy the
  required Company field manually (same as any empty default).
- User pastes into Notes: length is enforced at five hundred characters (truncate or block
  excess per validation story).
- Standard Lead duplicate or matching rules: failure surfaces through the error path in User
  Story 3 with the message returned by the platform.
- User lacks permission to create Leads or use the custom fields: create fails with a clear
  error; only users with the designated access profile can complete User Story 1.

## Requirements _(mandatory)_

### Functional Requirements

- **FR-001**: The product MUST provide a capture experience embedded on the Account record
  page administrators configure (Account Lightning record page).
- **FR-002**: The capture experience MUST collect: First Name (optional text), Last Name
  (required text), Email (required, valid email format), Phone (optional), Company
  (required text, defaulted from the parent Account’s name when available), Lead Source
  (required; choices exactly: Web, Phone Inquiry, Partner Referral, Other), Notes (optional
  text area, maximum five hundred characters).
- **FR-003**: On successful create, the product MUST show a success confirmation that
  includes the new Lead’s name and MUST clear all capture fields to their initial state.
- **FR-004**: On failed create, the product MUST show an error confirmation that includes the
  failure reason and MUST retain field values for retry.
- **FR-005**: The product MUST enforce required fields, email format, and notes length
  before invoking create.
- **FR-006**: On submit, the product MUST create one Lead record with the captured values
  and MUST set standard or specified fields so the Lead is usable in normal sales flows.
- **FR-007**: The Lead object MUST gain custom storage: a lookup to the Account the user
  was on when capturing (Source Account), and long text for notes from the form (Capture
  Notes), with API names `Source_Account__c` and `Capture_Notes__c` respectively, the latter
  limited to five hundred characters at the data model.
- **FR-008**: Each successful Lead MUST populate Source Account with the current Account
  and Capture Notes with the Notes value when provided.
- **FR-009**: A permission set `Lead_Capture_Access` MUST exist and, when assigned, MUST
  grant users the ability to read and create Leads, field access for both custom fields,
  and permission to run the save logic backing the capture experience.

### Key Entities

- **Account**: Parent context for capture; supplies default Company name from its Name
  field.
- **Lead**: Person/company interest record created from the form; includes standard fields
  aligned to the capture fields plus Source Account and Capture Notes custom fields.
- **Permission assignment**: `Lead_Capture_Access` bundles the rights needed for this flow.

### Constitution-Driven Non-Functional Requirements

- **Code quality**: Single-feature change set; sharing and field-level access reviewed for
  Lead create from internal users only; validation rules documented for reviewers.
- **Testing**: User Story 1–3 each have acceptance scenarios above; automated regression for
  successful create, validation blocking, and error path per repository constitution;
  manual UAT on an Account record page with and without the permission set assigned.
- **UX consistency**: Capture layout follows org Lightning design patterns; keyboard focus
  moves logically; loading state during submit; toasts for success and error align with
  standard Lightning feedback patterns.
- **Performance**: Single Lead create per submit; no unbounded data in one transaction;
  target that submit completes within typical interactive expectations (under three seconds
  under normal org load) or surfaces the error path.

## Success Criteria _(mandatory)_

### Measurable Outcomes

- **SC-001**: A representative user completes a valid capture and sees confirmation in
  under two minutes on first attempt when they know the lead details.
- **SC-002**: One hundred percent of documented invalid combinations (missing required,
  bad email, notes over limit) are blocked before create, with visible guidance.
- **SC-003**: In a documented QA set of at least five distinct save-failure cases, every
  case shows the user a non-empty message that states the problem or what to do next.
- **SC-004**: For users with `Lead_Capture_Access`, every successful test submission creates
  exactly one Lead with Source Account equal to the viewed Account.

## Assumptions

- Target users are internal CRM users working in Lightning Experience on desktop; mobile
  layout follows default responsive behavior without a separate mobile-only design for v1.
- Lead Source values are fixed to the four listed values for this release; org-wide
  picklist alignment is handled during implementation if required by the platform.
- Company may be edited after defaulting from Account Name if the user needs a different
  company label on the Lead than the Account name.
- Duplicate Lead rules, validation rules, or required fields elsewhere on Lead may cause
  failures handled by User Story 3.
- Administrators will place the capture experience on the intended Account flexipage and
  assign `Lead_Capture_Access` to the appropriate personas.
- Engineering will use the developer component name `leadCaptureForm` for the capture
  experience referenced in this specification.
