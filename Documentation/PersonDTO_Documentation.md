# PersonDTO Class Documentation

## Overview

`PersonDTO` is a Data Transfer Object (DTO) class designed to represent person information in Salesforce. It provides a structured way to handle person data with nested address and phone number information, making it ideal for JSON serialization/deserialization and data transfer between different layers of your application.

---

## Class Structure

### Main Class: PersonDTO

The main class contains person-level properties and two inner classes for complex data structures.

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `firstName` | String | First name of the person |
| `lastName` | String | Last name of the person |
| `gender` | String | Gender of the person |
| `age` | Integer | Age of the person |
| `address` | Address | Nested address information (inner class) |
| `phoneNumbers` | List\<PhoneNumber\> | List of phone numbers (inner class) |

---

## Constructors

### 1. No-Argument Constructor

```apex
public PersonDTO()
```

**Purpose:**  
Creates an empty PersonDTO instance with default values. This constructor is essential for JSON deserialization.

**Behavior:**
- Initializes the `phoneNumbers` list as an empty `List<PhoneNumber>()`
- All other properties remain `null` until explicitly set
- This is the constructor called automatically when using `JSON.deserialize()`

**Usage Example:**
```apex
// Create empty instance
PersonDTO person = new PersonDTO();

// Set properties manually
person.firstName = 'Alice';
person.lastName = 'Smith';
person.gender = 'female';
person.age = 32;

// Initialize address
person.address = new PersonDTO.Address('202', 'Los Angeles', 'CA');

// Add phone numbers
person.phoneNumbers.add(new PersonDTO.PhoneNumber('mobile', '9876543210'));
```

**When to Use:**
- When deserializing JSON into a PersonDTO object
- When you need to build the object incrementally by setting properties one at a time
- When working with Salesforce's JSON parser

---

### 2. Parameterized Constructor (4 Arguments)

```apex
public PersonDTO(String firstName, String lastName, String gender, Integer age)
```

**Purpose:**  
Creates a PersonDTO instance with the four main person attributes pre-populated. This is a convenience constructor for quick object creation.

**Parameters Explained:**

1. **firstName** (`String`)
   - The person's first name
   - Example: `'Alice'`
   - Can be null if unknown

2. **lastName** (`String`)
   - The person's last name
   - Example: `'Smith'`
   - Can be null if unknown

3. **gender** (`String`)
   - The person's gender
   - Example: `'female'`, `'male'`, `'non-binary'`
   - Flexible string format to accommodate various gender values
   - Can be null if not specified

4. **age** (`Integer`)
   - The person's age in years
   - Example: `32`
   - Must be a whole number (Integer type)
   - Can be null if unknown

**Behavior:**
- **Calls the no-arg constructor first**: The line `this();` invokes the no-arg constructor, which initializes the `phoneNumbers` list
- **Sets the four parameters**: Assigns the provided values to their respective properties
- **Leaves nested objects null**: The `address` property remains `null` and must be set separately if needed
- **Initializes empty phoneNumbers list**: Ready to accept phone number entries

**Internal Flow:**
```apex
public PersonDTO(String firstName, String lastName, String gender, Integer age) {
    this();                    // Step 1: Call no-arg constructor (initializes phoneNumbers list)
    this.firstName = firstName; // Step 2: Assign first name
    this.lastName = lastName;   // Step 3: Assign last name
    this.gender = gender;       // Step 4: Assign gender
    this.age = age;            // Step 5: Assign age
    // address remains null - must be set separately
    // phoneNumbers is now an empty list - ready for entries
}
```

**Usage Example:**
```apex
// Create person with basic info
PersonDTO person = new PersonDTO('Alice', 'Smith', 'female', 32);

// At this point:
// - person.firstName = 'Alice'
// - person.lastName = 'Smith'
// - person.gender = 'female'
// - person.age = 32
// - person.address = null (needs to be set)
// - person.phoneNumbers = empty List<PhoneNumber>

// Add address separately
person.address = new PersonDTO.Address('202', 'Los Angeles', 'CA');

// Add phone numbers
person.phoneNumbers.add(new PersonDTO.PhoneNumber('mobile', '9876543210'));
person.phoneNumbers.add(new PersonDTO.PhoneNumber('home', '5551234567'));
```

**When to Use:**
- When you have the basic person information available at instantiation time
- When you want cleaner, more readable code for object creation
- When address and phone numbers will be added later in the code flow
- When migrating from or integrating with systems that provide these four core fields

**Why Only 4 Parameters?**
- The constructor includes only the most essential person attributes
- Address and phone numbers are complex nested objects that are better set separately
- Keeping the parameter list to 4 maintains code readability (Salesforce best practice threshold)
- More flexible - not all persons may have addresses or phone numbers at creation time

---

## Inner Classes

### Address Inner Class

