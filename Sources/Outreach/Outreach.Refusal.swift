extension Outreach {
    public enum Refusal: String, Swift.Error, Sendable, Equatable {
        case notFound
        case unnamed
        case taken
        case tooLong
        case undated
        case unreviewed
        case unreadable
        case unavailable
    }
}
