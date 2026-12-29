#if SQL
    import ISO_8601_1
    import ISO_9075_3
    import Outreach
    import Outreach_Schema
    import Outreach_Store
    import SQL
    import SQL_Migrations
    import SQLite
    import SQLite_SQL
    import Testing
    import Time

    @Suite struct `Former Shape Tests` {
        static let former = Outreach.Schema.Former(table: "venues", column: "venue", attributes: ["site", "city", "note"])

        static func shape<Database: ISO.`9075`.`3`.Database>(_ database: Database) async throws {
            var migrator = SQL.Migrator<Database>(table: Outreach.Schema.table)
            migrator.register("Inventory") { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
                for statement: ISO.`9075`.`2`.Fragment in [
                    #"CREATE TABLE "venues" ("number" BIGINT NOT NULL PRIMARY KEY, "name" TEXT NOT NULL UNIQUE, "site" TEXT NOT NULL, "city" TEXT NOT NULL, "note" TEXT NOT NULL, "status" TEXT NOT NULL, "changed" BIGINT NOT NULL)"#,
                    #"CREATE TABLE "outreachContacts" ("number" BIGINT NOT NULL PRIMARY KEY, "venue" BIGINT, "name" TEXT NOT NULL, "role" TEXT NOT NULL, "organisation" TEXT NOT NULL, "channel" TEXT NOT NULL, "address" TEXT NOT NULL, "note" TEXT NOT NULL, "source" TEXT NOT NULL, "basis" TEXT NOT NULL, "purpose" TEXT NOT NULL, "informed" TEXT NOT NULL, "review" TEXT NOT NULL)"#,
                    #"CREATE INDEX "outreachContactsByVenue" ON "outreachContacts" ("venue", "number")"#,
                    #"CREATE TABLE "outreachApproaches" ("number" BIGINT NOT NULL PRIMARY KEY, "venue" BIGINT NOT NULL, "contact" BIGINT, "sent" TEXT NOT NULL, "day" TEXT NOT NULL, "channel" TEXT NOT NULL, "reply" TEXT NOT NULL)"#,
                    #"INSERT INTO "venues" VALUES (1, 'Quill Quay', 'https://example.com', 'Harbourtown', 'A note', 'approached', 100), (2, 'Ink Hall', '', '', '', 'found', 200)"#,
                    #"INSERT INTO "outreachContacts" VALUES (1, 1, 'Ann Example', 'Curator', '', 'email', 'ann@example.com', '', 'Their site', 'interest', 'Offer', '2026-11-18', '2027-11-20'), (2, NULL, 'Lone Advisor', '', 'Invented Firm', 'linkedin', '', '', '', 'consent', '', '', '2027-11-20')"#,
                    #"INSERT INTO "outreachApproaches" VALUES (1, 1, 1, 'The invitation', '2026-11-20', 'email', 'Yes'), (2, 2, NULL, 'A letter', '2026-11-21', 'post', '')"#,
                ] {
                    _ = try connection.execute(statement)
                }
            }
            try await migrator.migrate(database)
        }

        @Test func `a store that holds rows in the former shape keeps them all`() async throws {
            let database = try SQLite.Database()
            try await Self.shape(database)
            try await Outreach.Schema.migrate(database, former: Self.former)
            try await Outreach.Schema.migrate(database, former: Self.former)
            let register = Outreach.Register(database: database, now: { Time.Instant(secondsSinceUnixEpoch: 1_795_000_000) })
            let listing = try await register.listing(nil, after: nil, limit: 10)

            #expect(listing.entries.map(\.details.name.description) == ["Ink Hall", "Quill Quay"])
            #expect(listing.counts == ["approached": 1, "found": 1])
            let quay = try #require(listing.entries.last)
            #expect(quay.number == 1 && quay.changed == Time.Instant(secondsSinceUnixEpoch: 100) && quay.details.status == "approached")
            #expect(quay.details["site"].description == "https://example.com" && quay.details["city"].description == "Harbourtown")
            #expect(quay.details["note"].description == "A note")
            #expect(quay.contacts.map(\.details.name.description) == ["Ann Example"])
            #expect(quay.contacts.map(\.details.informed?.extended) == ["2026-11-18"])
            #expect(quay.approaches.map(\.details.sent.description) == ["The invitation"])
            #expect(quay.approaches.map(\.details.contact) == [1])
            #expect(listing.entries.first?.approaches.map(\.details.sent.description) == ["A letter"])
            #expect(listing.people.map(\.details.name.description) == ["Lone Advisor"])

            let added = try await register.entries.add(try .init(name: try .init("New Venue"), status: "found"))
            #expect(added == 3)
        }

        @Test func `the former table is kept as it was`() async throws {
            let database = try SQLite.Database()
            try await Self.shape(database)
            try await Outreach.Schema.migrate(database, former: Self.former)
            let names = try await database.read(as: ISO.`9075`.`3`.Error.self) { connection throws(ISO.`9075`.`3`.Error) in
                try connection.fetchAll(#"SELECT "name" FROM "venues" ORDER BY "number""#) { row throws(ISO.`9075`.`3`.Error) in
                    switch try row.value(named: "name") {
                    case .text(let name): name
                    case let value: throw .decoding("a name, not \(value)")
                    }
                }
            }
            #expect(names == ["Quill Quay", "Ink Hall"])
        }

        @Test func `a new store that is given a former table ends in the same shape`() async throws {
            let database = try SQLite.Database()
            try await Outreach.Schema.migrate(database, former: Self.former)
            let register = Outreach.Register(database: database, now: { Time.Instant(secondsSinceUnixEpoch: 1) })
            let number = try await register.entries.add(try .init(name: try .init("Quill Quay"), status: "found", values: ["city": try .init("Harbourtown")]))
            #expect(try await register.entry(number).details["city"].description == "Harbourtown")
        }
    }
#endif