Represents a physical address with three components.

**Constructor:**
```apex
public Address(String streetAddress, String city, String state)
```

**Parameters:**
- `streetAddress`: Street address (e.g., '202', '123 Main St')
- `city`: City name (e.g., 'Los Angeles')
- `state`: State code or name (e.g., 'CA', 'California')

**Example:**
```apex
PersonDTO.Address addr = new PersonDTO.Address('202', 'Los Angeles', 'CA');
```

---

### PhoneNumber Inner Class

Represents a phone number with type and value.

**Constructor:**
```apex
public PhoneNumber(String type, String numberValue)
```

**Parameters:**
- `type`: Phone type (e.g., 'mobile', 'home', 'work', 'fax')
- `numberValue`: The actual phone number as a string

**Example:**
```apex
PersonDTO.PhoneNumber phone = new PersonDTO.PhoneNumber('mobile', '9876543210');
```

---

## Complete Usage Examples

### Example 1: Using Parameterized Constructor with Full Data

```apex
// Create person with constructor
PersonDTO person = new PersonDTO('Alice', 'Smith', 'female', 32);

// Add address
person.address = new PersonDTO.Address('202', 'Los Angeles', 'CA');

// Add multiple phone numbers
person.phoneNumbers.add(new PersonDTO.PhoneNumber('mobile', '9876543210'));
person.phoneNumbers.add(new PersonDTO.PhoneNumber('work', '5551234567'));

// Convert to JSON
String jsonOutput = person.toJson();
System.debug(jsonOutput);
```

**Output:**
```json
{
  "firstName": "Alice",
  "lastName": "Smith",
  "gender": "female",
  "age": 32,
  "address": {
    "streetAddress": "202",
    "city": "Los Angeles",
    "state": "CA"
  },
  "phoneNumbers": [
    {
      "type": "mobile",
      "numberValue": "9876543210"
    },
    {
      "type": "work",
      "numberValue": "5551234567"
    }
  ]
}
```

### Example 2: Deserializing from JSON

```apex
String jsonString = '{"firstName":"Alice","lastName":"Smith","gender":"female","age":32,"address":{"streetAddress":"202","city":"Los Angeles","state":"CA"},"phoneNumbers":[{"type":"mobile","numberValue":"9876543210"}]}';

// Deserialize - uses no-arg constructor internally
PersonDTO person = PersonDTO.fromJson(jsonString);

// Access properties
System.debug('Name: ' + person.firstName + ' ' + person.lastName);
System.debug('City: ' + person.address.city);
System.debug('Mobile: ' + person.phoneNumbers[0].numberValue);
```

### Example 3: Building Incrementally with No-Arg Constructor

```apex
// Create empty instance
PersonDTO person = new PersonDTO();

// Set properties as data becomes available
person.firstName = 'John';
person.lastName = 'Doe';

// Later, when more data is available
person.gender = 'male';
person.age = 45;

// Add address when known
person.address = new PersonDTO.Address('123 Main St', 'New York', 'NY');

// Add phone numbers as they're collected
person.phoneNumbers.add(new PersonDTO.PhoneNumber('mobile', '1234567890'));
```

---

## Key Design Decisions

### Why Two Constructors?

1. **No-arg constructor**: Required for JSON deserialization and provides maximum flexibility
2. **4-parameter constructor**: Convenience method for common use cases where basic info is available upfront

### Why Not a Constructor with All Parameters?

Creating a constructor like `PersonDTO(firstName, lastName, gender, age, address, phoneNumbers)` would:
- Violate Salesforce best practices (excessive parameters)
- Reduce code readability
- Be less flexible (forces you to have all data upfront)
- Make the code harder to maintain

### Constructor Chaining

The parameterized constructor calls `this()` to invoke the no-arg constructor first. This ensures:
- The `phoneNumbers` list is always initialized
- Consistent object state regardless of which constructor is used
- Code reuse and maintainability

---

## Best Practices

1. **Always use the parameterized constructor** when you have the four basic fields available
2. **Set address and phone numbers separately** after construction for better code clarity
3. **Use fromJson()** when deserializing JSON strings
4. **Use toJson()** when you need to serialize the object to JSON
5. **Check for null** before accessing nested objects (address, phoneNumbers)

---

## Related Methods

- `toJson()` - Serializes the PersonDTO instance to a JSON string
- `fromJson(String)` - Static method to deserialize JSON into a PersonDTO instance

---

## API Version

- **Current Version**: 66.0
- **Class Type**: Public (no sharing keyword - pure data container)

---

## File Locations

- **Class File**: `force-app/main/default/classes/PersonDTO.cls`
- **Metadata File**: `force-app/main/default/classes/PersonDTO.cls-meta.xml`
- **Documentation**: `Documentation/PersonDTO_Documentation.md`