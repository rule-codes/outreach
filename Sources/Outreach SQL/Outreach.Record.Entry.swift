#if SQL
    public import Outreach
    public import SQL
    import SQL_Macros

    extension Outreach.Record {
        @Table("outreachSubjects")
        public struct Entry: SQL.Table, Equatable, Sendable {
            public let number: Int
            public let name: String
            public let status: String
            public let changed: Int

            package init(number: Int, name: String, status: String, changed: Int) {
                self.number = number
                self.name = name
                self.status = status
                self.changed = changed
            }
        }
    }

    extension Outreach.Record.Entry {
        package static func page(status: String?, after: String?, limit: Int) -> some SQL.SelectStatementOf<Self> {
            Self.where {
                if let status { $0.status.eq(status) }
            }
            .where {
                if let after { $0.name.gt(after) }
            }
            .order(by: \.name)
            .limit(limit)
        }

        package static func numbered(_ number: Int) -> SQL.Where<Self> {
            Self.where { $0.number.eq(number) }
        }

        package static func named(_ name: String) -> SQL.Where<Self> {
            Self.where { $0.name.eq(name) }
        }

        package static var latest: some SQL.SelectStatementOf<Self> {
            Self.order { $0.number.desc() }.limit(1)
        }

        package static func revised(_ row: Self) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(row.number) }.update {
                $0.name = row.name
                $0.status = row.status
                $0.changed = row.changed
            }
        }

        package static func touched(_ number: Int, at changed: Int) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(number) }.update { $0.changed = changed }
        }

        package static func deletion(_ number: Int) -> some SQL.Statement<()> {
            Self.where { $0.number.eq(number) }.delete()
        }
    }
#endif
