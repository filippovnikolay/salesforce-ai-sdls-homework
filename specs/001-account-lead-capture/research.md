# Research: Lead capture from Account record

## Apex sharing and security

**Decision**: Implement `LeadCaptureController` as `with sharing`. Before `insert`, verify
`Lead.SObjectType.getDescribe().isCreateable()` and field-level create access for populated
fields; use `Security.stripInaccessible(AccessType.CREATABLE, leads)` after building the
`Lead` list so inaccessible fields are removed and DML respects FLS.

**Rationale**: Aligns with constitution and permission-set–based rollout; avoids exposing
fields the user cannot write.

**Alternatives considered**: `without sharing` for guaranteed insert — rejected without a
documented security exception; `inherited sharing` — unnecessary for this entry-point class.

## Error handling contract

**Decision**: Use `@AuraEnabled` method that returns a structured JSON-serializable wrapper
(e.g. `LeadCaptureResult` with `success`, `leadId`, `leadName`, `message`) OR throws
`AuraHandledException` with a user-safe message for catastrophic cases. Prefer return
wrapper so LWC always parses one shape and shows `message` in error toasts without parsing
stack traces.

**Rationale**: Spec requires failure reason in toast; wrapper keeps LWC logic simple and
testable.

**Alternatives considered**: Throw on every failure — works but complicates LWC branch
logic for partial success; mix of return and throw — rejected for consistency.

## Bulkification

**Decision**: Public `@AuraEnabled` method accepts `List<LeadCaptureRequest>` (even if UI
sends one element). Build `List<Lead>`, one `insert` with `Database.insert(..., false)` or
all-or-nothing insert based on product choice: use **all-or-nothing** `insert(leads)` for
simplicity in MVP UI; bulk tests pass multiple requests in one call to prove no SOQL/DML
inside loops.

**Rationale**: Satisfies bulk patterns for review and governor limits if the method is ever
reused.

**Alternatives considered**: Single sObject parameter only — simpler signature but weaker
proof of bulk safety in tests.

## Lead Source values

**Decision**: Map UI picklist to standard `Lead.LeadSource` with the four values: Web,
Phone Inquiry, Partner Referral, Other. Deploy or verify picklist metadata so these values
exist in target orgs; if org uses translated labels, API values still match English values
listed in spec.

**Rationale**: Spec names exact values; standard field avoids custom picklist duplication.

**Alternatives considered**: Custom picklist field — rejected as redundant with Lead Source
standard semantics.

## Flexipage placement

**Decision**: Add `leadCaptureForm` to existing `Account_Record_Page.flexipage-meta.xml`
in a secondary column or tab region (e.g. `sidebar` or `main` region after related lists)
with a unique `identifier` such as `leadCaptureForm`.

**Rationale**: Repo already tracks this flexipage; admins merging to other orgs should
compare layout.

**Alternatives considered**: New flexipage type — unnecessary scope for MVP.

## LWC modularity

**Decision**: Extract pure functions in `validation.js` (email regex, required field map,
notes length) and constants in `constants.js` (max length, source options). Main component
handles wire/record context, imperative Apex, toast, and form state.

**Rationale**: Jest can target modules directly; matches user request for proper structure.

**Alternatives considered**: Single large JS file — rejected for maintainability.
