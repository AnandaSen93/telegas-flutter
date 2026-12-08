# Full Project Page-wise API Requirements

## 1. Scope and status

This document is based on the 49 Flutter view files under `lib/views` and
their local providers. The app now has a shared API client and a login flow
connected to the backend. Registration is connected as well; most other
screens still use local data or are not connected, so proposed routes remain
subject to backend confirmation.

- **Base URL:** `https://mopeka.wgi-it.com` (override with
  `--dart-define=API_BASE_URL=...` when needed).
- **API version prefix:** `/api/v1`.
- **Authentication:** The backend returns a Bearer access token at login. The
  app currently keeps the authenticated session in memory only.
- Confirm every proposed endpoint, field, authorization rule, and response
  before implementation.

### Screen coverage (49 view files)

- **Initial:** Splash, Onboarding, Choose App, Login, Register, OTP
  Verification, Email Verified.
- **Customer:** Home, Menu, Notifications, Order List, Others, Profile, Role
  Home Placeholder, Services, Order Confirmed.
- **Distributor:** Home, Jobs, Menu, Notifications, Orders, Profile Options,
  Profile.
- **Partner:** Landing; Estate Add Customer, Unit Customers, Earnings, Home,
  Menu, Notifications, Profile Options, Profile, Add Unit, Units; Affiliate
  Customers, Earnings, Home, Menu, Notifications, Profile Options, Profile,
  Referrals.
- **Technician:** History, Home, Jobs, Menu, Notifications, Profile Options,
  Profile.

## 2. Initial and authentication pages

### Splash

- **API name / expected endpoint URL:** None.
- **Request parameters / response parameters:** None.
- **Task description:** Keep splash timing and app startup routing local.
  Fetch authenticated user state only if the agreed session-bootstrap flow requires it.

### Onboarding

- **API name / expected endpoint URL:** None.
- **Request parameters / response parameters:** None.
- **Task description:** Keep onboarding slides and completion state in local
  preferences. Do not request backend data for static intro content.

### Choose App / Role Selection

- **API name / expected endpoint URL:** None.
- **Request parameters / response parameters:** None; the four role choices
  are currently local.
- **Task description:** Keep role selection local unless roles become
  backend-managed.
  Pass the selected role into authentication and route only after success.

### Login and Forgot Password

