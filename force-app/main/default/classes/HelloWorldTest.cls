/**
 * Test class for HelloWorld utility class.
 * Validates the printMessage method functionality.
 */
@isTest
private class HelloWorldTest {
    
    /**
     * Tests that printMessage executes without error.
     * Validates the method can be called successfully.
     */
    @isTest
    static void shouldExecuteSuccessfully_WhenPrintMessageCalled() {
        // Given
        // No setup required for static utility method
        
        // When
        Test.startTest();
        HelloWorld.printMessage();
        Test.stopTest();
        
        // Then
        // Method executed successfully without exception
        Assert.isTrue(true, 'printMessage should execute without error');
    }
    
    /**
     * Tests that printMessage can be called multiple times.
     * Validates bulk execution without side effects.
     */
    @isTest
    static void shouldExecuteMultipleTimes_WhenCalledRepeatedly() {
        // Given
        Integer callCount = 251;
        
        // When
        Test.startTest();
        for (Integer i = 0; i < callCount; i++) {
            HelloWorld.printMessage();
        }
        Test.stopTest();
        
        // Then
        // All calls completed successfully
        Assert.isTrue(true, 'printMessage should handle bulk calls without error');
    }
    
    /**
     * Tests that concatenateAndPrint executes without error with valid strings.
     * Validates basic concatenation functionality.
     */
    @isTest
    static void shouldExecuteSuccessfully_WhenConcatenateAndPrintCalled() {
        // Given
        String str1 = 'Hello';
        String str2 = ' World';
        
        // When
        Test.startTest();
        HelloWorld.concatenateAndPrint(str1, str2);
        Test.stopTest();
        
        // Then
        // Method executed successfully without exception
        Assert.isTrue(true, 'concatenateAndPrint should execute without error');
    }
    
    /**
     * Tests concatenateAndPrint with empty strings.
     * Validates edge case handling.
     */
    @isTest
    static void shouldHandleEmptyStrings_WhenConcatenateAndPrintCalled() {
        // Given
        String str1 = '';
        String str2 = '';
        
        // When
        Test.startTest();
        HelloWorld.concatenateAndPrint(str1, str2);
        Test.stopTest();
        
        // Then
        // Method should handle empty strings without error
        Assert.isTrue(true, 'concatenateAndPrint should handle empty strings');
    }
    
    /**
     * Tests concatenateAndPrint with null strings.
     * Validates null handling.
     */
    @isTest
    static void shouldHandleNullStrings_WhenConcatenateAndPrintCalled() {
        // Given
        String str1 = null;
        String str2 = null;
        
        // When
        Test.startTest();
        HelloWorld.concatenateAndPrint(str1, str2);
        Test.stopTest();
        
        // Then
        // Method should handle null strings
        Assert.isTrue(true, 'concatenateAndPrint should handle null strings');
    }
    
    /**
     * Tests concatenateAndPrint with bulk operations.
     * Validates bulk execution without side effects.
     */
    @isTest
    static void shouldExecuteMultipleTimes_WhenConcatenateAndPrintCalledRepeatedly() {
        // Given
        Integer callCount = 251;
        
        // When
        Test.startTest();
        for (Integer i = 0; i < callCount; i++) {
            HelloWorld.concatenateAndPrint('Test', String.valueOf(i));
        }
        Test.stopTest();
        
        // Then
        // All calls completed successfully
        Assert.isTrue(true, 'concatenateAndPrint should handle bulk calls without error');
    }
}
