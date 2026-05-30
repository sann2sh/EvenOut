# EvenOut Backend API Documentation

Base URL for all endpoints: `http://localhost:3000/api/v1` (for local development)

**Authentication:** 
Almost all endpoints require a Bearer token in the Authorization header. 
Header: `Authorization: Bearer <your_jwt_access_token>`

---

## 1. Authentication (`/auth`)

### Sign Up
- **URL:** `POST /auth/signup`
- **Auth Required:** No
- **Function:** Registers a new user with an email and password. Automatically creates their profile in the database.
- **Request Body:**
  ```json
  {
    "email": "user@example.com",
    "password": "securepassword123",
    "display_name": "John Doe"
  }
  ```
- **Response:** Returns the created user object and a success message.

### Log In
- **URL:** `POST /auth/login`
- **Auth Required:** No
- **Function:** Authenticates the user and returns JWT tokens.
- **Request Body:**
  ```json
  {
    "email": "user@example.com",
    "password": "securepassword123"
  }
  ```
- **Response:** Returns `access_token`, `refresh_token`, and the user object.

---

## 2. Users (`/users`)

### Get My Profile
- **URL:** `GET /users/me`
- **Function:** Retrieves the currently authenticated user's profile details.
- **Response:** `{ id, email, display_name, avatar_url, split_score, ... }`

### Update My Profile
- **URL:** `PATCH /users/me`
- **Function:** Updates the user's profile details (like display name or avatar).
- **Request Body:**
  ```json
  {
    "display_name": "New Name",
    "avatar_url": "https://...",
    "fcm_token": "device_token"
  }
  ```
- **Response:** Returns the updated user object.

### Get User Profile (Public)
- **URL:** `GET /users/:id/profile`
- **Function:** Gets basic public info of another user.

---

## 3. Friendships (`/friendships`)

### Send Friend Request
- **URL:** `POST /friendships/requests`
- **Function:** Sends a friend request to another user.
- **Request Body:**
  ```json
  {
    "addressee_id": "uuid-of-friend"
  }
  ```
- **Response:** Returns the created friendship record (status: pending).

### Get Friends
- **URL:** `GET /friendships`
- **Function:** Gets a list of all accepted friends for the current user.
- **Response:** Array of user objects.

### Get Pending Requests
- **URL:** `GET /friendships/requests`
- **Function:** Gets all pending incoming friend requests.
- **Response:** Array of friendship request objects.

### Respond to Request
- **URL:** `PATCH /friendships/requests/:id`
- **Function:** Accepts or declines a friend request. (`:id` is the friendship record ID)
- **Request Body:**
  ```json
  {
    "status": "accepted" // or "declined"
  }
  ```

### Remove Friend
- **URL:** `DELETE /friendships/:id`
- **Function:** Unfriends a user.

---

## 4. Groups (`/groups`)

### Create Group
- **URL:** `POST /groups`
- **Function:** Creates a new ledger group and assigns the creator as an admin.
- **Request Body:**
  ```json
  {
    "name": "Goa Trip",
    "description": "Fun times",
    "currency": "NPR" // Optional
  }
  ```
- **Response:** Group object containing `invite_code` and `invite_qr_url`.

### Get My Groups
- **URL:** `GET /groups`
- **Function:** Retrieves all active groups the user is a part of.
- **Response:** Array of group objects.

### Get Group Details
- **URL:** `GET /groups/:id`
- **Function:** Gets details of a specific group.

### Join Group (via Code)
- **URL:** `POST /groups/join`
- **Function:** Joins a group using a generated 8-character code.
- **Request Body:**
  ```json
  {
    "invite_code": "A1B2C3D4"
  }
  ```

### Add Friend to Group Directly
- **URL:** `POST /groups/:id/members`
- **Function:** Adds an accepted friend directly to the group without needing an invite code.
- **Request Body:**
  ```json
  {
    "user_id": "uuid-of-friend"
  }
  ```

### Get Group Members
- **URL:** `GET /groups/:id/members`
- **Function:** Returns all active members of the group.

### Remove Member
- **URL:** `DELETE /groups/:id/members/:userId`
- **Function:** Removes a member. (Requires Admin role or self-removal).

### Archive/Delete Group
- **URL:** `DELETE /groups/:id`
- **Function:** Soft-deletes the group.

---

## 5. Expenses (`/expenses`)

