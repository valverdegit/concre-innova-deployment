# Corrections for BugReportG10

The release manifest selects API `d18a505e0af1b313d1963d2e98f9f35d980f5713`
and frontend `e12631f582f9e6f36ff8e3e1ee2b5655a0728e68`.

- **BUG-001:** Home opens the advisor dialog directly. It no longer navigates
  to the catalog. Home and Catalog share the same advisor dialog and styles.
- **BUG-002:** The quotation page resets scroll immediately before paint,
  overriding the global smooth-scrolling rule so the request form is visible.
- **BUG-003:** The API supplies a correctly encoded success message after
  profile updates, even when the existing SQL procedure returns legacy text.
  SQL source scripts use the corrected Unicode literal. Error messages and
  response fields remain intact.
- **ADM-55:** Exact searches such as `PED-020` continue to use the order-detail
  endpoint. An aborted older search cannot replace the current results.
  Pagination totals remain correct for exact matches outside the current page.

No new database migration is required. Do not run the full database export
against the live database to apply this release. The corrected SQL literals
are for future database creation; the API normalizes the existing response.

CI builds and tests both selected application commits. Browser checks use a
local fixture API with fictitious records; they do not modify live users or
orders. Publishing application changes to Azure remains a separate deploy.

For an application rollback, redeploy the preceding API
`9937bcc7f805fe5076eed4428493448dbc396bb4` and frontend
`6b117fbfb57294f333dafb2c4dadd01ffc849195`. No data rollback is needed.
