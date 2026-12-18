/// Partial Boolean permissions write on 2.26.0+; nil omits a key, explicit false is sent.
/// Library/tag selection arrays remain at the request's top level.
public struct UserPermissionsPatch: Encodable, Sendable {
    /// Permission to download media from the server.
    public let download: Bool?

    /// Permission to update library items.
    public let update: Bool?

    /// Permission to delete library items.
    public let delete: Bool?

    /// Permission to upload items to the server.
    public let upload: Bool?

    /// Permission to create e-reader devices; exact wire casing.
    public let createEreader: Bool?

    /// Bypasses library selections.
    public let accessAllLibraries: Bool?

    /// Bypasses tag selections.
    public let accessAllTags: Bool?

    /// Permission to access explicit content.
    public let accessExplicitContent: Bool?

    /// Uses itemTagsSelected as a denylist when accessAllTags is false.
    public let selectedTagsNotAccessible: Bool?

    /// Creates a permissions patch, omitting nil values and transmitting explicit false values.
    public init(
        download: Bool? = nil,
        update: Bool? = nil,
        delete: Bool? = nil,
        upload: Bool? = nil,
        createEreader: Bool? = nil,
        accessAllLibraries: Bool? = nil,
        accessAllTags: Bool? = nil,
        accessExplicitContent: Bool? = nil,
        selectedTagsNotAccessible: Bool? = nil
    ) {
        self.download = download
        self.update = update
        self.delete = delete
        self.upload = upload
        self.createEreader = createEreader
        self.accessAllLibraries = accessAllLibraries
        self.accessAllTags = accessAllTags
        self.accessExplicitContent = accessExplicitContent
        self.selectedTagsNotAccessible = selectedTagsNotAccessible
    }

    func merging(_ legacy: UserPermissions?) -> [String: Bool] {
        var values: [String: Bool] = [:]
        if let legacy {
            values["download"] = legacy.download
            values["update"] = legacy.update
            values["delete"] = legacy.delete
            values["upload"] = legacy.upload
            values["createEreader"] = legacy.createEreader
            values["accessAllLibraries"] = legacy.accessAllLibraries
            values["accessAllTags"] = legacy.accessAllTags
            values["accessExplicitContent"] = legacy.accessExplicitContent
            values["selectedTagsNotAccessible"] = legacy.selectedTagsNotAccessible
        }
        if let download { values["download"] = download }
        if let update { values["update"] = update }
        if let delete { values["delete"] = delete }
        if let upload { values["upload"] = upload }
        if let createEreader { values["createEreader"] = createEreader }
        if let accessAllLibraries { values["accessAllLibraries"] = accessAllLibraries }
        if let accessAllTags { values["accessAllTags"] = accessAllTags }
        if let accessExplicitContent { values["accessExplicitContent"] = accessExplicitContent }
        if let selectedTagsNotAccessible { values["selectedTagsNotAccessible"] = selectedTagsNotAccessible }
        return values
    }
}
