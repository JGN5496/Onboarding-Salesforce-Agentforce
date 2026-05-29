# Implementation Plan

## [Overview]
Refactor AccountTrigger and ContactTrigger to follow the standardized trigger handler pattern already established by OpportunityTrigger.

This refactoring addresses code maintainability and testability issues in the current trigger implementations. AccountTrigger and ContactTrigger currently contain business logic directly within the trigger body, violating separation of concerns principles. By extracting logic into dedicated handler classes following the existing OpportunityTriggerHandler pattern, we achieve better code organization, easier unit testing, and consistent trigger architecture across the org. The refactored handlers will use standardized variable naming conventions (lstNewObjects, lstOldObjects, mapNewObjects, mapOldObjects) and method signatures (onBeforeInsert, onAfterUpdate, etc.) that align with Salesforce best practices and match the existing OpportunityTriggerHandler implementation.

## [Types]
No new custom types, interfaces, or enums are required for this refactoring.

This is a pure code restructuring effort that moves existing business logic into handler classes. All operations work with standard Salesforce SObject types (Account, Contact) and collections (List, Map). The trigger context variables (Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap) will be passed as method parameters using standardized naming conventions.

## [Files]

### New Files to Create:
- `force-app/main/default/classes/AccountTriggerHandler.cls` - Handler class for Account trigger business logic
- `force-app/main/default/classes/AccountTriggerHandler.cls-meta.xml` - Metadata file for AccountTriggerHandler (API version 66.0, Active status)
- `force-app/main/default/classes/ContactTriggerHandler.cls` - Handler class for Contact trigger business logic
- `force-app/main/default/classes/ContactTriggerHandler.cls-meta.xml` - Metadata file for ContactTriggerHandler (API version 66.0, Active status)
- `force-app/main/default/classes/AccountTriggerHandlerTest.cls` - Bulkified test class for AccountTriggerHandler (minimum 251 records)
- `force-app/main/default/classes/AccountTriggerHandlerTest.cls-meta.xml` - Metadata file for test class
- `force-app/main/default/classes/ContactTriggerHandlerTest.cls` - Bulkified test class for ContactTriggerHandler (minimum 251 records)
- `force-app/main/default/classes/ContactTriggerHandlerTest.cls-meta.xml` - Metadata file for test class

### Existing Files to Modify:
- `force-app/main/default/triggers/AccountTrigger.trigger` - Replace inline logic with handler delegation using switch statement
- `force-app/main/default/triggers/ContactTrigger.trigger` - Replace inline logic with handler delegation using switch statement

### Files Unchanged:
- `force-app/main/default/triggers/OpportunityTrigger.trigger` - Already follows correct pattern (reference implementation)
- `force-app/main/default/classes/OpportunityTriggerHandler.cls` - Already follows correct pattern (reference implementation)
- All `-meta.xml` files for triggers remain unchanged (API version 65.0/66.0, Active status)

## [Functions]

### AccountTriggerHandler.cls (New):
- `public static void onBeforeInsert(List<Account> lstNewAccounts)` - Handles before insert logic for high-value customer description and Finance industry rating assignment
- `public static void onBeforeUpdate(List<Account> lstNewAccounts, Map<Id, Account> mapOldAccounts)` - Handles before update logic (same business rules as insert)

### ContactTriggerHandler.cls (New):
- `public static void onBeforeInsert(List<Contact> lstNewContacts)` - Handles before insert logic for default email generation and web lead source description
- `public static void onBeforeUpdate(List<Contact> lstNewContacts, Map<Id, Contact> mapOldContacts)` - Handles before update logic (same business rules as insert)

### AccountTrigger.trigger (Modified):
- Remove: Inline for-loop logic for AnnualRevenue and Industry field updates
- Add: Switch statement on Trigger.operationType with BEFORE_INSERT and BEFORE_UPDATE cases calling AccountTriggerHandler methods

### ContactTrigger.trigger (Modified):
- Remove: Inline for-loop logic for Email generation and LeadSource description
- Add: Switch statement on Trigger.operationType with BEFORE_INSERT and BEFORE_UPDATE cases calling ContactTriggerHandler methods

