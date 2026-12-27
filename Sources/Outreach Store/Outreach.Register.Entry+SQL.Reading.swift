#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface
    import Tagged

    extension Outreach.Register.Entry: SQL.Reading {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(Outreach.Absence) -> Outreach.Entry {
            let number = asked.number.underlying
            let row = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.numbered(number).fetch.one(connection)
            }
            guard let row, let entry = try Outreach.Entry.read([row], connection).first else { throw .notFound }
            return entry
        }
    }
#endif
