# Urban Eye — Flutter app (Sprint 1 → Sprint 4)

Civic issue reporting app for Kathmandu Metropolitan City.
Citizens report problems (parking, waste, street lights, roads, water & drainage,
illegal construction); each report is routed automatically to the right
department admin, worked on by field workers, and tracked on a status timeline.

* **Architecture:** MVVM + Repository (same pattern as the AI39A reference repo)
  `View → ViewModel (ChangeNotifier + Provider) → Repo (abstract) → RepoImpl (Firebase)`
* **Database / backend:** Firebase Auth (phone OTP + email), Cloud Firestore,
  Firebase Storage, Firebase Cloud Messaging, one Cloud Function, Trigger Email extension
* **Scope:** only the 42 user stories planned for Sprints 1–4 in `UrbanEye.xlsx`.

---

## 1. Folder structure

```
lib/
├── main.dart                 MultiProvider: every Repo + ViewModel is registered here
├── firebase_options.dart     placeholder → replace with `flutterfire configure`
├── constants/                colours, theme, categories (US-08), statuses, rules
├── model/                    UserModel, StaffModel, ReportModel, TimelineEntry, ...
├── repository/               one abstract repo + one Firebase impl per feature
│   ├── auth_repo(.dart|_impl)          US-01, US-02
│   ├── report_repo(.dart|_impl)        citizen reporting (US-05…US-13, US-16…US-18, ...)
│   ├── feed_repo(.dart|_impl)          US-14, US-58
│   ├── admin_repo(.dart|_impl)         dashboards + admin actions
│   ├── staff_repo(.dart|_impl)         US-65, US-66
│   ├── routing_repo(.dart|_impl)       US-67, US-68
│   ├── field_worker_repo(.dart|_impl)  US-71
│   ├── schedule_repo(.dart|_impl)      US-25, US-26
│   ├── notification_repo(.dart|_impl)  US-63
│   └── report_status_helper.dart       shared status-change logic (timeline + notify)
├── services/                 device helpers: GPS, OCR, watermark, notifications, priority
├── viewmodel/                one ViewModel per feature (loading / error / data)
└── view/                     screens, one folder per feature
    ├── splash/               session check + role router (US-01.4, US-02.2)
    ├── authentication/       phone OTP, OTP, profile setup, staff login
    ├── citizen/              citizen home (bottom navigation)
    ├── report/               category → form → map pin → success, detail, track
    │   └── widgets/          one widget per category-specific feature
    ├── feed/                 public feed + filter + upvote
    ├── my_reports/
    ├── schedule/             collection schedule (citizen + Waste Admin)
    ├── notification/         notification centre + bell
    ├── admin/
    │   ├── dashboards/       one file per department dashboard (6 files)
    │   └── widgets/          shared dashboard layout, filters, assign / reject
    ├── staff/                add / edit / deactivate / replace admins & field workers
    ├── super_admin/          all reports, departments, admins
    ├── field_worker/         tasks + task detail
    ├── profile/
    └── common/               shared widgets, RoleGuard (US-02.3)
functions/index.js            Cloud Function: sends a push for each notification (US-63)
firestore.rules               role-based security rules (US-02.3 / US-02.4)
storage.rules
test/urban_eye_logic_test.dart  logic tests (no Firebase needed)
```

---

## 2. What is in each sprint

Every file starts with a comment naming the user stories it implements, so you can
search the project for `US-15` (for example) and find all of its code.

### Sprint 1
| Story | Feature | Main files |
|---|---|---|
| US-01 | OTP login & registration (SMS ≤60 s, expires 5 min, max 3 wrong tries, stays logged in) | `view/authentication/phone_login_screen.dart`, `otp_screen.dart`, `profile_setup_screen.dart`, `viewmodel/auth_view_model.dart`, `repository/auth_repo_impl.dart` |
| US-02 | Role-based login (Citizen, Field Worker, Dept Admin, Super Admin) | `view/splash/role_router.dart`, `view/common/role_guard.dart`, `view/authentication/staff_login_screen.dart`, `firestore.rules` |
| US-05 | Photo / video upload (≤5 photos, 5 MB, or 1 video ≤30 s; compressed) | `view/report/widgets/media_picker_section.dart`, `viewmodel/report_view_model.dart`, `services/media_check_service.dart` |
| US-06 | Auto GPS location (lat, lng, ward, address; GPS-off handling) | `view/report/widgets/location_section.dart`, `services/location_service.dart` |
| US-07 | Manual pin drop on map (OpenStreetMap, boundary warning) | `view/report/map_picker_screen.dart` |
| US-08 | Category & sub-category | `constants/report_categories.dart`, `view/report/select_category_screen.dart`, `widgets/sub_category_selector.dart` |
| US-11 | Tracking ID `UE-<CAT>-<YEAR>-<NUMBER>` + search | `report_repo_impl.dart → generateTrackingId`, `report_success_screen.dart`, `track_report_screen.dart` |
| US-31 | Report street light fault (exposed wire = urgent) | `widgets/streetlight_fields.dart`, `report_categories.dart` |
| US-36 | Report potholes / cracks / damaged road | `report_categories.dart`, `create_report_screen.dart` |
| US-56 | Priority score (urgency, severity, reporters, upvotes) | `services/priority_service.dart`, `viewmodel/report_filter.dart` |
| US-63 | Push notification on every status change + notification centre | `services/push_notification_service.dart`, `services/local_notification_service.dart`, `repository/notification_repo_impl.dart`, `view/notification/`, `functions/index.js` |
| US-65 | Add department admin by email (validation, no duplicates, invitation email) | `view/staff/staff_form_screen.dart`, `repository/staff_repo_impl.dart` |

