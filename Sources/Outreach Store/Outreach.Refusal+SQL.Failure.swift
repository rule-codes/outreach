#if SQL
    public import ISO_9075_3
    public import Outreach
    public import SQL

    extension Outreach.Refusal: SQL.Failure {
        public init(_ error: ISO.`9075`.`3`.Error) {
            self = .unavailable
        }
    }
#endif
