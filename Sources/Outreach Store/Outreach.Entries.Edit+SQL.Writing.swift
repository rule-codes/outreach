#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged
    public import Time

    extension Outreach.Entries.Edit: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in context: Time.Instant) throws(Outreach.Refusal) {
            let (number, details, moment) = (asked.number.underlying, asked.details, Int(context.seconds))
            try Outreach.Entry.Present(number: number).run(connection)
            let namesake = try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.named(details.name.description).fetch.one(connection)
            }
            guard namesake == nil || namesake?.number == number else { throw .taken }
            try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.revised(Outreach.Record.Entry(number: number, name: details.name.description, status: details.status, changed: moment)).execute(connection)
            }
            try Outreach.Entry.Details.Attributes(entry: number, values: details.values).run(connection)
        }
    }
#endif
