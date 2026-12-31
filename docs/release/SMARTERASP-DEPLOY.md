# Testing deployment on SmarterASP.NET (thearqamschools.com)

Status: **live for testing since 2 November 2026** at https://thearqamschools.com (hidden from search engines). The site stays hidden from search engines
(`Site:NoIndex = true`) during testing. Every step that changes the live site,
DNS or the database needs the owner's go-ahead.

## 1. SmarterASP.NET control panel

1. **Databases → MSSQL → Create database**, version **MSSQL 2025**. Note the
   server name, database name, user and password (keep them private).
2. **Websites**: note the site folder and the **FTP** host and user.
3. Add the domain `thearqamschools.com` (and `www.thearqamschools.com`) to the
   site, and install the free SSL certificate offered by the panel.
4. Note the site's **IP address** (needed for Cloudflare DNS) and its temporary
   test address, if one is shown.

## 2. Database

**Easiest (no SSMS):** after the `DB_CONNECTION_STRING` secret is set (step 3), push the
branch `deploy/smarterasp-db`. The workflow `Database setup (SmarterASP testing)` checks the
server is SQL Server 2025, runs the scripts below on an empty database, and on later runs
only the numbered change scripts (each one runs once).

**By hand (SSMS, "Remote Connect" from the panel details):** connect to the new, empty
database and run, in this order:

