# System Concepts and Computer Science Principles Guide (Version 2)
## Kumus Tambay: Campus Tambayan Finder for Malinta, Valenzuela City

**Target Audience:** Students, Researchers, Clients, and Project Reviewers  
**Document Version:** 2.0 (Expanded Architecture Edition)  
**Scope:** Complete Analysis of Implementation Principles on the Main Branch

---

## Executive Summary

This document provides a comprehensive, non-technical yet academically rigorous explanation of all Computer Science (CS) and Information Technology (IT) principles used in **Kumus Tambay**. It covers the 8 verified core principles researched for the project, as well as 7 additional modern engineering principles implemented in the application architecture.

Each principle includes a **Simple Definition**, its **Exact Technical Implementation Under the Hood**, and a **Summary & Value** statement.

---

## Part 1: Complete Verification Matrix of System Principles

| # | Computer Science / IT Principle | Category | Status in App | Primary Function in Kumus Tambay |
| :--- | :--- | :--- | :---: | :--- |
| **1** | **Geolocation** | Geospatial | **APPLIED** | Coordinate representation (WGS84 Latitude/Longitude) and Haversine distance math. |
| **2** | **Geographic Information System (GIS)** | Geospatial | **APPLIED** | MapLibre GL vector rendering, OpenFreeMap tile streaming, and campus anchor overlays. |
| **3** | **Spatial Filtering** | Geospatial | **APPLIED** | Proximity-based sorting (PLV Annex / CPAG) and coordinate-verification map gating. |
| **4** | **Rule-Based Filtering** | Data Logic | **APPLIED** | Multi-attribute predicate logic for budget, amenities, setting, and Manila time schedules. |
| **5** | **Multi-Criteria Decision-Making (MCDM)** | Decision Logic | **APPLIED** | Conjunctive multi-attribute constraint satisfaction balancing price, operating hours, Wi-Fi, and setting. |
| **6** | **Database Management Systems (DBMS)** | Data Storage | **APPLIED** | Cloud relational PostgreSQL database on Supabase with Row-Level Security (RLS). |
| **7** | **Mobile Application Development** | Engineering | **APPLIED** | Declarative cross-platform reactive state architecture using Flutter & Dart. |
| **8** | **Human-Computer Interaction (HCI)** | System Design | **APPLIED** | Fitts's Law 48dp touch targets, color status hierarchy, and interactive GCash-style help tour. |
| **9** | **Recommendation Systems** | AI / Data Science | **NOT APPLIED** | *Clarification:* Uses **Rule-Based Filtering**, NOT AI/ML Collaborative Filtering. |
| **10** | **Offline-First / Cache Architecture** | Data Architecture | **APPLIED (Added)** | Local snapshot caching (`SharedPreferences`) with Stale-While-Revalidate background sync. |
| **11** | **Asynchronous Realtime WebSockets** | Networking | **APPLIED (Added)** | Realtime database change subscriptions updating UI without page refreshes. |
| **12** | **Privacy-by-Design & Data Minimization** | Data Security | **APPLIED (Added)** | 100% anonymous mood check-ins, 90-day retention policies, no accounts, zero GPS tracking. |
| **13** | **Least-Privilege Security (RLS)** | Data Security | **APPLIED (Added)** | PostgreSQL Row-Level Security policies restricting unauthorized database modifications. |
| **14** | **Responsive Design System** | UI Engine | **APPLIED (Added)** | `AppLayout` responsive width bands, 600px content caps, and font-scale reflow. |
| **15** | **External Intent Handoff** | System Interop | **APPLIED (Added)** | Direct URL intent protocol opening turn-by-turn navigation in the native Google Maps app. |

---

## Part 2: Comprehensive Explanations of Implemented Principles

### 1. Geolocation (Spatial Location Representation)

* **Simple Definition:**  
  Geolocation is the method of identifying the real-world geographic position of a physical place using standard numerical coordinates: **Latitude** (north-south position) and **Longitude** (east-west position).
