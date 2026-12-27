import ISO_8601_1
import Outreach
import Outreach_Test_Support
import Testing

@Suite struct `Register Tests` {
    @Test func `an entry read from a form keeps each attribute, trimmed, and takes the first status unless one of the subject's is given`() throws {
        let details = try Outreach.Entry.Details(
            values: ["name": "  Quill Quay ", "city": "Harbourtown", "status": "nonsense", "unknown": "x"],
            subject: .venue
        )
        #expect(details.name.description == "Quill Quay")
        #expect(details["city"].description == "Harbourtown" && details["note"].description.isEmpty)
        #expect(details.values.keys.sorted() == ["city", "note", "site"])
        #expect(details.status == "found")
        #expect(try Outreach.Entry.Details(values: ["name": "Quill Quay", "status": "booked"], subject: .venue).status == "booked")
    }

    @Test func `an entry needs a name of at most 120 characters, and no field is longer than 2000`() {
        #expect(throws: Outreach.Refusal.unnamed) { try Outreach.Entry.Details(values: ["name": "   "], subject: .venue) }
        #expect(throws: Outreach.Refusal.tooLong) { try Outreach.Entry.Details(values: ["name": String(repeating: "a", count: 121)], subject: .venue) }
        #expect(throws: Outreach.Refusal.tooLong) {
            try Outreach.Entry.Details(values: ["name": "Quill Quay", "note": String(repeating: "a", count: 2001)], subject: .venue)
        }
    }

    @Test func `a contact needs a name and a review-by day, takes the standard basis, and an unknown channel is other`() throws {
        let contact = try Outreach.Contact.Details(values: ["name": "Invented Person", "channel": "pigeon", "review": "2027-11-20"], basis: .invented)
        #expect(contact.channel == .other && contact.basis == "interest" && contact.informed == nil)
        #expect(throws: Outreach.Refusal.unnamed) { try Outreach.Contact.Details(values: [:], basis: .invented) }
        #expect(throws: Outreach.Refusal.unreviewed) { try Outreach.Contact.Details(values: ["name": "Invented Person"], basis: .invented) }
        #expect(throws: Outreach.Refusal.unreadable) {
            try Outreach.Contact.Details(values: ["name": "Invented Person", "review": "2027-11-20", "basis": "hunch"], basis: .invented)
        }
    }

    @Test func `an approach needs a day and what was sent, and names a contact only by number`() throws {
        let sent = try Outreach.Approach.Details(values: ["day": "2026-11-20", "sent": "The invitation", "contact": "", "channel": "email"])
        #expect(sent.day == ISO.`8601`.`1`.CalendarDate(extended: "2026-11-20"))
        #expect(sent.contact == nil && sent.reply.description.isEmpty)
        #expect(try Outreach.Approach.Details(values: ["day": "2026-11-20", "sent": "A call", "contact": "3"]).contact == 3)
        #expect(throws: Outreach.Refusal.undated) { try Outreach.Approach.Details(values: ["day": "20 Nov", "sent": "A call"]) }
        #expect(throws: Outreach.Refusal.unnamed) { try Outreach.Approach.Details(values: ["day": "2026-11-20", "sent": ""]) }
    }
}