### Test Class Methods (New):
**AccountTriggerHandlerTest.cls:**
- `@isTest static void shouldSetHighValueDescription_WhenAnnualRevenueExceedsThreshold()` - Tests bulk insert with 251+ accounts where AnnualRevenue > 1,000,000
- `@isTest static void shouldSetHotRating_WhenIndustryIsFinance()` - Tests bulk insert with Finance industry accounts
- `@isTest static void shouldSetBothFields_WhenBothConditionsMet()` - Tests combined conditions
- `@isTest static void shouldNotModifyFields_WhenConditionsNotMet()` - Negative test with low revenue and non-Finance industry
- `@isTest static void shouldHandleNullValues_WhenFieldsAreNull()` - Tests null handling for AnnualRevenue and Industry
- `@isTest static void shouldApplySameLogic_OnUpdate()` - Tests before update trigger context with bulk data

**ContactTriggerHandlerTest.cls:**
- `@isTest static void shouldGenerateEmail_WhenEmailIsBlank()` - Tests bulk insert with 251+ contacts missing email addresses
- `@isTest static void shouldSetWebDescription_WhenLeadSourceIsWeb()` - Tests web lead source description assignment
- `@isTest static void shouldHandleBothConditions_WhenBothApply()` - Tests combined email generation and web description
- `@isTest static void shouldPreserveExistingEmail_WhenEmailProvided()` - Tests that existing emails are not overwritten
- `@isTest static void shouldHandleNullNames_WhenGeneratingEmail()` - Tests null handling for FirstName and LastName
- `@isTest static void shouldApplySameLogic_OnUpdate()` - Tests before update trigger context with bulk data

## [Classes]

### AccountTriggerHandler (New):
**Location:** `force-app/main/default/classes/AccountTriggerHandler.cls`
**Access Modifier:** public
**Pattern:** Static utility class (no instance methods, no constructor needed)
**Key Methods:**
- `onBeforeInsert(List<Account>)` - Processes new Account records for high-value customer flagging and Finance industry rating
- `onBeforeUpdate(List<Account>, Map<Id, Account>)` - Applies same business rules on updates with old value comparison capability

**Business Logic:**
- If `AnnualRevenue > 1000000`, set `Description = 'High-value customer'`
- If `Industry == 'Finance'`, set `Rating = 'Hot'`
- Both conditions evaluated independently for each record
- Bulkified processing using for-loops over collections

### ContactTriggerHandler (New):
**Location:** `force-app/main/default/classes/ContactTriggerHandler.cls`
**Access Modifier:** public
**Pattern:** Static utility class (no instance methods, no constructor needed)
**Key Methods:**
- `onBeforeInsert(List<Contact>)` - Processes new Contact records for email generation and web lead description
- `onBeforeUpdate(List<Contact>, Map<Id, Contact>)` - Applies same business rules on updates with old value comparison capability

**Business Logic:**
- If `String.isBlank(Email)`, generate email: `FirstName.LastName@example.com`
- If `LeadSource == 'Web'`, set `Description = 'Came from website signup'`
- Both conditions evaluated independently for each record
- Null-safe email generation with proper string concatenation

### AccountTriggerHandlerTest (New):
**Location:** `force-app/main/default/classes/AccountTriggerHandlerTest.cls`
**Access Modifier:** @isTest private
**Pattern:** Test class following existing test patterns (Given-When-Then structure, Assert.* methods)
**Test Data Volume:** Minimum 251 records per test method to validate bulkification
**Coverage Target:** 100% code coverage of AccountTriggerHandler methods

### ContactTriggerHandlerTest (New):
**Location:** `force-app/main/default/classes/ContactTriggerHandlerTest.cls`
**Access Modifier:** @isTest private
**Pattern:** Test class following existing test patterns (Given-When-Then structure, Assert.* methods)
**Test Data Volume:** Minimum 251 records per test method to validate bulkification
**Coverage Target:** 100% code coverage of ContactTriggerHandler methods

## [Dependencies]

No new external dependencies or package installations required.

This refactoring leverages only standard Salesforce platform features and built-in Apex classes. All required functionality (String methods, List/Map collections, Trigger context variables, Test framework) is available in the current API version (66.0 as specified in sfdx-project.json). The handler pattern follows the existing OpportunityTriggerHandler implementation, ensuring consistency with the codebase's established patterns.

## [Testing]

### Test File Requirements:

