#if SQL
    public import Outreach
    public import SQL
    import SQL_Macros

    extension Outreach.Record {
        @Table("outreachSubjectValues")
        public struct Value: SQL.Table, Equatable, Sendable {
            public let subject: Int
            public let key: String
            public let value: String

            package init(subject: Int, key: String, value: String) {
                self.subject = subject
                self.key = key
                self.value = value
            }
        }
    }

    extension Outreach.Record.Value {
        package static func of(_ entries: [Int]) -> some SQL.SelectStatementOf<Self> {
            Self.where { $0.subject.in(entries) }
        }

        package static func deletion(of entry: Int) -> some SQL.Statement<()> {
            Self.where { $0.subject.eq(entry) }.delete()
        }
    }
#endif
