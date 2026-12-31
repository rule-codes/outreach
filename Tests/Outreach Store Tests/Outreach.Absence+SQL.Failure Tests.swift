#if SQL
    import ISO_9075_3
    import Outreach
    import Outreach_Store
    import Testing

    @Suite struct `Outreach.Absence+SQL.Failure Tests` {
        @Test func `a failure of the database is read as an unreadable register`() {
            #expect(Outreach.Absence(ISO.`9075`.`3`.Error.connection("closed")) == .unreadable)
        }
    }
#endif
