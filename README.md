# UrbanEye AI — Flutter app (Sprint 1 → Sprint 7)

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
* **Scope:** the 68 user stories planned for Sprints 1–7 in `UrbanEye.xlsx`.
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
| `view/authentication/login_screen.dart`, `register_screen.dart`, `forget_password.dart`, `widgets/` | same files (sign up is part of `login_screen.dart`) + `staff_activation_screen.dart` |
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
│   ├── abusive_words.dart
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
│   ├── ai_suggestion.dart
│   ├── building_permit_model.dart
│   ├── civic_badge.dart
│   ├── comment_model.dart
│   ├── department_stats.dart
│   ├── flood_area_model.dart
│   ├── missed_pickup_model.dart
│   ├── notification_model.dart
│   ├── parking_zone_model.dart
│   ├── pending_report.dart
│   ├── plate_history.dart
│   ├── pole_model.dart
│   ├── report_draft.dart
│   ├── report_model.dart
│   ├── road_closure_model.dart
│   ├── schedule_model.dart
│   ├── sla_config.dart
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
│   ├── flood_area_repo.dart
│   ├── flood_area_repo_impl.dart
│   ├── map_repo.dart
│   ├── map_repo_impl.dart
│   ├── missed_pickup_repo.dart
│   ├── missed_pickup_repo_impl.dart
│   ├── notification_repo.dart
│   ├── notification_repo_impl.dart
│   ├── offender_repo.dart
│   ├── offender_repo_impl.dart
│   ├── offline_repo.dart
│   ├── offline_repo_impl.dart
│   ├── parking_zone_repo.dart
│   ├── parking_zone_repo_impl.dart
│   ├── permit_repo.dart
│   ├── permit_repo_impl.dart
│   ├── pole_repo.dart
│   ├── pole_repo_impl.dart
│   ├── rating_repo.dart
│   ├── rating_repo_impl.dart
│   ├── report_repo.dart
│   ├── report_repo_impl.dart
│   ├── report_status_helper.dart
│   ├── road_closure_repo.dart
│   ├── road_closure_repo_impl.dart
│   ├── routing_repo.dart
│   ├── routing_repo_impl.dart
│   ├── schedule_repo.dart
│   ├── schedule_repo_impl.dart
│   ├── sla_repo.dart
│   ├── sla_repo_impl.dart
│   ├── spam_repo.dart
│   ├── spam_repo_impl.dart
│   ├── staff_repo.dart
│   ├── staff_repo_impl.dart
│   ├── truck_repo.dart
│   ├── truck_repo_impl.dart
│   ├── user_repo.dart
│   └── user_repo_impl.dart
├── services/
│   ├── after_photo_service.dart
│   ├── ai_vision_service.dart
│   ├── connectivity_service.dart
│   ├── flood_cluster_service.dart
│   ├── geo_service.dart
│   ├── local_notification_service.dart
│   ├── location_service.dart
│   ├── media_check_service.dart
│   ├── navigation_service.dart
│   ├── ocr_service.dart
│   ├── priority_service.dart
│   ├── profanity_filter.dart
│   ├── push_notification_service.dart
│   └── watermark_service.dart
├── view/
│   ├── role_router.dart
│   ├── splash_screen.dart
│   ├── account_review/
│   │   ├── account_review_screen.dart
│   │   └── widgets/
│   │       ├── account_tile.dart
│   │       ├── block_account_sheet.dart
│   │       └── blocked_banner.dart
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
│   ├── ai/
│   │   ├── ai_category_screen.dart
│   │   └── widgets/
│   │       ├── ai_analyzing_card.dart
│   │       ├── ai_category_result.dart
│   │       ├── ai_entry_card.dart
│   │       ├── confidence_bar.dart
│   │       └── pothole_suggestion_card.dart
│   ├── authentication/
│   │   ├── forget_password.dart
│   │   ├── login_screen.dart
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
│   │       ├── closure_map_marker.dart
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
│   │   ├── point_picker_screen.dart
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
│   │       ├── osm_tile_layer.dart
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
│   ├── flood_area/
│   │   ├── flood_area_form_screen.dart
│   │   ├── flood_areas_screen.dart
│   │   └── widgets/
│   │       ├── flood_area_sheet.dart
│   │       ├── flood_area_tile.dart
│   │       └── radius_slider.dart
│   ├── missed_pickup/
│   │   ├── missed_pickup_form_screen.dart
│   │   ├── missed_pickups_admin_screen.dart
│   │   └── widgets/
│   │       ├── missed_pickup_card.dart
│   │       ├── missed_pickup_status_pill.dart
│   │       ├── missed_pickup_tile.dart
│   │       └── reschedule_sheet.dart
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
│   ├── offender/
│   │   ├── plate_history_screen.dart
│   │   ├── plate_search_screen.dart
│   │   └── widgets/
│   │       ├── plate_history_tile.dart
│   │       ├── plate_summary_card.dart
│   │       ├── repeat_offender_pill.dart
│   │       └── violation_tile.dart
│   ├── offline/
│   │   ├── pending_uploads_screen.dart
│   │   └── widgets/
│   │       ├── offline_banner.dart
│   │       ├── pending_upload_card.dart
│   │       └── pending_uploads_banner.dart
│   ├── parking_zone/
│   │   ├── parking_zone_editor_screen.dart
│   │   ├── parking_zones_screen.dart
│   │   └── widgets/
│   │       ├── zone_info_sheet.dart
│   │       ├── zone_polygons.dart
│   │       └── zone_tile.dart
│   ├── permit/
│   │   ├── manage_permits_screen.dart
│   │   ├── permit_form_screen.dart
│   │   ├── permit_lookup_screen.dart
│   │   └── widgets/
│   │       ├── permit_not_found_card.dart
│   │       ├── permit_result_card.dart
│   │       ├── permit_search_bar.dart
│   │       ├── permit_status_pill.dart
│   │       └── permit_tile.dart
│   ├── points/
│   │   ├── my_points_screen.dart
│   │   └── widgets/
│   │       ├── badge_tile.dart
│   │       ├── how_to_earn_card.dart
│   │       ├── points_history_tile.dart
│   │       └── points_summary_card.dart
│   ├── pole/
│   │   ├── manage_poles_screen.dart
│   │   ├── pole_form_screen.dart
│   │   ├── pole_scanner_screen.dart
│   │   └── widgets/
│   │       ├── pole_qr_card.dart
│   │       ├── pole_tile.dart
│   │       └── scan_frame_overlay.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   └── widgets/
│   │       ├── edit_profile_dialog.dart
│   │       ├── language_setting_tile.dart
│   │       ├── profile_header_card.dart
│   │       ├── profile_menu_tile.dart
│   │       └── reminder_setting_tile.dart
│   ├── rating/
│   │   ├── rate_resolution_screen.dart
│   │   └── widgets/
│   │       ├── given_rating_card.dart
│   │       ├── rate_resolution_card.dart
│   │       ├── rating_summary_card.dart
│   │       └── star_rating_bar.dart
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
│   ├── road_closure/
│   │   ├── road_closure_form_screen.dart
│   │   ├── road_closures_screen.dart
│   │   └── widgets/
│   │       ├── closure_dates_card.dart
│   │       ├── closure_map_sheet.dart
│   │       └── road_closure_tile.dart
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
│   ├── sla/
│   │   ├── overdue_reports_screen.dart
│   │   ├── sla_settings_screen.dart
│   │   └── widgets/
│   │       ├── overdue_alert_banner.dart
│   │       └── sla_hours_tile.dart
│   ├── staff/
│   │   ├── staff_form_screen.dart
│   │   ├── staff_list_screen.dart
│   │   └── widgets/
│   │       ├── replace_admin_dialog.dart
│   │       ├── staff_tile.dart
│   │       └── ward_chip_selector.dart
│   ├── streetlight_map/
│   │   ├── streetlight_map_screen.dart
│   │   └── widgets/
│   │       ├── pole_status_legend.dart
│   │       ├── pole_status_marker.dart
│   │       ├── pole_status_sheet.dart
│   │       └── pole_status_style.dart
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
│       ├── live_truck_map_screen.dart
│       ├── manage_trucks_screen.dart
│       ├── route_editor_screen.dart
│       ├── truck_form_screen.dart
│       └── widgets/
│           ├── duty_status_card.dart
│           ├── live_tracking_card.dart
│           ├── route_summary_tile.dart
│           ├── truck_alert_card.dart
│           ├── truck_eta_card.dart
│           ├── truck_map_marker.dart
│           ├── truck_tile.dart
│           └── working_hours_fields.dart
└── viewmodel/
    ├── admin_view_model.dart
    ├── ai_view_model.dart
    ├── comment_view_model.dart
    ├── feed_view_model.dart
    ├── field_worker_view_model.dart
    ├── flood_area_view_model.dart
    ├── language_view_model.dart
    ├── map_view_model.dart
    ├── missed_pickup_view_model.dart
    ├── notification_view_model.dart
    ├── offender_view_model.dart
    ├── offline_view_model.dart
    ├── parking_zone_view_model.dart
    ├── permit_view_model.dart
    ├── points_view_model.dart
    ├── pole_view_model.dart
    ├── rating_view_model.dart
    ├── report_filter.dart
    ├── report_view_model.dart
    ├── road_closure_view_model.dart
    ├── schedule_view_model.dart
    ├── sla_view_model.dart
    ├── spam_view_model.dart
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

