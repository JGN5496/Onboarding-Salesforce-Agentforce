/**
 * Data Transfer Object for person information including address and phone numbers.
 * Used to pass structured person data between layers without exposing SObjects.
 * Serialization-friendly for use with JSON.serialize/deserialize and API responses.
 *
 * @example
 * // Create from constructor
 * PersonDTO person = new PersonDTO('Alice', 'Smith', 'female', 32);
 *
 * // Deserialize from JSON
 * String jsonString = '{"firstName":"Alice","lastName":"Smith","gender":"female","age":32}';
 * PersonDTO person = PersonDTO.fromJson(jsonString);
 *
 * // Serialize to JSON
 * String json = person.toJson();
 */
public class PersonDTO {

    // ─── Properties ──────────────────────────────────────────────────────

    /** First name of the person */
    public String firstName { get; set; }

    /** Last name of the person */
    public String lastName { get; set; }

    /** Gender of the person */
    public String gender { get; set; }

    /** Age of the person */
    public Integer age { get; set; }

    /** Address information */
    public Address address { get; set; }

    /** List of phone numbers */
    public List<PhoneNumber> phoneNumbers { get; set; }

    // ─── Constructors ────────────────────────────────────────────────────

    /**
     * No-arg constructor for deserialization compatibility
     */
    public PersonDTO() {
        this.phoneNumbers = new List<PhoneNumber>();
    }

    /**
     * Parameterized constructor for convenience
     * @param firstName First name of the person
     * @param lastName Last name of the person
     * @param gender Gender of the person
     * @param age Age of the person
     */
    public PersonDTO(String firstName, String lastName, String gender, Integer age) {
        this();
        this.firstName = firstName;
        this.lastName = lastName;
        this.gender = gender;
        this.age = age;
    }

    // ─── Utility Methods ─────────────────────────────────────────────────

    /**
     * Serializes this DTO to a JSON string
     * @return JSON representation of this DTO
     */
    public String toJson() {
        return JSON.serialize(this);
    }

    /**
     * Deserializes a JSON string into a PersonDTO instance
     * @param jsonString The JSON string to deserialize
     * @return A PersonDTO instance
     * @example
     * String json = '{"firstName":"Alice","lastName":"Smith","gender":"female","age":32}';
     * PersonDTO person = PersonDTO.fromJson(json);
     */
    public static PersonDTO fromJson(String jsonString) {
        if (String.isBlank(jsonString)) {
            return new PersonDTO();
        }
        return (PersonDTO) JSON.deserialize(jsonString, PersonDTO.class);
    }

    // ─── Inner Classes ───────────────────────────────────────────────────

    /**
     * Represents a physical address with street, city, and state information
     */
    public class Address {
        /** Street address */
        public String streetAddress { get; set; }

        /** City name */
        public String city { get; set; }

        /** State code or name */
        public String state { get; set; }

        /**
         * No-arg constructor for JSON deserialization
         */
        public Address() {
            // Intentionally empty - used for JSON deserialization
        }

        /**
         * Parameterized constructor for convenience
         * @param streetAddress Street address
         * @param city City name
         * @param state State code or name
         */
        public Address(String streetAddress, String city, String state) {
            this.streetAddress = streetAddress;
            this.city = city;
            this.state = state;
        }
    }

    /**
     * Represents a phone number with type and value
     */
    public class PhoneNumber {
        /** Type of phone number (mobile, home, work, etc.) */
        public String type { get; set; }

        /** The phone number value */
        public String numberValue { get; set; }

        /**
         * No-arg constructor for JSON deserialization
         */
        public PhoneNumber() {
            // Intentionally empty - used for JSON deserialization
        }

        /**
         * Parameterized constructor for convenience
         * @param type Type of phone number
         * @param numberValue The phone number value
         */
        public PhoneNumber(String type, String numberValue) {
            this.type = type;
            this.numberValue = numberValue;
        }
    }
}