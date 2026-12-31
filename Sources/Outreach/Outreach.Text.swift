internal import Standard_Library_Extensions

extension Outreach {
    public struct Text: Sendable, Hashable, CustomStringConvertible {
        public let description: String

        public init(_ text: some StringProtocol) throws(Outreach.Refusal) {
            let trimmed = String(String(text).trimming(where: \.isWhitespace))
            guard trimmed.count <= Self.longest else { throw .tooLong }
            description = trimmed
        }

        init(unchecked description: String) {
            self.description = description
        }
    }
}

extension Outreach.Text {
    public static let longest = 2000
    public static let empty = Self(unchecked: "")
}
