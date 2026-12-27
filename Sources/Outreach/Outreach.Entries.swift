public import Interface

extension Outreach {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Entries: Outreach.Entries.Interface, Sendable {
        public protocol Interface {
            func add(_ details: Outreach.Entry.Details) async throws(Outreach.Refusal) -> Outreach.Entry.Number
            func edit(_ number: Outreach.Entry.Number, details: Outreach.Entry.Details) async throws(Outreach.Refusal)
            func remove(_ number: Outreach.Entry.Number) async throws(Outreach.Refusal)
        }
    }
}