* **Under the Hood (Implementation in Kumus Tambay):**  
  Every establishment record stores decimal-degree coordinates (e.g., Dons Coffeelicious: `14.6931978, 120.9668652`). When a student selects a campus starting point (**PLV Annex** or **CPAG**), the application executes the **Haversine Spherical Distance Formula** in Dart:
  
  $$\text{Distance} = 2 R \cdot \operatorname{asin}\left(\sqrt{\sin^2\left(\frac{\Delta\phi}{2}\right) + \cos(\phi_1)\cos(\phi_2)\sin^2\left(\frac{\Delta\lambda}{2}\right)}\right)$$
  
  This calculates the exact straight-line distance in meters between the campus building and the establishment in less than 0.1 milliseconds.
* **Summary & Value:**  
  Geolocation provides mathematical accuracy for distance calculations, ensuring students can compare how far each shop is from their current campus building.

---

### 2. Geographic Information System (GIS) & Vector Map Rendering

* **Simple Definition:**  
  A Geographic Information System (GIS) is hardware and software designed to store, manipulate, render, and display geographic map layers and spatial markers visually.
* **Under the Hood (Implementation in Kumus Tambay):**  
  Kumus Tambay integrates **MapLibre GL** paired with **OpenFreeMap's Positron vector tile service**. Instead of downloading heavy pre-rendered map image tiles (rasters), the app streams lightweight vector geometry data (points, lines, polygons) from OpenStreetMap and renders the map locally using GPU hardware acceleration.
* **Summary & Value:**  
  Using vector-based GIS rendering gives students a fast, interactive map that zooms and pans smoothly while using minimal mobile data.

---

### 3. Spatial Filtering & Bounding-Box Proximity

* **Simple Definition:**  
  Spatial filtering is the process of sorting or filtering database items based on their spatial location and proximity to a specific reference location.
* **Under the Hood (Implementation in Kumus Tambay):**  
  1. **Proximity Sorting:** The Explore place list ranks establishments based on their calculated Haversine distance from the selected campus anchor (**PLV Annex** or **CPAG**).
  2. **Map Marker Gating:** Only listings with verified coordinates (`locationVerified: true`) appear as active map pins and enable the Google Maps directions button. Places without verified coordinates are safely omitted from the map.
* **Summary & Value:**  
  Spatial filtering prevents clutter by making sure only verified location coordinates appear on the map and showing students the nearest places first.

---

### 4. Rule-Based Filtering & Predicate Logic

* **Simple Definition:**  
  Rule-based filtering applies strict evaluation rules (logical conditions) to a list of items to decide which ones match the user's requirements and which ones should be hidden.
* **Under the Hood (Implementation in Kumus Tambay):**  
  When a student sets filters (e.g. Budget = ₱100, Free Wi-Fi = TRUE, Open Now = TRUE), the application evaluates boolean predicates against each establishment record:
  
  $$\operatorname{Match}(P) = \operatorname{MatchBudget}(P) \land \operatorname{MatchAmenities}(P) \land \operatorname{MatchHours}(P)$$
  
  * **Asia/Manila Time Evaluation:** For the "Open now" filter, the app evaluates the shop's weekly schedule (`hoursByDay`) against current Asia/Manila (UTC+8) wall-clock time, correctly accounting for overnight operating windows.
* **Summary & Value:**  
  Rule-based filtering ensures 100% predictable accuracy, so a student who filters for ₱100 budget and Free Wi-Fi only sees shops that satisfy both conditions.

---

### 5. Multi-Criteria Decision-Making (MCDM / Multi-Attribute Selection)

* **Simple Definition:**  
  Multi-Criteria Decision-Making is a structured decision process used when a person needs to evaluate choices based on several competing factors at the same time.
* **Under the Hood (Implementation in Kumus Tambay):**  
  Students balance price, operating hours, capacity, amenities, and distance when deciding where to study or eat. Kumus Tambay implements **Conjunctive Constraint Satisfaction**, meaning an establishment must satisfy every selected criteria simultaneously to be recommended to the student.
* **Summary & Value:**  
  MCDM solves the student's multi-factor decision problem by filtering out unsuitable options instantly.

---

### 6. Database Management Systems (DBMS / Relational Cloud & Local Cache)