### Sprint 6
| Story | Feature | Main files |
|---|---|---|
| US-10 | Offline report saving with auto-sync ("Pending upload", upload when internet returns, confirmation, original time + GPS kept) | `view/offline/*`, `viewmodel/offline_view_model.dart`, `repository/offline_repo_impl.dart` (phone storage), `services/connectivity_service.dart`, `model/pending_report.dart` |
| US-19 | Repeat offender vehicle tracking (verified violations per plate, "Repeat Offender" from 3, full history) | `view/offender/*`, `viewmodel/offender_view_model.dart`, `repository/offender_repo_impl.dart`, `model/plate_history.dart`, parking dashboard |
| US-28 | Live garbage truck tracking (every 30 s, only in working hours, route + arrival time) | `view/truck/live_truck_map_screen.dart`, `route_editor_screen.dart`, `truck/widgets/*`, `viewmodel/truck_view_model.dart`, `services/geo_service.dart` |
| US-29 | Missed pickup complaint (after the slot has passed, sent to Waste Admin, reschedule + notify) | `view/missed_pickup/*`, `viewmodel/missed_pickup_view_model.dart`, `repository/missed_pickup_repo_impl.dart` |
| US-32 | QR code / pole ID scan (fills pole ID + location, typed ID, invalid ID error) | `view/pole/*`, `report/widgets/streetlight_fields.dart`, `viewmodel/pole_view_model.dart`, `repository/pole_repo_impl.dart` |
| US-39 | Road closure and repair alerts (Road Admin posts, nearby wards notified, on map until end date) | `view/road_closure/*`, `viewmodel/road_closure_view_model.dart`, `repository/road_closure_repo_impl.dart`, `functions/index.js → roadClosureAlert`, city map layer |
| US-45 | Flood-prone area map (3+ waterlogging reports within 300 m, admin add/remove, layer on/off) | `view/flood_area/*`, `services/flood_cluster_service.dart`, `viewmodel/flood_area_view_model.dart`, `repository/flood_area_repo_impl.dart`, city map layer |
| US-51 | Building permit verification lookup (permit / house / ward search, status + floors + validity, "Report this building") | `view/permit/*`, `viewmodel/permit_view_model.dart`, `repository/permit_repo_impl.dart` |
| US-61 | Rate resolution quality (1-5 stars + comment, 7 days, average on department dashboard) | `view/rating/*`, `viewmodel/rating_view_model.dart`, `repository/rating_repo_impl.dart`, department dashboard + Super Admin stats |

