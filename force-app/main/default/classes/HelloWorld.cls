/**
 * HelloWorld utility class for demonstrating basic Apex functionality.
 * This class provides a simple method to print a greeting message.
 */
public class HelloWorld {
    
    /**
     * Prints "Hello Agentforce" to the debug log.
     * This method demonstrates basic System.debug functionality.
     * 
     * @example
     * HelloWorld.printMessage();
     */
    public static void printMessage() {
        System.debug('Hello Agentforce');
    }
    
    /**
     * Concatenates two strings and prints the result to the debug log.
     * 
     * @param str1 The first string to concatenate
     * @param str2 The second string to concatenate
     * 
     * @example
     * HelloWorld.concatenateAndPrint('Hello', ' World');
     */
    public static void concatenateAndPrint(String str1, String str2) {
        String result = str1 + str2;
        System.debug(result);
    }

}