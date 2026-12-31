# The API returns structured data; the client owns every user-facing string

The usage API describes Bundles with codes (`kind`, `coverage`, `unit`, nullable `limit`) rather than display text such as "Data NL & EU". The app derives all titles and labels itself, in Dutch and English, from String Catalogs. We chose this over server-supplied strings because the UI is bilingual and a server string would need a locale negotiation on every response.

The cost is that a new Bundle `kind` or `coverage` needs an app release. The client skips values it doesn't recognise instead of failing the whole response.
