#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged
    public import Time

    extension Outreach.Log.Edit: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in context: Time.Instant) throws(Outreach.Refusal) {
            let (number, details, moment) = (asked.number.underlying, asked.details, Int(context.seconds))
            guard
                let found = try Outreach.Refusal.database({ () throws(ISO.`9075`.`3`.Error) in
                    try Outreach.Record.Approach.numbered(number).fetch.one(connection)
                })
            else { throw .notFound }
            try Outreach.Approach.Reached(contact: details.contact?.underlying, entry: found.subject).run(connection)
            try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Approach.revised(Outreach.Record.Approach(number: number, subject: found.subject, details: details)).execute(connection)
                try Outreach.Record.Entry.touched(found.subject, at: moment).execute(connection)
            }
        }
    }
#endif
