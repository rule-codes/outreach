extension Outreach {
    public struct Basis: Sendable {
        public let options: [Option]
        public let standard: String

        public init(options: [Option], standard: String) {
            self.options = options
            self.standard = standard
        }
    }
}

extension Outreach.Basis {
    public func option(_ key: String) -> Option? {
        options.first { $0.key == key }
    }
}
