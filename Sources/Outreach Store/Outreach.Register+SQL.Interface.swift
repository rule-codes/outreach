#if SQL
    public import ISO_9075_3
    public import Outreach
    public import SQL
    public import SQL_Interface
    public import Time

    extension Outreach.Register: SQL.Interface {
        public init(database: some ISO.`9075`.`3`.Database, now: @escaping @Sendable () -> Time.Instant) {
            self.init(
                listing: Outreach.Register.Listing.function(over: database),
                entry: Outreach.Register.Entry.function(over: database),
                contact: Outreach.Register.Contact.function(over: database),
                approach: Outreach.Register.Approach.function(over: database),
                entries: Outreach.Entries(database: database, now: now),
                contacts: Outreach.Contacts(database: database, now: now),
                approaches: Outreach.Log(database: database, now: now)
            )
        }
    }
#endif
