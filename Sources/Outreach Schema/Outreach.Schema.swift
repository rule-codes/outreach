#if SQL
    public import ISO_9075_3
    public import Outreach
    public import SQL
    import SQL_Macros
    public import SQL_Migrations

    extension Outreach {
        // UNFROZEN: a namespace without cases has no layout to fix
        public enum Schema {}
    }

    extension Outreach.Schema {
        public static let table = ISO.`9075`.`2`.Identifier("outreachMigrations")

        public static func migrator<Database: ISO.`9075`.`3`.Database>(former: Former? = nil) -> SQL.Migrator<Database> {
            var migrator = SQL.Migrator<Database>(table: table)
            migrator.register("Inventory") { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
                if let former {
                    _ = try connection.execute(former.creation)
                    try people(column: former.column, connection)
                } else {
                    try subjects(connection)
                    try people(column: "subject", connection)
                }
            }
            if let former {
                migrator.register("Subjects") { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
                    try subjects(connection)
                    try former.carry(connection)
                }
            }
            return migrator
        }

        public static func migrate<Database: ISO.`9075`.`3`.Database>(
            _ database: Database,
            former: Former? = nil
        ) async throws(SQL.Migrator<Database>.Error) {
            try await migrator(former: former).migrate(database)
        }

        static func subjects<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable>(
            _ connection: borrowing Connection
        ) throws(ISO.`9075`.`3`.Error) {
            for statement in [
                #sql(
                    """
                    CREATE TABLE "outreachSubjects" (
                        "number" BIGINT NOT NULL PRIMARY KEY,
                        "name" TEXT NOT NULL UNIQUE,
                        "status" TEXT NOT NULL,
                        "changed" BIGINT NOT NULL
                    )
                    """,
                    as: Void.self
                ),
                #sql(#"CREATE INDEX "outreachSubjectsByStatus" ON "outreachSubjects" ("status", "name")"#, as: Void.self),
                #sql(
                    """
                    CREATE TABLE "outreachSubjectValues" (
                        "subject" BIGINT NOT NULL,
                        "key" TEXT NOT NULL,
                        "value" TEXT NOT NULL,
                        PRIMARY KEY ("subject", "key")
                    )
                    """,
                    as: Void.self
                ),
            ] {
                _ = try connection.execute(statement.query)
            }
        }

        static func people<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable>(
            column: String,
            _ connection: borrowing Connection
        ) throws(ISO.`9075`.`3`.Error) {
            for statement: ISO.`9075`.`2`.Fragment in [
                """
                CREATE TABLE "outreachContacts" (
                    "number" BIGINT NOT NULL PRIMARY KEY,
                    \(quote: column) BIGINT,
                    "name" TEXT NOT NULL,
                    "role" TEXT NOT NULL,
                    "organisation" TEXT NOT NULL,
                    "channel" TEXT NOT NULL,
                    "address" TEXT NOT NULL,
                    "note" TEXT NOT NULL,
                    "source" TEXT NOT NULL,
                    "basis" TEXT NOT NULL,
                    "purpose" TEXT NOT NULL,
                    "informed" TEXT NOT NULL,
                    "review" TEXT NOT NULL
                )
                """,
                #"CREATE INDEX "outreachContactsBySubject" ON "outreachContacts" (\#(quote: column), "number")"#,
                #"CREATE INDEX "outreachContactsByReview" ON "outreachContacts" ("review")"#,
                """
                CREATE TABLE "outreachApproaches" (
                    "number" BIGINT NOT NULL PRIMARY KEY,
                    \(quote: column) BIGINT NOT NULL,
                    "contact" BIGINT,
                    "sent" TEXT NOT NULL,
                    "day" TEXT NOT NULL,
                    "channel" TEXT NOT NULL,
                    "reply" TEXT NOT NULL
                )
                """,
                #"CREATE INDEX "outreachApproachesBySubject" ON "outreachApproaches" (\#(quote: column), "day", "number")"#,
            ] {
                _ = try connection.execute(statement)
            }
        }
    }
#endif
