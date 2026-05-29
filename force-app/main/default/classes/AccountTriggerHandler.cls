/**
 * @description Handler class for AccountTrigger
 * Implements standardized trigger handler pattern with bulkified logic
 */
public with sharing class AccountTriggerHandler {
    
    /**
     * @description Handles before insert trigger context
     * Business Logic: Set high-value customer description and Finance industry rating
     * @param lstNewAccounts List of new Account records (Trigger.new)
     */
    public static void onBeforeInsert(List<Account> lstNewAccounts) {
        for (Account acc : lstNewAccounts) {
            // Set Description for high-value accounts
            if (acc.AnnualRevenue != null && acc.AnnualRevenue > 1000000) {
                acc.Description = 'High-value customer';
            }
            
            // Set Rating for Finance industry accounts
            if (acc.Industry == 'Finance') {
                acc.Rating = 'Hot';
            }
        }
    }
    
    /**
     * @description Handles before update trigger context
     * Business Logic: Apply same rules as insert (high-value description and Finance rating)
     * @param lstNewAccounts List of new Account records (Trigger.new)
     * @param mapOldAccounts Map of old Account records (Trigger.oldMap)
     */
    public static void onBeforeUpdate(List<Account> lstNewAccounts, Map<Id, Account> mapOldAccounts) {
        for (Account acc : lstNewAccounts) {
            // Set Description for high-value accounts
            if (acc.AnnualRevenue != null && acc.AnnualRevenue > 1000000) {
                acc.Description = 'High-value customer';
            }
            
            // Set Rating for Finance industry accounts
            if (acc.Industry == 'Finance') {
                acc.Rating = 'Hot';
            }
        }
    }
}