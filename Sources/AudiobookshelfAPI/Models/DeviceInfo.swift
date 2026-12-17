//
//  DeviceInfo.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-18.
//

/// Session device information. Historical sessions without an associated device may send an empty object.
public struct DeviceInfo {

    /// Unique identifier.
    public let id: String?

    /// Optional wire userId (2.26.0+); anonymous devices can omit it or send null.
    public let userId: String?

    /// Device identifier, as provided in the request.
    public let deviceId: String?

    /// The IP address that the request came from.
    public let ipAddress: String?

    /// The browser name, taken from the user agent.
    public let browserName: String?

    /// The browser version, taken from the user agent.
    public let browserVersion: String?

    /// The name of OS, taken from the user agent.
    public let osName: String?

    /// The version of the OS, taken from the user agent.
    public let osVersion: String?

    /// The device name, constructed automatically from other attributes.
    public let deviceName: String?

    /// The device type, taken from the user agent.
    public let deviceType: String?

    /// The client device's manufacturer, as provided in the request.
    public let manufacturer: String?

    /// The client device's model, as provided in the request.
    public let model: String?

    /// For an Android device, the Android SDK version of the client, as provided in the request.
    public let sdkVersion: String?

    /// Name of the client, as provided in the request.
    public let clientName: String?

    /// Version of the client, as provided in the request.
    public let clientVersion: String?

}

extension DeviceInfo: Decodable {

    private enum CodingKeys: CodingKey {
        case id, userId, deviceId, ipAddress, browserName, browserVersion, osName, osVersion
        case deviceName, deviceType, manufacturer, model, sdkVersion, clientName, clientVersion
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id)
        userId = try container.decodeIfPresent(String.self, forKey: .userId)
        deviceId = try container.decodeIfPresent(String.self, forKey: .deviceId)
        ipAddress = try container.decodeIfPresent(String.self, forKey: .ipAddress)
        browserName = try container.decodeIfPresent(String.self, forKey: .browserName)
        browserVersion = try container.decodeIfPresent(String.self, forKey: .browserVersion)
        osName = try container.decodeIfPresent(String.self, forKey: .osName)
        osVersion = try container.decodeIfPresent(String.self, forKey: .osVersion)
        deviceName = try container.decodeIfPresent(String.self, forKey: .deviceName)
        deviceType = try container.decodeIfPresent(String.self, forKey: .deviceType)
        manufacturer = try container.decodeIfPresent(String.self, forKey: .manufacturer)
        model = try container.decodeIfPresent(String.self, forKey: .model)
        // Older servers copied the client's numeric Android SDK version without string conversion.
        if try !container.contains(.sdkVersion) || container.decodeNil(forKey: .sdkVersion) {
            sdkVersion = nil
        } else if let version = try? container.decode(String.self, forKey: .sdkVersion) {
            sdkVersion = version
        } else if let version = try? container.decode(Int.self, forKey: .sdkVersion) {
            sdkVersion = String(version)
        } else {
            sdkVersion = String(try container.decode(Double.self, forKey: .sdkVersion))
        }
        clientName = try container.decodeIfPresent(String.self, forKey: .clientName)
        clientVersion = try container.decodeIfPresent(String.self, forKey: .clientVersion)
    }

}
extension DeviceInfo: Sendable {}