### Create Expense
- **URL:** `POST /expenses`
- **Function:** Records a new expense. For Offline-First, the frontend should generate and pass the `id`. For P2P expenses (no group), omit the `group_id`.
- **Request Body:**
  ```json
  {
    "id": "generated-uuid-by-client", // Optional
    "group_id": "uuid-of-group",      // Optional (omit for P2P)
    "amount": 1000,
    "description": "Dinner",
    "category": "food",               // Optional
    "split_mode": "equal",            // 'equal', 'exact', 'percentage', 'chaos_roulette'
    "splits": [
      { "user_id": "user1-id" },
      { "user_id": "user2-id" }
    ]
  }
  ```
- **Response:** Returns the saved expense and its splits.

### Get Expenses
- **URL:** `GET /expenses?groupId=xxx`
- **Function:** Gets all expenses for a group. Omit `groupId` query parameter to get all P2P expenses involving the user.
- **Response:** Array of expense objects including their `expense_splits`.

### Update Expense
- **URL:** `PATCH /expenses/:id`
- **Function:** Edits an expense (only allowed by the creator). Uses `version` for offline conflict resolution.
- **Request Body:**
  ```json
  {
    "description": "Updated Dinner",
    "version": 2,
    "is_deleted": false
  }
  ```

---

## 6. Settlements (`/settlements`)

### Record Settlement
- **URL:** `POST /settlements`
- **Function:** Records a payment from one user to another. Omit `group_id` for P2P settlements.
- **Request Body:**
  ```json
  {
    "id": "generated-uuid-by-client", // Optional
    "group_id": "uuid-of-group",      // Optional (omit for P2P)
    "payer_id": "user-paying-id",
    "payee_id": "user-receiving-id",
    "amount": 500,
    "status": "confirmed",            // 'pending', 'confirmed', 'rejected'
    "esewa_transaction_id": "00P4F2"  // Optional
  }
  ```

### Get Settlements
- **URL:** `GET /settlements?groupId=xxx`
- **Function:** Gets all settlements for a group, or P2P settlements if `groupId` is omitted.
- **Response:** Array of settlements.

---

## 7. Balances & Optimization (`/balances`)

### Get Raw Group Balances
- **URL:** `GET /balances/groups/:id`
- **Function:** Gets the raw total balance of each user in a group (e.g. +500, -250, -250).
- **Response:**
  ```json
  [
    {
      "userId": "uuid",
      "displayName": "John",
      "netBalance": 500
    }
  ]
  ```

### Get Optimized Settlements (Greedy Algorithm)
- **URL:** `GET /balances/groups/:id/optimized`
- **Function:** Runs the greedy algorithm to determine exactly who should pay whom to settle all debts with the minimum number of transactions.
- **Response:**
  ```json
  [
    {
      "payerId": "uuid-1",
      "payerName": "Alice",
      "payeeId": "uuid-2",
      "payeeName": "Bob",
      "amount": 250
    }
  ]
  ```


Endpoint: PATCH https://evenout-ilq1.onrender.com/api/v1/users/me Headers: Authorization: Bearer <your_access_token>

Example 1: Updating EVERYTHING
```
json
{
  "display_name": "Sann2sh",
  "phone_number": "+9779800000000",
  "avatar_url": "https://example.com/my-avatar.png"
}
Example 2: Updating ONLY the Phone Number (Partial Update)
```json
{
  "phone_number": "+9779800000000"
}

