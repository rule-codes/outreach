extension Outreach.Entry {
    public struct Details: Sendable, Hashable {
        public let name: Outreach.Text
        public let status: String
        public let values: [String: Outreach.Text]

        public init(name: Outreach.Text, status: String, values: [String: Outreach.Text] = [:]) throws(Outreach.Refusal) {
            guard !name.description.isEmpty else { throw .unnamed }
            guard name.description.count <= Self.longest else { throw .tooLong }
            self.name = name
            self.status = status
            self.values = values
        }
    }
}

extension Outreach.Entry.Details {
    public static let longest = 120

    public init(values: [String: String], subject: Outreach.Subject) throws(Outreach.Refusal) {
        let status = values["status"].flatMap(subject.status)?.key ?? subject.initial
        var attributes: [String: Outreach.Text] = [:]
        for attribute in subject.attributes {
            attributes[attribute.key] = try Outreach.Text(values[attribute.key] ?? "")
        }
        try self.init(name: try Outreach.Text(values["name"] ?? ""), status: status, values: attributes)
    }

    public var fields: [String: String] {
        var fields = values.mapValues(\.description)
        fields["name"] = name.description
        fields["status"] = status
        return fields
    }

    public subscript(_ key: String) -> Outreach.Text {
        values[key] ?? .empty
    }
}