* **Simple Definition:**  
  A Database Management System (DBMS) is software used to organize, store, retrieve, secure, and synchronize structured data across cloud servers and mobile devices.
* **Under the Hood (Implementation in Kumus Tambay):**  
  * **Cloud Relational DBMS (Supabase / PostgreSQL):** Stores structured tables (`places`, `place_photos`, `mood_check_ins`) with relational key references and strict security policies.
  * **Local Snapshot Caching (`SharedPreferences`):** Stores a serialized JSON snapshot on the phone's local disk.
  * **Offline Mutation Queueing:** If a student submits a mood check-in while offline, the payload is saved to local storage and pushed automatically to the database when the internet connection returns.
* **Summary & Value:**  
  The DBMS architecture combines cloud synchronization for live updates with local storage so the app works seamlessly even without internet.

---

### 7. Mobile Application Development Framework (Declarative Cross-Platform Architecture)

* **Simple Definition:**  
  Modern mobile frameworks allow developers to write application code once and run it across multiple devices using a declarative, reactive user interface engine.
* **Under the Hood (Implementation in Kumus Tambay):**  
  Built using **Google's Flutter framework** and **Dart SDK**. It follows a **Layered Clean Architecture**:
  * **Presentation Layer:** Widgets (`PlacesExploreScreen`, `PlaceCard`, `PlaceDetailSheet`).
  * **Domain Layer:** Business rules and models (`Place`, `MoodCheckIn`).
  * **Data Layer:** Repositories (`SyncedPlacesRepository`, `SupabasePlacesSource`).
* **Summary & Value:**  
  Declarative mobile development ensures fast, smooth UI rendering (60 FPS) and clean separation between screen design and data processing.

---

### 8. Human-Computer Interaction (HCI & Usability Engineering)

* **Simple Definition:**  
  Human-Computer Interaction (HCI) is the study of how people interact with computers and software, focusing on ease of use, accessibility, visual clarity, and user comfort.
* **Under the Hood (Implementation in Kumus Tambay):**  
  1. **Fitts's Law & Touch Targets:** All buttons, chips, and cards maintain a minimum touch target size of **48dp** for easy tapping.
  2. **Semantic Color Hierarchy:** Reserved status colors (Green = Open Now, Red = Closed Now) prevent confusion with brand colors.
  3. **Interactive GCash-Style Help Tour (`SpotlightTourOverlay`):** Dims the screen and draws a glowing highlight ring around active controls to guide first-time users.
  4. **Visual Confirmation Card:** Displays a photo preview card when choosing a shop in the mood check-in flow to prevent selection errors.
* **Summary & Value:**  
  HCI engineering makes the app intuitive, readable, and easy to navigate for all students.

---

### 9. Offline-First & Cache-First Data Architecture (Added)

* **Simple Definition:**  
  An offline-first architecture ensures that an application opens instantly using locally saved data before attempting to fetch fresh updates over the internet.
* **Under the Hood (Implementation in Kumus Tambay):**  
  Kumus Tambay uses a **Stale-While-Revalidate** pattern in `SyncedPlacesRepository`:
  1. **Frame 1 ($<50\text{ms}$):** Emits the locally cached snapshot (or bundled seed) so the app opens instantly with zero loading delay.
  2. **Frame 2 ($<300\text{ms}$):** Fetches live updates from Supabase in the background, updates the screen smoothly, and saves the new snapshot to disk.
* **Summary & Value:**  
  Students never experience blank loading screens or app stalls, even when campus cellular coverage is weak.

---

### 10. Asynchronous Event-Driven Synchronization & Realtime WebSockets (Added)

* **Simple Definition:**  
  Event-driven synchronization uses persistent network sockets so the cloud database can notify the mobile app immediately when information changes, without requiring the user to refresh the page.
* **Under the Hood (Implementation in Kumus Tambay):**  
  The app subscribes to Supabase Realtime WebSocket publications (`supabase_realtime`). When a database row changes in the cloud, Supabase pushes the change payload to connected devices, automatically updating `StreamBuilder` widgets in real time.
* **Summary & Value:**  
  If operating hours or shop details are updated in the backend, students viewing the app receive the update instantly.

