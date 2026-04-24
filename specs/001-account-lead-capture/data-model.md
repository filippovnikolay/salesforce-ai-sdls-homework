# Data model: Lead capture from Account record

## Entities

### Account (standard)

| Usage   | Detail                                                              |
| ------- | ------------------------------------------------------------------- |
| Context | `recordId` on flexipage supplies current Account Id.                |
| Default | `Name` copied into Lead `Company` on load (user may edit per spec). |

### Lead (standard + custom)

| API / field         | Type                | Required on form | Notes                                               |
| ------------------- | ------------------- | ---------------- | --------------------------------------------------- |
| `FirstName`         | Text                | No               | Optional                                            |
| `LastName`          | Text                | Yes              |                                                     |
| `Email`             | Email               | Yes              | Format validated in LWC                             |
| `Phone`             | Phone               | No               | Optional                                            |
| `Company`           | Text                | Yes              | Default from `Account.Name`                         |
| `LeadSource`        | Picklist            | Yes              | Values: Web, Phone Inquiry, Partner Referral, Other |
| `Source_Account__c` | Lookup(Account)     | Yes (system)     | Set from current Account on submit                  |
| `Capture_Notes__c`  | Long Text Area(500) | No               | Maps to Notes field on form; max 500 chars          |

### Permission set: `Lead_Capture_Access`

| Grant  | Detail                                                                                                    |
| ------ | --------------------------------------------------------------------------------------------------------- |
| Object | Lead: Read, Create                                                                                        |
| Fields | FLS Read/Edit on `Source_Account__c`, `Capture_Notes__c` and any standard Lead fields written by the form |
| Apex   | Class access: `LeadCaptureController`                                                                     |

## Validation rules (product + platform)

- **Client**: Required Last Name, Email (format), Company, Lead Source; Notes ≤ 500 chars.
- **Server**: Trust DML exceptions for duplicate rules, validation rules, and required
  fields not covered client-side; surface `getDmlMessage()` (or aggregated message) in
  toast via wrapper.

## Relationships

```
Account (1) ──< (many) Lead via Source_Account__c
```

No schema change to Account; only Lead custom fields.
