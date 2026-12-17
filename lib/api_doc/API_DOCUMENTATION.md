# Mopeka API Documentation

> Generated from the supplied OpenAPI specification (`3.1.0`).

## 1. API Overview

- **API title:** FastAPI Backend
- **API version:** 1.0.0
- **Description:** A complete, production-ready FastAPI backend with MVC architecture
- **Base URL:** `https://mopeka.wgi-it.com`
- **API version prefix:** `/api/v1`
- **Content type:** `application/json` for JSON request bodies; multipart endpoints are identified individually.
- **Specification format:** OpenAPI 3.1.0

**Base URL note:** The supplied OpenAPI JSON does not define a `servers` entry. The host above is taken from the Swagger documentation URL provided (`https://mopeka.wgi-it.com`) and should be confirmed with the API owner before production use.

> Full Flutter page-wise API implementation requirements are documented in
> [FULL_PROJECT_API_REQUIREMENTS.md](./FULL_PROJECT_API_REQUIREMENTS.md).
> Proposed routes are explicitly marked there and are not present in the supplied OpenAPI specification.

## 2. Authentication

The specification defines an HTTP Bearer security scheme. Endpoints marked as requiring authentication should be called with:

```http
Authorization: Bearer <access_token>
Content-Type: application/json
```

Login is documented without a security requirement. The specification does not describe the exact token response fields or token expiry behavior.

## 3. Common conventions

- Path parameters are inserted into the URL, for example `/api/v1/admin/customers/{customer_id}`.
- Query parameters are appended to the URL, for example `?page=1&page_size=20`.
- `integer` means a whole number; `number` means a numeric value that may contain decimals.
- Fields accepting `null` are nullable. Optional means the field may be omitted; nullable means it may explicitly be sent as `null`.
- FastAPI validation failures are documented as HTTP `422` where shown. The standard validation response schema is `HTTPValidationError`.
- Request examples below are illustrative values generated from the declared request schemas; replace them with real IDs and values.

## 4. Endpoint index

| Method | Endpoint | Summary | Authentication |
|---|---|---|---|
| `GET` | `/api/v1/admin/affiliates` | List Affiliates | Bearer |
| `POST` | `/api/v1/admin/affiliates` | Create Affiliate | Bearer |
| `GET` | `/api/v1/admin/affiliates/{affiliate_id}` | Get Affiliate | Bearer |
| `PUT` | `/api/v1/admin/affiliates/{affiliate_id}` | Update Affiliate | Bearer |
| `DELETE` | `/api/v1/admin/affiliates/{affiliate_id}` | Delete Affiliate | Bearer |
| `POST` | `/api/v1/admin/affiliates/{affiliate_id}/approve` | Approve Affiliate | Bearer |
| `POST` | `/api/v1/admin/affiliates/{affiliate_id}/reject` | Reject Affiliate | Bearer |
| `POST` | `/api/v1/admin/affiliates/{affiliate_id}/notes` | Create Affiliate Note | Bearer |
| `POST` | `/api/v1/admin/login` | Admin Login | Not specified |
| `POST` | `/api/v1/admin/forgot-password` | Admin Forgot Password | Not specified |
| `POST` | `/api/v1/admin/logout` | Admin Logout | Not specified |
| `GET` | `/api/v1/admin/profile` | Admin Me | Bearer |
| `POST` | `/api/v1/admin/profile` | Admin Update Profile | Bearer |
| `PUT` | `/api/v1/admin/profile` | Admin Update Profile | Bearer |
| `GET` | `/api/v1/admin/me` | Admin Me | Bearer |
| `POST` | `/api/v1/admin/change-password` | Admin Change Password | Bearer |
| `GET` | `/api/v1/admin/currencies` | List Currencies | Bearer |
| `POST` | `/api/v1/admin/currencies` | Create Currency | Bearer |
| `GET` | `/api/v1/admin/currencies/active` | List Active Currencies | Bearer |
| `GET` | `/api/v1/admin/currencies/{currency_id}` | Get Currency | Bearer |
| `PUT` | `/api/v1/admin/currencies/{currency_id}` | Update Currency | Bearer |
| `DELETE` | `/api/v1/admin/currencies/{currency_id}` | Delete Currency | Bearer |
| `PATCH` | `/api/v1/admin/currencies/{currency_id}/status` | Update Currency Status | Bearer |
| `GET` | `/api/v1/admin/customers` | List Customers | Bearer |
| `POST` | `/api/v1/admin/customers` | Create Customer | Bearer |
| `GET` | `/api/v1/admin/customers/{customer_id}` | Get Customer | Bearer |
| `PUT` | `/api/v1/admin/customers/{customer_id}` | Update Customer | Bearer |
| `DELETE` | `/api/v1/admin/customers/{customer_id}` | Delete Customer | Bearer |
| `POST` | `/api/v1/admin/customers/{customer_id}/notes` | Add Customer Note | Bearer |
| `POST` | `/api/v1/admin/service-areas` | Create Service Area | Bearer |
| `GET` | `/api/v1/admin/service-areas/{service_area_id}` | Get Service Area | Bearer |
| `PUT` | `/api/v1/admin/service-areas/{service_area_id}` | Update Service Area | Bearer |
| `DELETE` | `/api/v1/admin/service-areas/{service_area_id}` | Delete Service Area | Bearer |
| `GET` | `/api/v1/admin/service-areas/distributor/{distributor_id}` | List Service Areas For Distributor | Bearer |
| `POST` | `/api/v1/admin/service-pincodes` | Create Service Pincode | Bearer |
| `GET` | `/api/v1/admin/service-pincodes/lookup` | Lookup Service Pincodes | Bearer |
| `GET` | `/api/v1/admin/service-pincodes/{service_pincode_id}` | Get Service Pincode | Bearer |
| `PUT` | `/api/v1/admin/service-pincodes/{service_pincode_id}` | Update Service Pincode | Bearer |
| `DELETE` | `/api/v1/admin/service-pincodes/{service_pincode_id}` | Delete Service Pincode | Bearer |
| `GET` | `/api/v1/admin/service-pincodes/distributor/{distributor_id}` | List Service Pincodes For Distributor | Bearer |
| `GET` | `/api/v1/admin/distributors` | List Distributors | Bearer |
| `POST` | `/api/v1/admin/distributors` | Create Distributor | Bearer |
| `GET` | `/api/v1/admin/distributors/{distributor_id}` | Get Distributor | Bearer |
| `PUT` | `/api/v1/admin/distributors/{distributor_id}` | Update Distributor | Bearer |
| `DELETE` | `/api/v1/admin/distributors/{distributor_id}` | Delete Distributor | Bearer |
| `GET` | `/api/v1/admin/distributors/{distributor_id}/technicians` | List Distributor Technicians | Bearer |
| `GET` | `/api/v1/admin/products` | List Products | Bearer |
| `POST` | `/api/v1/admin/products` | Create Product | Bearer |
| `GET` | `/api/v1/admin/products/active` | List Active Products | Bearer |
| `GET` | `/api/v1/admin/products/{product_id}` | Get Product | Bearer |
| `PUT` | `/api/v1/admin/products/{product_id}` | Update Product | Bearer |
| `DELETE` | `/api/v1/admin/products/{product_id}` | Delete Product | Bearer |
| `PATCH` | `/api/v1/admin/products/{product_id}/status` | Toggle Product Status | Bearer |
| `POST` | `/api/v1/admin/products/upload-image` | Upload Product Image | Bearer |
| `GET` | `/api/v1/admin/services` | List Services | Bearer |
| `POST` | `/api/v1/admin/services` | Create Service | Bearer |
| `GET` | `/api/v1/admin/services/active` | List Active Services | Bearer |
| `GET` | `/api/v1/admin/services/{service_id}` | Get Service | Bearer |
| `PUT` | `/api/v1/admin/services/{service_id}` | Update Service | Bearer |
| `DELETE` | `/api/v1/admin/services/{service_id}` | Delete Service | Bearer |
| `PATCH` | `/api/v1/admin/services/{service_id}/status` | Update Service Status | Bearer |
| `GET` | `/api/v1/admin/packages` | List Subscription Packages | Bearer |
| `POST` | `/api/v1/admin/packages` | Create Subscription Package | Bearer |
| `GET` | `/api/v1/admin/packages/{package_id}` | Get Subscription Package | Bearer |
| `PUT` | `/api/v1/admin/packages/{package_id}` | Update Subscription Package | Bearer |
| `DELETE` | `/api/v1/admin/packages/{package_id}` | Delete Subscription Package | Bearer |
| `PATCH` | `/api/v1/admin/packages/{package_id}/status` | Update Subscription Package Status | Bearer |
| `GET` | `/api/v1/admin/settings/` | Get System Settings | Bearer |
| `GET` | `/api/v1/admin/settings` | Get System Settings | Bearer |
| `GET` | `/api/v1/admin/settings/company` | Get Company Settings | Bearer |
| `POST` | `/api/v1/admin/settings/company` | Update Company Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/company` | Update Company Settings | Bearer |
| `GET` | `/api/v1/admin/settings/application` | Get Application Settings | Bearer |
| `POST` | `/api/v1/admin/settings/application` | Update Application Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/application` | Update Application Settings | Bearer |
| `GET` | `/api/v1/admin/settings/payment` | Get Payment Settings | Bearer |
| `POST` | `/api/v1/admin/settings/payment` | Update Payment Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/payment` | Update Payment Settings | Bearer |
| `GET` | `/api/v1/admin/settings/integrations` | Get Integrations Settings | Bearer |
| `POST` | `/api/v1/admin/settings/integrations` | Update Integrations Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/integrations` | Update Integrations Settings | Bearer |
| `GET` | `/api/v1/admin/settings/security` | Get Security Settings | Bearer |
| `POST` | `/api/v1/admin/settings/security` | Update Security Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/security` | Update Security Settings | Bearer |
| `GET` | `/api/v1/admin/settings/permissions` | Get Permission Settings | Bearer |
| `POST` | `/api/v1/admin/settings/permissions/{user_type}` | Update Permission Settings | Bearer |
| `PUT` | `/api/v1/admin/settings/permissions/{user_type}` | Update Permission Settings | Bearer |
| `GET` | `/api/v1/admin/technicians` | List Technicians | Bearer |
| `POST` | `/api/v1/admin/technicians` | Create Technician | Bearer |
| `GET` | `/api/v1/admin/technicians/{technician_id}` | Get Technician | Bearer |
| `PUT` | `/api/v1/admin/technicians/{technician_id}` | Update Technician | Bearer |
| `DELETE` | `/api/v1/admin/technicians/{technician_id}` | Delete Technician | Bearer |
| `GET` | `/api/v1/app/roles` | Get Roles | Not specified |
| `GET` | `/api/v1/app/affiliate/profile` | Get Affiliate Profile | Bearer |
| `GET` | `/api/v1/app/affiliate/referrals` | Get Affiliate Referrals | Bearer |
| `POST` | `/api/v1/app/affiliate/customers` | Add Customer Lead | Bearer |
| `POST` | `/api/v1/app/auth/send-otp` | Send Otp | Not specified |
| `POST` | `/api/v1/app/auth/verify-otp` | Verify Otp | Not specified |
| `POST` | `/api/v1/app/auth/customer/verify-email` | Verify Customer Email | Not specified |
| `POST` | `/api/v1/app/auth/customer/login` | Login Customer | Not specified |
| `GET` | `/api/v1/app/auth/affiliate/partner-types` | Get Affiliate Partner Types | Not specified |
| `POST` | `/api/v1/app/auth/affiliate/register` | Register Affiliate | Not specified |
| `POST` | `/api/v1/app/auth/affiliate/verify-email` | Verify Affiliate Email | Not specified |
| `POST` | `/api/v1/app/auth/affiliate/resend-verification` | Resend Affiliate Verification | Not specified |
| `POST` | `/api/v1/app/auth/affiliate/login` | Login Affiliate | Not specified |
| `POST` | `/api/v1/app/auth/login` | Login Unified | Not specified |
| `GET` | `/api/v1/app/auth/me` | Get Current User Profile | Bearer |
| `POST` | `/api/v1/app/auth/register` | Register User | Not specified |
| `GET` | `/api/v1/app/distributors` | List Distributors | Bearer |
| `GET` | `/api/v1/app/distributors/{distributor_id}` | Get Distributor | Bearer |
| `GET` | `/api/v1/app/distributors/nearby` | Get Nearby Distributors | Bearer |
| `GET` | `/api/v1/app/profile` | Get My Profile | Bearer |
| `GET` | `/api/v1/admin/estates/customer-import/sample` | Download Sample Template | Bearer |
| `GET` | `/api/v1/admin/estates/customer-imports/{import_id}` | Get Customer Import Details | Bearer |
| `GET` | `/api/v1/admin/estates` | List Estates | Bearer |
| `POST` | `/api/v1/admin/estates` | Create Estate | Bearer |
| `GET` | `/api/v1/admin/estates/{estate_id}` | Get Estate | Bearer |
| `PUT` | `/api/v1/admin/estates/{estate_id}` | Update Estate | Bearer |
| `DELETE` | `/api/v1/admin/estates/{estate_id}` | Delete Estate | Bearer |
| `GET` | `/api/v1/admin/estates/{estate_id}/import-sample` | Download Estate Sample Template | Bearer |
| `POST` | `/api/v1/admin/estates/{estate_id}/import-customers` | Import Estate Customers | Bearer |
| `GET` | `/api/v1/admin/estates/{estate_id}/customer-imports` | List Estate Customer Imports | Bearer |
| `GET` | `/api/v1/admin/estates/{estate_id}/customers` | List Estate Customers | Bearer |
| `GET` | `/health` | Health Check | Not specified |
| `GET` | `/` | Root | Not specified |

## 5. Detailed API reference

### Admin Affiliate Management

#### GET `/api/v1/admin/affiliates`

**Purpose:** List Affiliates

List affiliates with pagination, status filter, partner type filter, and search

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates`
- **Authentication:** Bearer token required
- **Operation ID:** `list_affiliates_api_v1_admin_affiliates_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by name, email, phone, code, or company |
| `status` | `query` | `AffiliateStatus | null` | No | Filter by affiliate status |
| `partner_type` | `query` | `PartnerType | null` | No | Filter by partner type |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/affiliates`

