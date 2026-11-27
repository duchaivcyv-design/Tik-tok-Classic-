# TikLite Authentication API Contract

All endpoints must use HTTPS and return JSON. The client sends UTF-8 JSON with `Content-Type: application/json`.

## Phone OTP

### `POST /v1/auth/phone/send-code`

Request:

```json
{"phone":"+84901234567"}
```

Success (`200` or `202`):

```json
{"accepted":true}
```

The server must send the code through a legitimate SMS provider, enforce a short expiry, rate-limit by phone/IP/device, limit attempts, and avoid revealing whether an account exists.

### `POST /v1/auth/phone/verify`

Request:

```json
{"phone":"+84901234567","code":"123456"}
```

Success:

```json
{"session_token":"APP_SESSION_TOKEN","handle":"@user"}
```

The `session_token` must be an application session token, not the OTP or a provider token.

## Sign in with Apple

### `POST /v1/auth/apple`

Request:

```json
{
  "identity_token":"APPLE_ID_TOKEN_JWT",
  "subject":"APPLE_USER_IDENTIFIER",
  "nonce":"RAW_NONCE"
}
```

The backend must validate the JWS signature against Apple's current public keys, `iss == https://appleid.apple.com`, the expected `aud` (the app's client identifier), `exp`, and the SHA-256 nonce claim. Do not trust the client-supplied `subject` without matching it to the verified token's `sub` claim.

Success:

```json
{"session_token":"APP_SESSION_TOKEN","handle":"@user"}
```

## Google OAuth

### `POST /v1/auth/google`

Request:

```json
{
  "identity_token":"GOOGLE_ID_TOKEN_JWT",
  "subject":"GOOGLE_SUBJECT"
}
```

The backend must verify the Google ID token signature and claims (`iss`, `aud`, `exp`, `sub`) against Google's published keys and the configured server/client audience. Match `subject` against the verified `sub` claim.

Success:

```json
{"session_token":"APP_SESSION_TOKEN","handle":"@user"}
```

## Error response

Return a non-2xx status with a user-safe message:

```json
{"message":"The verification code has expired."}
```

Do not return stack traces, signing secrets, provider private keys, or raw database errors.
