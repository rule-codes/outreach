#if SQL
    public import ISO_9075_3
    public import Outreach
    public import SQL
    public import SQL_Interface

    extension Outreach.Contacts: SQL.Interface {
        public typealias Context = Int

        public init(database: some ISO.`9075`.`3`.Database, now: @escaping @Sendable () -> Int) {
            self.init(over: database, in: now)
        }
    }
#endif
