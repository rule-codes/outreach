#if SQL
    import Outreach
    import SQL

    extension Outreach.Text {
        init(stored text: String) throws(Outreach.Absence) {
            do throws(Outreach.Refusal) {
                self = try Self(text)
            } catch {
                throw .unreadable
            }
        }
    }
#endif
