# outreach

Use this package to keep the people you want to reach, the approaches made to them and their replies, and to delete a person's details after their review-by date.

It is generic over what is approached and over the lawful basis. You give both as values, with how each is stored and shown:

- `Outreach.Subject`: its name in tool calls, the words of its page, its statuses and its attributes. Statuses and attributes are stored by their keys.
- `Outreach.Basis`: the lawful bases on which a person's details may be kept, stored by their keys.

A person records where they were found, the basis, the purpose, when they were informed and the review-by day. The page and the tools delete everyone past that day before they read. What was sent to a deleted person stays, without the person: do not write a person's details into that text.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/outreach", branch: "main", traits: ["SQL", "HTML", "MCP"])`
- `Outreach`: the values and the contracts
- `Outreach SQL`, `Outreach Schema`, `Outreach Store`, trait `SQL`: the tables, their migrations and the store, over SQLite or PostgreSQL
- `Outreach Words`, `Outreach HTML`, `Outreach Site`, trait `HTML`: the page and the forms posted to it, in English and Dutch
- `Outreach MCP`, trait `MCP`: the tools for an agent
- `Outreach Test Support`: an invented subject and basis, and the laws of the store

## A store that already holds subjects

The store keeps subjects in `outreachSubjects` and their attributes in `outreachSubjectValues`, and people and approaches in `outreachContacts` and `outreachApproaches`, which name a subject in the column `subject`.

A store that keeps its subjects in one table of its own (columns `number`, `name`, `status`, `changed`, and one text column per attribute), and names a subject in the two other tables by another column, is moved by giving that table to the migrator:

```swift
try await Outreach.Schema.migrate(database, former: .init(table: "venues", column: "venue", attributes: ["site", "city"]))
```

The migration named `Inventory` in `outreachMigrations` is the one that store already ran. The migration `Subjects` copies every row into the two new tables, renames the column, and leaves the former table as it is.