### Sprint 2
| Story | Feature | Main files |
|---|---|---|
| US-09 | Anonymous reporting (public sees "Anonymous Citizen", admins can still see reporter) | `create_report_screen.dart`, `report_repo_impl.dart` (private sub-document), `admin_report_detail_screen.dart` |
| US-12 | Status timeline (date, time, who; reject reason) | `view/common/widgets/status_timeline.dart`, `repository/report_status_helper.dart` |
| US-14 | Public feed, name or anonymous, filters (category, ward, status) | `view/feed/public_feed_screen.dart`, `feed/widgets/feed_filter_sheet.dart`, `repository/feed_repo_impl.dart` |
| US-15 | Parking Admin dashboard | `view/admin/dashboards/parking_admin_dashboard.dart` |
| US-17 | Parking violation type | `view/report/widgets/parking_fields.dart` |
| US-22 | Waste Admin dashboard | `view/admin/dashboards/waste_admin_dashboard.dart` |
| US-23 | Report garbage pile / overflowing bin | `report_categories.dart` (waste sub-categories) |
| US-35 | Road Admin dashboard (sort by severity / upvotes) | `view/admin/dashboards/road_admin_dashboard.dart` |
| US-55 | Duplicate merging (same category, 50 m, 7 days) | `view/admin/duplicates_screen.dart`, `admin_repo_impl.dart → findDuplicates / mergeReports` |
| US-66 | Deactivate, replace, assign wards to admins | `view/staff/staff_list_screen.dart`, `staff_form_screen.dart`, `staff_repo_impl.dart` |

### Sprint 3
| Story | Feature | Main files |
|---|---|---|
| US-18 | Date / time / GPS / tracking-ID watermark; gallery photos >24 h rejected for parking | `services/watermark_service.dart`, `services/media_check_service.dart` |
| US-21 | Forward verified parking report to traffic police (email) | `admin_report_detail_screen.dart`, `traffic_police_settings_screen.dart`, `admin_repo_impl.dart → forwardToTrafficPolice` |
| US-25 | Ward-wise garbage collection schedule | `view/schedule/collection_schedule_screen.dart`, `manage_schedule_screen.dart`, `schedule_repo_impl.dart` |
| US-30 | Streetlight Admin dashboard | `view/admin/dashboards/streetlight_admin_dashboard.dart` |
| US-37 | Severity rating (Dangerous in red; admin can change) | `view/report/widgets/severity_selector.dart`, `report_card.dart`, `admin_report_detail_screen.dart` |
| US-41 | Water & Drainage Admin dashboard (urgent on top) | `view/admin/dashboards/water_admin_dashboard.dart` |
| US-42 | Report pipe leak / no supply / contaminated water | `report_categories.dart` |
| US-67 | Auto-forward new report to dept admin (email + dashboard + push) | `repository/routing_repo_impl.dart → forwardToAdmin` |
| US-71 | Field worker app: tasks, navigation, In Progress, after photo | `view/field_worker/`, `field_worker_repo_impl.dart`, `field_worker_view_model.dart` |

