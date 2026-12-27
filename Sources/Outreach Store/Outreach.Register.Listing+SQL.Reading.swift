#if SQL
    import ISO_9075_3
    public import Outreach
    import Outreach_SQL
    public import SQL
    public import SQL_Interface

    extension Outreach.Register.Listing: SQL.Reading {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(Outreach.Absence) -> Outreach.Overview {
            let limit = max(asked.limit, 1)
            let rows = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.page(status: asked.status, after: asked.after, limit: limit + 1).fetch.all(connection)
            }
            let counted = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Entry.group(by: \.status).select { ($0.status, $0.number.count()) }.fetch.all(connection)
            }
            let alone = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Contact.alone(limit: limit + 1).fetch.all(connection)
            }
            let shown = Swift.Array(rows.prefix(limit))
            var counts: [String: Int] = [:]
            for (status, count) in counted {
                counts[status] = Int(count)
            }
            return Outreach.Overview(
                entries: try Outreach.Entry.read(shown, connection),
                counts: counts,
                people: try alone.prefix(limit).map(Outreach.Contact.init(stored:)),
                next: rows.count > limit ? shown.last?.name : nil,
                morePeople: alone.count > limit
            )
        }
    }
#endif
