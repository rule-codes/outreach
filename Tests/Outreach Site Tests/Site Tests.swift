#if HTML && SQL
    import Form
    import ISO_639
    import Outreach
    import Outreach_Schema
    import Outreach_Site
    import Outreach_Store
    import Outreach_Test_Support
    import SQLite
    import SQLite_SQL
    import Testing
    import Time

    @Suite struct `Site Tests` {
        func site() async throws -> Outreach.Site {
            let database = try SQLite.Database()
            try await Outreach.Schema.migrate(database)
            return Outreach.Site(
                Outreach.Register(database: database, now: { Time.Instant(secondsSinceUnixEpoch: 1_795_000_000) }),
                subject: .venue,
                basis: .invented,
                address: "/review?tab=venues",
                language: .en,
                today: { nil }
            )
        }

        static func pairs(_ pairs: [(String, String)]) -> [Form.Pair] {
            pairs.map { Form.Pair($0.0, $0.1) }
        }

        static func text(_ answer: Outreach.Site.Answer) -> String {
            guard case .page(let bytes) = answer else { return "" }
            return String(decoding: bytes, as: UTF8.self)
        }

        @Test func `the page is headed by the site's name`() async throws {
            let site = try await site()
            #expect(!site.name().isEmpty)
            #expect(Self.text(await site.page([])).contains(site.name()))
        }

        @Test func `an entry added through the form is on the page, whose forms post to the path`() async throws {
            let site = try await site()
            #expect(await site.post(Self.pairs([("action", "entry-add"), ("name", "Fixture Venue")])) == .redirect("/review?tab=venues#entry-1"))
            let page = Self.text(await site.page([]))
            #expect(page.contains("Fixture Venue"))
            #expect(page.contains(#"action="/review""#) && !page.contains(#"action="/review?"#))
        }

        @Test func `an entry without a name is refused and kept on the filter`() async throws {
            let site = try await site()
            let refused = await site.post(Self.pairs([("action", "entry-add"), ("filter", "found")]))
            #expect(refused == .redirect("/review?tab=venues&status=found&refused=unnamed"))
        }

        @Test func `a form with another action is not the register's`() async throws {
            let site = try await site()
            #expect(await site.post(Self.pairs([("action", "award")])) == nil)
        }

        @Test func `an edit moves an entry to its status, and the filter finds it there`() async throws {
            let site = try await site()
            _ = await site.post(Self.pairs([("action", "entry-add"), ("name", "Quill Quay"), ("city", "Harbourtown")]))
            let edited = await site.post(
                Self.pairs([("action", "entry-edit"), ("number", "1"), ("subject", "1"), ("filter", "approached"), ("name", "Quill Quay"), ("status", "approached")])
            )
            #expect(edited == .redirect("/review?tab=venues&status=approached#entry-1"))
            #expect(!Self.text(await site.page(Self.pairs([("status", "found")]))).contains(#"id="entry-1""#))
            let approached = Self.text(await site.page(Self.pairs([("status", "approached")])))
            #expect(approached.contains(#"id="entry-1""#) && approached.contains(#"<option value="approached" selected"#))
        }

        @Test func `a refused change goes back with the reason and changes nothing`() async throws {
            let site = try await site()
            _ = await site.post(Self.pairs([("action", "entry-add"), ("name", "Quill Quay")]))
            #expect(await site.post(Self.pairs([("action", "entry-add"), ("name", "Quill Quay")])) == .redirect("/review?tab=venues&refused=taken"))
            #expect(await site.post(Self.pairs([("action", "entry-edit"), ("number", "9"), ("subject", "9"), ("name", "Nobody")])) == .redirect("/review?tab=venues&refused=notFound#entry-9"))
            let page = Self.text(await site.page(Self.pairs([("refused", "taken")])))
            #expect(page.contains("Quill Quay") && page.contains(#"class="site-notice site-problem""#))
        }

        @Test func `the page keeps an entry's contacts and what was sent, and removes them`() async throws {
            let site = try await site()
            _ = await site.post(Self.pairs([("action", "entry-add"), ("name", "Quill Quay")]))
            #expect(
                await site.post(
                    Self.pairs([("action", "contact-add"), ("subject", "1"), ("name", "Invented Person"), ("channel", "email"), ("address", "person@example.com"), ("review", "2027-11-20")])
                ) == .redirect("/review?tab=venues#entry-1")
            )
            #expect(
                await site.post(Self.pairs([("action", "approach-add"), ("subject", "1"), ("contact", "1"), ("channel", "email"), ("day", "2026-11-20"), ("sent", "The invitation")]))
                    == .redirect("/review?tab=venues#entry-1")
            )
            #expect(
                await site.post(Self.pairs([("action", "approach-add"), ("subject", "1"), ("channel", "email"), ("sent", "Undated")]))
                    == .redirect("/review?tab=venues&refused=undated#entry-1")
            )
            let page = Self.text(await site.page([]))
            #expect(page.contains("Invented Person") && page.contains("The invitation") && page.contains(#"value="2026-11-20""#))
            #expect(await site.post(Self.pairs([("action", "contact-remove"), ("number", "1"), ("subject", "1")])) == .redirect("/review?tab=venues#entry-1"))
            #expect(await site.post(Self.pairs([("action", "entry-remove"), ("number", "1"), ("subject", "1")])) == .redirect("/review?tab=venues"))
            #expect(!Self.text(await site.page([])).contains("Quill Quay"))
        }

        @Test func `a person on their own is added from the page and listed there`() async throws {
            let site = try await site()
            #expect(await site.post(Self.pairs([("action", "contact-add"), ("name", "Lone Advisor"), ("review", "2027-11-20")])) == .redirect("/review?tab=venues"))
            #expect(Self.text(await site.page([])).contains("Lone Advisor"))
        }

        @Test func `a long register has a next page`() async throws {
            let site = try await site()
            for index in 1...(Outreach.Site.length + 1) {
                _ = await site.post(Self.pairs([("action", "entry-add"), ("name", "Venue \(100 + index)")]))
            }
            #expect(Self.text(await site.page([])).contains("after=Venue+150"))
            #expect(Self.text(await site.page(Self.pairs([("after", "Venue 150")]))).contains("Venue 151"))
        }
    }
#endif
