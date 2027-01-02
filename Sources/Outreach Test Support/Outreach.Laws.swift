#if SQL
    public import ISO_9075_3
    public import Outreach
    import Outreach_Store
    public import SQL_Test_Support
    import ISO_8601_1
    import Tagged
    public import Time_Test_Support

    extension Outreach {
        public enum Laws {}
    }

    extension Outreach.Laws {
        public static func violations(of database: some ISO.`9075`.`3`.Database) async -> [SQL_Test_Support::Laws.Violation] {
            await violations { moment in Outreach.Register(database: database, now: { moment }) }
        }

        public static func violations(of register: (Time.Instant) -> Outreach.Register) async -> [SQL_Test_Support::Laws.Violation] {
            let collector = SQL_Test_Support::Laws.Collector()
            func refused<E: Swift.Error & Equatable>(_ law: String, _ refusal: E, _ body: () async throws(E) -> Void) async {
                do throws(E) {
                    try await body()
                    collector.record(law, expected: "\(refusal)", actual: "no refusal")
                } catch {
                    collector.expect(law, error, refusal)
                }
            }

            guard
                let nineteenth = ISO.`8601`.`1`.CalendarDate(extended: "2026-11-19"),
                let twentieth = ISO.`8601`.`1`.CalendarDate(extended: "2026-11-20"),
                let twentyFirst = ISO.`8601`.`1`.CalendarDate(extended: "2026-11-21"),
                let nextYear = ISO.`8601`.`1`.CalendarDate(extended: "2027-11-20")
            else {
                collector.record("the laws' days", expected: "days", actual: "none")
                return collector.violations
            }
            let later = register(Time.Instant(secondsSinceUnixEpoch: 1_795_000_100))
            let register = register(Time.Instant(secondsSinceUnixEpoch: 1_795_000_000))

            await collector.attempt("a new register holds nothing") {
                let listing = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("a new register holds nothing", listing.entries.count, 0)
                collector.expect("a new register counts nothing", listing.counts, [:])
            }

            await collector.attempt("entries are listed by name, each with its number, details and the moment it changed") {
                let quay = try Self.entry("Quill Quay", city: "Harbourtown", site: "https://example.com/quill")
                let ink = try Self.entry("Ink Hall", note: "Invented hall")
                collector.expect("a first entry gets number 1", try await register.entries.add(quay), 1)
                collector.expect("a second entry gets number 2", try await register.entries.add(ink), 2)
                let listing = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("entries are listed by name", listing.entries.map(\.details.name.description), ["Ink Hall", "Quill Quay"])
                collector.expect("an entry keeps every detail it was given", listing.entries.last?.details, quay)
                collector.expect("the counts follow the status", listing.counts, ["found": 2])
                collector.expect("an entry remembers when it changed", listing.entries.first?.changed, Time.Instant(secondsSinceUnixEpoch: 1_795_000_000))
                collector.expect("one entry is read by its number", try await register.entry(1).details, quay)
            }

            await collector.attempt("a page holds as many as asked, and says where the next starts") {
                let first = try await register.listing(nil, after: nil, limit: 1)
                collector.expect("a page holds as many as asked", first.entries.map(\.number), [2])
                collector.expect("a page with more after it says so", first.next, "Ink Hall")
                let second = try await register.listing(nil, after: first.next, limit: 1)
                collector.expect("the next page starts after it", second.entries.map(\.number), [1])
                collector.expect("the last page has no next", second.next, nil)
            }

            await refused("a second entry with a name already there is refused", Outreach.Refusal.taken) { () throws(Outreach.Refusal) in
                _ = try await register.entries.add(try Self.entry("Ink Hall"))
            }

            await collector.attempt("editing an entry changes its details and its status, and the filter follows") {
                let approached = try Self.entry("Ink Hall", city: "Harbourtown", status: "approached")
                try await later.entries.edit(2, details: approached)
                let all = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("an edited entry keeps the edit", all.entries.first?.details, approached)
                collector.expect("an edit moves the entry's moment", all.entries.first?.changed, Time.Instant(secondsSinceUnixEpoch: 1_795_000_100))
                collector.expect("the counts follow the status", all.counts, ["found": 1, "approached": 1])
                collector.expect("filtering by status lists only those", try await register.listing("approached", after: nil, limit: 10).entries.map(\.number), [2])
            }

            await refused("renaming an entry to another's name is refused", Outreach.Refusal.taken) { () throws(Outreach.Refusal) in
                try await register.entries.edit(2, details: try Self.entry("Quill Quay"))
            }

            await refused("editing an entry that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.entries.edit(99, details: try Self.entry("Nobody"))
            }

            await collector.attempt("a contact and what was sent to it belong to one entry and are listed with it") {
                let person = try Outreach.Contact.Details(
                    name: try .init("Invented Person"),
                    role: try .init("Curator"),
                    channel: .email,
                    address: try .init("person@example.com"),
                    source: try .init("Their own site"),
                    basis: "interest",
                    purpose: try .init("Offering an exhibition"),
                    review: nextYear
                )
                let contact = try await later.contacts.add(person, to: 1)
                collector.expect("a first contact gets number 1", contact, 1)
                collector.expect("a contact is read by its number", try await register.contact(contact).details, person)
                let first = try Outreach.Approach.Details(contact: contact, sent: try .init("The invitation"), day: twentieth, channel: .email)
                let earlier = try Outreach.Approach.Details(sent: try .init("A call"), day: nineteenth, channel: .phone, reply: try .init("Call back"))
                collector.expect("a first approach gets number 1", try await register.approaches.add(first, for: 1), 1)
                collector.expect("a second approach gets number 2", try await register.approaches.add(earlier, for: 1), 2)
                let replied = try Outreach.Approach.Details(contact: contact, sent: try .init("The invitation"), day: twentieth, channel: .email, reply: try .init("Yes"))
                try await register.approaches.edit(1, details: replied)
                let quay = try await register.entry(1)
                collector.expect("an entry lists its contacts", quay.contacts.map(\.details), [person])
                collector.expect("an entry lists what was sent by day", quay.approaches.map(\.number), [2, 1])
                collector.expect("a reply is kept with what was sent", try await register.approach(1).details, replied)
                collector.expect("the other entry has no contacts", try await register.entry(2).contacts.count, 0)
            }

            await refused("a contact for an entry that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                _ = try await register.contacts.add(try .init(name: try .init("Nobody"), channel: .email, basis: "interest", review: nextYear), to: 99)
            }

            await refused("what was sent to another entry's contact is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                _ = try await later.approaches.add(try .init(contact: 1, sent: try .init("Wrong"), day: twentyFirst, channel: .email), for: 2)
            }

            await refused("an approach for an entry that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                _ = try await register.approaches.add(try .init(sent: try .init("Lost"), day: twentyFirst, channel: .email), for: 99)
            }

            await refused("editing an approach that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.approaches.edit(99, details: try .init(sent: try .init("Lost"), day: twentyFirst, channel: .email))
            }

            await refused("moving an approach to another entry's contact is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.approaches.edit(2, details: try .init(contact: 99, sent: try .init("A call"), day: nineteenth, channel: .phone))
            }

            await refused("editing a contact that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.contacts.edit(99, details: try .init(name: try .init("Nobody"), channel: .email, basis: "interest", review: nextYear))
            }

            await refused("removing a contact that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.contacts.remove(99)
            }

            await refused("removing an approach that does not exist is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.approaches.remove(99)
            }

            await collector.attempt("removed approach is gone and the rest stays") {
                let number = try await register.approaches.add(try .init(sent: try .init("Passing"), day: twentyFirst, channel: .email), for: 1)
                try await register.approaches.remove(number)
                collector.expect("removed approach is gone and the rest stays", try await register.entry(1).approaches.map(\.number), [2, 1])
            }

            await collector.attempt("removing a contact keeps what was sent to them, without them") {
                try await register.contacts.remove(1)
                let quay = try await register.entry(1)
                collector.expect("a removed contact is gone", quay.contacts.count, 0)
                collector.expect("what was sent to a removed contact stays", quay.approaches.map(\.details.contact), [nil, nil])
            }

            await collector.attempt("removing an entry removes its contacts and approaches and nothing else") {
                _ = try await register.contacts.add(try .init(name: try .init("Ink Person"), channel: .linkedin, basis: "interest", review: nextYear), to: 2)
                _ = try await register.contacts.add(try .init(name: try .init("Quay Person"), channel: .phone, basis: "interest", review: nextYear), to: 1)
                try await register.entries.remove(1)
                let listing = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("a removed entry is gone", listing.entries.map(\.number), [2])
                collector.expect("the other entry keeps its contacts", listing.entries.first?.contacts.map(\.details.name.description), ["Ink Person"])
                collector.expect("a removed entry's approaches are gone", await SQL_Test_Support::Laws.absent { () throws(Outreach.Refusal) in try await register.approaches.remove(2) }, true)
            }

            await collector.attempt("a person may belong to no entry, and is listed on their own") {
                let alone = try Outreach.Contact.Details(name: try .init("Lone Advisor"), organisation: try .init("Invented Firm"), channel: .linkedin, basis: "consent", review: nextYear)
                let number = try await register.contacts.add(alone, to: nil)
                let listing = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("a person without an entry is listed among the people", listing.people.map(\.details), [alone])
                collector.expect("a person without an entry is on no entry", listing.entries.lazy.flatMap(\.contacts).contains { $0.number == number }, false)
            }

            await collector.attempt("a person past their review-by date is deleted, and only they are") {
                let lapsing = try Outreach.Contact.Details(name: try .init("Lapsing Person"), channel: .email, basis: "interest", review: twentieth)
                let number = try await register.contacts.add(lapsing, to: 2)
                _ = try await register.approaches.add(try .init(contact: number, sent: try .init("A letter"), day: nineteenth, channel: .post), for: 2)
                collector.expect("nothing lapses before the review-by date", try await register.contacts.purge(before: twentieth), 0)
                collector.expect("one person lapses after it", try await register.contacts.purge(before: twentyFirst), 1)
                let listing = try await register.listing(nil, after: nil, limit: 10)
                collector.expect("the lapsed person is gone", (listing.entries.flatMap(\.contacts) + listing.people).map(\.details.name.description).sorted(), ["Ink Person", "Lone Advisor"])
                collector.expect("what was sent to them stays, without them", listing.entries.flatMap(\.approaches).map(\.details.contact), [nil])
            }

            await refused("removing an entry twice is refused", Outreach.Refusal.notFound) { () throws(Outreach.Refusal) in
                try await register.entries.remove(1)
            }

            return collector.violations
        }

        static func entry(
            _ name: String,
            city: String = "",
            site: String = "",
            note: String = "",
            status: String = "found"
        ) throws(Outreach.Refusal) -> Outreach.Entry.Details {
            try Outreach.Entry.Details(values: ["name": name, "city": city, "site": site, "note": note, "status": status], subject: .venue)
        }
    }
#endif
