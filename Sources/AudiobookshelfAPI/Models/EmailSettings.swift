/// SMTP transport and sender settings returned by the server.
public struct EmailSettings: Decodable, Sendable {
    /// The identifier of the server's email settings.
    public let id: String?

    /// The SMTP server hostname.
    public let host: String?

    /// The SMTP server port.
    public let port: Int?

    /// Whether the SMTP connection uses TLS from the start.
    public let secure: Bool?

    /// Whether the SMTP connection rejects untrusted TLS certificates.
    public let rejectUnauthorized: Bool?

    /// The SMTP username.
    public let user: String?

    /// The SMTP password.
    public let pass: String?

    /// The sender email address.
    public let fromAddress: String?

    /// The destination for test email.
    public let testAddress: String?

    /// The e-reader devices configured in the server's email settings.
    public let ereaderDevices: [EReaderDevice]?
}
