# UrbanEye AI — Flutter app (Sprint 1 → Sprint 5)

Civic issue reporting app for Kathmandu Metropolitan City.
Citizens report problems (parking, waste, street lights, roads, water & drainage,
illegal construction); each report is routed automatically to the right
department admin, handled by field workers, and tracked on a status timeline.

* **Architecture:** MVVM + Repository, same structure as the AI39A reference repo
  `view → viewmodel (ChangeNotifier + Provider) → repository (abstract) → repository_impl (Firebase)`
* **Login:** email + password for every role (register, log in, forget password,
  staff activation). Session is saved with SharedPreferences (`userId`) like the reference.
* **UI:** every screen is built from small widgets; each feature folder has its own
  `widgets/` folder. Lists and details load with **shimmer** placeholders,
  buttons use **flutter_spinkit**.
* **Database / backend:** Firebase Auth, Cloud Firestore, Firebase Storage,
  Firebase Cloud Messaging, one Cloud Function, Trigger Email extension.
* **Scope:** the 52 user stories planned for Sprints 1–5 in `UrbanEye.xlsx`.
* **Language:** Nepali / English toggle on the login screen and in Profile (US-03).
* **Logo & colours:** UrbanEye AI logo (`assets/images/logo.png`), palette taken from the logo.

---

## 1. Project structure

Same top-level layout as the reference repo:

| Reference (AI39A) | Urban Eye |
|---|---|
| `constants/app_images.dart` | `constants/` (images, colours, theme, categories, statuses, rules) |
| `model/user_model.dart`, `product_model.dart` | `model/` (user, staff, report, timeline, schedule, notification) |
| `repository/user_repo.dart` + `user_repo_impl.dart` | `repository/<feature>_repo.dart` + `<feature>_repo_impl.dart` |
| `viewmodel/user_view_model.dart` | `viewmodel/<feature>_view_model.dart` |
| `view/splash_screen.dart` | `view/splash_screen.dart` |
| `view/authentication/login_screen.dart`, `register_screen.dart`, `forget_password.dart`, `widgets/` | same files + `staff_activation_screen.dart` |
| `view/dashboard/dashboard_screen.dart`, `home_screen.dart`, `widgets/` | citizen dashboard (bottom bar) + home feed |
| `assets/images/` | `assets/images/logo.png` |

`services/` holds device helpers that are not Firebase data (GPS, OCR, watermark,
local notifications, priority score).

<details>
<summary><b>Full file tree</b> (click to open)</summary>