### Sprint 7
| Story | Feature | Main files |
|---|---|---|
| US-04 | Spam and abuse protection (10 reports / hour, 3 fake = flagged, Super Admin blocks / unblocks, abusive words filtered) | `view/account_review/*`, `viewmodel/spam_view_model.dart`, `repository/spam_repo_impl.dart`, `services/profanity_filter.dart`, `constants/abusive_words.dart`, reject dialog "Fake / spam report" |
| US-20 | No-parking zone map layer (red areas, Parking Admin add / edit / remove, tap for name + rules) | `view/parking_zone/*`, `viewmodel/parking_zone_view_model.dart`, `repository/parking_zone_repo_impl.dart`, city map layer, `services/geo_service.dart → pointInPolygon` |
| US-33 | Streetlight status map (green / yellow / orange, tap for ID + status + last repair, live updates) | `view/streetlight_map/*`, `model/pole_model.dart` (status), `repository/report_status_helper.dart → _updatePole`, pole form status |
| US-38 | AI pothole detection (sub-category + severity in ≤ 5 s, accept or change) | `view/ai/widgets/pothole_suggestion_card.dart`, `services/ai_vision_service.dart → detectPothole`, `viewmodel/ai_view_model.dart`, `ml/` |
| US-53 | AI auto-categorization (one of six categories in ≤ 5 s, accept or change) | `view/ai/ai_category_screen.dart`, `ai/widgets/*`, `services/ai_vision_service.dart → suggestCategory`, `ml/` |
| US-60 | Civic points and badges (10 verified + 5 resolved, badges at 50 / 200 / 500, rejected = 0) | `view/points/*`, `model/civic_badge.dart`, `viewmodel/points_view_model.dart`, `repository/report_status_helper.dart → _givePoints` |
| US-72 | SLA deadlines and auto-escalation (time per category, "Overdue", email + dashboard alert) | `view/sla/*`, `model/sla_config.dart`, `viewmodel/sla_view_model.dart`, `repository/sla_repo_impl.dart`, `functions/index.js → slaEscalation`, "Overdue" pill on every report card |

