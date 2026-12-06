//
//  EmailSettings.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-02-06.
//

public struct EmailSettings: Decodable, Sendable {

    /// The identifier of the server's email settings.
    public let id: String?

    public let host: String?

    public let port: Int?

    public let secure: Bool?

    /// Whether the SMTP connection rejects untrusted TLS certificates.
    public let rejectUnauthorized: Bool?

    public let user: String?

    public let pass: String?

    public let fromAddress: String?

    public let testAddress: String?

    /// The e-reader devices configured in the server's email settings.
    public let ereaderDevices: [EReaderDevice]?

}
