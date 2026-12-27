public import Interface

extension Outreach {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Register: Outreach.Register.Interface, Sendable {
        public protocol Interface {
            func listing(_ status: String?, after: String?, limit: Int) async throws(Outreach.Absence) -> Outreach.Overview
            func entry(_ number: Outreach.Entry.Number) async throws(Outreach.Absence) -> Outreach.Entry
            func contact(_ number: Outreach.Contact.Number) async throws(Outreach.Absence) -> Outreach.Contact
            func approach(_ number: Outreach.Approach.Number) async throws(Outreach.Absence) -> Outreach.Approach

            var entries: Outreach.Entries { get }
            var contacts: Outreach.Contacts { get }
            var approaches: Outreach.Log { get }
        }
    }
}
