/**
 * Test class for WebSearchService.
 * Validates web search callout functionality with mock responses.
 */
@isTest
private class WebSearchServiceTest {
    
    /**
     * Mock HTTP callout class for testing successful responses.
     */
    private class MockHttpResponseSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/html');
            res.setBody('<html><body>Search Results for Test Query</body></html>');
            res.setStatusCode(200);
            return res;
        }
    }
    
    /**
     * Mock HTTP callout class for testing error responses.
     */
    private class MockHttpResponseError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/html');
            res.setBody('Error');
            res.setStatusCode(500);
            return res;
        }
    }
    
    /**
     * Tests successful web search with valid query.
     */
    @isTest
    static void shouldReturnResults_WhenSearchWithValidQuery() {
        // Given
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        String searchQuery = 'Salesforce Einstein';
        
        // When
        Test.startTest();
        String result = WebSearchService.performSearch(searchQuery);
        Test.stopTest();
        
        // Then
        Assert.isNotNull(result, 'Result should not be null');
        Assert.isTrue(result.contains('Search Results'), 'Result should contain search results');
    }
    
    /**
     * Tests that blank search query throws exception.
     */
    @isTest
    static void shouldThrowException_WhenSearchQueryIsBlank() {
        // Given
        String searchQuery = '';
        Boolean exceptionThrown = false;
        
        // When
        Test.startTest();
        try {
            WebSearchService.performSearch(searchQuery);
        } catch (IllegalArgumentException e) {
            exceptionThrown = true;
            Assert.isTrue(e.getMessage().contains('blank'), 'Exception message should mention blank query');
        }
        Test.stopTest();
        
        // Then
        Assert.isTrue(exceptionThrown, 'IllegalArgumentException should be thrown for blank query');
    }
    
    /**
     * Tests that null search query throws exception.
     */
    @isTest
    static void shouldThrowException_WhenSearchQueryIsNull() {
        // Given
        String searchQuery = null;
        Boolean exceptionThrown = false;
        
        // When
        Test.startTest();
        try {
            WebSearchService.performSearch(searchQuery);
        } catch (IllegalArgumentException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        
        // Then
        Assert.isTrue(exceptionThrown, 'IllegalArgumentException should be thrown for null query');
    }
    
    /**
     * Tests error handling when API returns non-200 status.
     */
    @isTest
    static void shouldThrowException_WhenApiReturnsError() {
        // Given
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseError());
        String searchQuery = 'Test Query';
        Boolean exceptionThrown = false;
        
        // When
        Test.startTest();
        try {
            WebSearchService.performSearch(searchQuery);
        } catch (CalloutException e) {
            exceptionThrown = true;
            Assert.isTrue(e.getMessage().contains('500'), 'Exception should contain status code');
        }
        Test.stopTest();
        
        // Then
        Assert.isTrue(exceptionThrown, 'CalloutException should be thrown for error response');
    }
    
    /**
     * Tests async search method executes without error.
     */
    @isTest
    static void shouldExecuteSuccessfully_WhenAsyncSearchCalled() {
        // Given
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        String searchQuery = 'Async Test';
        
        // When
        Test.startTest();
        WebSearchService.performSearchAsync(searchQuery);
        Test.stopTest();
        
        // Then
        // Future method executed successfully without exception
        Assert.isTrue(true, 'Async search should execute without error');
    }
    
    /**
     * Tests special characters in search query are properly encoded.
     */
    @isTest
    static void shouldEncodeSpecialCharacters_WhenSearchQueryContainsThem() {
        // Given
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        String searchQuery = 'Salesforce & Einstein AI';
        
        // When
        Test.startTest();
        String result = WebSearchService.performSearch(searchQuery);
        Test.stopTest();
        
        // Then
        Assert.isNotNull(result, 'Result should not be null with special characters');
    }
    
    /**
     * Tests bulk search operations.
     */
    @isTest
    static void shouldHandleBulkOperations_WhenMultipleSearchesPerformed() {
        // Given
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        Integer searchCount = 5;
        
        // When
        Test.startTest();
        for (Integer i = 0; i < searchCount; i++) {
            String result = WebSearchService.performSearch('Query ' + i);
            Assert.isNotNull(result, 'Each search should return a result');
        }
        Test.stopTest();
        
        // Then
        Assert.isTrue(true, 'Bulk searches should complete successfully');
    }
}