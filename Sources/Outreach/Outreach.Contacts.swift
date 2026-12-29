public import Cardinal
public import ISO_8601_1
public import Interface

extension Outreach {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Contacts: Outreach.Contacts.Interface, Sendable {
        public protocol Interface {
            func add(_ details: Outreach.Contact.Details, to entry: Outreach.Entry.Number?) async throws(Outreach.Refusal) -> Outreach.Contact.Number
            func edit(_ number: Outreach.Contact.Number, details: Outreach.Contact.Details) async throws(Outreach.Refusal)
            func remove(_ number: Outreach.Contact.Number) async throws(Outreach.Refusal)
            func purge(before day: ISO.`8601`.`1`.CalendarDate) async throws(Outreach.Refusal) -> Cardinal
        }
    }
}
