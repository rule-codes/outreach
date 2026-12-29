#if SQL
    import ISO_9075_3
    import Outreach
    import Outreach_SQL
    import SQL
    import Tagged
    import Time

    extension Outreach.Entry {
        static func read(
            _ rows: [Outreach.Record.Entry],
            _ connection: borrowing some SQL.Connection
        ) throws(Outreach.Absence) -> [Self] {
            let numbers = rows.map(\.number)
            guard !numbers.isEmpty else { return [] }
            let values = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Value.of(numbers).fetch.all(connection)
            }
            let contacts = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Contact.of(numbers).fetch.all(connection)
            }
            let approaches = try Outreach.Absence.database { () throws(ISO.`9075`.`3`.Error) in
                try Outreach.Record.Approach.of(numbers).fetch.all(connection)
            }
            let attributes = Dictionary(grouping: values, by: \.subject)
            let people = try Dictionary(grouping: contacts.map(Outreach.Contact.init(stored:)), by: { $0.entry?.underlying ?? 0 })
            let sent = try Dictionary(grouping: approaches.map(Outreach.Approach.init(stored:)), by: \.entry.underlying)
            return try rows.map { row throws(Outreach.Absence) in
                var stored: [String: Outreach.Text] = [:]
                for value in attributes[row.number] ?? [] {
                    stored[value.key] = try Outreach.Text(stored: value.value)
                }
                let details: Outreach.Entry.Details
                do throws(Outreach.Refusal) {
                    details = try Outreach.Entry.Details(name: try Outreach.Text(row.name), status: row.status, values: stored)
                } catch {
                    throw .unreadable
                }
                return Outreach.Entry(
                    number: Number(row.number),
                    details: details,
                    contacts: people[row.number] ?? [],
                    approaches: sent[row.number] ?? [],
                    changed: Time.Instant(secondsSinceUnixEpoch: Int64(row.changed))
                )
            }
        }
    }
#endif
