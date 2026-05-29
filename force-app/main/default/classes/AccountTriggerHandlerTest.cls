/**
 * @description Test class for AccountTriggerHandler
 * Validates bulk processing with 251+ records for high-value customer and Finance industry logic
 */
@isTest
private class AccountTriggerHandlerTest {
    
    private static final Integer BULK_SIZE = 251;
    
    /**
     * @description Test high-value customer description assignment on bulk insert
     * Given: 251+ accounts with AnnualRevenue > 1,000,000
     * When: Accounts are inserted
     * Then: Description should be set to 'High-value customer'
     */
    @isTest
    static void shouldSetHighValueDescription_WhenAnnualRevenueExceedsThreshold() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'HighValueAccount_' + i,
                AnnualRevenue = 1500000 // Over $1M threshold
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Description FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals('High-value customer', acc.Description, 
                               'Description should be set for high-value accounts');
        }
    }
    
    /**
     * @description Test Finance industry rating assignment on bulk insert
     * Given: 251+ accounts with Industry = 'Finance'
     * When: Accounts are inserted
     * Then: Rating should be set to 'Hot'
     */
    @isTest
    static void shouldSetHotRating_WhenIndustryIsFinance() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'FinanceAccount_' + i,
                Industry = 'Finance'
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Rating FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals('Hot', acc.Rating, 
                               'Rating should be set to Hot for Finance industry accounts');
        }
    }
    
    /**
     * @description Test both conditions applied when both criteria met
     * Given: 251+ accounts with AnnualRevenue > 1,000,000 AND Industry = 'Finance'
     * When: Accounts are inserted
     * Then: Both Description and Rating should be set
     */
    @isTest
    static void shouldSetBothFields_WhenBothConditionsMet() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'HighValueFinanceAccount_' + i,
                AnnualRevenue = 2000000, // Over $1M threshold
                Industry = 'Finance'
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Description, Rating FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals('High-value customer', acc.Description, 
                               'Description should be set for high-value accounts');
            System.assertEquals('Hot', acc.Rating, 
                               'Rating should be set to Hot for Finance industry accounts');
        }
    }
    
    /**
     * @description Test that fields are not modified when conditions are not met
     * Given: 251+ accounts with low revenue and non-Finance industry
     * When: Accounts are inserted
     * Then: Description and Rating should remain null
     */
    @isTest
    static void shouldNotModifyFields_WhenConditionsNotMet() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'StandardAccount_' + i,
                AnnualRevenue = 50000, // Below $1M threshold
                Industry = 'Technology'
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Description, Rating FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals(null, acc.Description, 
                               'Description should remain null when revenue is below threshold');
            System.assertEquals(null, acc.Rating, 
                               'Rating should remain null when industry is not Finance');
        }
    }
    
    /**
     * @description Test null handling for AnnualRevenue and Industry fields
     * Given: 251+ accounts with null AnnualRevenue and null Industry
     * When: Accounts are inserted
     * Then: No exceptions thrown, fields remain null
     */
    @isTest
    static void shouldHandleNullValues_WhenFieldsAreNull() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'NullFieldAccount_' + i
                // AnnualRevenue and Industry are null by default
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Description, Rating, AnnualRevenue, Industry 
                                          FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals(null, acc.AnnualRevenue, 'AnnualRevenue should remain null');
            System.assertEquals(null, acc.Industry, 'Industry should remain null');
            System.assertEquals(null, acc.Description, 'Description should remain null');
            System.assertEquals(null, acc.Rating, 'Rating should remain null');
        }
    }
    
    /**
     * @description Test that same logic applies on update context
     * Given: 251+ accounts initially without high-value or Finance attributes
     * When: Accounts are updated to meet the criteria
     * Then: Description and Rating should be set appropriately
     */
    @isTest
    static void shouldApplySameLogic_OnUpdate() {
        // Given: Insert accounts without criteria met
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'UpdateTestAccount_' + i,
                AnnualRevenue = 50000,
                Industry = 'Technology'
            ));
        }
        insert accounts;
        
        // When: Update to meet criteria
        Test.startTest();
        for (Account acc : accounts) {
            acc.AnnualRevenue = 1500000; // Now over $1M
            acc.Industry = 'Finance'; // Now Finance
        }
        update accounts;
        Test.stopTest();
        
        // Then
        List<Account> updatedAccounts = [SELECT Id, Description, Rating FROM Account];
        System.assertEquals(BULK_SIZE, updatedAccounts.size(), 'Should update all accounts');
        
        for (Account acc : updatedAccounts) {
            System.assertEquals('High-value customer', acc.Description, 
                               'Description should be set on update when revenue exceeds threshold');
            System.assertEquals('Hot', acc.Rating, 
                               'Rating should be set to Hot on update when industry is Finance');
        }
    }
    
    /**
     * @description Test edge case with AnnualRevenue exactly at threshold
     * Given: 251+ accounts with AnnualRevenue = exactly 1,000,000
     * When: Accounts are inserted
     * Then: Description should NOT be set (condition is > not >=)
     */
    @isTest
    static void shouldNotSetDescription_WhenRevenueEqualsThreshold() {
        // Given
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'ThresholdAccount_' + i,
                AnnualRevenue = 1000000 // Exactly $1M
            ));
        }
        
        // When
        Test.startTest();
        insert accounts;
        Test.stopTest();
        
        // Then
        List<Account> insertedAccounts = [SELECT Id, Description FROM Account];
        System.assertEquals(BULK_SIZE, insertedAccounts.size(), 'Should insert all bulk accounts');
        
        for (Account acc : insertedAccounts) {
            System.assertEquals(null, acc.Description, 
                               'Description should NOT be set when revenue equals threshold (> not >=)');
        }
    }
    
    /**
     * @description Test governor limits with large data volume
     * Given: 251+ accounts processed in bulk
     * When: Multiple trigger operations executed
     * Then: No governor limit exceptions thrown
     */
    @isTest
    static void shouldNotHitGovernorLimits_WithBulkData() {
        // Given & When
        Test.startTest();
        
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            accounts.add(new Account(
                Name = 'GovernorTestAccount_' + i,
                AnnualRevenue = 1500000,
                Industry = 'Finance'
            ));
        }
        insert accounts;
        
        // Update all accounts
        for (Account acc : accounts) {
            acc.AnnualRevenue = 2000000;
        }
        update accounts;
        
        Test.stopTest();
        
        // Then: No exceptions means governor limits not exceeded
        List<Account> finalAccounts = [SELECT Id, Description, Rating FROM Account];
        System.assertEquals(BULK_SIZE, finalAccounts.size(), 
                           'All accounts should be processed without hitting governor limits');
    }
}