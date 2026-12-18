/// An email delivery destination for ebooks, including optional access restrictions.
public struct EReaderDevice: Codable, Sendable {
    /// The name of the eReader device.
    public let name: String

    /// The email associated with the eReader device.
    public let email: String

    /// The access policy for the device.
    public let availabilityOption: String?

    /// The users allowed to access the device.
    public let users: [String]?

    /// Creates an ebook email destination with optional user-access restrictions.
    public init(
        name: String,
        email: String,
        availabilityOption: String? = nil,
        users: [String]? = nil
    ) {
        self.name = name
        self.email = email
        self.availabilityOption = availabilityOption
        self.users = users
    }
}
