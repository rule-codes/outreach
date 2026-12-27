#if SQL
    import ISO_9075_3
    import Outreach
    import Outreach_SQL
    import SQL

    extension Outreach.Entry {
        struct Present: Sendable {
            let number: Int
        }
    }

    extension Outreach.Entry.Present: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Outreach.Refusal) {
            let number = self.number
            let count = try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.numbered(number).fetch.count(connection)
            }
            guard count > 0 else { throw .notFound }
        }
    }
#endif
