#if SQL
    import ISO_8601_1
    import Outreach
    import Outreach_SQL
    import SQL
    import Tagged

    extension Outreach.Approach {
        init(stored row: Outreach.Record.Approach) throws(Outreach.Absence) {
            guard let channel = Outreach.Channel(rawValue: row.channel), let day = ISO.`8601`.`1`.CalendarDate(extended: row.day) else { throw .unreadable }
            let (sent, reply) = (try Outreach.Text(stored: row.sent), try Outreach.Text(stored: row.reply))
            do throws(Outreach.Refusal) {
                self.init(
                    number: Number(row.number),
                    entry: Outreach.Entry.Number(row.subject),
                    details: try Details(contact: row.contact.map { Outreach.Contact.Number($0) }, sent: sent, day: day, channel: channel, reply: reply)
                )
            } catch {
                throw .unreadable
            }
        }
    }
#endif
