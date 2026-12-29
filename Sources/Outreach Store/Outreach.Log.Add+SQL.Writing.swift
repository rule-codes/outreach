#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged
    public import Time

    extension Outreach.Log.Add: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in context: Time.Instant) throws(Outreach.Refusal) -> Outreach.Approach.Number {
            let (details, entry, moment) = (asked.details, asked.entry.underlying, Int(context.seconds))
            try Outreach.Entry.Present(number: entry).run(connection)
            try Outreach.Approach.Reached(contact: details.contact?.underlying, entry: entry).run(connection)
            return Outreach.Approach.Number(
                try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Int in
                    let number = (try Outreach.Record.Approach.latest.fetch.one(connection)?.number ?? 0) + 1
                    try Outreach.Record.Approach.insertion(Outreach.Record.Approach(number: number, subject: entry, details: details)).execute(connection)
                    try Outreach.Record.Entry.touched(entry, at: moment).execute(connection)
                    return number
                }
            )
        }
    }
#endif
