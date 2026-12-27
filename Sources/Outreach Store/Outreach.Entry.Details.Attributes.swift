#if SQL
    import ISO_9075_3
    import Outreach
    import Outreach_SQL
    import SQL

    extension Outreach.Entry.Details {
        struct Attributes: Sendable {
            let entry: Int
            let values: [String: Outreach.Text]
        }
    }

    extension Outreach.Entry.Details.Attributes: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Outreach.Refusal) {
            try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Value.deletion(of: entry).execute(connection)
                for (key, value) in values.sorted(by: { $0.key < $1.key }) {
                    try Outreach.Record.Value.insertion(Outreach.Record.Value(subject: entry, key: key, value: value.description)).execute(connection)
                }
            }
        }
    }
#endif
