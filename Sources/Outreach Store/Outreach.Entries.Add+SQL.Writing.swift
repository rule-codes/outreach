#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged
    public import Time

    extension Outreach.Entries.Add: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in context: Time.Instant) throws(Outreach.Refusal) -> Outreach.Entry.Number {
            let (details, moment) = (asked.details, Int(context.seconds))
            let namesakes = try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.named(details.name.description).fetch.count(connection)
            }
            guard namesakes == 0 else { throw .taken }
            let number = try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Int in
                let number = (try Outreach.Record.Entry.latest.fetch.one(connection)?.number ?? 0) + 1
                try Outreach.Record.Entry.insertion(Outreach.Record.Entry(number: number, name: details.name.description, status: details.status, changed: moment)).execute(connection)
                return number
            }
            try Outreach.Entry.Details.Attributes(entry: number, values: details.values).run(connection)
            return Outreach.Entry.Number(number)
        }
    }
#endif
