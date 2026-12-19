# Jhang Elite Club — Membership Website

Private membership club in Jhang, Punjab, Pakistan.
Site: **https://jhangeliteclub.com**

Stack: plain PHP 8.1+ (no framework), PDO + MySQL 8 / MariaDB 10.6+,
Bootstrap 5.3 via CDN, Apache on cPanel shared hosting.
Theme: Deep Navy `#0B1F3A` + Gold `#C9A227`.

## Membership plans

| Plan | Price | Covers |
|------|-------|--------|
| 3 Months | Rs. 1,000 | 3 months |
| 6 Months | Rs. 1,600 | 6 months |
| Yearly | Rs. 2,800 | 12 months |

The 6 Months plan saves **Rs. 400** versus two 3-month plans
(Rs. 1,000 × 2 = Rs. 2,000), i.e. **20% OFF**; the Yearly plan saves
**Rs. 1,200** versus four 3-month plans (Rs. 1,000 × 4 = Rs. 4,000),
i.e. **30% OFF**. Savings are computed from the stored fees
(`fee_3months`, `fee_6months`, `fee_12months` in Settings) wherever
they are shown — they are never hard-coded.

**Physical printed card:** a member who wants the card physically
printed and delivered pays an extra **Rs. 500** one-time
(`physical_card_fee` in Settings). Tick the option on the Register
page; the amount to pay updates to plan fee + Rs. 500.

Membership IDs look like **JEC-0001** (4-digit, zero-padded) and are
issued only when an admin approves a member.

## Welcome email on approval

When an admin approves a member for the first time (the moment the
JEC ID is issued), the member gets a welcome email from the club
business email, if they gave an email address when registering.
The email says welcome, and includes their name, their JEC
membership ID, their plan and how long the membership is valid for.
Members who gave no email address get no email, and nothing breaks.

The email is sent with PHPMailer (`phpmailer/phpmailer`, see
`composer.json`; run `composer install` after uploading if the
`vendor/phpmailer` folder is missing). The SMTP details are set in
**Admin > Settings > Email (SMTP)**: host, port, username, password,
encryption (tls / ssl / none), from email and from name. They ship
empty: enter the club email account details there. The **Send Test
Email** button on the same page sends a test message to the admin
notification email using the typed values, without saving, and
reports honestly whether it worked and how it was sent. When no
SMTP host is set, the site falls back to the server mail transport.

Sending never blocks the approval: if the welcome email cannot be
sent, the approval still completes, the failure is written to the
activity log (`member.greeting_email_failed`) and the admin sees a
note on the member page. A successful send is logged as
`member.greeting_email_sent`.

## cPanel deployment steps

1. **Upload the files**
   - Zip the contents of this `website/` folder and upload it to
     `public_html` in cPanel > File Manager, then extract it.
   - Or upload via FTP/SFTP into `public_html`.
   - The folder structure must stay as-is: `index.php` at the root,
     `includes/`, `admin/`, `assets/`, `uploads/`, `vendor/`.

2. **Create the database**
   - cPanel > MySQL Databases: create a database (e.g.
     `youruser_jhangeliteclub`) and a MySQL user with a strong
     password, then add the user to the database with ALL privileges.

3. **Import the schema**
   - cPanel > phpMyAdmin: select the new database, click **Import**,
     choose `install.sql`, click **Go**.
   - This creates all tables and seed data: settings, one Super Admin,
     3 sample members (JEC-0001 to JEC-0003) and 4 sample vendors.

4. **Edit the configuration**
   - Open `includes/config.php` and set `DB_NAME`, `DB_USER` and
     `DB_PASS` to the database, user and password from step 2.
   - `SITE_URL` is already `https://jhangeliteclub.com`.
   - Do not change anything else unless you know what it does.

5. **Set folder permissions**
   - `uploads/` and its subfolders (`uploads/members`,
     `uploads/vendors`, `uploads/settings`, `uploads/payments`) must
     be writable by the web server (755, or 775 if your host needs
     it). `vendor/phpqrcode/cache/` must also be writable so QR
     codes can be generated.
   - All other files: 644, folders: 755.

6. **Enable SSL**
   - cPanel > SSL/TLS Status: enable AutoSSL / Let's Encrypt for
     `jhangeliteclub.com` (and `www`). The site forces HTTPS via
     `.htaccess`, so SSL must be active or pages will not load.

7. **First login**
   - Go to `https://jhangeliteclub.com/admin/login.php`.
   - Use the admin account created separately for this site.
     Admin credentials are not stored in this repository.
     Then go to **Settings** and fill in the
     club phone, WhatsApp, email, payment QR code and payment
     methods. To send the welcome emails, also fill in the
     SMTP details in **Settings > Email (SMTP)** and use the
     **Send Test Email** button to check them.

