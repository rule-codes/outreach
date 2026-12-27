#if SQL
    import ISO_8601_1
    import Outreach
    import Outreach_SQL
    import SQL
    import Tagged

    extension Outreach.Contact {
        init(stored row: Outreach.Record.Contact) throws(Outreach.Absence) {
            guard
                let channel = Outreach.Channel(rawValue: row.channel),
                let review = ISO.`8601`.`1`.CalendarDate(extended: row.review)
            else { throw .unreadable }
            let informed = row.informed.isEmpty ? nil : ISO.`8601`.`1`.CalendarDate(extended: row.informed)
            do throws(Outreach.Refusal) {
                self.init(
                    number: Number(row.number),
                    entry: row.subject.map { Outreach.Entry.Number($0) },
                    details: try Details(
                        name: try Outreach.Text(row.name),
                        role: try Outreach.Text(row.role),
                        organisation: try Outreach.Text(row.organisation),
                        channel: channel,
                        address: try Outreach.Text(row.address),
                        note: try Outreach.Text(row.note),
                        source: try Outreach.Text(row.source),
                        basis: row.basis,
                        purpose: try Outreach.Text(row.purpose),
                        informed: informed,
                        review: review
                    )
                )
            } catch {
                throw .unreadable
            }
        }
    }
#endif
