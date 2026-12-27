public import Interface

extension Outreach {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Log: Outreach.Log.Interface, Sendable {
        public protocol Interface {
            func add(_ details: Outreach.Approach.Details, for entry: Outreach.Entry.Number) async throws(Outreach.Refusal) -> Outreach.Approach.Number
            func edit(_ number: Outreach.Approach.Number, details: Outreach.Approach.Details) async throws(Outreach.Refusal)
            func remove(_ number: Outreach.Approach.Number) async throws(Outreach.Refusal)
        }
    }
}
