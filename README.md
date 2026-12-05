# National Park Management System

Oracle SQL and PL/SQL group project for visitor management, parking, campsite availability, tour reservations, transaction cancellation and park reporting.

## Execution
Use an Oracle Database schema and SQLcl or SQL*Plus (not MySQL). In a fresh dedicated schema, run:

```sql
@01_create_tables.sql
@02_insert_data.sql
@03_view_tables.sql
```

Run individual feature scripts using `@feature_01_add_visitor.sql` and the corresponding filenames for other features. Each contains original demonstration calls and may change data. Use a fresh schema or reset between demonstrations for reproducibility. Features 7 and 8 are two implementations of tour reservation, renamed to avoid overwriting each other. Feature 4 is the individual parking availability contribution identified in the original document.

`00_drop_tables.sql` is destructive; use only to reset a disposable project schema. Missing-object errors are possible if objects have not been created. Stored routines remain until replaced or explicitly dropped.

## Notes
Extracted from the original group project document; original logic and test data retained, except for correcting the drop-table keyword, adding sequence cleanup, explicit seed commit, server output settings, and distinguishing the two reservation procedure names. Not execution-tested against Oracle. Original tests are not guaranteed repeatable and may have dependencies or data conflicts. Preserve group attribution when publishing.