**Purpose:** Create Affiliate

Create a new affiliate partner directly from the admin panel

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates`
- **Authentication:** Bearer token required
- **Operation ID:** `create_affiliate_api_v1_admin_affiliates_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AdminAffiliateCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Primary contact name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Account email; format: `email` |
| `phone` | `string` | Yes | Account phone; minLength: `3`, maxLength: `50` |
| `partner_type` | `PartnerType` | No | Partner type category; default: `MARKETING_AFFILIATE` |
| `company_name` | `string | null` | No | — |
| `business_registration_no` | `string | null` | No | — |
| `affiliate_code` | `string | null` | No | Custom referral code or auto-generated if omitted |
| `default_commission_rate` | `number | null` | No | Default commission percentage or amount; default: `0.0` |
| `status` | `AffiliateStatus | null` | No | Affiliate status; default: `PENDING_APPROVAL` |
| `password` | `string | null` | No | default: `Telegas@2026` |
| `address_line1` | `string` | No | minLength: `2`, maxLength: `255`, default: `Main Office` |
| `address_line2` | `string | null` | No | — |
| `city` | `string` | Yes | minLength: `2`, maxLength: `100` |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string` | No | minLength: `2`, maxLength: `20`, default: `00233` |
| `country` | `string` | No | maxLength: `100`, default: `Ghana` |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "partner_type": "DEVELOPER",
  "company_name": "example_company_name",
  "business_registration_no": "example_business_registration_no",
  "affiliate_code": "example_affiliate_code",
  "default_commission_rate": 0.0,
  "status": "PENDING_APPROVAL",
  "password": "example_password",
  "address_line1": "Main Office",
  "address_line2": "example_address_line2",
  "city": "example_city",
  "state_region": "example_state_region",
  "postal_code": "00233",
  "country": "Ghana"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/affiliates/{affiliate_id}`

**Purpose:** Get Affiliate

Get detailed affiliate profile, contact addresses, referral stats, and approval info

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_affiliate_api_v1_admin_affiliates__affiliate_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/affiliates/{affiliate_id}`

**Purpose:** Update Affiliate

Update affiliate settings, company profile, commission rate, or user status

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_affiliate_api_v1_admin_affiliates__affiliate_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `AdminAffiliateUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `partner_type` | `PartnerType | null` | No | — |
| `company_name` | `string | null` | No | — |
| `business_registration_no` | `string | null` | No | — |
| `affiliate_code` | `string | null` | No | — |
| `default_commission_rate` | `number | null` | No | — |
| `status` | `AffiliateStatus | null` | No | — |
| `address_line1` | `string | null` | No | — |
| `address_line2` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "password": "example_password",
  "partner_type": "DEVELOPER",
  "company_name": "example_company_name",
  "business_registration_no": "example_business_registration_no",
  "affiliate_code": "example_affiliate_code",
  "default_commission_rate": 0.0,
  "status": "PENDING_APPROVAL",
  "address_line1": "example_address_line1",
  "address_line2": "example_address_line2",
  "city": "example_city",
  "state_region": "example_state_region",
  "postal_code": "example_postal_code",
  "country": "example_country"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/affiliates/{affiliate_id}`

**Purpose:** Delete Affiliate

Soft-delete / suspend an affiliate partner account

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_affiliate_api_v1_admin_affiliates__affiliate_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/affiliates/{affiliate_id}/approve`

**Purpose:** Approve Affiliate

Approve a pending affiliate partner and grant system access

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}/approve`
- **Authentication:** Bearer token required
- **Operation ID:** `approve_affiliate_api_v1_admin_affiliates__affiliate_id__approve_post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/affiliates/{affiliate_id}/reject`

**Purpose:** Reject Affiliate

Reject a pending affiliate partner with reason

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}/reject`
- **Authentication:** Bearer token required
- **Operation ID:** `reject_affiliate_api_v1_admin_affiliates__affiliate_id__reject_post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `AffiliateRejectRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `rejection_reason` | `string` | Yes | Reason for affiliate rejection; minLength: `3`, maxLength: `500` |


**Example request:**

```json
{
  "rejection_reason": "example_rejection_reason"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/affiliates/{affiliate_id}/notes`

**Purpose:** Create Affiliate Note

Record an administrative note for an affiliate partner

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/affiliates/{affiliate_id}/notes`
- **Authentication:** Bearer token required
- **Operation ID:** `create_affiliate_note_api_v1_admin_affiliates__affiliate_id__notes_post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `affiliate_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `AdminAffiliateNoteRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `text` | `string` | Yes | Note text content; minLength: `1`, maxLength: `2000` |


**Example request:**

