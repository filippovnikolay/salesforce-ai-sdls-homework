public with sharing class LeadCaptureController {
  private static final Set<String> ALLOWED_LEAD_SOURCES = new Set<String>{
    'Web',
    'Phone Inquiry',
    'Partner Referral',
    'Other'
  };

  public class LeadCaptureRequest {
    @AuraEnabled
    public String accountId { get; set; }
    @AuraEnabled
    public String firstName { get; set; }
    @AuraEnabled
    public String lastName { get; set; }
    @AuraEnabled
    public String email { get; set; }
    @AuraEnabled
    public String phone { get; set; }
    @AuraEnabled
    public String company { get; set; }
    @AuraEnabled
    public String leadSource { get; set; }
    @AuraEnabled
    public String captureNotes { get; set; }
  }

  public class LeadCaptureResult {
    @AuraEnabled
    public Boolean success { get; set; }
    @AuraEnabled
    public String leadId { get; set; }
    @AuraEnabled
    public String leadName { get; set; }
    @AuraEnabled
    public String message { get; set; }
  }

  @AuraEnabled(cacheable=false)
  public static List<LeadCaptureResult> createLeads(
    List<LeadCaptureRequest> requests
  ) {
    List<LeadCaptureResult> results = new List<LeadCaptureResult>();
    if (requests == null || requests.isEmpty()) {
      return results;
    }

    Integer n = requests.size();
    for (Integer i = 0; i < n; i++) {
      results.add(new LeadCaptureResult());
    }

    if (!Lead.SObjectType.getDescribe().isCreateable()) {
      for (Integer i = 0; i < n; i++) {
        results[i].success = false;
        results[i].message = 'You do not have permission to create leads.';
      }
      return results;
    }

    List<Lead> toInsert = new List<Lead>();
    List<Integer> batchIndexToRequestIndex = new List<Integer>();

    for (Integer i = 0; i < n; i++) {
      LeadCaptureRequest req = requests[i];
      String validationMessage = validateRequest(req);
      if (validationMessage != null) {
        results[i].success = false;
        results[i].message = validationMessage;
        continue;
      }
      Lead leadRow = buildLead(req);
      toInsert.add(leadRow);
      batchIndexToRequestIndex.add(i);
    }

    if (toInsert.isEmpty()) {
      return results;
    }

    SObjectAccessDecision decision = Security.stripInaccessible(
      AccessType.CREATABLE,
      toInsert
    );
    List<SObject> stripped = decision.getRecords();

    Database.SaveResult[] saveResults = Database.insert(stripped, false);

    for (Integer b = 0; b < saveResults.size(); b++) {
      Integer requestIndex = batchIndexToRequestIndex[b];
      LeadCaptureRequest original = requests[requestIndex];
      if (saveResults[b].isSuccess()) {
        results[requestIndex].success = true;
        results[requestIndex].leadId = saveResults[b].getId();
        results[requestIndex].leadName = buildLeadDisplayName(original);
      } else {
        results[requestIndex].success = false;
        results[requestIndex].message = firstDmlMessage(saveResults[b]);
      }
    }

    return results;
  }

  private static String validateRequest(LeadCaptureRequest req) {
    if (req == null) {
      return 'Request was empty.';
    }
    if (String.isBlank(req.accountId)) {
      return 'Account is required.';
    }
    Id accountId;
    try {
      accountId = req.accountId;
    } catch (Exception ex) {
      return 'Account Id is not valid.';
    }
    if (accountId.getSObjectType() != Account.SObjectType) {
      return 'Account Id must reference an Account.';
    }
    if (String.isBlank(req.lastName)) {
      return 'Last Name is required.';
    }
    if (String.isBlank(req.email)) {
      return 'Email is required.';
    }
    if (String.isBlank(req.company)) {
      return 'Company is required.';
    }
    if (String.isBlank(req.leadSource)) {
      return 'Lead Source is required.';
    }
    if (!ALLOWED_LEAD_SOURCES.contains(req.leadSource)) {
      return 'Lead Source is not an allowed value.';
    }
    if (!String.isBlank(req.captureNotes) && req.captureNotes.length() > 500) {
      return 'Notes cannot exceed 500 characters.';
    }
    return null;
  }

  private static Lead buildLead(LeadCaptureRequest req) {
    Lead l = new Lead();
    l.FirstName = req.firstName;
    l.LastName = req.lastName;
    l.Email = req.email;
    l.Phone = req.phone;
    l.Company = req.company;
    l.LeadSource = req.leadSource;
    l.Source_Account__c = req.accountId;
    l.Capture_Notes__c = req.captureNotes;
    return l;
  }

  private static String buildLeadDisplayName(LeadCaptureRequest req) {
    String first = String.isBlank(req.firstName)
      ? ''
      : req.firstName.trim() + ' ';
    String last = String.isBlank(req.lastName) ? '' : req.lastName.trim();
    String composed = (first + last).trim();
    return String.isBlank(composed) ? 'Lead' : composed;
  }

  private static String firstDmlMessage(Database.SaveResult sr) {
    if (sr == null || sr.isSuccess()) {
      return 'Unknown error.';
    }
    for (Database.Error err : sr.getErrors()) {
      return err.getMessage();
    }
    return 'Lead could not be created.';
  }
}