## Railway deployment (temporary live site)

The site is also ready to run on Railway from the GitHub
repo `arcsale/jhang-elite-club` (branch `main`). No code changes
are needed: `includes/config.php` reads the database from the
environment (`MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`,
`MYSQLUSER`, `MYSQLPASSWORD`, or `DATABASE_URL`).

1. **Create the Railway project**
   - In Railway, create a new project and add a **MySQL** service.
   - Add a service from the GitHub repo `arcsale/jhang-elite-club`
     (Dockerfile deploy; Railway detects `Dockerfile`).

2. **Link the database variables**
   - In the web service, add the MySQL service as a reference, or
     copy its variables: `MYSQLHOST`, `MYSQLPORT`,
     `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`.
   - No other variables are required. `SITE_URL` is optional; when
     it is not set, the site uses the Railway public domain.

3. **Import the database (once)**
   - From a terminal with the Railway CLI linked to the project:
     `railway run sh scripts/railway-import.sh`
   - This imports `install.sql`: all tables, settings, 3 sample
     members (JEC-0001 to JEC-0003) and 4 sample vendors.
   - If the database already exists from an earlier install, apply
     `migrations/001-sync-2026-12-07.sql` instead (new vendor
     categories, vendor email column and payment methods setting).

4. **Deploy and open the site**
   - Railway builds the Dockerfile and deploys. Open the generated
     domain; the home page, Register, Vendors and Verify pages
     should load.
   - First admin login is at `/admin/login.php`, using the
     admin account created separately for this site. Admin
     credentials are not stored in this repository. Then enter
     the SMTP details in **Settings > Email (SMTP)** and press **Send Test Email** before real welcome
     emails can go out.

5. **Notes**
   - Binary images are stored in the repo as base64 text
     (`assets/img/*.b64`) because the GitHub connector cannot push
     binary files. The Docker image decodes them at build time
     (`scripts/decode-assets.sh`); after a plain clone, run that
     script once by hand.
   - `uploads/` is writable in the container. On Railway the
     filesystem is ephemeral: uploaded member photos and payment
     screenshots are lost on redeploy. For a permanent site, move
     uploads to object storage or the cPanel host.

## Project structure

```
website/
├── index.php, about.php, register.php, vendors.php,
│   verify.php, contact.php, faq.php   Public pages
├── admin/                          Admin panel
│   ├── login.php, dashboard.php, members.php, member_view.php,
│   ├── member_edit.php, payments.php, collect_payment.php,
│   ├── receipt.php, print_card.php, print_bulk.php,
│   ├── vendors.php, vendor_edit.php, vendor_requests.php,
│   ├── settings.php, admins.php, activity_log.php, reports.php
│   └── logout.php
├── includes/
│   ├── config.php                  DB credentials, site constants
│   ├── db.php                      PDO singleton
│   ├── functions.php               Helpers (fees, status, uploads, IDs)
│   ├── mailer.php                  Email sending (PHPMailer / mail())
│   ├── auth.php                    Admin login / lockout / guards
│   ├── csrf.php                    CSRF tokens
│   ├── header.php / footer.php     Public layout
│   └── admin_header.php / admin_footer.php
├── assets/css/style.css            Navy + Gold theme
├── assets/js/main.js               Hero slider (2s), previews, confirms
├── assets/img/                     Crown logo, hero image, placeholder
├── uploads/                        Member photos, payment screenshots
│   └── members|vendors|settings|payments
├── vendor/phpqrcode/               QR code library (QRcode::png)
├── vendor/phpmailer/               PHPMailer (welcome emails; composer install)
├── composer.json                   PHPMailer dependency
├── install.sql                     Full schema + seed data
├── .htaccess                       HTTPS, folder protection
├── README.md                       This file
└── ADMIN_GUIDE.md                  Admin user guide
```

## Key rules for future work

- Fees come from Settings (`fee_3months`, `fee_6months`, `fee_12months`,
  `physical_card_fee`) — never hard-code a price anywhere.
- Membership IDs are issued only inside a DB transaction via
  `issue_membership_id()` in `includes/functions.php`.
- Receipt numbers come from `next_receipt_no()` (RCPT-YYYY-00001,
  counter resets each year).
- All output goes through `e()`; all queries use PDO prepared
  statements; all admin POST forms use `csrf_field()`.
- Member status is computed by `member_status()` — Active includes
  the grace period (`grace_period_days`, default 7) after `paid_until`.
- The welcome email is sent only on a first approval, after the
  transaction commits, and only when the member gave an email
  address. It never blocks the approval; a failure is logged as
  `member.greeting_email_failed` and noted on the member page.

## Not included (future additions)

- Complaints / Refund pages (public form + admin handling).
- Track-by-phone application status page (status is checked by
  Membership ID + CNIC last 4 on the Verify page instead).
