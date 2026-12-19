-- ============================================================
-- Jhang Elite Club — Migration 001
-- Apply to an EXISTING database created from an earlier
-- install.sql (fresh installs do not need this file).
--
-- What it does:
--   1. Adds the new vendor categories (Doctors, Sports, Legal,
--      Kids, Events & Functions) to the vendors ENUM.
--   2. Adds the vendor email column (used for the greeting email
--      when a vendor is activated).
--   3. Adds the payment_methods setting (structured payment
--      methods shown on the Register page).
--
-- Run in phpMyAdmin (Import) or from the command line:
--   mysql -u <user> -p <database> < migrations/001-sync-2026-12-07.sql
-- ============================================================

ALTER TABLE vendors
    MODIFY category ENUM('Restaurant', 'Gym', 'Clinic', 'Pharmacy', 'Clothing', 'Salon', 'Hotel', 'Doctors', 'Sports', 'Legal', 'Kids', 'Events & Functions', 'Other') NOT NULL DEFAULT 'Other';

ALTER TABLE vendors
    ADD COLUMN email VARCHAR(150) NULL AFTER whatsapp;

INSERT INTO settings (`key`, value) VALUES
    ('payment_methods', '[]')
ON DUPLICATE KEY UPDATE value = VALUES(value);

