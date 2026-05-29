# WebSearchService Class Documentation

## Overview

The `WebSearchService` class is a utility class designed to perform Google web searches through HTTP callouts from within Salesforce. This class provides both synchronous and asynchronous methods to query Google's search engine and retrieve search results.

### When to Use This Class

You would use this class when:
- You need to programmatically search the web for information from within Salesforce
- You want to integrate external web search capabilities into your Salesforce application
- You need to retrieve search results that can be processed or displayed in Salesforce
- You want to automate research or data gathering tasks that involve web searches

### Important Prerequisites

Before using this class, you must:
1. **Set up Remote Site Settings**: Add `https://www.google.com` to your Salesforce Remote Site Settings to allow outbound HTTP callouts
2. **Review API Terms**: Ensure your usage complies with Google's Terms of Service for automated queries
3. **Consider Rate Limits**: Be aware that excessive automated queries may be blocked by Google

---

## Methods

### 1. `performSearch(String searchQuery)`

#### What It Does
This method performs a synchronous (blocking) Google web search and returns the HTML response containing search results. It's the main workhorse of the class.

#### When to Use It
- When you need immediate search results in your code flow
- When calling from a synchronous context (like a controller method, batch job, or scheduled job)
- When you need to process the search results immediately after making the call

#### Parameters
- **`searchQuery`** (String, required): The search term or phrase you want to query Google with
  - Cannot be blank or null
  - Will be automatically URL-encoded to handle special characters

#### Return Type
- **Returns**: `String` - The full HTTP response body containing Google's search results (typically HTML)

#### Exceptions
- **`IllegalArgumentException`**: Thrown if the search query is blank or null
- **`CalloutException`**: Thrown if the HTTP callout fails or returns a non-200 status code

#### Best Practices
- Always validate your search query before calling this method
- Wrap calls in try-catch blocks to handle potential exceptions gracefully
- Be mindful of governor limits (max 100 callouts per transaction)
- Consider the 120-second timeout when planning user experience

#### Example Usage

```apex
// Basic usage
try {
    String results = WebSearchService.performSearch('Salesforce Einstein');
    System.debug('Search completed successfully');
    // Process results here
} catch (IllegalArgumentException e) {
    System.debug('Invalid search query: ' + e.getMessage());
} catch (CalloutException e) {
    System.debug('Search failed: ' + e.getMessage());
}

// Searching with a dynamic query
String userQuery = 'Lightning Web Components tutorial';
String searchResults = WebSearchService.performSearch(userQuery);
```

---

### 2. `performSearchAsync(String searchQuery)`

#### What It Does
This method performs an asynchronous Google web search using a future method. The search happens in the background without blocking your current transaction.