1. `Database/hosting/smarterasp_setup.sql` (replaces `00`, which cannot run on shared hosting)
2. `Database/01_schema.sql`
3. `Database/02_seed_data.sql`
4. `Database/04_simplify_navigation.sql`
5. `Database/05_franchise_header_button.sql`
6. `Database/06_contact_franchise_forms.sql` (adds the contact and franchise application forms)
7. `Database/07_news_and_flat_menu.sql` (news categories, flat main menu, footer "Explore")
8. `Database/08_about_timeline_leadership.sql` (empty, hidden timeline and leadership sections on About)
9. `Database/09_owner_review_changes.sql` (owner's review: menus, About/Academics/Admissions layout, Facebook link, Privacy Policy and Terms of Service)
10. `Database/10_faisalabad_region_campuses.sql` (93 Faisalabad region campuses, with their cities and districts)
11. `Database/11_owner_second_review.sql` (motto, Facebook link, class names, level ages and key points, journey 1993).
    It contains Arabic text and is saved as UTF-8: by hand on Windows use `sqlcmd ... -f 65001 -i Database\11_owner_second_review.sql`,
    or check in SSMS that the Arabic looks right before pressing Execute. The GitHub workflow (Linux sqlcmd) reads it correctly.
12. `Database/12_approved_content_v1_4.sql` (approved content v1.4: head offices, About, Academics, Admissions, FAQ,
    footer; adds head_offices.mobile and facebook_url; UTF-8, same note as 11)
13. `Database/13_undo_content_except_about.sql` (undoes 12 everywhere except About Us, from the 12 backups)
14. `Database/14_about_notes_and_sample_news.sql` (About: journey heading and text, Vision seal, Core Values badge; five "Sample:" news posts; UTF-8)
15. `Database/15_about_photos_and_core_values.sql` (founder and CEO photos on About; Core Values without "We believe in:" and the statement)
16. `Database/16_photo_asad_sakhawat_ali.sql` (photo of Mr. Asad Sakhawat Ali on About > Leadership)
17. `Database/17_news_event_photos.sql` (table `post_images`: photos of news posts and events). The site's
    application pool needs write permission on `media\public-media\` (uploads go to `news\` and `events\`) and on
    `App_Data\removed-media\` (removed photos are moved there, not deleted). Check with one test upload after deploying.
18. `Database/18_news_venue.sql` (optional venue for news posts; the news date is now editable in the admin panel)
19. `Database/19_home_content_and_stage_classes.sql` (homepage words and photos editable under Admin > Home Page;
    a "classes" line for each stage of the academic levels). Uploaded page photos go to `media\public-media\pages\`.
20. `Database/20_flyer_campuses.sql` (campuses from the flyer that were not on the website; 7 hidden until confirmed)
21. `Database/21_books_ordering.sql` (books ordering: books, stock, customers, orders, payments, returns; Books Manager role).
    Payment receipts are saved under `App_Data\private\book-receipts\` (needs write permission; never served directly).

Skip `03_fulltext.sql` (optional, and Full-Text Search may not be offered).

## 3. GitHub settings (repository → Settings → Secrets and variables → Actions)

| Name | Kind | Value |
|---|---|---|
| `FTP_SERVER` | secret | FTP host only, e.g. `win1234.site4now.net` |
| `FTP_USERNAME` | secret | FTP user |
| `FTP_PASSWORD` | secret | FTP password |
| `DB_CONNECTION_STRING` | secret | `Data Source=<server>;Initial Catalog=<db>;User Id=<user>;Password=<password>;Encrypt=True;TrustServerCertificate=True;Application Name=TheArqamSchools.Web` |
| `ADMIN_SETUP_KEY` | secret | a random key of 24+ characters; remove after the first Super Admin exists |
| `FTP_REMOTE_DIR` | variable | the site folder on the FTP server, e.g. `/site1` |
| `SITE_URL` | variable | `https://thearqamschools.com` (default) |
| `SITE_REQUIRE_HTTPS` | variable | `true`; `false` only until the certificate works |
| `SMOKE_URL` | variable | optional address to check after upload |
| `MAIL_HOST`, `MAIL_USER`, `MAIL_PASSWORD`, `MAIL_FROM`, `MAIL_NOTIFY_TO` | secrets | optional: email to the school when a form is sent |
| `MAIL_PORT`, `MAIL_ENABLE_SSL` | variables | optional, default `587` / `true` |

**Recommended protection:** create a GitHub **Environment** named `smarterasp-testing`
(Settings → Environments), allow only the branch `deploy/smarterasp`, add the owner as
a required reviewer, and put the secrets above in that environment instead of the
repository. Then add `environment: smarterasp-testing` to the deploy job. Every upload
then waits for the owner's click, and other branches cannot read the secrets.

**Fixed machine key:** shared hosting may change the ASP.NET machine key when the app
restarts, which signs every admin out. Before go-live, add a fixed `<machineKey>` to the
server's Web.config (generated once, kept only on the server).

## 4. Upload (only with the owner's go-ahead)

Push the tested commit to the branch `deploy/smarterasp`. The workflow
`Deploy to SmarterASP (testing)` builds in Release mode, checks the Razor views,
writes the settings above into the published `Web.config`, checks the output and
uploads it over FTPS (with `app_offline.htm` while files change). Every push to
the development branch runs the same steps as a dry run without uploading.

## 5. Cloudflare DNS

- `A` record `thearqamschools.com` → the SmarterASP IP; `CNAME` `www` → `thearqamschools.com`.
- During testing use **DNS only (grey cloud)**. If the proxy (orange cloud) is turned
  on later, set SSL/TLS mode to **Full (strict)**; the site reads the real visitor
  address from Cloudflare for its form limits.

## 6. First sign-in

1. Open `https://thearqamschools.com/admin/setup`, enter the setup key and create
   the first Super Admin.
2. Sign in at `/admin/login` and set up the authenticator app (required).
3. Delete the `ADMIN_SETUP_KEY` secret and deploy again; the setup page then stays off.

## 7. Check

`/robots.txt` must say `Disallow: /`. Then go through the pages, both forms, the
admin inbox, campus and page editing, on a phone and a computer.

## What happened on the first deployment (2 November 2026)

- The trial plan allows one database and one FTP user. The existing database was MSSQL 2022;
  it was empty, so it was deleted and recreated as **MSSQL 2025** (`db_ad0939_tasweb`,
  server `sql8012.site4now.net`). The upload uses the default FTP user with folder `/site1`.
- The database was set up by the `Database setup (SmarterASP testing)` workflow.
- `FtpWebRequest` failed on sub-folders (550), so `Publish-Ftp.ps1` now uses `curl.exe`.
- Every page answered 401 until the account's **Security Lock** was turned off
  (SmarterASP account Dashboard: verify the account with two-step verification).
- The free SSL (Let's Encrypt, HTTP validation) needs `/.well-known/` to be served as static
  files without the HTTPS redirect; `.well-known/web.config` does that. It failed while the
  Security Lock was on (401 in the validation log) and succeeded after.
- DNS at Cloudflare: `A @` and `A www` → `208.98.35.184`, **DNS only** (grey cloud).
- GitHub variables now: `SITE_URL` and `SMOKE_URL` = `https://thearqamschools.com`,
  `FTP_REMOTE_DIR` = `/site1`.

## 2 November 2026: News & Events update

- `07_news_and_flat_menu` and `08_about_timeline_leadership` ran on the testing database
  through `deploy/smarterasp-db` (04-06 reported "already applied").
- The site (commit 2e0d91e) was uploaded through `deploy/smarterasp`; the quick check
  answered 200 for all pages. `/news-events` is now in that check too.

## 3 November 2026: owner's second review and Faisalabad region campuses

- `09_owner_review_changes` (2 November), `10_faisalabad_region_campuses` and `11_owner_second_review`
  ran on the testing database through `deploy/smarterasp-db`; earlier scripts reported "already applied".
- The site (commit 8e5cbf2) was uploaded through `deploy/smarterasp` (156 files); the quick check answered
  200 for every page.
- Open items for the owner: founding year (1992 or 1993), Google Maps share links for both head offices,
  the real address of Pir Mahal Campus (hidden for now), two phone numbers (Multan 061-457888,
  Fatyana 0405-312248), the other regions' campus lists, Helvetica Inserat web-font licence.

## 6 November 2026: approved website content v1.4

- `12_approved_content_v1_4` ran on the testing database through `deploy/smarterasp-db` (earlier scripts:
  "already applied"). The site (commit 7338cf2, header lock-up in Scheherazade New, content v1.4, brand colours
  and fonts) was uploaded through `deploy/smarterasp` (160 files); every page in the quick check answered 200.
- Same day, owner's decision: `13_undo_content_except_about` ran through `deploy/smarterasp-db`; the site (commit
  4d61a5b) was uploaded. The first upload stopped with FTP 550 on `bin/TheArqamSchools.Web.dll` (file still in use
  on the server) and left the "being updated" page; re-running the failed job uploaded all 156 files and every page
  answered 200. If this happens again, re-run the failed job (Actions → the run → Re-run failed jobs).

**Before launch (Site:NoIndex = false):** archive the five sample posts from Database/14 (web addresses starting
`sample-`) in the admin panel (News & Events), so they leave the homepage, /news-events and the sitemap.
- 6 November 2026 (later): `14_about_notes_and_sample_news` ran through `deploy/smarterasp-db`; the site (commit
  4fecbd1) was uploaded (158 files) and every page in the quick check answered 200.
- 7 November 2026: `15_about_photos_and_core_values` ran through `deploy/smarterasp-db`; the site (commit 971227d)
  went up on the second attempt (FTP 550 on `bin/TheArqamSchools.Web.dll` again; "Re-run failed jobs" uploaded
  all 161 files and every page answered 200).
- 7 November 2026: `16_photo_asad_sakhawat_ali` ran through `deploy/smarterasp-db`; the site went up as commit
  fc9e09b and then cacbb67 (leadership cards show only the role), 162 files each, every page 200.
- 10 November 2026: `17_news_event_photos` ran through `deploy/smarterasp-db`; the site (commit 781b8ef, news and
  event photos) went up on the first attempt and every page answered 200. Still to confirm: one photo upload in the
  admin panel (write permission on `media\public-media` and `App_Data\removed-media`).
- 10 November 2026 (later): site only (commit 9ba2349): event/news detail page with one date, time and place panel,
  optional event times with a Clear button in the admin panel. No database change. Every page answered 200.
- 11 November 2026: `18_news_venue` ran through `deploy/smarterasp-db`; the site (commit 8e2bf44: news date and
  venue, bold/italic text, full-width detail title, "News & Events" admin menu) went up first time, every page 200.
- 13 November 2026: `19_home_content_and_stage_classes` ran through `deploy/smarterasp-db`; the site (commit ee706af:
  Admin > Home Page, photo fields, list items, bold/italic, footer spacing) went up first time, every page 200.
  Still to confirm on the server: one photo upload in a page section (write permission on `media\public-media\pages`).
- 18 November 2026: `20_flyer_campuses` ran through `deploy/smarterasp-db` (campuses from the old "Admission Open" flyer
  that were not on the website: 110 shown, 7 hidden until the owner confirms). No site upload was needed.
- 19 November 2026: Books ordering (parts 1–3). `21_books_ordering` ran through `deploy/smarterasp-db` (earlier scripts
  "already applied"; roles now 10 with "Books Manager"). The site (commit 1b6637d: public `/books`, Admin > Books with
  books/stock, customers, orders, payments, invoices with barcode and PDF, returns, reports with Print/PDF/Excel) went up
  first time; `/`, `/books`, `/about`, `/campuses`, `/admin/login` answered 200 and the menu shows "Books".
  Still to do on the server: write permission on `App_Data\private` for payment receipts.
- 19 November 2026 (later): `22_books_list` ran through `deploy/smarterasp-db`: 78 books from the owner's
  "TAS Books Quantity Form" (sale prices only; purchase price and stock 0 until the office enters them). No site upload.
- 19 November 2026 (later): `23_book_item_details` ran through `deploy/smarterasp-db` (vendor, retail price, discount %,
  minimum stock level). Then the site (commit c6cfb0f: owner's books notes, `fileEncoding="utf-8"` in Web.config so IIS
  reads the views as UTF-8; it had shown "â€“"/"Â·" in the books pages) went up first time. `/`, `/books`, `/about`,
  `/campuses`, `/admin/login` answered 200; no garbled characters in `/` or `/books`. Script 23 must always run before
  this code (the book queries read the new columns).
- 19 November 2026 (later): `24_book_categories` and `25_old_system_stock` ran through `deploy/smarterasp-db`
  (old system "Product Stock" report: 78 items updated, 23 new, stock = Stock Left; the safety check found no unknown
  items; 2 orders had already been handed over, 0 open). The site (commit aa440e5: Category books/stationery, book form
  layout) went up; `/`, `/books`, `/about`, `/campuses`, `/admin/login` answered 200, new admin.css served.
- 20 November 2026: `26_customer_payments` ran through `deploy/smarterasp-db` (customer payments with receipts,
  bank details, BankIslami and Bank Alfalah accounts shown to customers). The site (commit 40456a0: customers send bank
  payments with a receipt, office confirms or rejects, "Checked" shown as "Confirmed", Campus column in the orders list)
  went up first time; `/`, `/books`, `/about`, `/campuses`, `/admin/login` answered 200 and the new site.css is served.
  Receipts are saved under `App_Data\private\book-receipts`: that folder needs write permission on the server.
- 20 November 2026 (later): site only (commit 116f217, no database change): stock report like the old system, admin
  orders list fits the page and whole rows open the order, Books page contact lines (Phone, Mobile/WhatsApp), customer
  buttons, whole order cards clickable. `/`, `/books`, `/about`, `/campuses`, `/admin/login` answered 200.
- 20 November 2026 (later): `27_customer_accounts` ran through `deploy/smarterasp-db` (customer numbers, credit limit
  and days, returns per customer, return requests, messages; archives *_20261120). The site (commit 1269d68: Customer
  Accounts with ledger and reports, customer-wise returns and refunds, Payment Accounts, messages, work-to-do list,
  aging and campus reports, customer dashboard / My payments / Returns on the website) went up straight after it.
  `/`, `/books`, `/about`, `/campuses`, `/admin/login` answered 200; `/books/dashboard` sends a signed-out visitor to `/books`.
- 23 November 2026: `28_payments_and_removed_orders` ran through `deploy/smarterasp-db` (balance payments, removed
  cancelled orders; archive `book_payment_submissions_20261121`). The site (commit 5ecef8b: Make a payment towards the
  balance, statement PDF, Super Admin removes cancelled orders, Messages tab, customer menu and box, picture cards with
  Adjust, homepage finder, head offices on Campuses) went up straight after it. Then commit e2a1ae1: PDF addresses
  without ".pdf" (`/books/statement`, `/admin/books/orders/{no}/invoice-pdf`), because IIS answered 404 for addresses
  ending in .pdf (the admin invoice PDF link had the same problem before). Its first upload stopped on an FTP 550 for
  `bin/roslyn/VBCSCompiler.exe` and left the "being updated" page for a few minutes; re-running the workflow fixed it.
  `/`, `/campuses`, `/books`, `/about`, `/admin/login` answered 200; the PDF addresses send signed-out visitors to sign in.
- 24 November 2026: site only (commit a227a9b, no database change): Lahore head office WhatsApp button on Campuses,
  Facebook-style photo Adjust that matches the website (notes 52; photos adjusted before this should be adjusted again),
  My statement fits phone screens (note 53). `/`, `/campuses`, `/books`, `/about`, `/admin/login` answered 200.
- 27 November 2026: site only (commit 5e5bfbf, no database change): the simple Books flow (owner's notes 54-62): New
  order as the start page, check screen with Pick up / Delivery, payment step that places the order (bank + receipt,
  cash, or pay later, no amount typed), tracking line, Payments / More pages, tab bar on phones; the office types the
  amount on the receipt when confirming and sees "Payments to check" on the Books overview. Errors after a redirect now
  travel in the address (session state is off, so TempData never worked). `/`, `/campuses`, `/books`, `/about`,
  `/admin/login` answered 200; the signed-in Books pages send signed-out visitors to `/books`.
- 30 November 2026: site only (commit 6211446, no database change): customer order form back to classes one after the
  other with quantity boxes; simpler Books admin (tabs Today / Orders / Customers / Books & stock / Reports / More,
  search on every page, Today work lists, Orders quick filters, order page with one next-step button and More menu).
  `/`, `/campuses`, `/books`, `/about`, `/admin/login` answered 200; `/books/order` and `/admin/books` send signed-out
  visitors to sign in.
- 29 December 2026: `29_lahore_office_campuses` ran through `deploy/smarterasp-db` (Lahore office campus list: 80 new
  campuses added, 60 existing ones marked as Lahore Head Office with the list's phones and, where different, addresses;
  `branches.head_office` column; archives `branches_20261229`, `cities_20261229`). The site (commit 8fa0e2f: Head office
  filter and "Its campuses" button on Campuses, Head office field in the admin campus form) went up straight after it.
  The upload stopped twice on an FTP 550 for `bin/roslyn` files (compiler still running on the server); the third run,
  a few minutes later, worked. `/`, `/campuses`, `/campuses?office=lahore` (139 campuses), `/about`, `/books`,
  `/admin/login` answered 200; no sideways scrolling at 390 / 768 / 1024 / 1440 px.
- 29 December 2026 (later): `30_lahore_campus_corrections` ran through `deploy/smarterasp-db` (owner's corrections: list
  serials 12, 32, 45 hidden; Lahore office campuses show only landlines from the list's "Phone Office" column, no mobile
  or WhatsApp; "Al-Qalam Campus"; archive `branches_20261229b`). No site upload needed. `/campuses?office=lahore` shows
  136 campuses, 105 of them without a number; no `tel:03` or WhatsApp links on them.
- 31 December 2026: `31_delete_three_lahore_campuses` ran through `deploy/smarterasp-db` (owner: delete the three
  campuses hidden by 30 — Mughalpura, Warburton, Misali; `deleted_at` set, rows copied to `archive.branches_20261231`).
  No site upload needed.
