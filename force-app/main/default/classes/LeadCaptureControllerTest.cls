@IsTest
private class LeadCaptureControllerTest {
  @TestSetup
  static void setupData() {
    Account acc = new Account(Name = 'Capture Test Account');
    insert acc;
  }

  private static Account getTestAccount() {
    return [
      SELECT Id, Name
      FROM Account
      WHERE Name = 'Capture Test Account'
      LIMIT 1
    ];
  }

  @IsTest
  static void createLeads_single_success() {
    Account acc = getTestAccount();
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = acc.Id;
    req.firstName = 'Pat';
    req.lastName = 'Smith';
    req.email = 'pat.smith@example.com';
    req.phone = '555-0100';
    req.company = acc.Name;
    req.leadSource = 'Web';
    req.captureNotes = 'Met at booth';

    Test.startTest();
    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );
    Test.stopTest();

    System.assertEquals(1, results.size(), 'one result row');
    System.assertEquals(true, results[0].success, results[0].message);
    System.assertNotEquals(null, results[0].leadId);
    System.assertEquals('Pat Smith', results[0].leadName);

    Lead created = [
      SELECT Company, Email, LeadSource, Source_Account__c, Capture_Notes__c
      FROM Lead
      WHERE Id = :results[0].leadId
    ];
    System.assertEquals(acc.Name, created.Company);
    System.assertEquals('pat.smith@example.com', created.Email);
    System.assertEquals('Web', created.LeadSource);
    System.assertEquals(acc.Id, created.Source_Account__c);
    System.assertEquals('Met at booth', created.Capture_Notes__c);
  }

  @IsTest
  static void createLeads_bulk_success() {
    Account acc = getTestAccount();
    List<LeadCaptureController.LeadCaptureRequest> reqs = new List<LeadCaptureController.LeadCaptureRequest>();
    for (Integer i = 0; i < 5; i++) {
      LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
      req.accountId = acc.Id;
      req.lastName = 'Bulk' + i;
      req.email = 'bulk' + i + '@example.com';
      req.company = acc.Name;
      req.leadSource = 'Other';
      reqs.add(req);
    }

    Test.startTest();
    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      reqs
    );
    Test.stopTest();

    System.assertEquals(5, results.size());
    for (LeadCaptureController.LeadCaptureResult r : results) {
      System.assertEquals(true, r.success, r.message);
    }
  }

  @IsTest
  static void createLeads_validation_missingLastName() {
    Account acc = getTestAccount();
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = acc.Id;
    req.lastName = '';
    req.email = 'x@example.com';
    req.company = 'Co';
    req.leadSource = 'Web';

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );

    System.assertEquals(1, results.size());
    System.assertEquals(false, results[0].success);
    System.assert(results[0].message.contains('Last Name'));
  }

  @IsTest
  static void createLeads_validation_badLeadSource() {
    Account acc = getTestAccount();
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = acc.Id;
    req.lastName = 'Bad';
    req.email = 'bad@example.com';
    req.company = 'Co';
    req.leadSource = 'InvalidValue';

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );

    System.assertEquals(false, results[0].success);
    System.assert(results[0].message.contains('Lead Source'));
  }

  @IsTest
  static void createLeads_validation_notesTooLong() {
    Account acc = getTestAccount();
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = acc.Id;
    req.lastName = 'Long';
    req.email = 'long@example.com';
    req.company = 'Co';
    req.leadSource = 'Web';
    List<String> noteParts = new List<String>();
    for (Integer i = 0; i < 501; i++) {
      noteParts.add('x');
    }
    req.captureNotes = String.join(noteParts, '');

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );

    System.assertEquals(false, results[0].success);
    System.assert(results[0].message.contains('500'));
  }

  @IsTest
  static void createLeads_validation_nonAccountId() {
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = UserInfo.getUserId();
    req.lastName = 'X';
    req.email = 'x@example.com';
    req.company = 'Co';
    req.leadSource = 'Web';

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );

    System.assertEquals(false, results[0].success);
    System.assert(results[0].message.contains('Account'));
  }

  @IsTest
  static void createLeads_validation_invalidIdString() {
    LeadCaptureController.LeadCaptureRequest req = new LeadCaptureController.LeadCaptureRequest();
    req.accountId = 'not-an-id';
    req.lastName = 'X';
    req.email = 'x@example.com';
    req.company = 'Co';
    req.leadSource = 'Web';

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ req }
    );

    System.assertEquals(false, results[0].success);
  }

  @IsTest
  static void createLeads_emptyRequestList_returnsEmpty() {
    System.assertEquals(
      0,
      LeadCaptureController.createLeads(
          new List<LeadCaptureController.LeadCaptureRequest>()
        )
        .size()
    );
    System.assertEquals(0, LeadCaptureController.createLeads(null).size());
  }

  @IsTest
  static void createLeads_mixed_validAndInvalid() {
    Account acc = getTestAccount();
    LeadCaptureController.LeadCaptureRequest bad = new LeadCaptureController.LeadCaptureRequest();
    bad.accountId = acc.Id;
    bad.lastName = '';
    bad.email = 'a@a.com';
    bad.company = 'C';
    bad.leadSource = 'Web';

    LeadCaptureController.LeadCaptureRequest good = new LeadCaptureController.LeadCaptureRequest();
    good.accountId = acc.Id;
    good.lastName = 'Ok';
    good.email = 'ok@example.com';
    good.company = acc.Name;
    good.leadSource = 'Phone Inquiry';

    List<LeadCaptureController.LeadCaptureResult> results = LeadCaptureController.createLeads(
      new List<LeadCaptureController.LeadCaptureRequest>{ bad, good }
    );

    System.assertEquals(2, results.size());
    System.assertEquals(false, results[0].success);
    System.assertEquals(true, results[1].success);
  }
}
