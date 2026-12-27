#if SQL
    import ISO_8601_1
    public import Outreach
    public import SQL
    import SQL_Macros
    import Tagged

    extension Outreach.Record {
        @Table("outreachApproaches")
        public struct Approach: SQL.Table, Equatable, Sendable {
            public let number: Int
            public let subject: Int
            public let contact: Int?
            public let sent: String
            public let day: String
            public let channel: String
            public let reply: String
        }
    }

    extension Outreach.Record.Approach {
        package init(number: Int, subject: Int, details: Outreach.Approach.Details) {
            self.init(
                number: number,
                subject: subject,
                contact: details.contact?.underlying,
                sent: details.sent.description,
                day: details.day.extended,
                channel: details.channel.rawValue,
                reply: details.reply.description
            )
        }

        package static func of(_ entries: [Int]) -> some SQL.SelectStatementOf<Self> {
            Self.where { $0.subject.in(entries) }.order(by: \.day).order(by: \.number)
        }

        package static func numbered(_ number: Int) -> SQL.Where<Self> {
            Self.where { $0.number.eq(number) }
        }

        package static var latest: some SQL.SelectStatementOf<Self> {
            Self.order { $0.number.desc() }.limit(1)
        }

        package static func revised(_ row: Self) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(row.number) }.update {
                $0.contact = row.contact
                $0.sent = row.sent
                $0.day = row.day
                $0.channel = row.channel
                $0.reply = row.reply
            }
        }

        package static func unreached(_ contact: Int) -> some SQL.Statement<()> {
            Self.where { $0.contact.eq(contact) }.update { $0.contact = #bind(Int?.none) }
        }

        package static func unreached(expiredBefore day: String) -> some SQL.Statement<()> {
            Self.where { $0.contact.in(Outreach.Record.Contact.expired(before: day).select { Optional($0.number) }) }
                .update { $0.contact = #bind(Int?.none) }
        }

        package static func deletion(_ number: Int) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(number) }.delete()
        }

        package static func deletion(of entry: Int) -> some SQL.Statement<()> {
            Self.where { $0.subject.eq(entry) }.delete()
        }
    }
#endif
