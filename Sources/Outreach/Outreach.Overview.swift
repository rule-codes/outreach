import Product_Macro

extension Outreach {
    @Memberwise
    public struct Overview: Sendable, Hashable {
        public let entries: [Outreach.Entry]
        public let counts: [String: Int]
        @Default([]) public let people: [Outreach.Contact]
        @Default(nil) public let next: String?
        @Default(false) public let morePeople: Bool
    }
}
