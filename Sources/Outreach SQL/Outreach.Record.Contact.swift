#if SQL
    import ISO_8601_1
    public import Outreach
    public import SQL
    import SQL_Macros

    extension Outreach.Record {
        @Table("outreachContacts")
        public struct Contact: SQL.Table, Equatable, Sendable {
            public let number: Int
            public let subject: Int?
            public let name: String
            public let role: String
            public let organisation: String
            public let channel: String
            public let address: String
            public let note: String
            public let source: String
            public let basis: String
            public let purpose: String
            public let informed: String
            public let review: String

            package init(
                number: Int,
                subject: Int?,
                name: String,
                role: String,
                organisation: String,
                channel: String,
                address: String,
                note: String,
                source: String,
                basis: String,
                purpose: String,
                informed: String,
                review: String
            ) {
                self.number = number
                self.subject = subject
                self.name = name
                self.role = role
                self.organisation = organisation
                self.channel = channel
                self.address = address
                self.note = note
                self.source = source
                self.basis = basis
                self.purpose = purpose
                self.informed = informed
                self.review = review
            }
        }
    }

    extension Outreach.Record.Contact {
        package init(number: Int, subject: Int?, details: Outreach.Contact.Details) {
            self.init(
                number: number,
                subject: subject,
                name: details.name.description,
                role: details.role.description,
                organisation: details.organisation.description,
                channel: details.channel.rawValue,
                address: details.address.description,
                note: details.note.description,
                source: details.source.description,
                basis: details.basis,
                purpose: details.purpose.description,
                informed: details.informed?.extended ?? "",
                review: details.review.extended
            )
        }

        package static func of(_ entries: [Int]) -> some SQL.SelectStatementOf<Self> {
            Self.where { $0.subject.in(entries.map(Optional.some)) }.order(by: \.number)
        }

        package static func alone(limit: Int) -> some SQL.SelectStatementOf<Self> {
            Self.where { $0.subject.is(nil) }.order(by: \.number).limit(limit)
        }

        package static func numbered(_ number: Int) -> SQL.Where<Self> {
            Self.where { $0.number.eq(number) }
        }

        package static var latest: some SQL.SelectStatementOf<Self> {
            Self.order { $0.number.desc() }.limit(1)
        }

        package static func revised(_ row: Self) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(row.number) }.update {
                $0.name = row.name
                $0.role = row.role
                $0.organisation = row.organisation
                $0.channel = row.channel
                $0.address = row.address
                $0.note = row.note
                $0.source = row.source
                $0.basis = row.basis
                $0.purpose = row.purpose
                $0.informed = row.informed
                $0.review = row.review
            }
        }

        package static func deletion(_ number: Int) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(number) }.delete()
        }

        package static func deletion(of entry: Int) -> some SQL.Statement<()> {
            Self.where { $0.subject.eq(entry) }.delete()
        }

        package static func expired(before day: String) -> SQL.Where<Self> {
            Self.where { $0.review < day }
        }
    }
#endif
