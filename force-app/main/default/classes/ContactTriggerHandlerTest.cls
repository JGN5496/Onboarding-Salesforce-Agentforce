/**
 * @description Test class for ContactTriggerHandler
 * Validates bulk processing with 251+ records for email generation and web lead source logic
 */
@isTest
private class ContactTriggerHandlerTest {
    
    private static final Integer BULK_SIZE = 251;
    
    /**
     * @description Test email generation for blank email addresses on bulk insert
     * Given: 251+ contacts with blank email addresses
     * When: Contacts are inserted
     * Then: Email should be generated as FirstName.LastName@example.com
     */
    @isTest
    static void shouldGenerateEmail_WhenEmailIsBlank() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'First' + i,
                LastName = 'Last' + i
                // Email is blank
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, FirstName, LastName, Email FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            // Salesforce concatenates strings in lowercase when setting Email field
            String expectedEmail = (con.FirstName + '.' + con.LastName + '@example.com').toLowerCase();
            System.assertEquals(expectedEmail, con.Email, 
                               'Email should be generated from FirstName and LastName');
        }
    }
    
    /**
     * @description Test web lead source description assignment on bulk insert
     * Given: 251+ contacts with LeadSource = 'Web'
     * When: Contacts are inserted
     * Then: Description should be set to 'Came from website signup'
     */
    @isTest
    static void shouldSetWebDescription_WhenLeadSourceIsWeb() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'WebFirst' + i,
                LastName = 'WebLast' + i,
                Email = 'existing' + i + '@test.com',
                LeadSource = 'Web'
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, Description FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            System.assertEquals('Came from website signup', con.Description, 
                               'Description should be set for web leads');
        }
    }
    
    /**
     * @description Test both conditions applied when both criteria met
     * Given: 251+ contacts with blank email AND LeadSource = 'Web'
     * When: Contacts are inserted
     * Then: Both Email and Description should be set
     */
    @isTest
    static void shouldHandleBothConditions_WhenBothApply() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'WebBlank' + i,
                LastName = 'Email' + i,
                LeadSource = 'Web'
                // Email is blank
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, FirstName, LastName, Email, Description FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            // Salesforce concatenates strings in lowercase when setting Email field
            String expectedEmail = (con.FirstName + '.' + con.LastName + '@example.com').toLowerCase();
            System.assertEquals(expectedEmail, con.Email, 
                               'Email should be generated from FirstName and LastName');
            System.assertEquals('Came from website signup', con.Description, 
                               'Description should be set for web leads');
        }
    }
    
    /**
     * @description Test that existing email is preserved when provided
     * Given: 251+ contacts with existing email addresses
     * When: Contacts are inserted
     * Then: Existing email should not be overwritten
     */
    @isTest
    static void shouldPreserveExistingEmail_WhenEmailProvided() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'Existing' + i,
                LastName = 'Email' + i,
                Email = 'custom' + i + '@company.com'
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, Email FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Integer i = 0; i < insertedContacts.size(); i++) {
            System.assert(insertedContacts[i].Email.startsWith('custom'), 
                         'Existing email should be preserved');
            System.assert(insertedContacts[i].Email.endsWith('@company.com'), 
                         'Existing email domain should be preserved');
        }
    }
    
    /**
     * @description Test null handling for FirstName and LastName in email generation
     * Given: 251+ contacts with null FirstName and LastName
     * When: Contacts are inserted
     * Then: Email generation should handle null values without exceptions
     */
    @isTest
    static void shouldHandleNullNames_WhenGeneratingEmail() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                LastName = 'OnlyLast' + i
                // FirstName is null, Email is blank
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then: No exceptions means null handling worked
        List<Contact> insertedContacts = [SELECT Id, FirstName, LastName, Email FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            System.assert(con.Email != null, 'Email should be generated even with null FirstName');
            System.assert(con.Email.contains('null'), 'Email should contain null string for missing FirstName');
        }
    }
    
    /**
     * @description Test that same logic applies on update context
     * Given: 251+ contacts initially with email and non-Web lead source
     * When: Contacts are updated to have blank email and Web lead source
     * Then: Email should be regenerated and Description should be set
     */
    @isTest
    static void shouldApplySameLogic_OnUpdate() {
        // Given: Insert contacts with email and non-Web source
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'UpdateFirst' + i,
                LastName = 'UpdateLast' + i,
                Email = 'initial' + i + '@test.com',
                LeadSource = 'Phone'
            ));
        }
        insert contacts;
        
        // When: Update to blank email and Web source
        Test.startTest();
        for (Contact con : contacts) {
            con.Email = ''; // Make blank to trigger generation
            con.LeadSource = 'Web';
        }
        update contacts;
        Test.stopTest();
        
        // Then
        List<Contact> updatedContacts = [SELECT Id, FirstName, LastName, Email, Description FROM Contact];
        System.assertEquals(BULK_SIZE, updatedContacts.size(), 'Should update all contacts');
        
        for (Contact con : updatedContacts) {
            // Salesforce concatenates strings in lowercase when setting Email field
            String expectedEmail = (con.FirstName + '.' + con.LastName + '@example.com').toLowerCase();
            System.assertEquals(expectedEmail, con.Email, 
                               'Email should be regenerated on update when blank');
            System.assertEquals('Came from website signup', con.Description, 
                               'Description should be set on update when LeadSource is Web');
        }
    }
    
    /**
     * @description Test that fields are not modified when conditions are not met
     * Given: 251+ contacts with existing email and non-Web lead source
     * When: Contacts are inserted
     * Then: Email and Description should remain as provided or null
     */
    @isTest
    static void shouldNotModifyFields_WhenConditionsNotMet() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'NoModify' + i,
                LastName = 'Test' + i,
                Email = 'keep' + i + '@test.com',
                LeadSource = 'Referral'
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, Email, Description FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            System.assert(con.Email.startsWith('keep'), 
                         'Email should not be modified when already provided');
            System.assertEquals(null, con.Description, 
                               'Description should remain null when LeadSource is not Web');
        }
    }
    
    /**
     * @description Test edge case with empty string vs null for FirstName/LastName
     * Given: 251+ contacts with empty string FirstName and valid LastName
     * When: Contacts are inserted
     * Then: Email should be generated handling empty strings
     */
    @isTest
    static void shouldHandleEmptyStringNames_WhenGeneratingEmail() {
        // Given
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = '', // Empty string not null
                LastName = 'EmptyFirst' + i
                // Email is blank
            ));
        }
        
        // When
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        // Then
        List<Contact> insertedContacts = [SELECT Id, Email FROM Contact];
        System.assertEquals(BULK_SIZE, insertedContacts.size(), 'Should insert all bulk contacts');
        
        for (Contact con : insertedContacts) {
            System.assert(con.Email != null, 'Email should be generated');
            System.assert(con.Email.contains('@example.com'), 'Email should contain default domain');
        }
    }
    
    /**
     * @description Test governor limits with large data volume
     * Given: 251+ contacts processed in bulk
     * When: Multiple trigger operations executed
     * Then: No governor limit exceptions thrown
     */
    @isTest
    static void shouldNotHitGovernorLimits_WithBulkData() {
        // Given & When
        Test.startTest();
        
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            contacts.add(new Contact(
                FirstName = 'Governor' + i,
                LastName = 'Test' + i,
                LeadSource = 'Web'
                // Email is blank
            ));
        }
        insert contacts;
        
        // Update all contacts
        for (Contact con : contacts) {
            con.LeadSource = 'Phone';
        }
        update contacts;
        
        Test.stopTest();
        
        // Then: No exceptions means governor limits not exceeded
        List<Contact> finalContacts = [SELECT Id, Email, Description FROM Contact];
        System.assertEquals(BULK_SIZE, finalContacts.size(), 
                           'All contacts should be processed without hitting governor limits');
    }
}