extension Outreach {
    public enum Absence: Swift.Error, Sendable, Equatable {
        case notFound
        case unreadable
    }
}