```
lib/
├── firebase_options.dart
├── main.dart
├── constants/
│   ├── app_colors.dart
│   ├── app_constants.dart
│   ├── app_images.dart
│   ├── app_language.dart
│   ├── app_strings_ne.dart
│   ├── app_theme.dart
│   ├── report_categories.dart
│   ├── report_status.dart
│   └── sort_by.dart
├── model/
│   ├── after_photo.dart
│   ├── comment_model.dart
│   ├── department_stats.dart
│   ├── notification_model.dart
│   ├── report_draft.dart
│   ├── report_model.dart
│   ├── schedule_model.dart
│   ├── staff_model.dart
│   ├── timeline_entry.dart
│   ├── truck_model.dart
│   └── user_model.dart
├── repository/
│   ├── admin_repo.dart
│   ├── admin_repo_impl.dart
│   ├── comment_repo.dart
│   ├── comment_repo_impl.dart
│   ├── feed_repo.dart
│   ├── feed_repo_impl.dart
│   ├── field_worker_repo.dart
│   ├── field_worker_repo_impl.dart
│   ├── map_repo.dart
│   ├── map_repo_impl.dart
│   ├── notification_repo.dart
│   ├── notification_repo_impl.dart
│   ├── report_repo.dart
│   ├── report_repo_impl.dart
│   ├── report_status_helper.dart
│   ├── routing_repo.dart
│   ├── routing_repo_impl.dart
│   ├── schedule_repo.dart
│   ├── schedule_repo_impl.dart
│   ├── staff_repo.dart
│   ├── staff_repo_impl.dart
│   ├── truck_repo.dart
│   ├── truck_repo_impl.dart
│   ├── user_repo.dart
│   └── user_repo_impl.dart
├── services/
│   ├── after_photo_service.dart
│   ├── local_notification_service.dart
│   ├── location_service.dart
│   ├── media_check_service.dart
│   ├── navigation_service.dart
│   ├── ocr_service.dart
│   ├── priority_service.dart
│   ├── push_notification_service.dart
│   └── watermark_service.dart
├── view/
│   ├── role_router.dart
│   ├── splash_screen.dart
│   ├── admin/
│   │   ├── admin_report_detail_screen.dart
│   │   ├── dept_admin_home_screen.dart
│   │   ├── duplicates_screen.dart
│   │   ├── traffic_police_settings_screen.dart
│   │   ├── dashboards/
│   │   │   ├── construction_admin_dashboard.dart
│   │   │   ├── dashboard_router.dart
│   │   │   ├── parking_admin_dashboard.dart
│   │   │   ├── road_admin_dashboard.dart
│   │   │   ├── streetlight_admin_dashboard.dart
│   │   │   ├── waste_admin_dashboard.dart
│   │   │   └── water_admin_dashboard.dart
│   │   └── widgets/
│   │       ├── admin_action_tile.dart
│   │       ├── admin_actions_section.dart
│   │       ├── assign_worker_sheet.dart
│   │       ├── bulk_assign_bar.dart
│   │       ├── choice_sheet.dart
│   │       ├── dashboard_config.dart
│   │       ├── dashboard_count_row.dart
│   │       ├── dashboard_filter_sheet.dart
│   │       ├── date_range_button.dart
│   │       ├── department_dashboard_view.dart
│   │       ├── duplicate_card.dart
│   │       ├── reject_reason_dialog.dart
│   │       ├── reporter_info.dart
│   │       ├── score_badge.dart
│   │       └── verify_reject_buttons.dart
│   ├── authentication/
│   │   ├── forget_password.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── staff_activation_screen.dart
│   │   └── widgets/
│   │       ├── auth_header.dart
│   │       ├── auth_link_button.dart
│   │       ├── email_field.dart
│   │       ├── or_divider.dart
│   │       └── password_field.dart
│   ├── city_map/
│   │   ├── city_map_screen.dart
│   │   └── widgets/
│   │       ├── map_layer_panel.dart
│   │       ├── map_legend.dart
│   │       ├── map_report_sheet.dart
│   │       └── report_map_marker.dart
│   ├── comments/
│   │   ├── comments_screen.dart
│   │   └── widgets/
│   │       ├── comment_input_bar.dart
│   │       ├── comment_tile.dart
│   │       └── comments_preview_card.dart
│   ├── common/
│   │   ├── access_denied_screen.dart
│   │   ├── role_guard.dart
│   │   └── widgets/
│   │       ├── app_logo.dart
│   │       ├── app_text_field.dart
│   │       ├── count_card.dart
│   │       ├── detail_shimmer.dart
│   │       ├── empty_state.dart
│   │       ├── filter_icon_button.dart
│   │       ├── language_toggle.dart
│   │       ├── list_tile_shimmer.dart
│   │       ├── net_image.dart
│   │       ├── pill.dart
│   │       ├── primary_button.dart
│   │       ├── report_card.dart
│   │       ├── report_card_shimmer.dart
│   │       ├── report_list_shimmer.dart
│   │       ├── report_thumbnail.dart
│   │       ├── section_title.dart
│   │       ├── shimmer_box.dart
│   │       ├── status_timeline.dart
│   │       ├── t_text.dart
│   │       ├── timeline_event_card.dart
│   │       ├── timeline_row.dart
│   │       └── ward_dropdown.dart
│   ├── dashboard/
│   │   ├── dashboard_screen.dart
│   │   ├── home_screen.dart
│   │   └── widgets/
│   │       ├── category_filter_bar.dart
│   │       ├── dashboard_nav_item.dart
│   │       ├── feed_filter_sheet.dart
│   │       ├── feed_greeting.dart
│   │       └── upvote_button.dart
│   ├── field_worker/
│   │   ├── field_worker_home_screen.dart
│   │   ├── task_detail_screen.dart
│   │   └── widgets/
│   │       ├── task_action_bar.dart
│   │       └── task_list.dart
│   ├── my_reports/
│   │   ├── my_reports_screen.dart
│   │   └── widgets/
│   │       ├── my_report_card.dart
│   │       └── my_reports_summary.dart
│   ├── notification/
│   │   ├── notification_screen.dart
│   │   └── widgets/
│   │       ├── notification_bell.dart
│   │       └── notification_tile.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   └── widgets/
│   │       ├── edit_profile_dialog.dart
│   │       ├── language_setting_tile.dart
│   │       ├── profile_header_card.dart
│   │       ├── profile_menu_tile.dart
│   │       └── reminder_setting_tile.dart
│   ├── report/
│   │   ├── create_report_screen.dart
│   │   ├── map_picker_screen.dart
│   │   ├── reopen_report_screen.dart
│   │   ├── report_detail_screen.dart
│   │   ├── report_success_screen.dart
│   │   ├── select_category_screen.dart
│   │   ├── track_report_screen.dart
│   │   └── widgets/
│   │       ├── anonymous_switch_card.dart
│   │       ├── before_after_view.dart
│   │       ├── boundary_warning.dart
│   │       ├── category_tile.dart
│   │       ├── confidential_switch_card.dart
│   │       ├── edit_withdraw_buttons.dart
│   │       ├── info_row.dart
│   │       ├── location_section.dart
│   │       ├── location_summary.dart
│   │       ├── map_pin_card.dart
│   │       ├── media_add_tile.dart
│   │       ├── media_gallery.dart
│   │       ├── media_picker_section.dart
│   │       ├── media_source_sheet.dart
│   │       ├── media_thumb.dart
│   │       ├── merged_notice_card.dart
│   │       ├── page_dots.dart
│   │       ├── parking_fields.dart
│   │       ├── plate_number_field.dart
│   │       ├── reopen_card.dart
│   │       ├── reopen_photo_box.dart
│   │       ├── report_info_section.dart
│   │       ├── severity_option.dart
│   │       ├── severity_selector.dart
│   │       ├── streetlight_fields.dart
│   │       ├── sub_category_selector.dart
│   │       ├── tracking_id_box.dart
│   │       ├── waste_type_selector.dart
│   │       ├── water_depth_option.dart
│   │       ├── water_depth_selector.dart
│   │       └── withdraw_dialog.dart
│   ├── schedule/
│   │   ├── collection_schedule_screen.dart
│   │   ├── edit_ward_schedule_screen.dart
│   │   ├── manage_schedule_screen.dart
│   │   └── widgets/
│   │       ├── day_schedule_tile.dart
│   │       ├── reminder_switch_card.dart
│   │       ├── schedule_shimmer.dart
│   │       ├── slot_editor_card.dart
│   │       └── ward_schedule_tile.dart
│   ├── staff/
│   │   ├── staff_form_screen.dart
│   │   ├── staff_list_screen.dart
│   │   └── widgets/
│   │       ├── replace_admin_dialog.dart
│   │       ├── staff_tile.dart
│   │       └── ward_chip_selector.dart
│   ├── super_admin/
│   │   ├── all_reports_screen.dart
│   │   ├── departments_screen.dart
│   │   ├── super_admin_home_screen.dart
│   │   └── widgets/
│   │       ├── all_reports_filter_sheet.dart
│   │       ├── department_stats_card.dart
│   │       ├── reassign_admin_sheet.dart
│   │       ├── stat_cell.dart
│   │       └── summary_count_row.dart
│   └── truck/
│       ├── driver_duty_screen.dart
│       ├── manage_trucks_screen.dart
│       ├── truck_form_screen.dart
│       └── widgets/
│           ├── duty_status_card.dart
│           ├── truck_alert_card.dart
│           └── truck_tile.dart
└── viewmodel/
    ├── admin_view_model.dart
    ├── comment_view_model.dart
    ├── feed_view_model.dart
    ├── field_worker_view_model.dart
    ├── language_view_model.dart
    ├── map_view_model.dart
    ├── notification_view_model.dart
    ├── report_filter.dart
    ├── report_view_model.dart
    ├── schedule_view_model.dart
    ├── staff_view_model.dart
    ├── super_admin_view_model.dart
    ├── truck_view_model.dart
    └── user_view_model.dart
```
</details>

