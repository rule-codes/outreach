// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "outreach",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Outreach", targets: ["Outreach"]),
        .library(name: "Outreach SQL", targets: ["Outreach SQL"]),
        .library(name: "Outreach Schema", targets: ["Outreach Schema"]),
        .library(name: "Outreach Store", targets: ["Outreach Store"]),
        .library(name: "Outreach Words", targets: ["Outreach Words"]),
        .library(name: "Outreach HTML", targets: ["Outreach HTML"]),
        .library(name: "Outreach Site", targets: ["Outreach Site"]),
        .library(name: "Outreach MCP", targets: ["Outreach MCP"]),
        .library(name: "Outreach Test Support", targets: ["Outreach Test Support"]),
    ],
    traits: [
        .trait(name: "SQL", description: "Outreach SQL: the tables, their migrations and the register kept in a database"),
        .trait(name: "HTML", description: "Outreach HTML: the page of the register and the forms posted to it"),
        .trait(name: "MCP", description: "Outreach MCP: the tools an agent reads and keeps the register with"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/form", branch: "main"),
        .package(url: "https://github.com/rule-codes/html", branch: "main", traits: ["CSS", "Site"]),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/model-context-protocol", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/sql", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main", traits: ["SQL"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "Outreach",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Interface", package: "interface"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Outreach SQL",
            dependencies: [
                .target(name: "Outreach"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["SQL"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Macros", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["SQL"])),
            ]
        ),
        .target(
            name: "Outreach Schema",
            dependencies: [
                .target(name: "Outreach"),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["SQL"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Macros", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Migrations", package: "sql", condition: .when(traits: ["SQL"])),
            ]
        ),
        .target(
            name: "Outreach Store",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["SQL"])),
                .target(name: "Outreach"),
                .target(name: "Outreach SQL"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["SQL"])),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["SQL"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Interface", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["SQL"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["SQL"])),
            ]
        ),
        .target(
            name: "Outreach Words",
            dependencies: [
                .target(name: "Outreach"),
                .product(name: "ISO 639", package: "iso-639"),
            ]
        ),
        .target(
            name: "Outreach HTML",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Words"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTML"])),
                .product(name: "HTML", package: "html", condition: .when(traits: ["HTML"])),
                .product(name: "HTML CSS", package: "html", condition: .when(traits: ["HTML"])),
                .product(name: "HTML Site", package: "html", condition: .when(traits: ["HTML"])),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["HTML"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["HTML"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["HTML"])),
            ]
        ),
        .target(
            name: "Outreach Site",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach HTML"),
                .target(name: "Outreach Words"),
                .product(name: "Form", package: "form", condition: .when(traits: ["HTML"])),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["HTML"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["HTML"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["HTML"])),
            ]
        ),
        .target(
            name: "Outreach MCP",
            dependencies: [
                .target(name: "Outreach"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["MCP"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["MCP"])),
                .product(name: "Model Context Protocol Server", package: "model-context-protocol", condition: .when(traits: ["MCP"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["MCP"])),
            ]
        ),
        .target(
            name: "Outreach Test Support",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Store"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Test Support", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time Test Support", package: "time", condition: .when(traits: ["SQL"])),
            ]
        ),
        .testTarget(
            name: "Outreach Tests",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Test Support"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
            ]
        ),
        .testTarget(
            name: "Outreach Store Tests",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Schema"),
                .target(name: "Outreach Store"),
                .target(name: "Outreach Test Support"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["SQL"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Migrations", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQL Test Support", package: "sql", condition: .when(traits: ["SQL"])),
                .product(name: "SQLite", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "SQLite SQL", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["SQL"])),
            ]
        ),
        .testTarget(
            name: "Outreach Site Tests",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Schema"),
                .target(name: "Outreach Store"),
                .target(name: "Outreach Site"),
                .target(name: "Outreach Test Support"),
                .product(name: "Form", package: "form", condition: .when(traits: ["HTML"])),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "SQLite", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "SQLite SQL", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["SQL"])),
            ]
        ),
        .testTarget(
            name: "Outreach MCP Tests",
            dependencies: [
                .target(name: "Outreach"),
                .target(name: "Outreach Schema"),
                .target(name: "Outreach Store"),
                .target(name: "Outreach MCP"),
                .target(name: "Outreach Test Support"),
                .product(name: "JSON", package: "json", condition: .when(traits: ["MCP"])),
                .product(name: "Model Context Protocol Server", package: "model-context-protocol", condition: .when(traits: ["MCP"])),
                .product(name: "SQLite", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "SQLite SQL", package: "sqlite", condition: .when(traits: ["SQL"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["SQL"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
