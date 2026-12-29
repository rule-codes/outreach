#if SQL
    import ISO_8601_1
    import ISO_9075_3
    import Outreach
    import Outreach_Schema
    import Outreach_Store
    import Outreach_Test_Support
    import SQL
    import SQL_Migrations
    import SQL_Test_Support
    import SQLite
    import SQLite_SQL
    import Testing
    import Time

    @Suite struct `Store Law Tests` {
        @Test func `the register keeps its laws on SQLite in memory`() async throws {
            let database = try SQLite.Database()
            try await Outreach.Schema.migrate(database)
            #expect(await Outreach.Laws.violations(of: database) == [])
        }

        @Test func `each change says that the register is unavailable when its database fails`() async throws {
            let recording = SQL.Recording()
            let register = Outreach.Register(database: recording, now: { Time.Instant(secondsSinceUnixEpoch: 1_795_000_000) })
            let review = try #require(ISO.`8601`.`1`.CalendarDate(extended: "2027-11-20"))
            let entry = try Outreach.Entry.Details(name: try .init("Ink Hall"), status: "found")
            let contact = try Outreach.Contact.Details(name: try .init("Invented Person"), channel: .email, basis: "interest", review: review)
            let approach = try Outreach.Approach.Details(sent: try .init("A call"), day: review, channel: .phone)
            func unavailable(_ body: () async throws(Outreach.Refusal) -> Void) async {
                recording.fail(.decoding("lost"))
                await #expect(throws: Outreach.Refusal.unavailable) { try await body() }
            }
            await unavailable { () throws(Outreach.Refusal) in _ = try await register.entries.add(entry) }
            await unavailable { () throws(Outreach.Refusal) in try await register.entries.edit(1, details: entry) }
            await unavailable { () throws(Outreach.Refusal) in try await register.entries.remove(1) }
            await unavailable { () throws(Outreach.Refusal) in _ = try await register.contacts.add(contact, to: nil) }
            await unavailable { () throws(Outreach.Refusal) in try await register.contacts.edit(1, details: contact) }
            await unavailable { () throws(Outreach.Refusal) in try await register.contacts.remove(1) }
            await unavailable { () throws(Outreach.Refusal) in _ = try await register.contacts.purge(before: review) }
            await unavailable { () throws(Outreach.Refusal) in _ = try await register.approaches.add(approach, for: 1) }
            await unavailable { () throws(Outreach.Refusal) in try await register.approaches.edit(1, details: approach) }
            await unavailable { () throws(Outreach.Refusal) in try await register.approaches.remove(1) }
            #expect(recording.scopes == Array(repeating: .write, count: 10) && recording.executed.isEmpty)
        }
    }
#endif