```json
{
  "text": "example_text"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Auth

#### POST `/api/v1/admin/login`

**Purpose:** Admin Login

Admin user login endpoint with username/password

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/login`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `admin_login_api_v1_admin_login_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AdminLoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `username` | `string | null` | No | Admin username, email, or phone (e.g. 'admin') |
| `email` | `string | null` | No | Admin email |
| `identifier` | `string | null` | No | Admin identifier |
| `password` | `string` | Yes | Admin password; minLength: `1` |


**Example request:**

```json
{
  "username": "example_username",
  "email": "example_email",
  "identifier": "example_identifier",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/forgot-password`

**Purpose:** Admin Forgot Password

Generate new administrator password and email it to the administrator

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/forgot-password`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `admin_forgot_password_api_v1_admin_forgot_password_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AdminForgotPasswordRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Administrator email address; format: `email` |


**Example request:**

```json
{
  "email": "user@example.com"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/logout`

**Purpose:** Admin Logout

Admin logout endpoint

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/logout`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `admin_logout_api_v1_admin_logout_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/profile`

**Purpose:** Admin Me

Get authenticated admin profile

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/profile`
- **Authentication:** Bearer token required
- **Operation ID:** `admin_me_api_v1_admin_profile_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/profile`

**Purpose:** Admin Update Profile

Update administrator profile (name, email, phone) and profile photo (avatar)
Accepts multipart/form-data or application/json

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/profile`
- **Authentication:** Bearer token required
- **Operation ID:** `admin_update_profile_api_v1_admin_profile_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/profile`

**Purpose:** Admin Update Profile

Update administrator profile (name, email, phone) and profile photo (avatar)
Accepts multipart/form-data or application/json

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/profile`
- **Authentication:** Bearer token required
- **Operation ID:** `admin_update_profile_api_v1_admin_profile_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/me`

**Purpose:** Admin Me

Get authenticated admin profile

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/me`
- **Authentication:** Bearer token required
- **Operation ID:** `admin_me_api_v1_admin_me_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/change-password`

**Purpose:** Admin Change Password

Change password for authenticated admin user

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/change-password`
- **Authentication:** Bearer token required
- **Operation ID:** `admin_change_password_api_v1_admin_change_password_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AdminChangePasswordRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `current_password` | `string` | Yes | Current admin password; minLength: `1` |
| `new_password` | `string` | Yes | New admin password; minLength: `8`, maxLength: `128` |


**Example request:**

```json
{
  "current_password": "example_current_password",
  "new_password": "example_new_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Currency Master

#### GET `/api/v1/admin/currencies`

**Purpose:** List Currencies

List currencies with search, filtering, and pagination (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies`
- **Authentication:** Bearer token required
- **Operation ID:** `list_currencies_api_v1_admin_currencies_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by code, name, or symbol |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/currencies`

**Purpose:** Create Currency

Create a new currency (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies`
- **Authentication:** Bearer token required
- **Operation ID:** `create_currency_api_v1_admin_currencies_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `CurrencyCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string` | Yes | ISO currency code (e.g. GHS, USD); minLength: `2`, maxLength: `10` |
| `name` | `string` | Yes | Currency name; minLength: `2`, maxLength: `100` |
| `symbol` | `string` | Yes | Display symbol (e.g. GH₵, $); minLength: `1`, maxLength: `20` |
| `decimal_places` | `integer` | No | Decimal places for display; minimum: `0.0`, maximum: `4.0`, default: `2` |
| `is_default` | `boolean` | No | Whether this is the default platform currency; default: `False` |
| `is_active` | `boolean` | No | Whether this currency is active; default: `True` |
| `sort_order` | `integer` | No | Display sort order; default: `0` |


**Example request:**

```json
{
  "code": "example_code",
  "name": "example_name",
  "symbol": "example_symbol",
  "decimal_places": 2,
  "is_default": false,
  "is_active": true,
  "sort_order": 0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/currencies/active`

**Purpose:** List Active Currencies

List all active currencies for dropdown selectors (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies/active`
- **Authentication:** Bearer token required
- **Operation ID:** `list_active_currencies_api_v1_admin_currencies_active_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/currencies/{currency_id}`

**Purpose:** Get Currency

Get a single currency by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies/{currency_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_currency_api_v1_admin_currencies__currency_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `currency_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/currencies/{currency_id}`

**Purpose:** Update Currency

Update an existing currency (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies/{currency_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_currency_api_v1_admin_currencies__currency_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `currency_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `CurrencyUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `symbol` | `string | null` | No | — |
| `decimal_places` | `integer | null` | No | — |
| `is_default` | `boolean | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |


**Example request:**

```json
{
  "code": "example_code",
  "name": "example_name",
  "symbol": "example_symbol",
  "decimal_places": 0.0,
  "is_default": true,
  "is_active": true,
  "sort_order": 1
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/currencies/{currency_id}`

**Purpose:** Delete Currency

Soft delete a currency (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies/{currency_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_currency_api_v1_admin_currencies__currency_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `currency_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PATCH `/api/v1/admin/currencies/{currency_id}/status`

**Purpose:** Update Currency Status

Toggle active status of a currency (Admin only)

- **HTTP method:** `PATCH`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/currencies/{currency_id}/status`
- **Authentication:** Bearer token required
- **Operation ID:** `update_currency_status_api_v1_admin_currencies__currency_id__status_patch`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `currency_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `CurrencyStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


**Example request:**

```json
{
  "is_active": true
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Customer Management

#### GET `/api/v1/admin/customers`

**Purpose:** List Customers

List customers with pagination, search, status, referral attribution, and estate filters

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers`
- **Authentication:** Bearer token required
- **Operation ID:** `list_customers_api_v1_admin_customers_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by name, email, phone, or customer ID |
| `status` | `query` | `string | null` | No | Filter by customer account status |
| `affiliate_id` | `query` | `integer | null` | No | Filter by attributed affiliate ID |
| `estate_id` | `query` | `integer | null` | No | Filter by linked estate ID |
| `sort_by` | `query` | `string | null` | No | Sort field: name, email, created_at, status |
| `sort_dir` | `query` | `string | null` | No | Sort direction: asc or desc; default: `desc` |

**Example query string:**

```text
page=1&page_size=20&sort_dir=desc
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/customers`

**Purpose:** Create Customer

Create a new customer directly from the admin panel

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers`
- **Authentication:** Bearer token required
- **Operation ID:** `create_customer_api_v1_admin_customers_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AdminCustomerCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Customer full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Customer email address; format: `email` |
| `phone` | `string` | Yes | Customer phone number; minLength: `3`, maxLength: `50` |
| `alternate_phone` | `string | null` | No | Alternate phone number |
| `date_of_birth` | `string (date) | null` | No | Date of birth (YYYY-MM-DD) |
| `gender` | `string | null` | No | Gender |
| `password` | `string | null` | No | Initial customer password; default: `Telegas@2026` |
| `status` | `UserStatus | null` | No | Customer account status; default: `ACTIVE` |
| `address_type` | `AddressType | null` | No | Customer / address type; default: `RESIDENTIAL` |
| `address_line1` | `string` | Yes | Street address; minLength: `2`, maxLength: `255` |
| `address_line2` | `string | null` | No | — |
| `landmark` | `string | null` | No | — |
| `city` | `string` | Yes | minLength: `2`, maxLength: `100` |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string` | Yes | minLength: `2`, maxLength: `20` |
| `country` | `string` | No | maxLength: `100`, default: `Ghana` |
| `referral_code` | `string | null` | No | Optional affiliate referral code |
| `estate_id` | `integer | null` | No | Linked estate ID |
| `unit_number` | `string | null` | No | Apartment or unit number |
| `block_name` | `string | null` | No | Block or tower name |
| `floor` | `string | null` | No | Floor level |
| `meter_number` | `string | null` | No | Meter serial number |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "alternate_phone": "example_alternate_phone",
  "date_of_birth": "2026-12-02",
  "gender": "example_gender",
  "password": "example_password",
  "status": "PENDING_VERIFICATION",
  "address_type": "BILLING",
  "address_line1": "example_address_line1",
  "address_line2": "example_address_line2",
  "landmark": "example_landmark",
  "city": "example_city",
  "state_region": "example_state_region",
  "postal_code": "example_postal_code",
  "country": "Ghana",
  "referral_code": "example_referral_code",
  "estate_id": 1,
  "unit_number": "example_unit_number",
  "block_name": "example_block_name",
  "floor": "example_floor",
  "meter_number": "example_meter_number"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/customers/{customer_id}`

**Purpose:** Get Customer

Get detailed customer profile, addresses, and referral attribution

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers/{customer_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_customer_api_v1_admin_customers__customer_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `customer_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/customers/{customer_id}`

**Purpose:** Update Customer

Update customer details, status, or addresses

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers/{customer_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_customer_api_v1_admin_customers__customer_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `customer_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `AdminCustomerUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `alternate_phone` | `string | null` | No | — |
| `date_of_birth` | `string (date) | null` | No | — |
| `gender` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `status` | `UserStatus | null` | No | — |
| `address_type` | `AddressType | null` | No | — |
| `address_line1` | `string | null` | No | — |
| `address_line2` | `string | null` | No | — |
| `landmark` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `estate_id` | `integer | null` | No | — |
| `unit_number` | `string | null` | No | — |
| `block_name` | `string | null` | No | — |
| `floor` | `string | null` | No | — |
| `meter_number` | `string | null` | No | — |
| `referral_code` | `string | null` | No | Updated affiliate referral code, or empty string to clear |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "alternate_phone": "example_alternate_phone",
  "date_of_birth": "2026-12-02",
  "gender": "example_gender",
  "password": "example_password",
  "status": "PENDING_VERIFICATION",
  "address_type": "BILLING",
  "address_line1": "example_address_line1",
  "address_line2": "example_address_line2",
  "landmark": "example_landmark",
  "city": "example_city",
  "state_region": "example_state_region",
  "postal_code": "example_postal_code",
  "country": "example_country",
  "estate_id": 1,
  "unit_number": "example_unit_number",
  "block_name": "example_block_name",
  "floor": "example_floor",
  "meter_number": "example_meter_number",
  "referral_code": "example_referral_code"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/customers/{customer_id}`

**Purpose:** Delete Customer

Soft-delete / deactivate a customer account

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers/{customer_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_customer_api_v1_admin_customers__customer_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `customer_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/customers/{customer_id}/notes`

**Purpose:** Add Customer Note

Add an administrative note to a customer

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/customers/{customer_id}/notes`
- **Authentication:** Bearer token required
- **Operation ID:** `add_customer_note_api_v1_admin_customers__customer_id__notes_post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `customer_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `AdminCustomerNoteRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `text` | `string` | Yes | Note text content; minLength: `1`, maxLength: `2000` |


**Example request:**

```json
{
  "text": "example_text"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Distributor Service Areas

#### POST `/api/v1/admin/service-areas`

**Purpose:** Create Service Area

Create a new distributor service area (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-areas`
- **Authentication:** Bearer token required
- **Operation ID:** `create_service_area_api_v1_admin_service_areas_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `DistributorServiceAreaCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer` | Yes | ID of the distributor |
| `zone_name` | `string` | Yes | Service zone name; minLength: `1`, maxLength: `100` |
| `polygon_geojson` | `string | null` | No | GeoJSON string for polygon boundary |
| `is_active` | `integer` | Yes | Active status (0 or 1); minimum: `0.0`, maximum: `1.0` |


**Example request:**

```json
{
  "distributor_id": 1,
  "zone_name": "example_zone_name",
  "polygon_geojson": "example_polygon_geojson",
  "is_active": 0.0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/service-areas/{service_area_id}`

**Purpose:** Get Service Area

Get a single distributor service area by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-areas/{service_area_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_service_area_api_v1_admin_service_areas__service_area_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_area_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/service-areas/{service_area_id}`

**Purpose:** Update Service Area

Update an existing distributor service area (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-areas/{service_area_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_service_area_api_v1_admin_service_areas__service_area_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_area_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `DistributorServiceAreaUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer | null` | No | ID of the distributor |
| `zone_name` | `string | null` | No | Service zone name |
| `polygon_geojson` | `string | null` | No | GeoJSON string for polygon boundary |
| `is_active` | `integer | null` | No | Active status (0 or 1) |


**Example request:**

```json
{
  "distributor_id": 1,
  "zone_name": "example_zone_name",
  "polygon_geojson": "example_polygon_geojson",
  "is_active": 0.0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/service-areas/{service_area_id}`

**Purpose:** Delete Service Area

Delete a distributor service area (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-areas/{service_area_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_service_area_api_v1_admin_service_areas__service_area_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_area_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/service-areas/distributor/{distributor_id}`

**Purpose:** List Service Areas For Distributor

List all service areas for a specific distributor (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-areas/distributor/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `list_service_areas_for_distributor_api_v1_admin_service_areas_distributor__distributor_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Distributor Service Pincodes

#### POST `/api/v1/admin/service-pincodes`

**Purpose:** Create Service Pincode

Create a new distributor service pincode (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes`
- **Authentication:** Bearer token required
- **Operation ID:** `create_service_pincode_api_v1_admin_service_pincodes_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `DistributorServicePincodeCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer` | Yes | ID of the distributor |
| `pincode` | `string` | Yes | Postal code / area code; minLength: `1`, maxLength: `20` |
| `area_name` | `string` | Yes | Area name; minLength: `1`, maxLength: `100` |
| `city` | `string` | Yes | City name; minLength: `1`, maxLength: `100` |
| `is_active` | `integer` | Yes | Active status (0 or 1); minimum: `0.0`, maximum: `1.0` |


**Example request:**

```json
{
  "distributor_id": 1,
  "pincode": "example_pincode",
  "area_name": "example_area_name",
  "city": "example_city",
  "is_active": 0.0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/service-pincodes/lookup`

**Purpose:** Lookup Service Pincodes

Get distinct list of existing service pincodes with area and city (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes/lookup`
- **Authentication:** Bearer token required
- **Operation ID:** `lookup_service_pincodes_api_v1_admin_service_pincodes_lookup_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/service-pincodes/{service_pincode_id}`

**Purpose:** Get Service Pincode

Get a single distributor service pincode by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes/{service_pincode_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_service_pincode_api_v1_admin_service_pincodes__service_pincode_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_pincode_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/service-pincodes/{service_pincode_id}`

**Purpose:** Update Service Pincode

Update an existing distributor service pincode (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes/{service_pincode_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_service_pincode_api_v1_admin_service_pincodes__service_pincode_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_pincode_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `DistributorServicePincodeUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer | null` | No | ID of the distributor |
| `pincode` | `string | null` | No | Postal code / area code |
| `area_name` | `string | null` | No | Area name |
| `city` | `string | null` | No | City name |
| `is_active` | `integer | null` | No | Active status (0 or 1) |


**Example request:**

```json
{
  "distributor_id": 1,
  "pincode": "example_pincode",
  "area_name": "example_area_name",
  "city": "example_city",
  "is_active": 0.0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/service-pincodes/{service_pincode_id}`

**Purpose:** Delete Service Pincode

Delete a distributor service pincode (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes/{service_pincode_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_service_pincode_api_v1_admin_service_pincodes__service_pincode_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_pincode_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/service-pincodes/distributor/{distributor_id}`

**Purpose:** List Service Pincodes For Distributor

List all service pincodes for a specific distributor (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/service-pincodes/distributor/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `list_service_pincodes_for_distributor_api_v1_admin_service_pincodes_distributor__distributor_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Distributors

#### GET `/api/v1/admin/distributors`

**Purpose:** List Distributors

List distributors with pagination and filters (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors`
- **Authentication:** Bearer token required
- **Operation ID:** `list_distributors_api_v1_admin_distributors_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by business name, contact name, email, or phone |
| `status` | `query` | `string | null` | No | Filter by distributor status (ACTIVE, INACTIVE, SUSPENDED) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/distributors`

**Purpose:** Create Distributor

Create a new distributor (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors`
- **Authentication:** Bearer token required
- **Operation ID:** `create_distributor_api_v1_admin_distributors_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `DistributorCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `business_name` | `string` | Yes | Distributor business name; minLength: `2`, maxLength: `150` |
| `license_number` | `string | null` | No | Business license number |
| `contact_person` | `string` | Yes | Primary contact person name; minLength: `2`, maxLength: `100` |
| `contact_phone` | `string` | Yes | Contact phone number; minLength: `3`, maxLength: `50` |
| `contact_email` | `string (email)` | Yes | Contact email address; format: `email` |
| `office_address` | `string` | Yes | Office street address; minLength: `2`, maxLength: `100` |
| `city` | `string` | Yes | City; minLength: `2`, maxLength: `100` |
| `region` | `string` | Yes | Region/state; minLength: `2`, maxLength: `100` |
| `country` | `string` | No | Country; maxLength: `100`, default: `Ghana` |
| `status` | `DistributorStatus | null` | No | Distributor status; default: `ACTIVE` |
| `password` | `string | null` | No | Initial password for distributor portal; default: `Telegas@2026` |


**Example request:**

```json
{
  "business_name": "example_business_name",
  "license_number": "example_license_number",
  "contact_person": "example_contact_person",
  "contact_phone": "example_contact_phone",
  "contact_email": "user@example.com",
  "office_address": "example_office_address",
  "city": "example_city",
  "region": "example_region",
  "country": "Ghana",
  "status": "ACTIVE",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/distributors/{distributor_id}`

**Purpose:** Get Distributor

Get distributor by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_distributor_api_v1_admin_distributors__distributor_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/distributors/{distributor_id}`

**Purpose:** Update Distributor

Update distributor details (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_distributor_api_v1_admin_distributors__distributor_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `DistributorUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `business_name` | `string | null` | No | — |
| `license_number` | `string | null` | No | — |
| `contact_person` | `string | null` | No | — |
| `contact_phone` | `string | null` | No | — |
| `contact_email` | `string (email) | null` | No | — |
| `office_address` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `region` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `status` | `DistributorStatus | null` | No | — |
| `password` | `string | null` | No | — |


**Example request:**

```json
{
  "business_name": "example_business_name",
  "license_number": "example_license_number",
  "contact_person": "example_contact_person",
  "contact_phone": "example_contact_phone",
  "contact_email": "user@example.com",
  "office_address": "example_office_address",
  "city": "example_city",
  "region": "example_region",
  "country": "example_country",
  "status": "ACTIVE",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/distributors/{distributor_id}`

**Purpose:** Delete Distributor

Soft-delete / suspend a distributor (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_distributor_api_v1_admin_distributors__distributor_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/distributors/{distributor_id}/technicians`

**Purpose:** List Distributor Technicians

List technicians belonging to a specific distributor (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/distributors/{distributor_id}/technicians`
- **Authentication:** Bearer token required
- **Operation ID:** `list_distributor_technicians_api_v1_admin_distributors__distributor_id__technicians_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `50`, minimum: `1`, maximum: `100` |

**Example query string:**

```text
page=1&page_size=50
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Product Catalogue

#### GET `/api/v1/admin/products`

**Purpose:** List Products

List equipment products with search, filtering, and pagination (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products`
- **Authentication:** Bearer token required
- **Operation ID:** `list_products_api_v1_admin_products_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by SKU, name, or description |
| `category` | `query` | `string | null` | No | Filter by category (SENSOR, GAS_METER, etc.) |
| `commodity` | `query` | `string | null` | No | Filter by commodity compatibility |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |
| `sort_by` | `query` | `string` | No | Sort field (created_at, name, unit_price, sku); default: `created_at` |
| `sort_order` | `query` | `string` | No | Sort direction (asc, desc); default: `desc` |

**Example query string:**

```text
page=1&page_size=20&sort_by=created_at&sort_order=desc
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/products`

**Purpose:** Create Product

Create a new equipment product (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products`
- **Authentication:** Bearer token required
- **Operation ID:** `create_product_api_v1_admin_products_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `ProductCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `sku` | `string` | Yes | Unique product SKU; minLength: `2`, maxLength: `50` |
| `name` | `string` | Yes | Product display name; minLength: `2`, maxLength: `150` |
| `category` | `string` | Yes | Product category (SENSOR, GAS_METER, WATER_METER, CYLINDER, etc.) |
| `commodity_compatibility` | `string | null` | No | Commodity compatibility (LPG, PROPANE, WATER, UNIVERSAL); default: `UNIVERSAL` |
| `description` | `string` | Yes | Product description and specifications; minLength: `2` |
| `specifications` | `object | string | null` | No | Technical specifications dictionary or JSON string |
| `image_url` | `string | null` | No | URL or upload path to product picture |
| `unit_price` | `number | string` | Yes | Retail unit price |
| `cost_price` | `number | string | null` | No | Procurement cost price; default: `0.00` |
| `currency` | `string | null` | No | Currency code (e.g. GHS) |
| `is_active` | `boolean | null` | No | Active status; default: `True` |
| `initial_stock` | `integer | null` | No | Initial quantity in central warehouse; default: `0` |
| `low_stock_threshold` | `integer | null` | No | Low stock warning threshold; default: `5` |


**Example request:**

```json
{
  "sku": "example_sku",
  "name": "example_name",
  "category": "example_category",
  "commodity_compatibility": "example_commodity_compatibility",
  "description": "example_description",
  "specifications": {},
  "image_url": "example_image_url",
  "unit_price": 1.0,
  "cost_price": 1.0,
  "currency": "example_currency",
  "is_active": true,
  "initial_stock": 0.0,
  "low_stock_threshold": 0.0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/products/active`

**Purpose:** List Active Products

List all active products for dropdown selectors and package bundling (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/active`
- **Authentication:** Bearer token required
- **Operation ID:** `list_active_products_api_v1_admin_products_active_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `category` | `query` | `string | null` | No | Optional category filter |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/products/{product_id}`

**Purpose:** Get Product

Get full details for a product by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/{product_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_product_api_v1_admin_products__product_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `product_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/products/{product_id}`

**Purpose:** Update Product

Update an existing product (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/{product_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_product_api_v1_admin_products__product_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `product_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `ProductUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `sku` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `category` | `string | null` | No | — |
| `commodity_compatibility` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `specifications` | `object | string | null` | No | — |
| `image_url` | `string | null` | No | — |
| `unit_price` | `number | string | null` | No | — |
| `cost_price` | `number | string | null` | No | — |
| `currency` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |


**Example request:**

```json
{
  "sku": "example_sku",
  "name": "example_name",
  "category": "example_category",
  "commodity_compatibility": "example_commodity_compatibility",
  "description": "example_description",
  "specifications": {},
  "image_url": "example_image_url",
  "unit_price": 1.0,
  "cost_price": 1.0,
  "currency": "example_currency",
  "is_active": true
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/products/{product_id}`

**Purpose:** Delete Product

Soft-delete a product (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/{product_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_product_api_v1_admin_products__product_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `product_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PATCH `/api/v1/admin/products/{product_id}/status`

**Purpose:** Toggle Product Status

Toggle active status of a product (Admin only)

- **HTTP method:** `PATCH`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/{product_id}/status`
- **Authentication:** Bearer token required
- **Operation ID:** `toggle_product_status_api_v1_admin_products__product_id__status_patch`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `product_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `ProductStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


**Example request:**

```json
{
  "is_active": true
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/products/upload-image`

**Purpose:** Upload Product Image

Upload a product image file and receive the hosted URL (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/products/upload-image`
- **Authentication:** Bearer token required
- **Operation ID:** `upload_product_image_api_v1_admin_products_upload_image_post`

**Parameters:** None declared.

**Request body:** `multipart/form-data` (required)

Request schema: `Body_upload_product_image_api_v1_admin_products_upload_image_post`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `file` | `string (binary)` | Yes | format: `binary` |


**Example request:**

```json
{
  "file": "<binary file>"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Services Master

#### GET `/api/v1/admin/services`

**Purpose:** List Services

List services with search, filtering, and pagination (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services`
- **Authentication:** Bearer token required
- **Operation ID:** `list_services_api_v1_admin_services_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by code, name, or description |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/services`

**Purpose:** Create Service

Create a new service (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services`
- **Authentication:** Bearer token required
- **Operation ID:** `create_service_api_v1_admin_services_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `ServiceCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string` | Yes | Unique service code (e.g. GAS, WATER, GAS_WATER); minLength: `2`, maxLength: `30` |
| `name` | `string` | Yes | Display name (e.g. Gas, Water); minLength: `2`, maxLength: `100` |
| `description` | `string | null` | No | Optional service description |
| `is_active` | `boolean` | No | Whether service is active; default: `True` |
| `sort_order` | `integer` | No | Display sort order; default: `0` |


**Example request:**

```json
{
  "code": "example_code",
  "name": "example_name",
  "description": "example_description",
  "is_active": true,
  "sort_order": 0
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/services/active`

**Purpose:** List Active Services

List all active services for dropdown selectors (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services/active`
- **Authentication:** Bearer token required
- **Operation ID:** `list_active_services_api_v1_admin_services_active_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/services/{service_id}`

**Purpose:** Get Service

Get a single service by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services/{service_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_service_api_v1_admin_services__service_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/services/{service_id}`

**Purpose:** Update Service

Update an existing service (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services/{service_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_service_api_v1_admin_services__service_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `ServiceUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |


**Example request:**

```json
{
  "code": "example_code",
  "name": "example_name",
  "description": "example_description",
  "is_active": true,
  "sort_order": 1
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/services/{service_id}`

**Purpose:** Delete Service

Soft delete a service (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services/{service_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_service_api_v1_admin_services__service_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PATCH `/api/v1/admin/services/{service_id}/status`

**Purpose:** Update Service Status

Toggle active status of a service (Admin only)

- **HTTP method:** `PATCH`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/services/{service_id}/status`
- **Authentication:** Bearer token required
- **Operation ID:** `update_service_status_api_v1_admin_services__service_id__status_patch`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `service_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `ServiceStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


**Example request:**

```json
{
  "is_active": true
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Subscription Packages

#### GET `/api/v1/admin/packages`

**Purpose:** List Subscription Packages

List all subscription packages with search, filtering, and pagination (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages`
- **Authentication:** Bearer token required
- **Operation ID:** `list_subscription_packages_api_v1_admin_packages_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by name, slug, or description |
| `service_type` | `query` | `string | null` | No | Filter by service type code from Services Master |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE/INACTIVE) |
| `currency` | `query` | `string | null` | No | Filter by currency code (e.g. GHS, USD) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/packages`

**Purpose:** Create Subscription Package

Create a new subscription package (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages`
- **Authentication:** Bearer token required
- **Operation ID:** `create_subscription_package_api_v1_admin_packages_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `SubscriptionPackageCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Package name; minLength: `2`, maxLength: `100` |
| `service_type` | `string` | Yes | Service type: GAS, WATER, or GAS_WATER |
| `description` | `string` | Yes | Package description; minLength: `2` |
| `billing_cycle` | `string | null` | No | Billing cycle: MONTHLY, QUARTERLY, BIANNUAL, ANNUAL; default: `MONTHLY` |
| `base_price` | `number | string` | No | Base recurring price; default: `0.00` |
| `currency` | `string | null` | No | Currency code from Currency Master |
| `is_active` | `boolean | null` | No | Whether package is currently active; default: `True` |
| `sort_order` | `integer | null` | No | Display sort order; default: `0` |
| `included_services` | `array<string> | string | null` | No | List of included services/features or newline/comma separated text; default: `[]` |


**Example request:**

```json
{
  "name": "example_name",
  "service_type": "example_service_type",
  "description": "example_description",
  "billing_cycle": "example_billing_cycle",
  "base_price": 1.0,
  "currency": "example_currency",
  "is_active": true,
  "sort_order": 1,
  "included_services": [
    "example_included_services"
  ]
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/packages/{package_id}`

**Purpose:** Get Subscription Package

Get a single subscription package by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages/{package_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_subscription_package_api_v1_admin_packages__package_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `package_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/packages/{package_id}`

**Purpose:** Update Subscription Package

Update an existing subscription package (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages/{package_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_subscription_package_api_v1_admin_packages__package_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `package_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `SubscriptionPackageUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `service_type` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `billing_cycle` | `string | null` | No | — |
| `base_price` | `number | string | null` | No | — |
| `currency` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |
| `included_services` | `array<string> | string | null` | No | — |


**Example request:**

```json
{
  "name": "example_name",
  "service_type": "example_service_type",
  "description": "example_description",
  "billing_cycle": "example_billing_cycle",
  "base_price": 1.0,
  "currency": "example_currency",
  "is_active": true,
  "sort_order": 1,
  "included_services": [
    "example_included_services"
  ]
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/packages/{package_id}`

**Purpose:** Delete Subscription Package

Soft delete a subscription package (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages/{package_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_subscription_package_api_v1_admin_packages__package_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `package_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PATCH `/api/v1/admin/packages/{package_id}/status`

**Purpose:** Update Subscription Package Status

Toggle active status of a subscription package (Admin only)

- **HTTP method:** `PATCH`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/packages/{package_id}/status`
- **Authentication:** Bearer token required
- **Operation ID:** `update_subscription_package_status_api_v1_admin_packages__package_id__status_patch`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `package_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `SubscriptionPackageStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


**Example request:**

```json
{
  "is_active": true
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin System Settings

#### GET `/api/v1/admin/settings/`

**Purpose:** Get System Settings

Retrieve all system settings grouped by company, application, payment, integrations, and security

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/`
- **Authentication:** Bearer token required
- **Operation ID:** `get_system_settings_api_v1_admin_settings__get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings`

**Purpose:** Get System Settings

Retrieve all system settings grouped by company, application, payment, integrations, and security

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings`
- **Authentication:** Bearer token required
- **Operation ID:** `get_system_settings_api_v1_admin_settings_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/company`

**Purpose:** Get Company Settings

Retrieve company profile and contact settings

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/company`
- **Authentication:** Bearer token required
- **Operation ID:** `get_company_settings_api_v1_admin_settings_company_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/company`

**Purpose:** Update Company Settings

Update company profile and contact settings.
Accepts application/json or multipart/form-data (with 'logo' image file)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/company`
- **Authentication:** Bearer token required
- **Operation ID:** `update_company_settings_api_v1_admin_settings_company_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/company`

**Purpose:** Update Company Settings

Update company profile and contact settings.
Accepts application/json or multipart/form-data (with 'logo' image file)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/company`
- **Authentication:** Bearer token required
- **Operation ID:** `update_company_settings_api_v1_admin_settings_company_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/application`

**Purpose:** Get Application Settings

Retrieve application configuration, timezones, and supported services

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/application`
- **Authentication:** Bearer token required
- **Operation ID:** `get_application_settings_api_v1_admin_settings_application_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/application`

**Purpose:** Update Application Settings

Update application configuration settings

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/application`
- **Authentication:** Bearer token required
- **Operation ID:** `update_application_settings_api_v1_admin_settings_application_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/application`

**Purpose:** Update Application Settings

Update application configuration settings

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/application`
- **Authentication:** Bearer token required
- **Operation ID:** `update_application_settings_api_v1_admin_settings_application_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/payment`

**Purpose:** Get Payment Settings

Retrieve payment configuration and payment instructions

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/payment`
- **Authentication:** Bearer token required
- **Operation ID:** `get_payment_settings_api_v1_admin_settings_payment_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/payment`

**Purpose:** Update Payment Settings

Update payment configuration settings

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/payment`
- **Authentication:** Bearer token required
- **Operation ID:** `update_payment_settings_api_v1_admin_settings_payment_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/payment`

**Purpose:** Update Payment Settings

Update payment configuration settings

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/payment`
- **Authentication:** Bearer token required
- **Operation ID:** `update_payment_settings_api_v1_admin_settings_payment_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/integrations`

**Purpose:** Get Integrations Settings

Retrieve integration endpoints and configuration status

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/integrations`
- **Authentication:** Bearer token required
- **Operation ID:** `get_integrations_settings_api_v1_admin_settings_integrations_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/integrations`

**Purpose:** Update Integrations Settings

Update integration configuration settings. Secrets are masked on read.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/integrations`
- **Authentication:** Bearer token required
- **Operation ID:** `update_integrations_settings_api_v1_admin_settings_integrations_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/integrations`

**Purpose:** Update Integrations Settings

Update integration configuration settings. Secrets are masked on read.

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/integrations`
- **Authentication:** Bearer token required
- **Operation ID:** `update_integrations_settings_api_v1_admin_settings_integrations_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/security`

**Purpose:** Get Security Settings

Retrieve security and authentication policies

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/security`
- **Authentication:** Bearer token required
- **Operation ID:** `get_security_settings_api_v1_admin_settings_security_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/security`

**Purpose:** Update Security Settings

Update security and password policy settings

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/security`
- **Authentication:** Bearer token required
- **Operation ID:** `update_security_settings_api_v1_admin_settings_security_post`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/security`

**Purpose:** Update Security Settings

Update security and password policy settings

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/security`
- **Authentication:** Bearer token required
- **Operation ID:** `update_security_settings_api_v1_admin_settings_security_put`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/settings/permissions`

**Purpose:** Get Permission Settings

Retrieve module permissions catalog and configured permissions for stakeholder roles

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/permissions`
- **Authentication:** Bearer token required
- **Operation ID:** `get_permission_settings_api_v1_admin_settings_permissions_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `user_type` | `query` | `string | null` | No | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/settings/permissions/{user_type}`

**Purpose:** Update Permission Settings

Update module CRUD permissions for a stakeholder user type (distributor, affiliate, estate_manager)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/permissions/{user_type}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_permission_settings_api_v1_admin_settings_permissions__user_type__post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `user_type` | `path` | `string` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/settings/permissions/{user_type}`

**Purpose:** Update Permission Settings

Update module CRUD permissions for a stakeholder user type (distributor, affiliate, estate_manager)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/settings/permissions/{user_type}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_permission_settings_api_v1_admin_settings_permissions__user_type__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `user_type` | `path` | `string` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Admin Technicians

#### GET `/api/v1/admin/technicians`

**Purpose:** List Technicians

List technicians with pagination and filters (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/technicians`
- **Authentication:** Bearer token required
- **Operation ID:** `list_technicians_api_v1_admin_technicians_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by name, email, phone, employee code, vehicle, or distributor |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE, INACTIVE, SUSPENDED) |
| `availability` | `query` | `string | null` | No | Filter by availability (AVAILABLE, ON_JOB, OFF_DUTY, ON_LEAVE) |
| `distributor_id` | `query` | `integer | null` | No | Filter by distributor ID |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/technicians`

**Purpose:** Create Technician

Create a new field service technician (Admin only)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/technicians`
- **Authentication:** Bearer token required
- **Operation ID:** `create_technician_api_v1_admin_technicians_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `TechnicianCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Technician full name; minLength: `2`, maxLength: `150` |
| `email` | `string (email)` | Yes | Technician email address; format: `email` |
| `phone` | `string` | Yes | Technician contact phone; minLength: `3`, maxLength: `50` |
| `password` | `string | null` | No | Password for technician app login; default: `Telegas@2026` |
| `distributor_id` | `integer` | Yes | Distributor ID employing the technician |
| `employee_code` | `string | null` | No | Employee code (auto-generated if omitted) |
| `vehicle_type` | `VehicleType | null` | No | Vehicle type; default: `MOTORCYCLE` |
| `vehicle_registration_no` | `string | null` | No | Vehicle registration number |
| `availability_status` | `TechnicianAvailability | null` | No | Availability status; default: `AVAILABLE` |
| `status` | `TechnicianStatus | null` | No | Account status; default: `ACTIVE` |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "password": "example_password",
  "distributor_id": 1,
  "employee_code": "example_employee_code",
  "vehicle_type": "MOTORCYCLE",
  "vehicle_registration_no": "example_vehicle_registration_no",
  "availability_status": "AVAILABLE",
  "status": "ACTIVE"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/technicians/{technician_id}`

**Purpose:** Get Technician

Get technician by ID (Admin only)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/technicians/{technician_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_technician_api_v1_admin_technicians__technician_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `technician_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/technicians/{technician_id}`

**Purpose:** Update Technician

Update technician details (Admin only)

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/technicians/{technician_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_technician_api_v1_admin_technicians__technician_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `technician_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `TechnicianUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `distributor_id` | `integer | null` | No | — |
| `employee_code` | `string | null` | No | — |
| `vehicle_type` | `VehicleType | null` | No | — |
| `vehicle_registration_no` | `string | null` | No | — |
| `availability_status` | `TechnicianAvailability | null` | No | — |
| `status` | `TechnicianStatus | null` | No | — |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "password": "example_password",
  "distributor_id": 1,
  "employee_code": "example_employee_code",
  "vehicle_type": "MOTORCYCLE",
  "vehicle_registration_no": "example_vehicle_registration_no",
  "availability_status": "AVAILABLE",
  "status": "ACTIVE"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/technicians/{technician_id}`

**Purpose:** Delete Technician

Soft-delete / deactivate a technician (Admin only)

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/technicians/{technician_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_technician_api_v1_admin_technicians__technician_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `technician_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### App - Roles

#### GET `/api/v1/app/roles`

**Purpose:** Get Roles

Get all roles (master data)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/roles`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `get_roles_api_v1_app_roles_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `RoleListResponse` (application/json) |

---

### App Affiliate Portal

#### GET `/api/v1/app/affiliate/profile`

**Purpose:** Get Affiliate Profile

Get affiliate partner performance summary, unique affiliate code, and profile.

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/affiliate/profile`
- **Authentication:** Bearer token required
- **Operation ID:** `get_affiliate_profile_api_v1_app_affiliate_profile_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/app/affiliate/referrals`

**Purpose:** Get Affiliate Referrals

List customers referred by the authenticated affiliate.

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/affiliate/referrals`
- **Authentication:** Bearer token required
- **Operation ID:** `get_affiliate_referrals_api_v1_app_affiliate_referrals_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/affiliate/customers`

**Purpose:** Add Customer Lead

Upload or submit a customer lead directly linked to the affiliate's account.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/affiliate/customers`
- **Authentication:** Bearer token required
- **Operation ID:** `add_customer_lead_api_v1_app_affiliate_customers_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AffiliateCustomerCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Customer name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Customer email; format: `email` |
| `phone` | `string` | Yes | Customer phone; minLength: `7`, maxLength: `50` |
| `address_line1` | `string` | Yes | Street address; minLength: `3`, maxLength: `255` |
| `city` | `string` | Yes | City; minLength: `2`, maxLength: `100` |
| `postal_code` | `string` | Yes | Postal / Pincode; minLength: `2`, maxLength: `20` |
| `notes` | `string | null` | No | Lead notes |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "address_line1": "example_address_line1",
  "city": "example_city",
  "postal_code": "example_postal_code",
  "notes": "example_notes"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### App Authentication

#### POST `/api/v1/app/auth/send-otp`

**Purpose:** Send Otp

Send login OTP to registered email after validating credentials.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/send-otp`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `send_otp_api_v1_app_auth_send_otp_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `SendOtpRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `role_id` | `integer` | Yes | User role ID (4=ESTATE_MANAGER, 5=AFFILIATE, 6=DISTRIBUTOR, 7=TECHNICIAN, 8=CUSTOMER) |
| `email` | `string (email)` | Yes | Registered email address; format: `email` |
| `password` | `string` | Yes | Account password; minLength: `1` |


**Example request:**

```json
{
  "role_id": 1,
  "email": "user@example.com",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/verify-otp`

**Purpose:** Verify Otp

Verify OTP and return user details on success.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/verify-otp`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `verify_otp_api_v1_app_auth_verify_otp_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `VerifyOtpRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered email address; format: `email` |
| `otp` | `string` | Yes | OTP code; minLength: `1` |


**Example request:**

```json
{
  "email": "user@example.com",
  "otp": "example_otp"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/customer/verify-email`

**Purpose:** Verify Customer Email

Verify customer email and activate the account.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/customer/verify-email`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `verify_customer_email_api_v1_app_auth_customer_verify_email_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `CustomerVerifyEmailRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Customer email address; format: `email` |
| `token` | `string` | Yes | Verification token sent to customer; minLength: `4`, maxLength: `100` |


**Example request:**

```json
{
  "email": "user@example.com",
  "token": "example_token"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/customer/login`

**Purpose:** Login Customer

Customer login via registered email or mobile number.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/customer/login`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `login_customer_api_v1_app_auth_customer_login_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `LoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email_or_phone` | `string` | Yes | Registered email address or phone number; minLength: `3`, maxLength: `191` |
| `password` | `string` | Yes | Account password; minLength: `1` |


**Example request:**

```json
{
  "email_or_phone": "example_email_or_phone",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/app/auth/affiliate/partner-types`

**Purpose:** Get Affiliate Partner Types

List supported business / partner types for affiliate registration.

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/affiliate/partner-types`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `get_affiliate_partner_types_api_v1_app_auth_affiliate_partner_types_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/affiliate/register`

**Purpose:** Register Affiliate

Register a new affiliate partner account for Android/mobile onboarding.
Sets initial affiliate status to PENDING_APPROVAL and sends verification email.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/affiliate/register`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `register_affiliate_api_v1_app_auth_affiliate_register_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AffiliateRegisterRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Email address; format: `email` |
| `phone` | `string` | Yes | Mobile / phone number; minLength: `7`, maxLength: `50` |
| `password` | `string` | Yes | Account password; minLength: `6`, maxLength: `100` |
| `confirm_password` | `string` | Yes | Confirm password; minLength: `6`, maxLength: `100` |
| `partner_type` | `PartnerType` | Yes | Business / partner type |
| `terms_accepted` | `boolean` | Yes | Terms and conditions acceptance (must be true) |
| `company_name` | `string | null` | No | Company / Business legal name |
| `business_registration_no` | `string | null` | No | Business registration number |
| `address_line1` | `string | null` | No | Office / Business address |
| `address_line2` | `string | null` | No | Floor, suite, building |
| `city` | `string | null` | No | City |
| `state_region` | `string | null` | No | State or Region |
| `postal_code` | `string | null` | No | Postal code |
| `country` | `string | null` | No | Country; default: `Ghana` |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "password": "example_password",
  "confirm_password": "example_confirm_password",
  "partner_type": "DEVELOPER",
  "terms_accepted": true,
  "company_name": "example_company_name",
  "business_registration_no": "example_business_registration_no",
  "address_line1": "example_address_line1",
  "address_line2": "example_address_line2",
  "city": "example_city",
  "state_region": "example_state_region",
  "postal_code": "example_postal_code",
  "country": "example_country"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/affiliate/verify-email`

**Purpose:** Verify Affiliate Email

Verify affiliate email address and activate the affiliate account for login.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/affiliate/verify-email`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `verify_affiliate_email_api_v1_app_auth_affiliate_verify_email_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AffiliateVerifyEmailRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered affiliate email address; format: `email` |
| `token` | `string` | Yes | Verification token sent to email; minLength: `4`, maxLength: `100` |


**Example request:**

```json
{
  "email": "user@example.com",
  "token": "example_token"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/affiliate/resend-verification`

**Purpose:** Resend Affiliate Verification

Resend email verification link/token to a pending affiliate user.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/affiliate/resend-verification`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `resend_affiliate_verification_api_v1_app_auth_affiliate_resend_verification_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `AffiliateResendVerificationRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered affiliate email address; format: `email` |


**Example request:**

```json
{
  "email": "user@example.com"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/affiliate/login`

**Purpose:** Login Affiliate

Affiliate partner login via email or mobile number.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/affiliate/login`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `login_affiliate_api_v1_app_auth_affiliate_login_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `LoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email_or_phone` | `string` | Yes | Registered email address or phone number; minLength: `3`, maxLength: `191` |
| `password` | `string` | Yes | Account password; minLength: `1` |


**Example request:**

```json
{
  "email_or_phone": "example_email_or_phone",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/login`

**Purpose:** Login Unified

Unified login supporting any registered user role.

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/login`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `login_unified_api_v1_app_auth_login_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `LoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email_or_phone` | `string` | Yes | Registered email address or phone number; minLength: `3`, maxLength: `191` |
| `password` | `string` | Yes | Account password; minLength: `1` |


**Example request:**

```json
{
  "email_or_phone": "example_email_or_phone",
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/app/auth/me`

**Purpose:** Get Current User Profile

Get authenticated user's core identity.

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/me`
- **Authentication:** Bearer token required
- **Operation ID:** `get_current_user_profile_api_v1_app_auth_me_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/app/auth/register`

**Purpose:** Register User

Register a new user (all user types: ESTATE_MANAGER, AFFILIATE, DISTRIBUTOR, TECHNICIAN, CUSTOMER)

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/auth/register`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `register_user_api_v1_app_auth_register_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `UserRegisterRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Email address; format: `email` |
| `phone` | `string` | Yes | Phone number; minLength: `7`, maxLength: `50` |
| `address` | `string` | Yes | Address; minLength: `5`, maxLength: `500` |
| `password` | `string` | Yes | Account password; minLength: `6`, maxLength: `100` |
| `confirm_password` | `string` | Yes | Confirm password; minLength: `6`, maxLength: `100` |
| `role_type` | `integer` | Yes | User role type (4=ESTATE_MANAGER, 5=AFFILIATE, 6=DISTRIBUTOR, 7=TECHNICIAN, 8=CUSTOMER) |


**Example request:**

```json
{
  "name": "example_name",
  "email": "user@example.com",
  "phone": "example_phone",
  "address": "example_address",
  "password": "example_password",
  "confirm_password": "example_confirm_password",
  "role_type": 1
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### App Distributors

#### GET `/api/v1/app/distributors`

**Purpose:** List Distributors

List distributors with pagination and filters (App user)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/distributors`
- **Authentication:** Bearer token required
- **Operation ID:** `list_distributors_api_v1_app_distributors_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by business name, contact name, email, or phone |
| `status` | `query` | `string | null` | No | Filter by distributor status (ACTIVE, INACTIVE, SUSPENDED) |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/app/distributors/{distributor_id}`

**Purpose:** Get Distributor

Get distributor by ID (App user)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/distributors/{distributor_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_distributor_api_v1_app_distributors__distributor_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `distributor_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/app/distributors/nearby`

**Purpose:** Get Nearby Distributors

Get nearby distributors based on user location (App user)

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/distributors/nearby`
- **Authentication:** Bearer token required
- **Operation ID:** `get_nearby_distributors_api_v1_app_distributors_nearby_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `latitude` | `query` | `number` | Yes | User latitude |
| `longitude` | `query` | `number` | Yes | User longitude |
| `radius_km` | `query` | `number` | No | Search radius in km; default: `50`, minimum: `1.0`, maximum: `200.0` |

**Example query string:**

```text
radius_km=50
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### App Profile

#### GET `/api/v1/app/profile`

**Purpose:** Get My Profile

Get current customer's profile

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/app/profile`
- **Authentication:** Bearer token required
- **Operation ID:** `get_my_profile_api_v1_app_profile_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Estate Management

#### GET `/api/v1/admin/estates/customer-import/sample`

**Purpose:** Download Sample Template

Download sample template (CSV or XLSX) for estate customer batch upload

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/customer-import/sample`
- **Authentication:** Bearer token required
- **Operation ID:** `download_sample_template_api_v1_admin_estates_customer_import_sample_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `format` | `query` | `string` | No | Sample template format (csv or xlsx); default: `csv`, pattern: `^(csv|xlsx)$` |

**Example query string:**

```text
format=csv
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | Schema not defined (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

---

#### GET `/api/v1/admin/estates/customer-imports/{import_id}`

**Purpose:** Get Customer Import Details

Retrieve full details and error summary for a specific batch import

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/customer-imports/{import_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_customer_import_details_api_v1_admin_estates_customer_imports__import_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `import_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/estates`

**Purpose:** List Estates

List estates with pagination, search, status filter, and sorting

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates`
- **Authentication:** Bearer token required
- **Operation ID:** `list_estates_api_v1_admin_estates_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search term for estate name, code, manager, city, address |
| `status` | `query` | `string | null` | No | Filter by status (ACTIVE, PENDING, INACTIVE) |
| `sort_by` | `query` | `string | null` | No | Field to sort by; default: `created_at` |
| `sort_dir` | `query` | `string | null` | No | Sort direction: asc or desc; default: `desc` |

**Example query string:**

```text
page=1&page_size=20&sort_by=created_at&sort_dir=desc
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### POST `/api/v1/admin/estates`

**Purpose:** Create Estate

Create a new housing estate

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates`
- **Authentication:** Bearer token required
- **Operation ID:** `create_estate_api_v1_admin_estates_post`

**Parameters:** None declared.

**Request body:** `application/json` (required)

Request schema: `EstateCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `estate_name` | `string` | Yes | Estate name; minLength: `2`, maxLength: `150` |
| `estate_code` | `string | null` | No | Unique estate code (auto-generated if omitted) |
| `contact_person` | `string` | Yes | Manager or primary contact person; minLength: `2`, maxLength: `100` |
| `contact_phone` | `string | null` | No | Contact phone number; default: `` |
| `contact_email` | `string | null` | No | Contact email address; default: `` |
| `address` | `string` | Yes | Street address; minLength: `2`, maxLength: `255` |
| `city` | `string` | Yes | City; minLength: `1`, maxLength: `100` |
| `region` | `string | null` | No | State / Region; default: `` |
| `postal_code` | `string | null` | No | Postal / Pincode; default: `` |
| `country` | `string | null` | No | Country; default: `Ghana` |
| `commission_rate_percent` | `number | null` | No | Commission percentage; default: `0.0` |
| `status` | `string | null` | No | Estate status (ACTIVE, PENDING, INACTIVE); default: `ACTIVE` |
| `notes` | `string | null` | No | Optional notes |
| `manager_user_id` | `integer | null` | No | Linked user ID for estate manager |
| `password` | `string | null` | No | Initial manager login password (defaults to Telegas@2026) |


**Example request:**

```json
{
  "estate_name": "example_estate_name",
  "estate_code": "example_estate_code",
  "contact_person": "example_contact_person",
  "contact_phone": "example_contact_phone",
  "contact_email": "example_contact_email",
  "address": "example_address",
  "city": "example_city",
  "region": "example_region",
  "postal_code": "example_postal_code",
  "country": "example_country",
  "commission_rate_percent": 0.0,
  "status": "example_status",
  "notes": "example_notes",
  "manager_user_id": 1,
  "password": "example_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `201` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/estates/{estate_id}`

**Purpose:** Get Estate

Get detailed information for a specific estate

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `get_estate_api_v1_admin_estates__estate_id__get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### PUT `/api/v1/admin/estates/{estate_id}`

**Purpose:** Update Estate

Update an existing estate

- **HTTP method:** `PUT`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `update_estate_api_v1_admin_estates__estate_id__put`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |

**Request body:** `application/json` (required)

Request schema: `EstateUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `estate_name` | `string | null` | No | — |
| `estate_code` | `string | null` | No | — |
| `contact_person` | `string | null` | No | — |
| `contact_phone` | `string | null` | No | — |
| `contact_email` | `string | null` | No | — |
| `address` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `commission_rate_percent` | `number | null` | No | — |
| `status` | `string | null` | No | — |
| `notes` | `string | null` | No | — |
| `manager_user_id` | `integer | null` | No | — |


**Example request:**

```json
{
  "estate_name": "example_estate_name",
  "estate_code": "example_estate_code",
  "contact_person": "example_contact_person",
  "contact_phone": "example_contact_phone",
  "contact_email": "example_contact_email",
  "address": "example_address",
  "city": "example_city",
  "region": "example_region",
  "postal_code": "example_postal_code",
  "country": "example_country",
  "commission_rate_percent": 0.0,
  "status": "example_status",
  "notes": "example_notes",
  "manager_user_id": 1
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### DELETE `/api/v1/admin/estates/{estate_id}`

**Purpose:** Delete Estate

Soft-delete an estate

- **HTTP method:** `DELETE`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}`
- **Authentication:** Bearer token required
- **Operation ID:** `delete_estate_api_v1_admin_estates__estate_id__delete`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/estates/{estate_id}/import-sample`

**Purpose:** Download Estate Sample Template

Download sample template (CSV or XLSX) for a specific estate

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}/import-sample`
- **Authentication:** Bearer token required
- **Operation ID:** `download_estate_sample_template_api_v1_admin_estates__estate_id__import_sample_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |
| `format` | `query` | `string` | No | Sample template format (csv or xlsx); default: `csv`, pattern: `^(csv|xlsx)$` |

**Example query string:**

```text
format=csv
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | Schema not defined (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

---

#### POST `/api/v1/admin/estates/{estate_id}/import-customers`

**Purpose:** Import Estate Customers

Upload and process customer batch (CSV or XLSX) for an estate

- **HTTP method:** `POST`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}/import-customers`
- **Authentication:** Bearer token required
- **Operation ID:** `import_estate_customers_api_v1_admin_estates__estate_id__import_customers_post`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |

**Request body:** `multipart/form-data` (required)

Request schema: `Body_import_estate_customers_api_v1_admin_estates__estate_id__import_customers_post`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `file` | `string (binary)` | Yes | CSV or XLSX customer batch file; format: `binary` |
| `create_units` | `boolean` | No | Whether to create/link estate units; default: `True` |
| `default_password` | `string | null` | No | Optional default password for newly created customers |


**Example request:**

```json
{
  "file": "<binary file>",
  "create_units": true,
  "default_password": "example_default_password"
}
```

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/estates/{estate_id}/customer-imports`

**Purpose:** List Estate Customer Imports

List past customer batch imports for an estate

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}/customer-imports`
- **Authentication:** Bearer token required
- **Operation ID:** `list_estate_customer_imports_api_v1_admin_estates__estate_id__customer_imports_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

#### GET `/api/v1/admin/estates/{estate_id}/customers`

**Purpose:** List Estate Customers

List real customers and units mapped to a specific estate

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/api/v1/admin/estates/{estate_id}/customers`
- **Authentication:** Bearer token required
- **Operation ID:** `list_estate_customers_api_v1_admin_estates__estate_id__customers_get`

**Parameters**

| Name | Location | Data type | Required | Description / constraints |
|---|---|---|---:|---|
| `estate_id` | `path` | `integer` | Yes | — |
| `page` | `query` | `integer` | No | Page number; default: `1`, minimum: `1` |
| `page_size` | `query` | `integer` | No | Items per page; default: `20`, minimum: `1`, maximum: `100` |
| `search` | `query` | `string | null` | No | Search by resident name, email, phone, or unit |

**Example query string:**

```text
page=1&page_size=20
```

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | `object` (application/json) |
| `422` | Validation Error | `HTTPValidationError` (application/json) |

**Response example / data types:** The OpenAPI file declares a generic object response but does not define its properties. A reliable field-by-field response example cannot be produced from this specification.

---

### Health

#### GET `/health`

**Purpose:** Health Check

Health check endpoint

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/health`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `health_check_health_get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | Schema not defined (application/json) |

---

### Root

#### GET `/`

**Purpose:** Root

Root endpoint

- **HTTP method:** `GET`
- **Full URL:** `https://mopeka.wgi-it.com/`
- **Authentication:** No security requirement declared in the OpenAPI operation
- **Operation ID:** `root__get`

**Parameters:** None declared.

**Request body:** None declared.

**Responses**

| HTTP status | Meaning | Response content / schema |
|---|---|---|
| `200` | Successful Response | Schema not defined (application/json) |

---

## 6. Reusable data models

The following models are explicitly declared in the OpenAPI components section. They are used by the request bodies above and may also be referenced by validation responses.

### `AddressType`

| Data type | Allowed values |
|---|---|
| `string` | `BILLING`, `SHIPPING`, `RESIDENTIAL`, `COMMERCIAL`, `INDUSTRIAL` |

### `AdminAffiliateCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Primary contact name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Account email; format: `email` |
| `phone` | `string` | Yes | Account phone; minLength: `3`, maxLength: `50` |
| `partner_type` | `PartnerType` | No | Partner type category; default: `MARKETING_AFFILIATE` |
| `company_name` | `string | null` | No | — |
| `business_registration_no` | `string | null` | No | — |
| `affiliate_code` | `string | null` | No | Custom referral code or auto-generated if omitted |
| `default_commission_rate` | `number | null` | No | Default commission percentage or amount; default: `0.0` |
| `status` | `AffiliateStatus | null` | No | Affiliate status; default: `PENDING_APPROVAL` |
| `password` | `string | null` | No | default: `Telegas@2026` |
| `address_line1` | `string` | No | minLength: `2`, maxLength: `255`, default: `Main Office` |
| `address_line2` | `string | null` | No | — |
| `city` | `string` | Yes | minLength: `2`, maxLength: `100` |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string` | No | minLength: `2`, maxLength: `20`, default: `00233` |
| `country` | `string` | No | maxLength: `100`, default: `Ghana` |


### `AdminAffiliateNoteRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `text` | `string` | Yes | Note text content; minLength: `1`, maxLength: `2000` |


### `AdminAffiliateUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `partner_type` | `PartnerType | null` | No | — |
| `company_name` | `string | null` | No | — |
| `business_registration_no` | `string | null` | No | — |
| `affiliate_code` | `string | null` | No | — |
| `default_commission_rate` | `number | null` | No | — |
| `status` | `AffiliateStatus | null` | No | — |
| `address_line1` | `string | null` | No | — |
| `address_line2` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |


### `AdminChangePasswordRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `current_password` | `string` | Yes | Current admin password; minLength: `1` |
| `new_password` | `string` | Yes | New admin password; minLength: `8`, maxLength: `128` |


### `AdminCustomerCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Customer full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Customer email address; format: `email` |
| `phone` | `string` | Yes | Customer phone number; minLength: `3`, maxLength: `50` |
| `alternate_phone` | `string | null` | No | Alternate phone number |
| `date_of_birth` | `string (date) | null` | No | Date of birth (YYYY-MM-DD) |
| `gender` | `string | null` | No | Gender |
| `password` | `string | null` | No | Initial customer password; default: `Telegas@2026` |
| `status` | `UserStatus | null` | No | Customer account status; default: `ACTIVE` |
| `address_type` | `AddressType | null` | No | Customer / address type; default: `RESIDENTIAL` |
| `address_line1` | `string` | Yes | Street address; minLength: `2`, maxLength: `255` |
| `address_line2` | `string | null` | No | — |
| `landmark` | `string | null` | No | — |
| `city` | `string` | Yes | minLength: `2`, maxLength: `100` |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string` | Yes | minLength: `2`, maxLength: `20` |
| `country` | `string` | No | maxLength: `100`, default: `Ghana` |
| `referral_code` | `string | null` | No | Optional affiliate referral code |
| `estate_id` | `integer | null` | No | Linked estate ID |
| `unit_number` | `string | null` | No | Apartment or unit number |
| `block_name` | `string | null` | No | Block or tower name |
| `floor` | `string | null` | No | Floor level |
| `meter_number` | `string | null` | No | Meter serial number |


### `AdminCustomerNoteRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `text` | `string` | Yes | Note text content; minLength: `1`, maxLength: `2000` |


### `AdminCustomerUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `alternate_phone` | `string | null` | No | — |
| `date_of_birth` | `string (date) | null` | No | — |
| `gender` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `status` | `UserStatus | null` | No | — |
| `address_type` | `AddressType | null` | No | — |
| `address_line1` | `string | null` | No | — |
| `address_line2` | `string | null` | No | — |
| `landmark` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `state_region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `estate_id` | `integer | null` | No | — |
| `unit_number` | `string | null` | No | — |
| `block_name` | `string | null` | No | — |
| `floor` | `string | null` | No | — |
| `meter_number` | `string | null` | No | — |
| `referral_code` | `string | null` | No | Updated affiliate referral code, or empty string to clear |


### `AdminForgotPasswordRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Administrator email address; format: `email` |


### `AdminLoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `username` | `string | null` | No | Admin username, email, or phone (e.g. 'admin') |
| `email` | `string | null` | No | Admin email |
| `identifier` | `string | null` | No | Admin identifier |
| `password` | `string` | Yes | Admin password; minLength: `1` |


### `AffiliateCustomerCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Customer name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Customer email; format: `email` |
| `phone` | `string` | Yes | Customer phone; minLength: `7`, maxLength: `50` |
| `address_line1` | `string` | Yes | Street address; minLength: `3`, maxLength: `255` |
| `city` | `string` | Yes | City; minLength: `2`, maxLength: `100` |
| `postal_code` | `string` | Yes | Postal / Pincode; minLength: `2`, maxLength: `20` |
| `notes` | `string | null` | No | Lead notes |


### `AffiliateRegisterRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Email address; format: `email` |
| `phone` | `string` | Yes | Mobile / phone number; minLength: `7`, maxLength: `50` |
| `password` | `string` | Yes | Account password; minLength: `6`, maxLength: `100` |
| `confirm_password` | `string` | Yes | Confirm password; minLength: `6`, maxLength: `100` |
| `partner_type` | `PartnerType` | Yes | Business / partner type |
| `terms_accepted` | `boolean` | Yes | Terms and conditions acceptance (must be true) |
| `company_name` | `string | null` | No | Company / Business legal name |
| `business_registration_no` | `string | null` | No | Business registration number |
| `address_line1` | `string | null` | No | Office / Business address |
| `address_line2` | `string | null` | No | Floor, suite, building |
| `city` | `string | null` | No | City |
| `state_region` | `string | null` | No | State or Region |
| `postal_code` | `string | null` | No | Postal code |
| `country` | `string | null` | No | Country; default: `Ghana` |


### `AffiliateRejectRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `rejection_reason` | `string` | Yes | Reason for affiliate rejection; minLength: `3`, maxLength: `500` |


### `AffiliateResendVerificationRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered affiliate email address; format: `email` |


### `AffiliateStatus`

| Data type | Allowed values |
|---|---|
| `string` | `PENDING_APPROVAL`, `ACTIVE`, `SUSPENDED`, `REJECTED` |

### `AffiliateVerifyEmailRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered affiliate email address; format: `email` |
| `token` | `string` | Yes | Verification token sent to email; minLength: `4`, maxLength: `100` |


### `Body_import_estate_customers_api_v1_admin_estates__estate_id__import_customers_post`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `file` | `string (binary)` | Yes | CSV or XLSX customer batch file; format: `binary` |
| `create_units` | `boolean` | No | Whether to create/link estate units; default: `True` |
| `default_password` | `string | null` | No | Optional default password for newly created customers |


### `Body_upload_product_image_api_v1_admin_products_upload_image_post`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `file` | `string (binary)` | Yes | format: `binary` |


### `CurrencyCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string` | Yes | ISO currency code (e.g. GHS, USD); minLength: `2`, maxLength: `10` |
| `name` | `string` | Yes | Currency name; minLength: `2`, maxLength: `100` |
| `symbol` | `string` | Yes | Display symbol (e.g. GH₵, $); minLength: `1`, maxLength: `20` |
| `decimal_places` | `integer` | No | Decimal places for display; minimum: `0.0`, maximum: `4.0`, default: `2` |
| `is_default` | `boolean` | No | Whether this is the default platform currency; default: `False` |
| `is_active` | `boolean` | No | Whether this currency is active; default: `True` |
| `sort_order` | `integer` | No | Display sort order; default: `0` |


### `CurrencyStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


### `CurrencyUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `symbol` | `string | null` | No | — |
| `decimal_places` | `integer | null` | No | — |
| `is_default` | `boolean | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |


### `CustomerVerifyEmailRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Customer email address; format: `email` |
| `token` | `string` | Yes | Verification token sent to customer; minLength: `4`, maxLength: `100` |


### `DistributorCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `business_name` | `string` | Yes | Distributor business name; minLength: `2`, maxLength: `150` |
| `license_number` | `string | null` | No | Business license number |
| `contact_person` | `string` | Yes | Primary contact person name; minLength: `2`, maxLength: `100` |
| `contact_phone` | `string` | Yes | Contact phone number; minLength: `3`, maxLength: `50` |
| `contact_email` | `string (email)` | Yes | Contact email address; format: `email` |
| `office_address` | `string` | Yes | Office street address; minLength: `2`, maxLength: `100` |
| `city` | `string` | Yes | City; minLength: `2`, maxLength: `100` |
| `region` | `string` | Yes | Region/state; minLength: `2`, maxLength: `100` |
| `country` | `string` | No | Country; maxLength: `100`, default: `Ghana` |
| `status` | `DistributorStatus | null` | No | Distributor status; default: `ACTIVE` |
| `password` | `string | null` | No | Initial password for distributor portal; default: `Telegas@2026` |


### `DistributorServiceAreaCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer` | Yes | ID of the distributor |
| `zone_name` | `string` | Yes | Service zone name; minLength: `1`, maxLength: `100` |
| `polygon_geojson` | `string | null` | No | GeoJSON string for polygon boundary |
| `is_active` | `integer` | Yes | Active status (0 or 1); minimum: `0.0`, maximum: `1.0` |


### `DistributorServiceAreaUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer | null` | No | ID of the distributor |
| `zone_name` | `string | null` | No | Service zone name |
| `polygon_geojson` | `string | null` | No | GeoJSON string for polygon boundary |
| `is_active` | `integer | null` | No | Active status (0 or 1) |


### `DistributorServicePincodeCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer` | Yes | ID of the distributor |
| `pincode` | `string` | Yes | Postal code / area code; minLength: `1`, maxLength: `20` |
| `area_name` | `string` | Yes | Area name; minLength: `1`, maxLength: `100` |
| `city` | `string` | Yes | City name; minLength: `1`, maxLength: `100` |
| `is_active` | `integer` | Yes | Active status (0 or 1); minimum: `0.0`, maximum: `1.0` |


### `DistributorServicePincodeUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `distributor_id` | `integer | null` | No | ID of the distributor |
| `pincode` | `string | null` | No | Postal code / area code |
| `area_name` | `string | null` | No | Area name |
| `city` | `string | null` | No | City name |
| `is_active` | `integer | null` | No | Active status (0 or 1) |


### `DistributorStatus`

| Data type | Allowed values |
|---|---|
| `string` | `ACTIVE`, `INACTIVE`, `SUSPENDED` |

### `DistributorUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `business_name` | `string | null` | No | — |
| `license_number` | `string | null` | No | — |
| `contact_person` | `string | null` | No | — |
| `contact_phone` | `string | null` | No | — |
| `contact_email` | `string (email) | null` | No | — |
| `office_address` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `region` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `status` | `DistributorStatus | null` | No | — |
| `password` | `string | null` | No | — |


### `EstateCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `estate_name` | `string` | Yes | Estate name; minLength: `2`, maxLength: `150` |
| `estate_code` | `string | null` | No | Unique estate code (auto-generated if omitted) |
| `contact_person` | `string` | Yes | Manager or primary contact person; minLength: `2`, maxLength: `100` |
| `contact_phone` | `string | null` | No | Contact phone number; default: `` |
| `contact_email` | `string | null` | No | Contact email address; default: `` |
| `address` | `string` | Yes | Street address; minLength: `2`, maxLength: `255` |
| `city` | `string` | Yes | City; minLength: `1`, maxLength: `100` |
| `region` | `string | null` | No | State / Region; default: `` |
| `postal_code` | `string | null` | No | Postal / Pincode; default: `` |
| `country` | `string | null` | No | Country; default: `Ghana` |
| `commission_rate_percent` | `number | null` | No | Commission percentage; default: `0.0` |
| `status` | `string | null` | No | Estate status (ACTIVE, PENDING, INACTIVE); default: `ACTIVE` |
| `notes` | `string | null` | No | Optional notes |
| `manager_user_id` | `integer | null` | No | Linked user ID for estate manager |
| `password` | `string | null` | No | Initial manager login password (defaults to Telegas@2026) |


### `EstateUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `estate_name` | `string | null` | No | — |
| `estate_code` | `string | null` | No | — |
| `contact_person` | `string | null` | No | — |
| `contact_phone` | `string | null` | No | — |
| `contact_email` | `string | null` | No | — |
| `address` | `string | null` | No | — |
| `city` | `string | null` | No | — |
| `region` | `string | null` | No | — |
| `postal_code` | `string | null` | No | — |
| `country` | `string | null` | No | — |
| `commission_rate_percent` | `number | null` | No | — |
| `status` | `string | null` | No | — |
| `notes` | `string | null` | No | — |
| `manager_user_id` | `integer | null` | No | — |


### `HTTPValidationError`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `detail` | `array<ValidationError>` | No | — |


### `LoginRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email_or_phone` | `string` | Yes | Registered email address or phone number; minLength: `3`, maxLength: `191` |
| `password` | `string` | Yes | Account password; minLength: `1` |


### `PartnerType`

| Data type | Allowed values |
|---|---|
| `string` | `DEVELOPER`, `AGENT`, `PROPERTY_MANAGER`, `INSTALLER`, `MARKETING_AFFILIATE`, `OTHER` |

### `ProductCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `sku` | `string` | Yes | Unique product SKU; minLength: `2`, maxLength: `50` |
| `name` | `string` | Yes | Product display name; minLength: `2`, maxLength: `150` |
| `category` | `string` | Yes | Product category (SENSOR, GAS_METER, WATER_METER, CYLINDER, etc.) |
| `commodity_compatibility` | `string | null` | No | Commodity compatibility (LPG, PROPANE, WATER, UNIVERSAL); default: `UNIVERSAL` |
| `description` | `string` | Yes | Product description and specifications; minLength: `2` |
| `specifications` | `object | string | null` | No | Technical specifications dictionary or JSON string |
| `image_url` | `string | null` | No | URL or upload path to product picture |
| `unit_price` | `number | string` | Yes | Retail unit price |
| `cost_price` | `number | string | null` | No | Procurement cost price; default: `0.00` |
| `currency` | `string | null` | No | Currency code (e.g. GHS) |
| `is_active` | `boolean | null` | No | Active status; default: `True` |
| `initial_stock` | `integer | null` | No | Initial quantity in central warehouse; default: `0` |
| `low_stock_threshold` | `integer | null` | No | Low stock warning threshold; default: `5` |


### `ProductStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


### `ProductUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `sku` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `category` | `string | null` | No | — |
| `commodity_compatibility` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `specifications` | `object | string | null` | No | — |
| `image_url` | `string | null` | No | — |
| `unit_price` | `number | string | null` | No | — |
| `cost_price` | `number | string | null` | No | — |
| `currency` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |


### `RoleListResponse`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `status` | `integer` | Yes | — |
| `data` | `array<RoleResponse>` | Yes | — |


### `RoleResponse`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `id` | `integer` | Yes | — |
| `name` | `string` | Yes | — |
| `display_name` | `string` | Yes | — |
| `description` | `string | null` | No | — |


### `SendOtpRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `role_id` | `integer` | Yes | User role ID (4=ESTATE_MANAGER, 5=AFFILIATE, 6=DISTRIBUTOR, 7=TECHNICIAN, 8=CUSTOMER) |
| `email` | `string (email)` | Yes | Registered email address; format: `email` |
| `password` | `string` | Yes | Account password; minLength: `1` |


### `ServiceCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string` | Yes | Unique service code (e.g. GAS, WATER, GAS_WATER); minLength: `2`, maxLength: `30` |
| `name` | `string` | Yes | Display name (e.g. Gas, Water); minLength: `2`, maxLength: `100` |
| `description` | `string | null` | No | Optional service description |
| `is_active` | `boolean` | No | Whether service is active; default: `True` |
| `sort_order` | `integer` | No | Display sort order; default: `0` |


### `ServiceStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


### `ServiceUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `code` | `string | null` | No | — |
| `name` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |


### `SubscriptionPackageCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Package name; minLength: `2`, maxLength: `100` |
| `service_type` | `string` | Yes | Service type: GAS, WATER, or GAS_WATER |
| `description` | `string` | Yes | Package description; minLength: `2` |
| `billing_cycle` | `string | null` | No | Billing cycle: MONTHLY, QUARTERLY, BIANNUAL, ANNUAL; default: `MONTHLY` |
| `base_price` | `number | string` | No | Base recurring price; default: `0.00` |
| `currency` | `string | null` | No | Currency code from Currency Master |
| `is_active` | `boolean | null` | No | Whether package is currently active; default: `True` |
| `sort_order` | `integer | null` | No | Display sort order; default: `0` |
| `included_services` | `array<string> | string | null` | No | List of included services/features or newline/comma separated text; default: `[]` |


### `SubscriptionPackageStatusUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `is_active` | `boolean` | Yes | Active status |


### `SubscriptionPackageUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `service_type` | `string | null` | No | — |
| `description` | `string | null` | No | — |
| `billing_cycle` | `string | null` | No | — |
| `base_price` | `number | string | null` | No | — |
| `currency` | `string | null` | No | — |
| `is_active` | `boolean | null` | No | — |
| `sort_order` | `integer | null` | No | — |
| `included_services` | `array<string> | string | null` | No | — |


### `TechnicianAvailability`

| Data type | Allowed values |
|---|---|
| `string` | `AVAILABLE`, `ON_JOB`, `OFF_DUTY`, `ON_LEAVE` |

### `TechnicianCreateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Technician full name; minLength: `2`, maxLength: `150` |
| `email` | `string (email)` | Yes | Technician email address; format: `email` |
| `phone` | `string` | Yes | Technician contact phone; minLength: `3`, maxLength: `50` |
| `password` | `string | null` | No | Password for technician app login; default: `Telegas@2026` |
| `distributor_id` | `integer` | Yes | Distributor ID employing the technician |
| `employee_code` | `string | null` | No | Employee code (auto-generated if omitted) |
| `vehicle_type` | `VehicleType | null` | No | Vehicle type; default: `MOTORCYCLE` |
| `vehicle_registration_no` | `string | null` | No | Vehicle registration number |
| `availability_status` | `TechnicianAvailability | null` | No | Availability status; default: `AVAILABLE` |
| `status` | `TechnicianStatus | null` | No | Account status; default: `ACTIVE` |


### `TechnicianStatus`

| Data type | Allowed values |
|---|---|
| `string` | `ACTIVE`, `INACTIVE`, `SUSPENDED` |

### `TechnicianUpdateRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string | null` | No | — |
| `email` | `string (email) | null` | No | — |
| `phone` | `string | null` | No | — |
| `password` | `string | null` | No | — |
| `distributor_id` | `integer | null` | No | — |
| `employee_code` | `string | null` | No | — |
| `vehicle_type` | `VehicleType | null` | No | — |
| `vehicle_registration_no` | `string | null` | No | — |
| `availability_status` | `TechnicianAvailability | null` | No | — |
| `status` | `TechnicianStatus | null` | No | — |


### `UserRegisterRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `name` | `string` | Yes | Full name; minLength: `2`, maxLength: `191` |
| `email` | `string (email)` | Yes | Email address; format: `email` |
| `phone` | `string` | Yes | Phone number; minLength: `7`, maxLength: `50` |
| `address` | `string` | Yes | Address; minLength: `5`, maxLength: `500` |
| `password` | `string` | Yes | Account password; minLength: `6`, maxLength: `100` |
| `confirm_password` | `string` | Yes | Confirm password; minLength: `6`, maxLength: `100` |
| `role_type` | `integer` | Yes | User role type (4=ESTATE_MANAGER, 5=AFFILIATE, 6=DISTRIBUTOR, 7=TECHNICIAN, 8=CUSTOMER) |


### `UserStatus`

| Data type | Allowed values |
|---|---|
| `string` | `PENDING_VERIFICATION`, `ACTIVE`, `SUSPENDED`, `DEACTIVATED` |

### `ValidationError`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `loc` | `array<string | integer>` | Yes | — |
| `msg` | `string` | Yes | — |
| `type` | `string` | Yes | — |


### `VehicleType`

| Data type | Allowed values |
|---|---|
| `string` | `MOTORCYCLE`, `TRUCK`, `VAN`, `BICYCLE`, `FOOT` |

### `VerifyOtpRequest`

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `email` | `string (email)` | Yes | Registered email address; format: `email` |
| `otp` | `string` | Yes | OTP code; minLength: `1` |


## 7. Standard validation error model

The OpenAPI document references `HTTPValidationError` for validation failures. Its usual FastAPI structure is represented by the declared schema; inspect the model below for the exact fields:

| Field | Data type | Required | Description / constraints |
|---|---|---:|---|
| `detail` | `array<ValidationError>` | No | — |


## 8. Important specification gaps

1. **Base URL:** No `servers` array is present in the OpenAPI file. The documentation host is used as a provisional base URL and requires confirmation.
2. **Response properties:** Most successful responses are declared as generic `object` schemas without named properties. Therefore, exact response keys, nested structures, and response field data types are not available in this file.
3. **Authentication response:** The login endpoint's success response is generic; token field names and token format details are not defined.
4. **Some operations:** Certain operations do not declare request bodies or parameter details. This document does not infer missing inputs.
5. **Examples:** Request examples are schema-based illustrative examples, not captured live API payloads. Response examples are omitted where the schema does not support an accurate example.

## 9. Source

- Swagger documentation: https://mopeka.wgi-it.com/docs
- Source file: `api_json.json` supplied for this documentation generation.
