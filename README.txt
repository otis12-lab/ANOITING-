PROJECT STRUCTURE
restaurant-site/
  backend/                 (Node.js + Express server)
    server.js              API, working-hours check, saves orders, live updates
    config.js              restaurant name, hours, menu
    .env.example           template for three admin contacts and OTP providers
    package.json
  frontend/
    customer/              customer interface (menu, cart, place order)
    restaurant/            restaurant / receptionist interface (incoming orders)
    shared/                CSS used by both

HOW TO RUN
1. Install Node.js (LTS) from https://nodejs.org
2. Copy `backend/.env.example` to `backend/.env`. Fill in the three admins' email
   addresses and/or WhatsApp numbers. Exactly three admin
   accounts are allowed; each account needs at least one contact method.
3. Configure the SMTP settings for email codes and/or the WhatsApp Cloud API settings
   for WhatsApp codes. WhatsApp requires an active business API number and an approved
   message template named by `WHATSAPP_TEMPLATE_NAME` with one `{{1}}` body parameter.
   Never share or commit `backend/.env`.
4. Open the restaurant-site folder in Visual Studio / VS Code
5. In the terminal:
     cd backend
     npm install
     npm start
6. Customer ordering:  http://localhost:3000
   Receptionist orders: http://localhost:3000/restaurant
7. On the receptionist page, choose email or WhatsApp, request a one-time code at an
   approved admin contact, then verify the code. Codes expire after 10 minutes, are
   limited to five attempts, and successful sessions expire after 12 hours.
   The dashboard shows saved orders, updates live, and lets staff change order status.
8. Customers must verify the email address or WhatsApp number they want to use before
   placing an order. Customer codes expire after 10 minutes, allow five attempts, and
   verification lasts one hour. Customer contacts are not restricted to the admin list;
   admin sign-in remains limited to exactly three configured administrators.

INTERNET / LIVE ORDER DEPLOYMENT
- Deploy this as one always-on Node.js web service; do not host only the static frontend.
- Give customers and admins the same public HTTPS site URL. Customer orders are pushed
  to the admin dashboard through a live server-sent event stream.
- Set `NODE_ENV=production` and configure the three admins plus at least one OTP provider
  in the host's environment settings.
- Configure at least one customer code-delivery channel as well. Customer email uses the
  SMTP settings; customer WhatsApp uses `CUSTOMER_WHATSAPP_TEMPLATE_NAME` and
  `CUSTOMER_WHATSAPP_TEMPLATE_LANGUAGE`, with an approved template containing one `{{1}}`
  body parameter. Per-contact and per-IP limits help prevent code abuse.
- Set `DATABASE_URL` to your Supabase PostgreSQL connection string and keep
  `DATABASE_SSL=true`. On first startup, the app creates its orders table and imports
  any existing `ORDERS_FILE` orders without deleting or replacing the source file.
- If `DATABASE_URL` is blank, the app continues using the existing JSON-file storage.
- For this setup, the Supabase project is `Anoiting Delights Group`
  (`nutwvvtjcirrbwjvdsyg`). Add the connection URI to `backend/.env` locally or to the
  hosting provider's secret environment settings; never commit or share the URI.
- Orders are stored in a separate `restaurant_orders` table with row-level security
  enabled and direct client access revoked. The existing menu and restaurant tables are
  left unchanged.
- Keep this as one server instance. Order events and admin sessions are currently held
  in process memory; multiple instances require shared database and pub/sub services.

FLY.IO DEPLOYMENT
- The project root has a `Dockerfile` and `fly.toml` configured for one always-on Node
  machine in London, with HTTPS and a health check. Fly may charge for a running machine;
  review its current pricing before creating or starting one.
- Install `flyctl`, run `fly auth login`, then from the project root run
  `fly launch --no-deploy` followed by `fly deploy`. The app name in `fly.toml` must be
  globally available; if it is taken, choose a unique name and update the canonical URL,
  Open Graph URL, `robots.txt`, and `sitemap.xml` to match.
- Before deploying, set `DATABASE_URL`, all three administrator contacts, and working
  SMTP and/or WhatsApp provider secrets using Fly's secret settings. The app deliberately
  refuses to start in production without its database and a working verification method
  for each admin. Never commit or paste secrets into chat.
- The default public address is `https://anointing-restaurant-gh.fly.dev`. Search engines
  may take time to index a newly deployed site; submitting its sitemap through a search
  engine's webmaster tools can help, but indexing cannot be guaranteed.

ADMIN SIGN-IN SETUP
- Email codes use the SMTP integration settings in `backend/.env`.
- WhatsApp codes use the Meta WhatsApp Cloud API integration settings in `backend/.env`.
- Each admin may have either or both delivery methods configured.
- The receptionist interface has no shared-password fallback. Sign-in remains disabled
  until exactly three distinct admin accounts and at least one delivery channel are set up.
- No separate verification plugin is required; both delivery integrations are built into
  the website and must be configured with provider credentials before they can send codes.
- Customer email/WhatsApp verification uses the same configured delivery providers but
  does not add customer contacts to the three-admin allowlist.

TESTS
- From `backend`, run `npm test` to test order storage, database migration, and customer
  verification behavior.