**AI models (US-38, US-53):** the app code is complete and runs on the phone with ML Kit, but the
trained models are **not included** - they need your own photos. Follow `ml/README.md`
(collect → `train_model.py` → `evaluate_model.py` shows the ≥ 80% accuracy for the
acceptance criteria → copy to `assets/models/`). Without them the app falls back to
ML Kit's built-in labels and tells the user it is a basic model.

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
5. **Push notifications, truck alerts, road closure alerts, SLA escalation** (Blaze plan):
   `cd functions && npm install && cd .. && firebase deploy --only functions,firestore:indexes,firestore:rules`
   (`slaEscalation` runs every 30 minutes and emails overdue reports to the Super Admin, US-72;
   it needs the composite indexes in `firestore.indexes.json`)
   (`truckArrivalAlert` uses the users index in `firestore.indexes.json`;
   `roadClosureAlert` notifies citizens of the nearby wards, US-39).
6. **Truck alerts (US-27):** the Waste Admin adds trucks from the truck icon on the Waste dashboard;
   a Waste field worker opens **Truck duty** (truck icon on My tasks) and keeps the screen open while driving;
   citizens turn on **Garbage truck arrival alert** on the Schedule tab.
7. **Sprint 6 admin data** (each from an icon on that department's dashboard):
   * Waste Admin: truck **working hours** and **route on the map** (truck form, US-28), **Missed pickups** (US-29)
   * Streetlight Admin: **Poles and QR codes** — add each pole, then print its QR code (US-32)
   * Road Admin: **Road closures** (US-39) · Water Admin: **Flood-prone areas** (US-45)
   * Construction Admin: **Building permits** (US-51) · Parking Admin: **Search number plate** (US-19)
8. **Sprint 7 setup:**
   * Super Admin → Departments tab → timer icon: **SLA deadlines** (US-72); Reports tab → shield icon: **Account review** (US-04)
   * Parking Admin → **No-parking zones** (US-20) · Streetlight Admin → **Street light map**; set pole status in the pole form (US-33)
   * AI models: see `ml/README.md` (US-38, US-53)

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
Offline saving (US-10) keeps reports **on the phone only** (`shared_preferences` + the app folder),
never in Firebase, until they upload.

## 4. Firestore collections
| Collection | Purpose |
|---|---|
| `users/{uid}` | profile + role (citizen, field_worker, dept_admin, super_admin) |
| `staff/{email}` | invited admins / field workers |
| `reports/{id}` + `private/reporter` | report (public data) + reporter identity for admins |
| `reports/{id}/comments` | comments (US-59) |
| `trucks/{id}` | garbage trucks, route wards, working hours, route, live position while on duty (US-27, US-28) |
| `missed_pickups/{citizenId_date}` | missed pickup complaints (US-29) |
| `poles/{poleId}` | street light poles for the QR scan (US-32) |
| `road_closures/{id}` | road closures shown until the end date (US-39) |
| `flood_areas/{id}` | flood-prone areas added / removed by the Water Admin (US-45) |
| `building_permits/{permitNo}` | permits for the citizen lookup (US-51) |
| `parking_zones/{id}` | no-parking zones (US-20) |
| `settings/sla` | SLA hours per category / sub-category (US-72) |
| `counters`, `notifications`, `mail`, `collection_schedules`, `settings` | tracking numbers, notification centre, emails, ward schedules, traffic police email |

## 5. Design & language
* Logo: `assets/images/logo.png` (full) and `logo_icon.png` (eye only), shown on the splash and login screens.
* Colours: `lib/constants/app_colors.dart` (navy `#0D3764`, blue `#1B5E9E`, sky `#2E9BD6` from the logo),
  theme: `app_theme.dart`. Change these to match the Figma file; every widget uses them.
* Nepali text: `lib/constants/app_strings_ne.dart`. Every English text in the app goes through `tr()`
  or the `TText` widget; add a line to the map to translate a new text.
