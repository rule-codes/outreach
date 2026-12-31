#if SQL
    import ISO_9075_3
    public import Outreach
    import SQL

    extension Outreach.Schema {
        public struct Former: Sendable, Hashable {
            public let name: String
            public let column: String
            public let attributes: [String]

            public init(table name: String, column: String, attributes: [String]) {
                self.name = name
                self.column = column
                self.attributes = attributes
            }
        }
    }

    extension Outreach.Schema.Former {
        var creation: ISO.`9075`.`2`.Fragment {
            var statement: ISO.`9075`.`2`.Fragment = #"CREATE TABLE \#(quote: name) ("number" BIGINT NOT NULL PRIMARY KEY, "name" TEXT NOT NULL UNIQUE, "#
            for attribute in attributes {
                statement.append(#"\#(quote: attribute) TEXT NOT NULL, "#)
            }
            statement.append(#""status" TEXT NOT NULL, "changed" BIGINT NOT NULL)"#)
            return statement
        }

        func carry<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable>(
            _ connection: borrowing Connection
        ) throws(ISO.`9075`.`3`.Error) {
            _ = try connection.execute(
                #"INSERT INTO "outreachSubjects" ("number", "name", "status", "changed") SELECT "number", "name", "status", "changed" FROM \#(quote: name)"#
            )
            for attribute in attributes {
                _ = try connection.execute(
                    #"INSERT INTO "outreachSubjectValues" ("subject", "key", "value") SELECT "number", \#(.text(attribute)), \#(quote: attribute) FROM \#(quote: name)"#
                )
            }
            for table in ["outreachContacts", "outreachApproaches"] {
                _ = try connection.execute(#"ALTER TABLE \#(quote: table) RENAME COLUMN \#(quote: column) TO "subject""#)
            }
        }
    }
#endif
