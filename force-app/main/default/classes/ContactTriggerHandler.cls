/**
 * @description Handler class for ContactTrigger
 * Implements standardized trigger handler pattern with bulkified logic
 */
public with sharing class ContactTriggerHandler {
    
    /**
     * @description Handles before insert trigger context
     * Business Logic: Generate default email and set web lead source description
     * @param lstNewContacts List of new Contact records (Trigger.new)
     */
    public static void onBeforeInsert(List<Contact> lstNewContacts) {
        for (Contact con : lstNewContacts) {
            // Generate email if blank
            if (String.isBlank(con.Email)) {
                con.Email = con.FirstName + '.' + con.LastName + '@example.com';
            }
            
            // Set description for web leads
            if (con.LeadSource == 'Web') {
                con.Description = 'Came from website signup';
            }
        }
    }
    
    /**
     * @description Handles before update trigger context
     * Business Logic: Apply same rules as insert (email generation and web lead description)
     * @param lstNewContacts List of new Contact records (Trigger.new)
     * @param mapOldContacts Map of old Contact records (Trigger.oldMap)
     */
    public static void onBeforeUpdate(List<Contact> lstNewContacts, Map<Id, Contact> mapOldContacts) {
        for (Contact con : lstNewContacts) {
            // Generate email if blank
            if (String.isBlank(con.Email)) {
                con.Email = con.FirstName + '.' + con.LastName + '@example.com';
            }
            
            // Set description for web leads
            if (con.LeadSource == 'Web') {
                con.Description = 'Came from website signup';
            }
        }
    }
}