```
Notice how you completely leave out display_name and avatar_url? The backend is smart enough to ignore them and leave your existing name and avatar untouched in the database.

Example 3: Updating ONLY the Avatar
```json
{
  "avatar_url": "https://example.com/new-avatar.png"
}
```


New/Updated Endpoints
PATCH /api/v1/users/me — Now also accepts username
```
json
{
  "username": "sann2sh",
  "display_name": "Sann",
  "phone_number": "+977980000000",
  "avatar_url": "https://..."
}
```
Username rules: 3–50 chars, only letters, numbers, underscores (sann_2sh ✅, sann 2sh ❌)
If username is already taken, returns 409 Conflict with a clear error message.


GET /api/v1/users/search?query=sann — New search endpoint

Searches by both username AND display_name (case-insensitive).
Excludes yourself from results.
Returns up to 20 matches: [{ id, username, display_name, avatar_url }]




## 4. Test Case B: Parse via Public Image URL

*This mirrors exactly what the mobile app does when uploading to Supabase Storage first and sending the URL to NestJS.*

1. Create a new request in Postman:
   - **Method**: `POST`
   - **URL**: `{{baseUrl}}/expenses/parse-receipt`
   - **Auth**: `Bearer Token` -> `{{token}}`
2. Select the **Body** tab:
   - Choose **raw** and set the format to **JSON**.
   - Provide the public URL of the receipt image:
     ```json
     {
       "imageUrl": "https://raw.githubusercontent.com/tesseract-ocr/tesseract/main/testing/eurotext.png"
     }
     ```
3. Click **Send**!

### Expected Result
The backend downloads the image from the URL, sends it base64-encoded to Claude, and returns the structured JSON of items.

---

## 5. Test Case C: Save Expense with Receipt Attachment

After parsing the receipt, the user assigns the dishes/items on the UI and confirms the expense. When saving, the client submits the expense along with the `receipt_url` and `parsed_items`.

1. Create a new request in Postman:
   - **Method**: `POST`
   - **URL**: `{{baseUrl}}/expenses`
   - **Auth**: `Bearer Token` -> `{{token}}`
2. Select the **Body** tab -> **raw (JSON)**:
   ```json
   {
     "id": "a3bb98d2-441a-4d92-9335-bf4788c2be0f",
     "group_id": "<YOUR_GROUP_ID>",
     "amount": 1450,
     "description": "Dinner at Roadhouse",
     "split_mode": "exact",
     "splits": [
       { "user_id": "<YOUR_USER_ID>", "amount": 750 },
       { "user_id": "<FRIEND_USER_ID>", "amount": 700 }
     ],
     "receipt_url": "https://your-supabase-bucket.supabase.co/storage/v1/object/public/receipts/roadhouse_dinner.jpg",
     "parsed_items": [
       {
         "name": "Margarita Pizza",
         "quantity": 1,
         "unit_price": 750.00,
         "line_total": 750.00
       },
       {
         "name": "Everest Beer",
         "quantity": 2,
         "unit_price": 350.00,
         "line_total": 700.00
       }
     ]
   }
   ```
3. Click **Send**!






### Backend (NestJS)

#### [NEW] Firebase Service Integration
- Install dependencies: `firebase-admin`, `@nestjs/schedule`
- Create `FirebaseModule` and `FirebaseService` to initialize the Admin SDK using your service account credentials.

#### [MODIFY] Users Module
- Add endpoint `PATCH /users/fcm-token` to allow the Flutter frontend to update the `fcm_token` column in the `users` table whenever the device token refreshes.

#### [NEW] Nudges Module (Phase 2B - User Triggered)
- Create `NudgesController` with `POST /nudges/send`.
- Validates the request (ensures the requester is actually owed money by the target).
- Selects a random, quirky template (e.g., *"Did you forget your wallet in 2012? Pay [Name] Rs. 500!"*).
- Dispatches the push notification via `FirebaseService`.

#### [NEW] Cron / Scheduler Module (Phase 2A - Periodic)
- Create `ScheduleModule` using `@nestjs/schedule`.
- Implement a `@Cron()` job that runs daily.
- It will query the `peer_balances` SQL view. If it finds debts older than a specified threshold, it automatically triggers a reminder notification to the debtor's `fcm_token`.

---
### Frontend (Flutter App)

Even though I am strictly managing the backend code, here is exactly what you will need to build in the Flutter frontend:

#### 1. Firebase Setup
- Go to the Firebase Console -> Add Project -> "EvenOut".
- Register your Android app (download `google-services.json` into `android/app/`).
- Register your iOS app (download `GoogleService-Info.plist` into `ios/Runner/`).

#### 2. Install Packages
```yaml
dependencies:
  firebase_core: ^latest
  firebase_messaging: ^latest
  flutter_local_notifications: ^latest
```

#### 3. Token Registration Flow
On app startup (after a user logs in), run this logic:
1. Request notification permissions: `FirebaseMessaging.instance.requestPermission()`
2. Get the token: `String? token = await FirebaseMessaging.instance.getToken();`
3. Send this token to your backend via the new `PATCH /api/v1/users/fcm-token` API.

#### 4. Handling Notifications
- **Foreground**: Listen to `FirebaseMessaging.onMessage` and display a local popup or snackbar.
- **Background/Terminated**: Define a top-level `@pragma('vm:entry-point')` function for `FirebaseMessaging.onBackgroundMessage` so the OS can display the standard system notification tray.

#### 5. UI Implementation
- On the "Balances" screen, next to any user who owes you money, add a "Nudge" (🔔) button.
- Tapping it calls `POST /api/v1/nudges/send` with the debtor's `user_id`.