---

## 2. What is in each sprint

Every file starts with a comment naming the user stories it implements —
search the project for `US-15` (for example) to find all of its code.

### Sprint 1
| Story | Feature | Main files |
|---|---|---|
| US-01 | Email registration & login, forget password, stays logged in | `view/authentication/*`, `viewmodel/user_view_model.dart`, `repository/user_repo_impl.dart` |
| US-02 | Role-based login (Citizen, Field Worker, Dept Admin, Super Admin) | `view/role_router.dart`, `view/common/role_guard.dart`, `firestore.rules` |
| US-05 | Photo / video upload (≤5 photos, 5 MB, or 1 video ≤30 s) | `view/report/widgets/media_picker_section.dart`, `media_thumb.dart`, `media_add_tile.dart`, `services/media_check_service.dart` |
| US-06 | Auto GPS location (lat, lng, ward, address; GPS-off handling) | `view/report/widgets/location_section.dart`, `location_summary.dart`, `services/location_service.dart` |
| US-07 | Manual pin drop on map + boundary warning | `view/report/map_picker_screen.dart`, `widgets/map_pin_card.dart`, `widgets/boundary_warning.dart` |
| US-08 | Category & sub-category | `constants/report_categories.dart`, `view/report/select_category_screen.dart`, `widgets/category_tile.dart`, `widgets/sub_category_selector.dart` |
| US-11 | Tracking ID `UE-<CAT>-<YEAR>-<NUMBER>` + search | `report_repo_impl.dart → generateTrackingId`, `widgets/tracking_id_box.dart`, `track_report_screen.dart` |
| US-31 | Street light fault (exposed wire = urgent) | `view/report/widgets/streetlight_fields.dart` |
| US-36 | Potholes / cracks / damaged road | `report_categories.dart` |
| US-56 | Priority score | `services/priority_service.dart`, `viewmodel/report_filter.dart`, `admin/widgets/score_badge.dart` |
| US-63 | Push notification on every status change + notification centre | `services/push_notification_service.dart`, `view/notification/*`, `functions/index.js` |
| US-65 | Add department admin by email + invitation | `view/staff/staff_form_screen.dart`, `repository/staff_repo_impl.dart`, `view/authentication/staff_activation_screen.dart` |

