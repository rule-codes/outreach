#if MCP && SQL
    import JSON
    import Model_Context_Protocol_Server
    import Outreach
    import Outreach_MCP
    import Outreach_Schema
    import Outreach_Store
    import Outreach_Test_Support
    import SQLite
    import SQLite_SQL
    import Testing
    import Time

    @Suite struct `Tool Tests` {
        static func tools() async throws -> [ModelContextProtocol.Server.Tool] {
            let database = try SQLite.Database()
            try await Outreach.Schema.migrate(database)
            return Outreach.Tools(Outreach.Register(database: database, now: { Time.Instant(secondsSinceUnixEpoch: 1_795_000_000) }), subject: .venue, basis: .invented, today: { nil }).tools
        }

        static func call(_ tools: [ModelContextProtocol.Server.Tool], _ name: String, _ arguments: [(String, JSON)]) async throws -> (output: JSON, failed: Bool) {
            let tool = try #require(tools.first { $0.definition.name == name })
            let result = await tool.call(.object(arguments))
            guard case .text(let content) = result.content.first else { return (.null, true) }
            return (try JSON.parse(content.text), result.isError == true)
        }

        @Test func `an agent adds a venue, a person and what was sent, and a change keeps the fields it does not give`() async throws {
            let tools = try await Self.tools()
            let made = try await Self.call(tools, "save_venue", [("name", "Quill Quay"), ("site", "https://quill.example"), ("city", "Harbourtown")])
            #expect(!made.failed)
            let number = made.output["number"]
            let person = try await Self.call(
                tools,
                "save_contact",
                [
                    ("venue", number), ("name", "Ann Example"), ("role", "Curator"), ("channel", "email"), ("address", "ann@quill.example"), ("source", "Their own site"), ("purpose", "Exhibition"),
                    ("review", "2027-11-20"),
                ]
            )
            #expect(!person.failed && person.output["contacts"].array?.count == 1)
            let contact = person.output["contacts"][0]["number"]
            let changed = try await Self.call(tools, "save_contact", [("number", contact), ("role", "Director")])
            #expect(changed.output["contacts"][0]["role"] == "Director" && changed.output["contacts"][0]["address"] == "ann@quill.example")
            let sent = try await Self.call(tools, "save_outreach", [("venue", number), ("contact", contact), ("sent", "The offer"), ("day", "2026-11-18"), ("channel", "linkedin")])
            #expect(!sent.failed && sent.output["outreach"][0]["day"] == "2026-11-18")
            let record = sent.output["outreach"][0]["number"]
            let replied = try await Self.call(tools, "save_outreach", [("number", record), ("reply", "Gladly")])
            #expect(replied.output["outreach"][0]["reply"] == "Gladly" && replied.output["outreach"][0]["sent"] == "The offer")
            let edited = try await Self.call(tools, "save_venue", [("number", number), ("status", "approached")])
            #expect(edited.output["status"] == "approached" && edited.output["city"] == "Harbourtown")
            let alone = try await Self.call(tools, "save_contact", [("name", "Lone Advisor"), ("organisation", "Invented Firm"), ("basis", "consent"), ("review", "2027-11-20")])
            #expect(!alone.failed && alone.output["venue"] == .null && alone.output["basis"] == "consent")
            let read = try await Self.call(tools, "register", [("status", "approached")])
            #expect(read.output["people"].array?.count == 1)
            #expect(read.output["entries"].array?.count == 1 && read.output["counts"]["approached"] == 1)
            #expect(try await Self.call(tools, "remove_outreach", [("number", record)]).output["removed"] == true)
        }

        @Test func `an agent is told what is wrong instead of a write`() async throws {
            let tools = try await Self.tools()
            #expect(try await Self.call(tools, "save_contact", [("venue", 99), ("name", "Ann"), ("review", "2027-11-20")]).failed)
            #expect(try await Self.call(tools, "save_contact", [("number", 99), ("role", "Director")]).failed)
            #expect(try await Self.call(tools, "save_venue", [("site", "https://nameless.example")]).failed)
            #expect(try await Self.call(tools, "save_contact", [("venue", "Quill Quay"), ("name", "Ann"), ("review", "2027-11-20")]).failed)
            #expect(try await Self.call(tools, "remove_venue", []).failed)
            #expect(try await Self.call(tools, "save_contact", [("name", "Nobody Reviewed")]).failed)
            let person = try await Self.call(tools, "save_contact", [("name", "Lone Advisor"), ("basis", "consent"), ("informed", "2026-11-18"), ("review", "2027-11-20")])
            let number = person.output["number"]
            #expect(try await Self.call(tools, "save_contact", [("number", number), ("informed", "18-11-2026")]).failed)
            #expect(try await Self.call(tools, "save_contact", [("number", number), ("basis", "Consent")]).failed)
            let read = try await Self.call(tools, "register", [])
            #expect(read.output["entries"].array?.count == 0)
            #expect(read.output["people"].array?.count == 1)
            #expect(read.output["people"][0]["informed"] == "2026-11-18" && read.output["people"][0]["basis"] == "consent")
        }

        @Test func `an agent is told to keep the register, removes a person and a venue, and reads past the first page`() async throws {
            let database = try SQLite.Database()
            try await Outreach.Schema.migrate(database)
            let register = Outreach.Register(database: database, now: { Time.Instant(secondsSinceUnixEpoch: 1_795_000_000) })
            let provider = Outreach.Tools(register, subject: .venue, basis: .invented, today: { nil })
            #expect(provider.instructions.contains("save_venue, save_contact and save_outreach"))
            let tools = provider.tools
            for index in 0...Outreach.Tools.length {
                #expect(!(try await Self.call(tools, "save_venue", [("name", .string("Venue \(100 + index)"))])).failed)
            }
            let first = try await Self.call(tools, "register", [])
            #expect(first.output["entries"].array?.count == Outreach.Tools.length)
            let next = first.output["next"]
            #expect(next != .null)
            let second = try await Self.call(tools, "register", [("after", next)])
            #expect(second.output["entries"].array?.count == 1 && second.output["next"] == .null)
            let venue = second.output["entries"][0]["number"]
            let person = try await Self.call(tools, "save_contact", [("venue", venue), ("name", "Ann Example"), ("source", "Their own site"), ("purpose", "Exhibition"), ("review", "2027-11-20")])
            #expect(try await Self.call(tools, "remove_contact", [("number", person.output["contacts"][0]["number"])]).output["removed"] == true)
            #expect(try await Self.call(tools, "remove_venue", [("number", venue)]).output["removed"] == true)
        }
    }
#endif