**AccountTriggerHandlerTest.cls:**
- Must create minimum 251 Account records per test method to validate governor limit handling
- Use Test.startTest() / Test.stopTest() to reset governor limits
- Follow Given-When-Then commenting structure (matching WebSearchServiceTest.cls style)
- Use Assert.areEqual(), Assert.isTrue(), Assert.isNotNull() methods (modern Apex testing)
- Cover all code paths: both conditions true, each condition individually, both false, null values
- Test both insert and update contexts separately
- Validate Description field updated correctly for high-value accounts
- Validate Rating field updated correctly for Finance industry accounts

**ContactTriggerHandlerTest.cls:**
- Must create minimum 251 Contact records per test method to validate governor limit handling
- Use Test.startTest() / Test.stopTest() to reset governor limits
- Follow Given-When-Then commenting structure
- Use modern Assert.* methods for validations
- Cover email generation scenarios: blank email, null email, existing email preservation
- Cover LeadSource scenarios: Web source description, other sources, null source
- Test null handling for FirstName and LastName in email generation
- Test both insert and update contexts separately

### Existing Test Modifications:
No modifications needed to existing test classes (HelloWorldTest, MathUtilityTest, WebSearchServiceTest).

### Validation Strategies:
- Deploy all classes and triggers to scratch org or sandbox before production
- Execute all test classes: `sfdx force:apex:test:run --testlevel RunLocalTests --resultformat human`
- Verify 100% code coverage for both new handler classes
- Validate trigger execution with manual record creation/update in org
- Check debug logs for proper handler method invocation
- Confirm no existing functionality broken by refactoring

## [Implementation Order]

### Step 1: Create AccountTriggerHandler Class
Create `AccountTriggerHandler.cls` with `onBeforeInsert` and `onBeforeUpdate` methods containing the business logic currently in AccountTrigger. Include complete class documentation comments following existing patterns. Create corresponding `-meta.xml` file with API version 66.0.

### Step 2: Refactor AccountTrigger
Modify `AccountTrigger.trigger` to remove inline logic and implement switch statement on `Trigger.operationType` calling `AccountTriggerHandler.onBeforeInsert()` and `AccountTriggerHandler.onBeforeUpdate()` with standardized parameter names (lstNewAccounts, mapOldAccounts).

### Step 3: Create AccountTriggerHandlerTest Class
Build comprehensive test class with minimum 6 test methods covering all scenarios (high revenue, Finance industry, combined conditions, negative cases, null handling, update context). Each method must use 251+ records. Create corresponding `-meta.xml` file.

### Step 4: Validate Account Refactoring
Deploy AccountTriggerHandler, refactored AccountTrigger, and AccountTriggerHandlerTest to target org. Run tests and verify 100% coverage. Test manual Account creation/update in org UI to confirm functionality preserved.

### Step 5: Create ContactTriggerHandler Class
Create `ContactTriggerHandler.cls` with `onBeforeInsert` and `onBeforeUpdate` methods containing the business logic currently in ContactTrigger. Handle email generation with null-safe string concatenation. Include complete class documentation. Create corresponding `-meta.xml` file with API version 66.0.

### Step 6: Refactor ContactTrigger
Modify `ContactTrigger.trigger` to remove inline logic and implement switch statement on `Trigger.operationType` calling `ContactTriggerHandler.onBeforeInsert()` and `ContactTriggerHandler.onBeforeUpdate()` with standardized parameter names (lstNewContacts, mapOldContacts).

### Step 7: Create ContactTriggerHandlerTest Class
Build comprehensive test class with minimum 6 test methods covering all scenarios (blank email, null email, Web lead source, combined conditions, existing email preservation, null name handling, update context). Each method must use 251+ records. Create corresponding `-meta.xml` file.

### Step 8: Validate Contact Refactoring
Deploy ContactTriggerHandler, refactored ContactTrigger, and ContactTriggerHandlerTest to target org. Run tests and verify 100% coverage. Test manual Contact creation/update in org UI to confirm functionality preserved.

### Step 9: Final Validation
Run full test suite: `sfdx force:apex:test:run --testlevel RunLocalTests`. Verify all tests pass with no degradation in code coverage. Review debug logs for proper trigger-to-handler execution flow. Confirm all three triggers (Account, Contact, Opportunity) follow consistent pattern.

### Step 10: Documentation Update
Add inline comments to all handler methods explaining business logic. Ensure consistent formatting across all three handler classes. Document standardized variable naming conventions in code comments for future maintainability.