### Sprint 2
| Story | Feature | Main files |
|---|---|---|
| US-09 | Anonymous reporting | `view/report/widgets/anonymous_switch_card.dart`, `view/admin/widgets/reporter_info.dart` |
| US-12 | Status timeline | `view/common/widgets/status_timeline.dart`, `timeline_row.dart`, `timeline_event_card.dart` |
| US-14 | Public feed + filters | `view/dashboard/home_screen.dart`, `dashboard/widgets/feed_filter_sheet.dart`, `category_filter_bar.dart` |
| US-15 | Parking Admin dashboard | `view/admin/dashboards/parking_admin_dashboard.dart` |
| US-17 | Parking violation type | `view/report/widgets/parking_fields.dart` |
| US-22 | Waste Admin dashboard | `view/admin/dashboards/waste_admin_dashboard.dart` |
| US-23 | Garbage report | `report_categories.dart` |
| US-35 | Road Admin dashboard | `view/admin/dashboards/road_admin_dashboard.dart` |
| US-55 | Duplicate merging | `view/admin/duplicates_screen.dart`, `admin/widgets/duplicate_card.dart` |
| US-66 | Deactivate / replace / wards for admins | `view/staff/staff_list_screen.dart`, `staff/widgets/staff_tile.dart`, `replace_admin_dialog.dart`, `ward_chip_selector.dart` |