### Sprint 4
| Story | Feature | Main files |
|---|---|---|
| US-13 | Edit or withdraw while "Submitted" (same tracking ID) | `report_detail_screen.dart`, `report_repo_impl.dart → editReport / withdrawReport` |
| US-16 | Number plate OCR (Devanagari + English, editable, ≤5 s) | `services/ocr_service.dart`, `view/report/widgets/parking_fields.dart` |
| US-24 | Waste type tagging (multi-select, hazardous = high priority) | `view/report/widgets/waste_type_selector.dart` |
| US-26 | Collection-day reminder at 7:00 AM (on/off) | `services/local_notification_service.dart`, `schedule_view_model.dart`, `profile_screen.dart` |
| US-43 | Report blocked drain / open manhole (urgent, admin notified immediately) | `report_categories.dart`, `routing_repo_impl.dart` |
| US-47 | Construction Admin dashboard | `view/admin/dashboards/construction_admin_dashboard.dart` |
| US-48 | Report encroachment | `report_categories.dart` |
| US-58 | Upvote "I face this too" (one per user, raises priority) | `view/feed/widgets/upvote_button.dart`, `feed_repo_impl.dart → upvote` |
| US-68 | Auto-assignment by category + ward (default admin fallback, manual reassign) | `routing_repo_impl.dart → findAdminFor`, `super_admin/widgets/reassign_admin_sheet.dart` |
| US-69 | Super Admin copy of all reports with filters | `view/super_admin/all_reports_screen.dart`, `super_admin_view_model.dart` |
| US-73 | Bulk task assignment (one notification to the worker) | `department_dashboard_view.dart` (long-press), `admin_repo_impl.dart → bulkAssign` |

**Not included (planned for Sprint 5+):** Nepali/English toggle (US-03), spam limits (US-04),
offline save (US-10), repeat offenders (US-19), comments (US-59), confidential toggle (US-50),
truck tracking, map layers, AI detection, PDF export, analytics, etc.

---

## 3. Setup

### 3.1 Flutter
```bash
flutter pub get
```
The `android/` and `ios/` folders are included (app id `com.urbaneye.app`,
permissions for camera, location and notifications already added).

**iOS only:** ML Kit needs iOS 15.5. After the first `flutter run` on iOS,
open `ios/Podfile` and set `platform :ios, '15.5'`, then `cd ios && pod install`.

### 3.2 Firebase project
1. Create a Firebase project and run in this folder:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure        # choose Android + iOS, app id com.urbaneye.app
   ```
   This replaces `lib/firebase_options.dart` and creates `android/app/google-services.json`.
2. **Authentication** → enable **Phone** and **Email/Password**.
   For Phone auth on Android add your debug **SHA-1 and SHA-256**
   (`cd android && ./gradlew signingReport`) in Project settings.
   For testing without SMS, add test numbers under *Phone → Phone numbers for testing*
   (e.g. `+977 9800000001`, code `123456`).
3. **Firestore** and **Storage** → create them (region e.g. `asia-south1`), then deploy the rules:
   ```bash
   firebase deploy --only firestore:rules,storage
   ```
4. **Emails (US-21, US-65, US-67):** install the **"Trigger Email from Firestore"**
   extension, collection name `mail`, with any SMTP account (Gmail app password works).
5. **Push notifications (US-63):** needs the Blaze plan.
   ```bash
   cd functions && npm install && cd ..
   firebase deploy --only functions
   ```
   For iOS also upload an APNs key in Project settings → Cloud Messaging.

### 3.3 Create the first Super Admin
1. Firebase console → Authentication → *Add user* (email + password). Copy the **UID**.
2. Firestore → collection `users` → document id = that UID:
   ```json
   { "id": "<UID>", "name": "Super Admin", "email": "admin@urbaneye.np",
     "phone": "", "role": "super_admin", "isActive": true, "wards": [] }
   ```
3. Open the app → **Staff login** → log in.
   From *Admins* add one admin per department; each receives an invitation email,
   then uses **Staff login → First time? Activate account**.
   Department admins add their **field workers** the same way from their *Field workers* tab.
   The Waste Admin fills ward schedules from the calendar icon on the dashboard;
   the Parking Admin saves the traffic police email from the police icon.

### 3.4 Run
```bash
flutter run
flutter test        # logic tests, no Firebase needed
```

---

## 4. Firestore collections

| Collection | Purpose |
|---|---|
| `users/{uid}` | profile + role (citizen, field_worker, dept_admin, super_admin) |
| `staff/{email}` | invited admins / field workers, department, wards, active, default |
| `reports/{id}` | the report (public data only) |
| `reports/{id}/private/reporter` | real name + phone of the reporter (admins only, US-09) |
| `counters/{CODE-YEAR}` | running number for tracking IDs |
| `notifications/{id}` | in-app notification centre; each new doc is pushed by the Cloud Function |
| `mail/{id}` | outgoing emails (Trigger Email extension) |
| `collection_schedules/ward_{n}` | garbage collection slots per ward |
| `settings/app` | traffic police email |

No composite indexes are needed: lists are filtered and sorted in the ViewModels.

## 5. Design
Colours live in `lib/constants/app_colors.dart` and the theme in `app_theme.dart`.
To match the Figma file exactly, change the hex values there; all screens use them.
