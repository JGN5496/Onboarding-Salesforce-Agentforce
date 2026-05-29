/**
 * WebSearchService class for performing Google web search callouts.
 * This class provides functionality to search the web using Google's search API.
 */
public class WebSearchService {
    
    /**
     * Performs a synchronous Google web search with the provided search query.
     * 
     * @param searchQuery The search term to query Google with
     * @return String The HTTP response body containing search results
     * @throws CalloutException if the callout fails
     * 
     * @example
     * String results = WebSearchService.performSearch('Salesforce Einstein');
     */
    public static String performSearch(String searchQuery) {
        if (String.isBlank(searchQuery)) {
            throw new IllegalArgumentException('Search query cannot be blank');
        }
        
        // Encode the search query for URL
        String encodedQuery = EncodingUtil.urlEncode(searchQuery, 'UTF-8');
        
        // Construct the Google search URL
        String endpoint = 'https://www.google.com/search?q=' + encodedQuery;
        
        // Create HTTP request
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('GET');
        req.setTimeout(120000); // 120 seconds timeout
        
        // Send the request
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        // Check response status
        if (res.getStatusCode() == 200) {
            return res.getBody();
        } else {
            throw new CalloutException('Search failed with status code: ' + res.getStatusCode());
        }
    }
    
    /**
     * Performs an asynchronous Google web search using a future method.
     * Useful for making callouts from triggers or other non-async contexts.
     * 
     * @param searchQuery The search term to query Google with
     * 
     * @example
     * WebSearchService.performSearchAsync('Salesforce Trailhead');
     */
    @future(callout=true)
    public static void performSearchAsync(String searchQuery) {
        try {
            String results = performSearch(searchQuery);
            System.debug('Search results: ' + results);
        } catch (Exception e) {
            System.debug('Error performing search: ' + e.getMessage());
        }
    }
}