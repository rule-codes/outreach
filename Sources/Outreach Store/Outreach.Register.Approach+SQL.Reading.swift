#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged

    extension Outreach.Register.Approach: SQL.Reading {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(Outreach.Absence) -> Outreach.Approach {
            let number = asked.number.underlying
            let row = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Approach.numbered(number).fetch.one(connection)
            }
            guard let row else { throw .notFound }
            return try Outreach.Approach(stored: row)
        }
    }
#endif
