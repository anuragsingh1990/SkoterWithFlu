# API Initialization Flow for Android Home Screen

This document details the concurrent network APIs triggered when the user lands on the Home Screen (`HomeDashBoardActivity` + `HomeFragment`) for the `Scooternorway-PublicApp`. 

---

### 1. FCM Token Registration
*   **Trigger:** On `onCreate` (`HomeDashBoardActivity`) and `onCreateView` (`HomeFragment`).
*   **Endpoint:** `POST {BASE_URL}/public-app/push-token`
*   **Purpose:** Register the device token with the backend to receive push alerts (SOS, alarms).
*   **Response:** HTTP 200 OK standard response.

### 2. Global Notification Unread Count
*   **Trigger:** On `onResume` (`HomeFragment`).
*   **Endpoint:** `GET {BASE_URL}/public-app/notifications/global/unread-count?lat={lat}&lng={lng}`
*   **Purpose:** Checks for unread SOS, alarms, or club alerts near the user. Renders a red numeric badge over the notification bell icon.
*   **Response:** `{ "data": { "unreadCount": int } }`

### 3. Active Premium Membership
*   **Trigger:** In `fetchResponse()` inside `HomeFragment.onViewCreated()`.
*   **Endpoint:** `GET {MEMBERSHIP_BASE_URL}/membership/get-active-premium-membership/{userId}`
*   **Purpose:** Checks if the user is a premium member to toggle the UI state (e.g., hiding the Upgrade Card, showing expiry dates, enabling/disabling "Friends" features).
*   **Response:** `{ "data": { "isActiveMember": bool, "formattedValidDateUntil": string } }`

### 4. User Dashboard (Feeds & Stats)
*   **Trigger:** In `fetchResponse()` inside `HomeFragment`.
*   **Endpoint:** `GET {BASE_URL}/public-app/workouts/for-user/{userId}`
*   **Purpose:** Retrieves the user's historical workout metrics to calculate total distance, total time, last ride stats, and lists recent feeds/workouts on the dashboard.
*   **Response:** List of workout models mapped to `EventAndRecentFeeds` containing `publisherFullname`, `startTime`, `activity`, `distance`.

### 5. Club Events
*   **Trigger:** In `fetchResponse()` inside `HomeFragment`.
*   **Endpoint:** `GET {BASE_URL}/public-app/sync/events`
*   **Purpose:** Retrieves the list of upcoming club events. The UI parses out expired events and displays valid ones horizontally alongside the recent feeds.
*   **Response:** List of event models mapped to `EventAndRecentFeeds` containing `id`, `name`, `startDate`, `endDate`, `location`, `ticketPrice`, `maxAttendees`.

### 6. Friends List
*   **Trigger:** In `fetchResponse()` inside `HomeFragment`.
*   **Endpoint:** `GET {BASE_URL}/friends`
*   **Purpose:** Displays the total friend count and renders the profile pictures of the top 3 friends using Glide overlapping circles in the UI header.
*   **Response:** List of friend profiles containing `imagePath`.

### 7. Friend Requests
*   **Trigger:** In `fetchResponse()` inside `HomeFragment`.
*   **Endpoint:** `GET {BASE_URL}/friends/requests`
*   **Purpose:** Checks for pending incoming friend requests to display a red notification badge on the friends icon.
*   **Response:** List of request models, filtered locally by `isIncoming`.

### 8. Snow Conditions
*   **Trigger:** In `initializeLocationComponent()` after successful GPS location resolution.
*   **Endpoint:** `GET {BASE_URL}/snow-conditions?lat={lat}&lng={lng}`
*   **Purpose:** Displays live weather conditions, local snow depth (cm), and avalanche risk warnings (1-5 scale) mapped to specific imagery based on the user's current GPS location.
*   **Response:** `SnowConditionsData` containing `weather`, `snow`, and `avalanche` sub-models.

### 9. Fetch All Clubs (System Data Sync)
*   **Trigger:** In `checkLocationPermission()` inside `HomeFragment`. **Crucially, this is only called if `vmClientRealm.getAllClients()` returns an empty list.**
*   **Endpoint:** `GET {BASE_URL}/public-app/sync/system-data`
*   **Purpose:** Initial population of the master club list to configure geofencing.

---

### System API and Realm DB Functional Explanation
The `clubRequestUser()` API acts as a heavy "System Sync" endpoint that downloads the complete structural data of the entire application (Clubs/Clients, Areas, Regions, Geolocation coordinates). 
Because this data is large, highly static, and necessary for offline operation (such as offline map navigation and offline geofencing alerts while riding out of cell service in the wilderness), it is cached aggressively in the local **Realm Database**.

By checking `if (vmClientRealm.getAllClients().isEmpty())` on startup, the Home Screen behaves as an "Offline-First" dashboard. It prevents redownloading massive static system payloads on every launch, instantly spins up the local Geofencing observers using cached lat/lng coordinates, and ensures the app is fully functional for users opening the app in regions with spotty internet connections.
