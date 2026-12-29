#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged
    public import Time

    extension Outreach.Entries.Remove: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Time.Instant) throws(Outreach.Refusal) {
            let number = asked.number.underlying
            try Outreach.Entry.Present(number: number).run(connection)
            try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Approach.deletion(of: number).execute(connection)
                try Outreach.Record.Contact.deletion(of: number).execute(connection)
                try Outreach.Record.Value.deletion(of: number).execute(connection)
                try Outreach.Record.Entry.deletion(number).execute(connection)
            }
        }
    }
#endif