### Sprint 3
| Story | Feature | Main files |
|---|---|---|
| US-18 | Date / time / GPS / tracking-ID watermark; old gallery photos rejected | `services/watermark_service.dart`, `services/media_check_service.dart` |
| US-21 | Forward parking report to traffic police | `admin/widgets/admin_actions_section.dart`, `admin/traffic_police_settings_screen.dart` |
| US-25 | Ward-wise collection schedule | `view/schedule/*` |
| US-30 | Streetlight Admin dashboard | `view/admin/dashboards/streetlight_admin_dashboard.dart` |
| US-37 | Severity rating | `view/report/widgets/severity_selector.dart`, `severity_option.dart` |
| US-41 | Water & Drainage Admin dashboard (urgent on top) | `view/admin/dashboards/water_admin_dashboard.dart` |
| US-42 | Water problems | `report_categories.dart` |
| US-67 | Auto-forward to dept admin | `repository/routing_repo_impl.dart` |
| US-71 | Field worker app | `view/field_worker/*` |

### Sprint 4
| Story | Feature | Main files |
|---|---|---|
| US-13 | Edit / withdraw while Submitted | `view/report/widgets/edit_withdraw_buttons.dart`, `withdraw_dialog.dart` |
| US-16 | Number plate OCR | `services/ocr_service.dart`, `view/report/widgets/plate_number_field.dart` |
| US-24 | Waste type tagging | `view/report/widgets/waste_type_selector.dart` |
| US-26 | Collection-day reminder 7:00 AM | `services/local_notification_service.dart`, `schedule/widgets/reminder_switch_card.dart`, `profile/widgets/reminder_setting_tile.dart` |
| US-43 | Drain / manhole (urgent) | `report_categories.dart`, `routing_repo_impl.dart` |
| US-47 | Construction Admin dashboard | `view/admin/dashboards/construction_admin_dashboard.dart` |
| US-48 | Encroachment report | `report_categories.dart` |
| US-58 | Upvote | `view/dashboard/widgets/upvote_button.dart`, `feed_repo_impl.dart` |
| US-68 | Auto-assignment + manual reassign | `routing_repo_impl.dart`, `super_admin/widgets/reassign_admin_sheet.dart` |
| US-69 | Super Admin all reports | `view/super_admin/all_reports_screen.dart`, `widgets/all_reports_filter_sheet.dart` |
| US-73 | Bulk task assignment | `admin/widgets/department_dashboard_view.dart` (long-press), `bulk_assign_bar.dart` |


### Sprint 5
| Story | Feature | Main files |
|---|---|---|
| US-03 | Bilingual app (Nepali + English), remembered on next open | `constants/app_language.dart`, `constants/app_strings_ne.dart`, `view/common/widgets/t_text.dart`, `common/widgets/language_toggle.dart`, `viewmodel/language_view_model.dart` |
| US-27 | Garbage truck arrival notification (~1 km / 10 min, route wards only) | `view/truck/*` (admin trucks, driver duty), `truck/widgets/truck_alert_card.dart`, `viewmodel/truck_view_model.dart`, `repository/truck_repo_impl.dart`, `functions/index.js → truckArrivalAlert` |
| US-40 | Road condition map layer (colour by severity, resolved removed, on/off) | `view/city_map/*`, `viewmodel/map_view_model.dart`, `repository/map_repo_impl.dart` |
| US-44 | Waterlogging report with depth (waist = urgent, 24 h on map) | `view/report/widgets/water_depth_selector.dart`, `water_depth_option.dart`, `report_categories.dart`, city map layer |
| US-49 | Unsafe construction (debris on road shared with Road Admin) | `report_categories.dart → sharedDepartmentsFor`, `report_repo_impl.dart`, `admin_repo_impl.dart → getDepartmentReports`, road dashboard |
| US-50 | Confidential whistleblower mode | `view/report/widgets/confidential_switch_card.dart`, `report_repo_impl.dart` (no identity stored) |
| US-57 | Before/after photo: after photo within 100 m to resolve, side by side | `services/after_photo_service.dart`, `repository/report_status_helper.dart → resolveWithAfterPhoto`, `report/widgets/before_after_view.dart` |
| US-59 | Comments on reports (name / anonymous, admins hide abusive ones) | `view/comments/*`, `viewmodel/comment_view_model.dart`, `repository/comment_repo_impl.dart` |
| US-62 | Reopen within 7 days with reason + new photo | `view/report/reopen_report_screen.dart`, `widgets/reopen_card.dart`, `widgets/reopen_photo_box.dart`, `report_repo_impl.dart → reopenReport` |
| US-70 | Department-wise dashboard (total, pending, resolved, overdue, avg time, date range) | `view/super_admin/departments_screen.dart`, `widgets/department_stats_card.dart`, `stat_cell.dart`, `super_admin_view_model.dart → departmentStats` |

