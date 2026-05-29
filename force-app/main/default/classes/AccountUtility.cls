public with sharing class AccountUtility {
    
    // 1. Basic Query: Get the Top 5 Accounts by Annual Revenue
    public static List<Account> getTopAccounts() {
        List<Account> topAccounts = [
            SELECT Id, Name, AnnualRevenue, Industry 
            FROM Account 
            WHERE AnnualRevenue != null 
            ORDER BY AnnualRevenue DESC 
            LIMIT 5
        ];
        
        System.debug('--- Found ' + topAccounts.size() + ' top accounts ---');
        for(Account acc : topAccounts) {
            System.debug('Account: ' + acc.Name + ' | Revenue: ' + acc.AnnualRevenue);
        }
        
        return topAccounts;
    }

    // 2. Query with Bind Variable: Find Accounts by a specific Industry
    public static List<Account> getAccountsByIndustry(String industryName) {
        // The colon (:) tells Salesforce to inject the value of the Apex variable into the query
        List<Account> industryAccounts = [
            SELECT Id, Name, Phone, Website 
            FROM Account 
            WHERE Industry = :industryName
        ];
        
        System.debug('--- Found ' + industryAccounts.size() + ' accounts in the ' + industryName + ' industry ---');
        
        return industryAccounts;
    }

    // 3. Parent-to-Child Relationship Query: Get Accounts and their related Contacts
    public static List<Account> getAccountsWithContacts() {
        // The inner query (SELECT ... FROM Contacts) fetches the child records
        List<Account> accsWithContacts = [
            SELECT Id, Name, (SELECT Id, FirstName, LastName FROM Contacts) 
            FROM Account 
            LIMIT 5
        ];
        
        System.debug('--- Accounts and their Contact counts ---');
        for (Account acc : accsWithContacts) {
            System.debug('Account: ' + acc.Name + ' has ' + acc.Contacts.size() + ' related contacts.');
        }
        
        return accsWithContacts;        
    }
} 