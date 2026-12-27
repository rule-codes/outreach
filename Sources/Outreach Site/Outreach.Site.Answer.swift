#if HTML
    public import Outreach

    extension Outreach.Site {
        public enum Answer: Sendable, Equatable {
            case page([UInt8])
            case redirect(String)
            case unavailable
        }
    }
#endif
