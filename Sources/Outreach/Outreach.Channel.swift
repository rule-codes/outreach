extension Outreach {
    public enum Channel: String, Sendable, Hashable, CaseIterable {
        case email
        case phone
        case linkedin
        case form
        case post
        case meeting
        case other
    }
}
