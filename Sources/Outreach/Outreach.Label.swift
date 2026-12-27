public import ISO_639

extension Outreach {
    public struct Label: Sendable {
        let text: @Sendable (ISO.`639`.Alpha2) -> String

        public init(_ text: @escaping @Sendable (ISO.`639`.Alpha2) -> String) {
            self.text = text
        }
    }
}

extension Outreach.Label {
    public init(english: String, dutch: String) {
        self.init { language in language == .en ? english : dutch }
    }

    public func callAsFunction(_ language: ISO.`639`.Alpha2) -> String {
        text(language)
    }
}