**Change from the spreadsheet:** US-01 asked for phone OTP; as requested it now uses
**email + password** login (with a verification email on sign-up and a forget-password link).

---

## 3. Setup

### 3.1 Flutter
```bash
flutter pub get
```
`android/` and `ios/` are included (app id `com.urbaneye.app`, camera / location /
notification permissions added). **iOS:** after the first run set
`platform :ios, '15.5'` in `ios/Podfile` (needed by ML Kit OCR).

### 3.2 Firebase
1. ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure        # app id com.urbaneye.app
   ```
   This replaces `lib/firebase_options.dart` and adds `android/app/google-services.json`.
2. **Authentication → Sign-in method → Email/Password → Enable.**
3. Create **Firestore** and **Storage**, then deploy the rules:
   `firebase deploy --only firestore:rules,storage`
4. **Emails** (staff invitations, new-report emails, traffic police): install the
   **"Trigger Email from Firestore"** extension, collection `mail`, any SMTP account.
5. **Push notifications + truck alerts** (Blaze plan):
   `cd functions && npm install && cd .. && firebase deploy --only functions,firestore:indexes`
   (`truckArrivalAlert` uses the users index in `firestore.indexes.json`).
6. **Truck alerts (US-27):** the Waste Admin adds trucks from the truck icon on the Waste dashboard;
   a Waste field worker opens **Truck duty** (truck icon on My tasks) and keeps the screen open while driving;
   citizens turn on **Garbage truck arrival alert** on the Schedule tab.

### 3.3 First Super Admin
1. Authentication → *Add user* (email + password) → copy the **UID**.
2. Firestore → `users` → document id = UID:
   ```json
   { "id": "<UID>", "name": "Super Admin", "email": "admin@urbaneye.np",
     "contact": "", "role": "super_admin", "isActive": true, "wards": [] }
   ```
3. Log in with that email. Add department admins from **Admins**; they get an email and
   use **"Invited as staff? Activate your account"** on the login screen.
   Department admins add field workers from their **Field workers** tab.

### 3.4 Run
```bash
flutter run
flutter test        # logic tests, no Firebase needed
```

## 4. Firestore collections
| Collection | Purpose |
|---|---|
| `users/{uid}` | profile + role (citizen, field_worker, dept_admin, super_admin) |
| `staff/{email}` | invited admins / field workers |
| `reports/{id}` + `private/reporter` | report (public data) + reporter identity for admins |
| `reports/{id}/comments` | comments (US-59) |
| `trucks/{id}` | garbage trucks, route wards, live position while on duty (US-27) |
| `counters`, `notifications`, `mail`, `collection_schedules`, `settings` | tracking numbers, notification centre, emails, ward schedules, traffic police email |

## 5. Design & language
* Logo: `assets/images/logo.png` (full) and `logo_icon.png` (eye only), shown on the splash and login screens.
* Colours: `lib/constants/app_colors.dart` (navy `#0D3764`, blue `#1B5E9E`, sky `#2E9BD6` from the logo),
  theme: `app_theme.dart`. Change these to match the Figma file; every widget uses them.
* Nepali text: `lib/constants/app_strings_ne.dart`. Every English text in the app goes through `tr()`
  or the `TText` widget; add a line to the map to translate a new text.
