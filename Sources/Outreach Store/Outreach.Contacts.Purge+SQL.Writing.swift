#if SQL
    public import Cardinal
    import ISO_8601_1
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    public import Time

    extension Outreach.Contacts.Purge: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Time.Instant) throws(Outreach.Refusal) -> Cardinal {
            let day = asked.day.extended
            return try Outreach.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> Cardinal in
                try Outreach.Record.Approach.unreached(expiredBefore: day).execute(connection)
                return Cardinal(UInt(try Outreach.Record.Contact.expired(before: day).delete().returning(\.number).fetch.all(connection).count))
            }
        }
    }
#endif