#### When to Use It
- When calling from triggers (which don't allow synchronous callouts)
- When you don't need immediate results and want to avoid blocking the user
- When you want to perform a search as a "fire and forget" operation
- When you need to stay within governor limits in the current transaction

#### Parameters
- **`searchQuery`** (String, required): The search term or phrase you want to query Google with

#### Return Type
- **Returns**: `void` (no return value, as it runs asynchronously)

#### Exceptions
- Exceptions are caught internally and logged to the debug log
- Will not throw exceptions back to the calling code

#### Best Practices
- Use this method when immediate results aren't necessary
- Remember that future methods have their own governor limits (50 future calls per transaction)
- Check debug logs to see if the search was successful
- Combine with Platform Events or custom logging if you need to track async results

#### Example Usage

```apex
// Fire and forget search from a trigger
trigger AccountTrigger on Account (after insert) {
    for (Account acc : Trigger.new) {
        // Search for information about the new account
        WebSearchService.performSearchAsync(acc.Name + ' company information');
    }
}

// Async search from a controller
public class SearchController {
    @AuraEnabled
    public static void initiateBackgroundSearch(String query) {
        WebSearchService.performSearchAsync(query);
        // Returns immediately; search happens in background
    }
}
```

---

## How the Methods Work Internally

### `performSearch(String searchQuery)` - Line by Line

Let's walk through exactly what happens when you call this method:

1. **Validation Check**
   ```apex
   if (String.isBlank(searchQuery)) {
       throw new IllegalArgumentException('Search query cannot be blank');
   }
   ```
   - First, the method checks if your search query is empty, null, or just whitespace
   - If it is, it immediately throws an error to prevent making a useless callout
   - This saves API calls and helps you catch bugs early

2. **URL Encoding**
   ```apex
   String encodedQuery = EncodingUtil.urlEncode(searchQuery, 'UTF-8');
   ```
   - Takes your search query and converts it into a URL-safe format
   - Example: `"Salesforce & Einstein"` becomes `"Salesforce+%26+Einstein"`
   - This ensures special characters (spaces, ampersands, etc.) work correctly in URLs
   - Uses UTF-8 encoding to support international characters

3. **Build the Search URL**
   ```apex
   String endpoint = 'https://www.google.com/search?q=' + encodedQuery;
   ```
   - Constructs the complete Google search URL
   - Example result: `https://www.google.com/search?q=Salesforce+Einstein`
   - This is the same URL you'd see if you searched in your browser

4. **Create HTTP Request Object**
   ```apex
   HttpRequest req = new HttpRequest();
   req.setEndpoint(endpoint);
   req.setMethod('GET');
   req.setTimeout(120000);
   ```
   - Creates a new HTTP request object (think of it as a blank form)
   - Sets the destination URL (where to send the request)
   - Specifies we're using GET method (standard for retrieving web pages)
   - Sets a timeout of 120,000 milliseconds (120 seconds or 2 minutes)
   - If Google doesn't respond within 2 minutes, Salesforce will give up and throw an error

5. **Send the Request**
   ```apex
   Http http = new Http();
   HttpResponse res = http.send(req);
   ```
   - Creates an HTTP object (this is like the postal service that delivers your request)
   - Sends the request to Google and waits for a response
   - This is where the actual network communication happens
   - The code pauses here until Google responds or the timeout occurs

6. **Check the Response Status**
   ```apex
   if (res.getStatusCode() == 200) {
       return res.getBody();
   } else {
       throw new CalloutException('Search failed with status code: ' + res.getStatusCode());
   }
   ```
   - Checks if Google responded with status code 200 (which means "OK, here's your data")
   - If successful (200), returns the HTML body containing the search results
   - If unsuccessful (any other code like 404, 500, etc.), throws an error with the status code
   - Common status codes: 200 (success), 403 (forbidden), 404 (not found), 500 (server error)

### `performSearchAsync(String searchQuery)` - Line by Line

1. **Method Annotation**
   ```apex
   @future(callout=true)
   ```
   - This special annotation tells Salesforce: "Run this method in the background"
   - `callout=true` specifically says: "This method will make external HTTP calls"
   - Salesforce queues this up and runs it after your current transaction completes

2. **Try-Catch Wrapper**
   ```apex
   try {
       String results = performSearch(searchQuery);
       System.debug('Search results: ' + results);
   } catch (Exception e) {
       System.debug('Error performing search: ' + e.getMessage());
   }
   ```
   - Wraps everything in error handling so exceptions don't break the async process
   - Calls the synchronous `performSearch` method to do the actual work
   - Logs the results to the debug log (since there's no UI to display them)
   - If anything goes wrong, catches the error and logs it instead of crashing
   - This is why the async version is safer for background operations

---

## Complete Usage Examples

### Example 1: Search from a Lightning Web Component Controller

```apex
public class SearchComponentController {
    
    @AuraEnabled
    public static String searchWeb(String query) {
        try {
            String results = WebSearchService.performSearch(query);
            // You might want to parse and filter the HTML here
            return results;
        } catch (Exception e) {
            throw new AuraHandledException('Search failed: ' + e.getMessage());
        }
    }
}
```

### Example 2: Batch Job that Researches Accounts

```apex
public class AccountResearchBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id, Name FROM Account WHERE Industry = null');
    }
    
    public void execute(Database.BatchableContext bc, List<Account> scope) {
        for (Account acc : scope) {
            try {
                String searchResults = WebSearchService.performSearch(acc.Name + ' industry');
                // Parse results and update account
            } catch (Exception e) {
                System.debug('Failed to research account: ' + acc.Name);
            }
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Account research complete');
    }
}
```

---

## Important Notes and Limitations

### Governor Limits
- **Callouts per transaction**: Maximum 100 synchronous callouts per transaction
- **Future calls per transaction**: Maximum 50 future method calls per transaction
- **Total heap size**: Results can be large; watch your heap usage
- **Timeout**: Maximum 120 seconds per callout (already configured in the class)

### Remote Site Settings Required
You must add this to Setup > Security > Remote Site Settings:
- **Remote Site Name**: Google
- **Remote Site URL**: `https://www.google.com`
- **Active**: Checked

### Response Format
- The response is raw HTML from Google's search results page
- You'll need to parse this HTML if you want structured data
- Consider using a library or regex patterns to extract specific information
- Google's HTML structure can change, so parsing logic may need updates

### Rate Limiting and Terms of Service
- Google may block or rate-limit automated queries
- Consider implementing exponential backoff for failed requests
- Review Google's Terms of Service for automated queries
- For production use, consider using Google Custom Search API instead

### Testing Considerations
- Use `Test.setMock()` in test classes to avoid actual callouts
- Create mock HTTP responses for predictable testing
- Test both success and failure scenarios
- Don't make actual callouts in tests (they'll fail without Remote Site Settings)

---

## Related Salesforce Concepts

### HTTP Callouts
- This class demonstrates basic HTTP callout patterns in Salesforce
- Learn more: [Salesforce HTTP Callouts Documentation](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_classes_restful_http.htm)

### Future Methods
- The `@future` annotation enables asynchronous execution
- Learn more: [Future Methods Documentation](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_invoking_future_methods.htm)

### Remote Site Settings
- Required for all external HTTP callouts
- Learn more: [Remote Site Settings](https://help.salesforce.com/articleView?id=configuring_remoteproxy.htm)

---

## Summary

The `WebSearchService` class provides a simple but powerful way to perform web searches from within Salesforce. Use `performSearch()` when you need immediate results, and `performSearchAsync()` when you can wait for background processing. Always remember to set up Remote Site Settings and handle exceptions appropriately in your code.