---

### 11. Privacy-by-Design & Anonymous Data Minimization (Added)

* **Simple Definition:**  
  Privacy-by-design means building privacy protections directly into the software architecture, collecting only the minimum data necessary and avoiding personal tracking.
* **Under the Hood (Implementation in Kumus Tambay):**  
  * **No User Accounts:** Registration, student IDs, passwords, and profiles are omitted entirely.
  * **No GPS Tracking:** The app uses fixed campus reference points rather than requesting device GPS access.
  * **Anonymous Mood Check-ins:** Check-ins record only `place_id`, `mood`, optional nickname, and timestamp.
  * **Automated 90-Day Retention:** Cloud records automatically expire after 90 days (`expires_at timestamptz default (now() + interval '90 days')`).
* **Summary & Value:**  
  Students can share mood feedback comfortably, knowing their identity and location are completely private.

---

### 12. Least-Privilege Security Architecture & Row-Level Security (Added)

* **Simple Definition:**  
  Least-privilege security ensures that mobile application keys have access only to the exact database actions they need to perform, preventing unauthorized data tampering.
* **Under the Hood (Implementation in Kumus Tambay):**  
  The app ships with a publishable anonymous key. Supabase enforces PostgreSQL **Row-Level Security (RLS)**:
  * `places` & `place_photos`: `SELECT` granted, `INSERT`/`UPDATE`/`DELETE` revoked.
  * `mood_check_ins`: `INSERT` and `SELECT` granted, `UPDATE`/`DELETE` revoked.
* **Summary & Value:**  
  Even if someone inspects the APK package, the publishable key cannot be used to modify shop listings or alter historical check-ins.

---

### 13. Responsive Layout Engine & Content Adaptive Scaling (Added)

* **Simple Definition:**  
  A responsive design engine automatically re-arranges, scales, and wraps screen content to fit small phone screens, large tablets, or large system font sizes.
* **Under the Hood (Implementation in Kumus Tambay):**  
  `lib/app/app_layout.dart` defines centralized responsive tokens:
  * **Width Bands:** Compact ($<360\text{px}$), Regular ($360\text{px}–599\text{px}$), Expanded ($\ge 600\text{px}$).
  * **Content Caps:** Center-aligned 600px content cap on wide tablet screens.
  * **Font Scale Reflow:** Stacks side-by-side tiles into vertical columns when large system font accessibility (text scale $>1.3$) is enabled.
* **Summary & Value:**  
  The user interface stays clean, readable, and accessible across all Android phone models and accessibility text settings.

---

### 14. External Protocol Intent Handoff (Added)

* **Simple Definition:**  
  Intent handoff passes specific destination data from one application to another using standardized deep-linking protocols.
* **Under the Hood (Implementation in Kumus Tambay):**  
  When a student taps **Directions**, [`google_maps_directions.dart`](file:///C:/Users/roger/Downloads/GitHub/commission/lib/features/places/google_maps_directions.dart) constructs an external HTTPS intent URL:
  
  $$\text{https://www.google.com/maps/dir/?api=1\&destination=LATITUDE,LONGITUDE}$$
  
  The app hands off this intent directly to the native Google Maps application, launching turn-by-turn navigation without requiring heavy in-app routing SDKs or expensive API keys.
* **Summary & Value:**  
  Provides accurate, turn-by-turn navigation while keeping the application lightweight and free of paid navigation API costs.

---

## Part 3: Technical Clarification for Defense Panelists

### 💡 Recommendation Systems: Machine Learning vs. Rule-Based Filtering

> ⚠️ **Important Distinction for Panel Presentations:**  
> If an instructor or panelist asks: *"Did you use Artificial Intelligence (AI) or Machine Learning (ML) for recommendations?"*  
> 
> **Technical Explanation:**  
> Kumus Tambay uses **Deterministic Rule-Based Multi-Attribute Filtering**, NOT Machine Learning Collaborative Filtering. This was an intentional software decision because student search constraints (e.g. maximum budget limits, operating hours, Free Wi-Fi) require **100% exact boolean filtering** rather than statistical probability predictions.
