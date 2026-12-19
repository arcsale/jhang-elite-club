-- Jhang Elite Club — seed vendor contact backfill.
--
-- The four sample vendors were first imported without whatsapp and
-- map_url, so their WhatsApp / Directions buttons never rendered.
-- install.sql now seeds those columns, but existing databases need
-- this backfill. It is idempotent: it only touches a seed vendor
-- whose whatsapp is still empty, so any later admin edit is kept.
-- Applied by docker-entrypoint.sh on every container start.
UPDATE vendors
   SET whatsapp = '03001230001',
       map_url = 'https://www.google.com/maps/search/?api=1&query=Shahi%20Dastarkhwan%20Restaurant%2C%20Main%20Bazaar%20Road%2C%20Jhang'
 WHERE name = 'Shahi Dastarkhwan Restaurant'
   AND (whatsapp IS NULL OR whatsapp = '');

UPDATE vendors
   SET whatsapp = '03001230002',
       map_url = 'https://www.google.com/maps/search/?api=1&query=Al-Shifa%20Pharmacy%2C%20Railway%20Road%2C%20Jhang'
 WHERE name = 'Al-Shifa Pharmacy'
   AND (whatsapp IS NULL OR whatsapp = '');

UPDATE vendors
   SET whatsapp = '03001230003',
       map_url = 'https://www.google.com/maps/search/?api=1&query=Powerhouse%20Fitness%20Gym%2C%20Satellite%20Town%2C%20Jhang'
 WHERE name = 'Powerhouse Fitness Gym'
   AND (whatsapp IS NULL OR whatsapp = '');

UPDATE vendors
   SET whatsapp = '03001230004',
       map_url = 'https://www.google.com/maps/search/?api=1&query=Libaas%20Clothing%20House%2C%20Bazaar%20Chowk%2C%20Jhang'
 WHERE name = 'Libaas Clothing House'
   AND (whatsapp IS NULL OR whatsapp = '');
