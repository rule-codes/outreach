#if SQL
    import ISO_9075_3
    import Outreach
    import Outreach_SQL
    import SQL

    extension Outreach.Approach {
        struct Reached: Sendable {
            let contact: Int?
            let entry: Int
        }
    }

    extension Outreach.Approach.Reached: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Outreach.Refusal) {
            guard let contact else { return }
            let found = try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Contact.numbered(contact).fetch.one(connection)
            }
            guard found?.subject == entry else { throw .notFound }
        }
    }
#endif