1. **API name:** Sign in (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/auth/login`.
   - **Request parameters:** JSON `email`, `password`, and `selected_role`
     (Customer, Partner/Affiliate, Distributor, or Technician).
   - **Response parameters:** `access_token`, optional `refresh_token`, and
     authenticated user fields (`id`, `name`, `email`, `role`).
   - **Task description:** Replace demo navigation with server authentication
     and store session credentials securely.
     Route to the selected role only after the backend confirms access.
2. **API name:** Request password reset (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/auth/password/reset-request`.
   - **Request parameters:** JSON `email`.
   - **Response parameters:** `message` confirming the request was accepted;
     do not reveal whether an account exists.
   - **Task description:** Connect the forgot-password dialog to a reset
     request and display a neutral result message.
     Keep account existence private and surface service failures.

### Register

- **API name:** Create account (**Proposed**).
- **Expected endpoint URL:** `POST /api/v1/auth/register`.
- **Request parameters:** JSON `name`, `gender`, `email`, `mobile`, `address`,
  `password`, `confirm_password`, selected `role` (Customer, Partner, or
  Distributor), and `terms_accepted`. The gender dropdown currently does not
  save its selected value; wire that state before submitting it.
- **Response parameters:** `user_id`, `email`, `verification_required`, and
  `message`; the backend must define whether registration also returns a session.
- **Task description:** Submit the fields collected by the registration form
  and start email verification only after the server accepts the account.
  Do not treat local form validation or navigation as successful registration.

### OTP Verification

1. **API name:** Verify OTP (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/auth/otp/verify`.
   - **Request parameters:** JSON `email` and six-digit `code`.
   - **Response parameters:** `verified`, `user_id`, and next-step status;
     include session tokens only if verification completes sign-in.
   - **Task description:** Verify the code on the server instead of comparing
     it with the current hard-coded demo code.
     Continue only when the server confirms the code is valid and unexpired.
2. **API name:** Resend OTP (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/auth/otp/resend`.
   - **Request parameters:** JSON `email`.
   - **Response parameters:** `message` and `expires_at` (ISO-8601 datetime).
   - **Task description:** Replace the local demo resend action with a
     rate-limited backend request.
     Restart the timer only after the server accepts the resend.

### Email Verified

- **API name / expected endpoint URL:** No separate call; this page should
  display the successful result of OTP verification.
- **Request parameters / response parameters:** Use the verification result
  from the OTP API above.
- **Task description:** Show this screen only after the server confirms the
  submitted code.
  Do not use the screen itself as proof that an account was verified.

### Partner Landing

- **API name / expected endpoint URL:** None.
- **Request parameters / response parameters:** None; Referral Affiliate and
  Estate Partner options are local choices.
- **Task description:** Keep partner-type navigation local for the current
  flow.
  Require backend role authorization when loading either partner workspace.

## 3. Customer pages

### Customer Home and Package Browse

- **API name:** Load customer dashboard and catalogue (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/customer/dashboard` and
  `GET /api/v1/customer/catalog?type=products|packages`.
- **Request parameters:** Authenticated customer session; optional `type`
  query for catalogue.
- **Response parameters:** Dashboard summary, purchased-product state,
  catalogue items with `id`, `name`, `description`, `price`, and availability.
- **Task description:** Replace sample dashboard values and package cards with
  account and catalogue data.
  Keep purchase disabled until a purchase and payment flow is defined.

### Customer Services / New Order

1. **API name:** Load customer services and prices (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/customer/services`.
   - **Request parameters:** Authenticated customer session.
   - **Response parameters:** `items[]` with `service_id`, `utility_type`
     (gas, water, or both), title, description, unit price, capacity, and
     customer eligibility.
   - **Task description:** Replace hard-coded utility labels, prices, and
     service details with backend values.
     The server must determine final prices rather than trusting a client total.
2. **API name:** Get delivery availability (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/customer/delivery-slots`.
   - **Request parameters:** Query `service_id` and `date` (ISO-8601 date).
   - **Response parameters:** Available slots with `slot_id`, `start_time`,
     `end_time`, and availability.
   - **Task description:** Load selectable dates/time slots and prevent
     booking unavailable capacity.
     Keep the date/time picker in sync with slots returned for the selected date.
3. **API name:** Create delivery order (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/customer/orders`.
   - **Request parameters:** JSON `service_id` or `utility_type` (gas, water,
     or water + gas), `quantity`, `delivery_date`, `slot_id`, `address`
     (`address`, `city`, `region`), and `delivery_note`.
   - **Response parameters:** `order_id`, `status`, `service`, `quantity`,
     authoritative `total`, scheduled date/slot, and estimated delivery.
   - **Task description:** Submit the selected utility, quantity, address,
     schedule, and delivery note after the customer reviews the order.
     Capture the currently unbound delivery-note field and create the order before showing confirmation.

### Customer Order List and Order Confirmation / Tracking

1. **API name:** List customer orders (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/customer/orders`.
   - **Request parameters:** Optional `status`, `page`, and `page_size` query
     parameters.
   - **Response parameters:** `items` containing `order_id`, service/product,
     status, status message, and estimated delivery; pagination metadata.
   - **Task description:** Replace the hard-coded order list with the signed-in
     customer's orders and server statuses.
     Preserve local status labels and progress indicators as presentation only.
2. **API name:** Get order details and tracking (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/customer/orders/{order_id}` and
     `GET /api/v1/customer/orders/{order_id}/tracking`.
   - **Request parameters:** Path `order_id`; authenticated customer token.
   - **Response parameters:** Order details and tracking events with
     `status`, `message`, and `created_at`; exact schema to be agreed.
   - **Task description:** Load the selected order's latest status and
     delivery progress from the backend.
     Show a clear unavailable/error state if tracking has no data or fails.

### Customer Profile

1. **API name:** Get customer profile (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/customer/profile`.
   - **Request parameters:** Authenticated customer token.
   - **Response parameters:** `name`, `email`, `mobile`, `gender`,
     `date_of_birth`, `address`, `city`, `region`, and profile image URL.
2. **API name:** Update customer profile (**Proposed**).
   - **Expected endpoint URL:** `PATCH /api/v1/customer/profile`.
   - **Request parameters:** JSON changed profile fields: `email`, `mobile`,
     `gender`, `date_of_birth`, `address`, `city`, and `region`.
   - **Response parameters:** Updated profile object and `message`; profile
     image upload requires a separate agreed contract.
- **Task description:** Load profile values from the API and save changed
  details only after server validation.
  Keep profile image upload separate until its accepted format and endpoint are confirmed.

### Customer Menu, Others, and Legal / Support Links

- **Page names:** Customer Menu, Others, Support, Privacy Policy, and Terms
  and Condition.
- **API name / expected endpoint URL:** None for the current menu and
  unconnected links; use a configured web URL for legal content if required.
- **Request parameters / response parameters:** None.
- **Task description:** Keep static tab/menu labels local and route to the
  appropriate app screen or configured legal page.
  Add an API only if menu contents or support content become backend-managed.

### Role Home Placeholder

- **API name / expected endpoint URL:** None.
- **Request parameters / response parameters:** None.
- **Task description:** Keep this fallback page local while the selected role
  has no implemented home screen.
  Route supported roles to their role-specific home instead of fetching placeholder content.

### Customer Notifications

The app's current notification provider uses local fixtures. Proposed contract:

1. **API name:** List notifications.
   - **Expected endpoint URL:** `GET /api/v1/customer/notifications`.
   - **Request parameters:** Optional query `filter` (`all`, `unread`, `read`),
     `page`, and `page_size`.
   - **Response parameters:** `items[]` with `id`, `title`, `message`, `type`,
     `created_at`, and `is_read`; also `unread_count` and pagination metadata.
2. **API name:** Set notification read state.
   - **Expected endpoint URL:** `PATCH /api/v1/customer/notifications/{notification_id}/read`.
   - **Request parameters:** Path `notification_id`; JSON `is_read` boolean.
   - **Response parameters:** `id`, `is_read`, and `unread_count`.
3. **API name:** Mark all notifications read.
   - **Expected endpoint URL:** `POST /api/v1/customer/notifications/read-all`.
   - **Request parameters:** No body.
   - **Response parameters:** `updated_count` and `unread_count`.
- **Task description:** Replace local notifications with paginated server data
  and persist individual or bulk read changes.
  Revert optimistic UI changes and report an error if a mutation fails.

### Customer Settings

1. **API name:** Change customer password (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/customer/password/change`.
   - **Request parameters:** JSON `current_password`, `new_password`
     (minimum 8 characters), and `new_password_confirmation`.
   - **Response parameters:** `success` and `message`.
2. **API name:** Delete customer account (**Proposed**).
   - **Expected endpoint URL:** `DELETE /api/v1/customer/account`.
   - **Request parameters:** Authenticated customer session and the customer's
     explicit confirmation in the app; no body is currently collected.
   - **Response parameters:** `success` and `message`.
- **Task description:** Call password change or deletion only after local
  validation and the required user confirmation.
  Clear the session and navigate to Login only after deletion is confirmed by the API; add reauthentication UI if required by backend policy.

## 4. Distributor pages

### Distributor Home, Orders, and Jobs

1. **API name:** Get distributor dashboard (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/distributor/dashboard`.
   - **Request parameters:** Authenticated distributor token.
   - **Response parameters:** Order/job counts, status totals, and recent work.
2. **API name:** List distributor orders/jobs (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/distributor/orders`.
   - **Request parameters:** Optional `status`, `search`, `page`, and
     `page_size` query parameters.
   - **Response parameters:** `items[]` containing order id, customer summary,
     service summary, status, and schedule; pagination metadata.
3. **API name:** Assign and schedule an order (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/distributor/orders/{order_id}/assignment`.
   - **Request parameters:** Path `order_id`; JSON `technician_id`,
     `scheduled_at` or agreed schedule fields, `instructions`,
     `payment_confirmed`, and `customer_notified`.
   - **Response parameters:** Updated order, assigned technician, schedule,
     status, and notification result.
- **Task description:** Replace sample orders and technician choices with
  distributor-scoped backend records.
  Persist assignment and schedule selections before updating the order status.

### Distributor Profile and Profile Options

- **API name:** Get and update distributor profile (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/distributor/profile` and
  `PATCH /api/v1/distributor/profile`.
- **Request parameters:** Authenticated token; update uses editable profile
  fields (`name`, `email`, `phone`, `gender`, `date_of_birth`, address fields).
- **Response parameters:** Profile fields (`name`, `email`, `mobile`, gender,
  date of birth, and address fields) and an update message.
- **Task description:** Reuse the shared profile contract for distributor
  identity and profile edits.
  Profile options such as logout should clear the local session after any required server revocation.

### Distributor Menu and Notifications

- **Page names:** Distributor Menu and Distributor Notifications.
- **API name / expected endpoint URL:** Menu has no API; notifications use
  `GET /api/v1/distributor/notifications`,
  `PATCH /api/v1/distributor/notifications/{notification_id}/read`, and
  `POST /api/v1/distributor/notifications/read-all`.
- **Request parameters:** Notification query `filter`, `page`, `page_size`;
  mutation path id and `is_read` as specified in Customer Notifications.
- **Response parameters:** Role-scoped notification items, unread count, and
  pagination or mutation result.
- **Task description:** Keep navigation local and fetch notification data for
  the authenticated distributor role.
  Apply the same loading, empty, optimistic update, and error behavior as the customer notification page.

## 5. Estate Partner pages

### Estate Partner Home

- **API name:** Get estate dashboard (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/estate/dashboard`.
- **Request parameters:** Authenticated estate partner token; optional
  `estate_id` if a partner can manage multiple estates.
- **Response parameters:** Estate name/code/region, unit totals, occupancy,
  connected units, active customer counts, and summary earnings.
- **Task description:** Replace hard-coded estate identity and dashboard
  counts with the selected estate's backend summary.
  Derive percentages from server totals or validate them before display.

### Estate Units and Add / Update Estate

1. **API name:** List estate units (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/estate/units`.
   - **Request parameters:** Optional `estate_id`, `search`, `status`, `page`,
     and `page_size`.
   - **Response parameters:** `items[]` with unit id/number, description,
     resident, and status; pagination metadata.
2. **API name:** Create/update estate (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/estate/estates` and
     `PUT /api/v1/estate/estates/{estate_id}`.
   - **Request parameters:** JSON `name`, `code` (optional), `manager_name`,
     `contact_email`, `contact_phone`, `address`, `city`, `region`, `country`,
     and `postal_code`.
   - **Response parameters:** Saved estate id and estate details.
- **Task description:** Populate unit search results from the selected estate
  and submit the estate form to a partner-authorized endpoint.
  Do not treat the current local form validation message as a successful save.

### Estate Unit Customers and Add / Update Customer

1. **API name:** List customers for estate unit (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/estate/units/{unit_id}/customers`.
   - **Request parameters:** Path `unit_id`; optional `search`, `page`, and
     `page_size`.
   - **Response parameters:** Customer id, name, contact, unit assignment,
     status, and pagination metadata.
2. **API name:** Create/update estate customer (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/estate/customers` and
     `PUT /api/v1/estate/customers/{customer_id}`.
   - **Request parameters:** JSON `name`, `email`, `phone`, `alternate_phone`
     (optional), `date_of_birth` (optional), `gender` (optional),
     `estate_id`, `unit_id`, `address_line1`, `address_line2` (optional),
     `city`, `region`, `postal_code`, and `country`.
   - **Response parameters:** Saved customer id, profile fields, unit
     assignment, and status.
- **Task description:** Fetch customer records for the selected estate/unit
  and send form submissions to the estate customer service.
  Enforce estate ownership and unit membership on the backend.

### Estate Partner Earnings

- **API name:** List estate commissions and settlements (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/estate/earnings`.
- **Request parameters:** Optional `type` (`all`, `commission`, `settlement`),
  `search`, `from`, `to`, `page`, and `page_size`.
- **Response parameters:** Earning rows with type, title, unit, reference,
  date, amount, status; summary totals and pagination metadata.
- **Task description:** Replace sample earning rows with the signed-in estate
  partner's server records.
  Keep type filters and search consistent with the server-side result set.

### Estate Profile, Options, Menu, and Notifications

- **Page names:** Estate Partner Profile, Profile Options, Menu, and
  Notifications.
- **API name / expected endpoint URL:** Get and update estate profile
  (**Proposed**): `GET /api/v1/estate/profile` and
  `PATCH /api/v1/estate/profile`. Menu has no API. Notifications use
  `GET /api/v1/estate/notifications`,
  `PATCH /api/v1/estate/notifications/{notification_id}/read`, and
  `POST /api/v1/estate/notifications/read-all`.
- **Request parameters:** Profile updates use editable contact/profile fields;
  notifications use filter/pagination and read-state parameters.
- **Response parameters:** Profile object or notification items, unread count,
  and pagination metadata; profile response fields need backend definition.
- **Task description:** Load and save the current estate partner's profile and
  retrieve notifications for the active account.
  Keep menu navigation local and do not use administrative estate routes from this app.

## 6. Referral / Affiliate pages

### Affiliate Home and Referrals

- **Page names:** Referral Affiliate Home and All Referrals.
- **API name:** Get affiliate dashboard and referral records (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/affiliate/dashboard` and
  `GET /api/v1/affiliate/referrals`.
- **Request parameters:** Authenticated affiliate token.
- **Response parameters:** Referral counts, conversions, balances, referral
  code, and referral records with customer name, reference, status, and amount.
- **Task description:** Replace hard-coded referral counts, balances, code,
  and recent referrals with backend data.
  Use the same referral response for the dashboard preview and All Referrals page.

### Affiliate Customers and Add / Update Customer

1. **API name:** List affiliate customers (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/affiliate/customers`.
   - **Request parameters:** Optional `search`, `status`, `page`, and
     `page_size`.
   - **Response parameters:** Customer id, name, reference, status, contact,
     and pagination metadata.
2. **API name:** Add affiliate customer (**Proposed**).
   - **Expected endpoint URL:** `POST /api/v1/affiliate/customers`.
   - **Request parameters:** JSON `name`, `email`, `phone`, `alternate_phone`
     (optional), `date_of_birth` (optional), `gender` (optional),
     `address_line1`, `address_line2` (optional), `city`, `state`, `pincode`,
     and `country`.
   - **Response parameters:** Created customer id, reference, status, and
     submitted profile fields.
3. **API name:** Update affiliate customer (**Proposed**).
   - **Expected endpoint URL:** `PUT /api/v1/affiliate/customers/{customer_id}`.
   - **Request parameters:** Path `customer_id` and editable customer fields
     supported by the agreed schema.
   - **Response parameters:** Updated customer record and status.
- **Task description:** Load customer lists from the backend and persist add
  and edit actions instead of changing only local provider state.
  Include all collected form fields in the agreed create/update contract and return the server-assigned reference and status.

### Affiliate Earnings and Earning Details

- **API name:** List affiliate commissions and settlements (**Proposed**).
- **Expected endpoint URL:** `GET /api/v1/affiliate/earnings`.
- **Request parameters:** Optional `type` (`all`, `commission`, `settlement`),
  `search`, `from`, `to`, `page`, and `page_size`.
- **Response parameters:** Earning rows with type, title, customer reference,
  reference, date, amount, status; summary totals and pagination metadata.
- **Task description:** Replace local earning fixtures with the affiliate's
  commission and settlement records.
  Open the details sheet with a selected server row; request a detail endpoint if full breakdown is required.

### Affiliate Profile, Options, Menu, and Notifications

- **Page names:** Affiliate Profile, Profile Options, Menu, and Notifications.
- **API name / expected endpoint URL:** Get and update affiliate profile
  (**Proposed**): `GET /api/v1/affiliate/profile` and
  `PATCH /api/v1/affiliate/profile`. Menu has no API. Notifications use
  `GET /api/v1/affiliate/notifications`,
  `PATCH /api/v1/affiliate/notifications/{notification_id}/read`, and
  `POST /api/v1/affiliate/notifications/read-all`.
- **Request parameters:** Profile update uses editable identity/contact fields;
  notifications use filter/pagination and read-state parameters.
- **Response parameters:** Profile fields, or notification items and unread
  count.
- **Task description:** Load and update the affiliate's account details and
  fetch notifications under the affiliate session.
  Keep static navigation local and clear the session through the shared logout flow.

## 7. Technician pages

### Technician Home, Jobs, and History

1. **API name:** Get technician dashboard (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/technician/dashboard`.
   - **Request parameters:** Authenticated technician token.
   - **Response parameters:** Assigned, active, upcoming, and completed
     counts plus the next job summary.
2. **API name:** List technician jobs and history (**Proposed**).
   - **Expected endpoint URL:** `GET /api/v1/technician/jobs`.
   - **Request parameters:** Optional `status` (`assigned`, `accepted`,
     `on_the_way`, `completed`), `search`, `from`, `to`, `page`, and
     `page_size`.
   - **Response parameters:** `items[]` with job id, customer, service,
     status, address, schedule, instructions, and time; pagination metadata.
3. **API name:** Update technician job status (**Proposed**).
   - **Expected endpoint URL:** `PATCH /api/v1/technician/jobs/{job_id}/status`.
   - **Request parameters:** Path `job_id`; JSON `status` with a valid
     transition (`accepted`, `on_the_way`, or `completed`).
   - **Response parameters:** Updated job id, status, and `updated_at`.
- **Task description:** Replace hard-coded job/history records with work
  assigned to the authenticated technician.
  Allow only backend-approved status transitions and refresh dashboard totals after success.

### Technician Profile, Options, Menu, and Notifications

- **Page names:** Technician Profile, Profile Options, Menu, and Notifications.
- **API name / expected endpoint URL:** Get and update technician profile
  (**Proposed**): `GET /api/v1/technician/profile` and
  `PATCH /api/v1/technician/profile`. Menu has no API. Notifications use
  `GET /api/v1/technician/notifications`,
  `PATCH /api/v1/technician/notifications/{notification_id}/read`, and
  `POST /api/v1/technician/notifications/read-all`.
- **Request parameters:** Profile update uses editable profile/contact fields;
  notifications use filter/pagination and read-state parameters.
- **Response parameters:** Profile fields, or notification items, unread
  count, and pagination metadata.
- **Task description:** Load and update the technician's profile, and fetch
  notifications for the active technician session.
  Clear the local session on logout and call a revocation endpoint if one is agreed.

## 8. Cross-cutting development requirements

- Use the shared authenticated API client for base URL, bearer token, JSON
  serialization, timeouts, and consistent error parsing.
- For list pages, support loading, empty, refresh, pagination, and retry states;
  do not silently fall back to seeded data after an API error.
- Validate permissions server-side: customers can only access their own
  records; partners, distributors, and technicians can only access assigned
  organizations, orders, customers, and jobs.
- Agree on consistent success/error envelopes and document response fields
  before implementation.
- The 49 reviewed Flutter views contain no admin pages; this document covers
  the screens present in `lib/views`.
