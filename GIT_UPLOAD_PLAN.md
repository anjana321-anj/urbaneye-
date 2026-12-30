# UrbanEye AI — Git upload plan (Sprint 1 → 7)

Team: Saksham Shrestha, Reshma Bhurtel, Yasif Ansari, Lakpa Sherpa, Anjana Sharma.  
Every file in the project belongs to **exactly one person**, so nobody edits the same file and there are **no merge conflicts**. Sprint 1–4 owners come from the sprint backlogs in `UrbanEye.xlsx`. Sprints 5, 6 and 7 had no owners yet, so each person got stories in the area they already worked on (change them if your team decides otherwise).

## Count

| | |
|---|---|
| Features (epics) | **12** — F01 User Access & Security … F12 Admin Panel & Routing |
| User stories done (Sprint 1–7) | **68** |
| Sprint 1 / 2 / 3 / 4 / 5 / 6 / 7 | 12 / 10 / 9 / 11 / 10 / 9 / 7 stories |
| Project files | 442 (364 Dart files in `lib/`) |

## Who owns what

| Member | Stories | Branch |
|---|---|---|
| Saksham Shrestha | US-01 Login & register (email) · US-02 Role-based login · US-07 Manual pin drop · US-17 Violation type · US-66 Manage dept admins · US-65 Add dept admin by email · US-71 Field worker app · US-16 Number plate OCR · US-68 Auto-assignment · **S5: US-03 Nepali/English, US-57 Before/after photo** · **S6: US-19 Repeat offender vehicles** · **S7: US-04 Spam and abuse protection** (+ BASE lead) | `feature/saksham` |
| Reshma Bhurtel | US-05 Photo/video upload · US-22 Waste Admin dashboard · US-23 Garbage report · US-18 Watermark · US-67 Auto-forward to dept · US-26 Collection reminder · US-58 Upvote · **S5: US-27 Truck arrival alert, US-62 Reopen issue** · **S6: US-10 Offline saving + auto-sync, US-28 Live truck tracking** · **S7: US-60 Civic points and badges** | `feature/reshma` |
| Yasif Ansari | US-31 Street light report · US-06 Auto GPS · US-15 Parking Admin dashboard · US-55 Duplicate merging · US-14 Public feed · US-25 Ward collection schedule · US-42 Pipe leak report · US-43 Drain/manhole report · US-24 Waste type · US-48 Encroachment · **S5: US-40 Road condition map layer, US-44 Waterlogging with depth** · **S6: US-29 Missed pickup complaint, US-45 Flood-prone area map** · **S7: US-20 No-parking zone map** | `feature/yasif` |
| Lakpa Sherpa | US-56 Priority scoring · US-08 Category selection · US-09 Anonymous reporting · US-21 Traffic police forward · US-30 Streetlight Admin dashboard · US-13 Edit/withdraw · US-73 Bulk task assignment · **S5: US-50 Confidential mode, US-59 Comments** · **S6: US-32 Pole QR scan, US-61 Rate resolution** · **S7: US-33 Streetlight status map, US-53 AI auto-categorization (+ AI models in ml/)** | `feature/lakpa` |
| Anjana Sharma | US-63 Push notifications · US-11 Tracking ID · US-35 Road Admin dashboard · US-36 Pothole report · US-12 Status timeline · US-37 Severity rating · US-41 Water Admin dashboard · US-47 Construction Admin dashboard · US-69 Super Admin copy · **S5: US-49 Unsafe construction, US-70 Department-wise dashboard** · **S6: US-39 Road closure alerts, US-51 Building permit lookup** · **S7: US-72 SLA deadlines + escalation, US-38 AI pothole detection** | `feature/anjana` |

## Fresh upload (nothing on GitHub yet) — use `A_full_project`

1. **Step 1 — Saksham pushes the BASE folder straight to `development`** (config, Android/iOS, Firebase files, `main.dart`, constants, core models, common widgets, splash).
2. **Step 2 — everyone else (and Saksham again) waits for Step 1, then pushes their own folder** on their own feature branch and opens a Pull Request into `development`.
3. Merge the 5 PRs in any order — they only add new files, so GitHub shows *"No conflicts"* for every one.
4. After all 5 are merged, `development` has the full app. Everyone runs `git pull` then `flutter pub get` and `flutter run`.

> The app only builds after **all** pushes are merged (`main.dart` uses everybody's ViewModels). Do Step 2 in the same meeting.

### Step 1 — Saksham only (BASE)
```bash
git clone <repo-url> UrbanEye
cd UrbanEye
git checkout -b development        # or: git checkout development (if it already exists)
# copy EVERYTHING inside A_full_project/0_BASE_Saksham_push_first into this folder
git add .
git commit -m "Base: project setup, Firebase config, constants, core models, common widgets, splash"
git push -u origin development
```

### Step 2 — each member (own branch)
```bash
git clone <repo-url> UrbanEye      # first time only
cd UrbanEye
git checkout development
git pull origin development        # must already contain the BASE files
git checkout -b feature/<your-name>
# copy EVERYTHING inside your folder (e.g. A_full_project/3_Yasif) into this folder — say Yes to merge folders
git status                         # check: ONLY new files, no "modified:" lines
git add .
git commit -m "<your stories>, e.g. US-40 road map layer, US-44 waterlogging"
git push -u origin feature/<your-name>
```
Then on GitHub: **Compare & pull request → base: `development`** → Merge.

## Already uploaded Sprint 6? Push only the Sprint 7 changes
Use the folder **`B_sprint7_changes_only`** instead of `A_full_project`. It holds only the files that are new or changed since Sprint 6, split by owner.

1. **Saksham first:** `git checkout development && git pull`, copy `0_BASE_Saksham_push_first` over the project, commit *"Sprint 6 base: packages, rules, constants, models"* and push to `development`.
2. **Then everyone:** `git checkout development && git pull`, `git checkout -b feature/<name>-sprint7`, copy your folder over the project (replace files), `git status` must show only **your** files, commit, push, Pull Request into `development`.
3. Every changed file still has one owner, so GitHub shows *"No conflicts"*.
4. After all PRs are merged: `git pull`, `flutter pub get` (1 new package: google_mlkit_image_labeling), `flutter run`.

### Rules so it stays conflict-free
* Only touch **your own files**. If you need a change in someone else's file, ask that person to do it.
* BASE files (`pubspec.yaml`, `main.dart`, `lib/constants/`, `firestore.rules`, `lib/view/common/`) — **only Saksham** changes them after Step 1.
* Always `git pull origin development` before starting new work, and commit small.
* If `git status` shows `modified:` on a file that is not yours, undo it: `git checkout -- <file>`.
* Never commit `build/`, `.dart_tool/`, `functions/node_modules/` (already in `.gitignore`).
* Don't push straight to `main`; `development` → `main` only after the sprint review.

## File list per person

### Saksham Shrestha (Step 1 – push first) — 117 files
* `(project root)`: `.gitignore`, `.metadata`, `GIT_UPLOAD_PLAN.md`, `README.md`, `analysis_options.yaml`, `firebase.json`, `firestore.indexes.json`, `firestore.rules`, `pubspec.yaml`, `storage.rules`
* `android/  (whole folder)`
* `assets/  (whole folder)`
* `functions/  (whole folder)`
* `ios/  (whole folder)`
* `lib/constants/  (whole folder)`
* `lib/`: `firebase_options.dart`, `main.dart`
* `lib/model/`: `report_draft.dart`, `report_model.dart`, `timeline_entry.dart`, `user_model.dart`
* `lib/view/common/  (whole folder, incl. widgets/)`
* `lib/view/`: `role_router.dart`, `splash_screen.dart`
* `test/  (whole folder)`

### Saksham Shrestha — 63 files
* `lib/constants/`: `abusive_words.dart`
* `lib/model/`: `after_photo.dart`, `plate_history.dart`, `staff_model.dart`
* `lib/repository/`: `field_worker_repo.dart`, `field_worker_repo_impl.dart`, `offender_repo.dart`, `offender_repo_impl.dart`, `report_status_helper.dart`, `spam_repo.dart`, `spam_repo_impl.dart`, `staff_repo.dart`, `staff_repo_impl.dart`, `user_repo.dart`, `user_repo_impl.dart`
* `lib/services/`: `after_photo_service.dart`, `navigation_service.dart`, `ocr_service.dart`, `profanity_filter.dart`
* `lib/view/account_review/`: `account_review_screen.dart`
* `lib/view/account_review/widgets/`: `account_tile.dart`, `block_account_sheet.dart`, `blocked_banner.dart`
* `lib/view/authentication/`: `forget_password.dart`, `login_screen.dart`, `register_screen.dart`, `staff_activation_screen.dart`
* `lib/view/authentication/widgets/`: `auth_header.dart`, `auth_link_button.dart`, `email_field.dart`, `or_divider.dart`, `password_field.dart`
* `lib/view/field_worker/`: `field_worker_home_screen.dart`, `task_detail_screen.dart`
* `lib/view/field_worker/widgets/`: `task_action_bar.dart`, `task_list.dart`
* `lib/view/offender/`: `plate_history_screen.dart`, `plate_search_screen.dart`
* `lib/view/offender/widgets/`: `plate_history_tile.dart`, `plate_summary_card.dart`, `repeat_offender_pill.dart`, `violation_tile.dart`
* `lib/view/profile/`: `profile_screen.dart`
* `lib/view/profile/widgets/`: `edit_profile_dialog.dart`, `language_setting_tile.dart`, `profile_header_card.dart`, `profile_menu_tile.dart`
* `lib/view/report/`: `map_picker_screen.dart`
* `lib/view/report/widgets/`: `before_after_view.dart`, `map_pin_card.dart`, `parking_fields.dart`, `plate_number_field.dart`
* `lib/view/staff/`: `staff_form_screen.dart`, `staff_list_screen.dart`
* `lib/view/staff/widgets/`: `replace_admin_dialog.dart`, `staff_tile.dart`, `ward_chip_selector.dart`
* `lib/viewmodel/`: `field_worker_view_model.dart`, `language_view_model.dart`, `offender_view_model.dart`, `spam_view_model.dart`, `staff_view_model.dart`, `user_view_model.dart`

### Reshma Bhurtel — 56 files
* `lib/model/`: `civic_badge.dart`, `pending_report.dart`, `truck_model.dart`
* `lib/repository/`: `offline_repo.dart`, `offline_repo_impl.dart`, `report_repo.dart`, `report_repo_impl.dart`, `routing_repo.dart`, `routing_repo_impl.dart`, `truck_repo.dart`, `truck_repo_impl.dart`
* `lib/services/`: `connectivity_service.dart`, `geo_service.dart`, `local_notification_service.dart`, `media_check_service.dart`, `watermark_service.dart`
* `lib/view/admin/dashboards/`: `waste_admin_dashboard.dart`
* `lib/view/dashboard/widgets/`: `upvote_button.dart`
* `lib/view/offline/`: `pending_uploads_screen.dart`
* `lib/view/offline/widgets/`: `offline_banner.dart`, `pending_upload_card.dart`, `pending_uploads_banner.dart`
* `lib/view/points/`: `my_points_screen.dart`
* `lib/view/points/widgets/`: `badge_tile.dart`, `how_to_earn_card.dart`, `points_history_tile.dart`, `points_summary_card.dart`
* `lib/view/profile/widgets/`: `reminder_setting_tile.dart`
* `lib/view/report/`: `create_report_screen.dart`, `reopen_report_screen.dart`
* `lib/view/report/widgets/`: `media_add_tile.dart`, `media_gallery.dart`, `media_picker_section.dart`, `media_source_sheet.dart`, `media_thumb.dart`, `page_dots.dart`, `reopen_card.dart`, `reopen_photo_box.dart`
* `lib/view/schedule/widgets/`: `reminder_switch_card.dart`
* `lib/view/truck/`: `driver_duty_screen.dart`, `live_truck_map_screen.dart`, `manage_trucks_screen.dart`, `route_editor_screen.dart`, `truck_form_screen.dart`
* `lib/view/truck/widgets/`: `duty_status_card.dart`, `live_tracking_card.dart`, `route_summary_tile.dart`, `truck_alert_card.dart`, `truck_eta_card.dart`, `truck_map_marker.dart`, `truck_tile.dart`, `working_hours_fields.dart`
* `lib/viewmodel/`: `offline_view_model.dart`, `points_view_model.dart`, `report_view_model.dart`, `truck_view_model.dart`

### Yasif Ansari — 71 files
* `lib/model/`: `flood_area_model.dart`, `missed_pickup_model.dart`, `parking_zone_model.dart`, `schedule_model.dart`
* `lib/repository/`: `feed_repo.dart`, `feed_repo_impl.dart`, `flood_area_repo.dart`, `flood_area_repo_impl.dart`, `map_repo.dart`, `map_repo_impl.dart`, `missed_pickup_repo.dart`, `missed_pickup_repo_impl.dart`, `parking_zone_repo.dart`, `parking_zone_repo_impl.dart`, `schedule_repo.dart`, `schedule_repo_impl.dart`
* `lib/services/`: `flood_cluster_service.dart`, `location_service.dart`
* `lib/view/admin/dashboards/`: `parking_admin_dashboard.dart`
* `lib/view/admin/`: `duplicates_screen.dart`
* `lib/view/admin/widgets/`: `duplicate_card.dart`
* `lib/view/city_map/`: `city_map_screen.dart`
* `lib/view/city_map/widgets/`: `closure_map_marker.dart`, `map_layer_panel.dart`, `map_legend.dart`, `map_report_sheet.dart`, `report_map_marker.dart`
* `lib/view/dashboard/`: `dashboard_screen.dart`, `home_screen.dart`
* `lib/view/dashboard/widgets/`: `category_filter_bar.dart`, `dashboard_nav_item.dart`, `feed_filter_sheet.dart`, `feed_greeting.dart`
* `lib/view/flood_area/`: `flood_area_form_screen.dart`, `flood_areas_screen.dart`
* `lib/view/flood_area/widgets/`: `flood_area_sheet.dart`, `flood_area_tile.dart`, `radius_slider.dart`
* `lib/view/missed_pickup/`: `missed_pickup_form_screen.dart`, `missed_pickups_admin_screen.dart`
* `lib/view/missed_pickup/widgets/`: `missed_pickup_card.dart`, `missed_pickup_status_pill.dart`, `missed_pickup_tile.dart`, `reschedule_sheet.dart`
* `lib/view/parking_zone/`: `parking_zone_editor_screen.dart`, `parking_zones_screen.dart`
* `lib/view/parking_zone/widgets/`: `zone_info_sheet.dart`, `zone_polygons.dart`, `zone_tile.dart`
* `lib/view/report/widgets/`: `boundary_warning.dart`, `location_section.dart`, `location_summary.dart`, `merged_notice_card.dart`, `streetlight_fields.dart`, `waste_type_selector.dart`, `water_depth_option.dart`, `water_depth_selector.dart`
* `lib/view/schedule/`: `collection_schedule_screen.dart`, `edit_ward_schedule_screen.dart`, `manage_schedule_screen.dart`
* `lib/view/schedule/widgets/`: `day_schedule_tile.dart`, `schedule_shimmer.dart`, `slot_editor_card.dart`, `ward_schedule_tile.dart`
* `lib/viewmodel/`: `feed_view_model.dart`, `flood_area_view_model.dart`, `map_view_model.dart`, `missed_pickup_view_model.dart`, `parking_zone_view_model.dart`, `report_filter.dart`, `schedule_view_model.dart`

### Lakpa Sherpa — 72 files
* `assets/  (whole folder)`
* `lib/model/`: `ai_suggestion.dart`, `comment_model.dart`, `pole_model.dart`
* `lib/repository/`: `admin_repo.dart`, `admin_repo_impl.dart`, `comment_repo.dart`, `comment_repo_impl.dart`, `pole_repo.dart`, `pole_repo_impl.dart`, `rating_repo.dart`, `rating_repo_impl.dart`
* `lib/services/`: `ai_vision_service.dart`, `priority_service.dart`
* `lib/view/admin/dashboards/`: `dashboard_router.dart`, `streetlight_admin_dashboard.dart`
* `lib/view/admin/`: `dept_admin_home_screen.dart`, `traffic_police_settings_screen.dart`
* `lib/view/admin/widgets/`: `admin_action_tile.dart`, `admin_actions_section.dart`, `assign_worker_sheet.dart`, `bulk_assign_bar.dart`, `choice_sheet.dart`, `dashboard_config.dart`, `dashboard_count_row.dart`, `dashboard_filter_sheet.dart`, `date_range_button.dart`, `department_dashboard_view.dart`, `score_badge.dart`
* `lib/view/ai/`: `ai_category_screen.dart`
* `lib/view/ai/widgets/`: `ai_analyzing_card.dart`, `ai_category_result.dart`, `ai_entry_card.dart`, `confidence_bar.dart`
* `lib/view/comments/`: `comments_screen.dart`
* `lib/view/comments/widgets/`: `comment_input_bar.dart`, `comment_tile.dart`, `comments_preview_card.dart`
* `lib/view/my_reports/`: `my_reports_screen.dart`
* `lib/view/my_reports/widgets/`: `my_report_card.dart`, `my_reports_summary.dart`
* `lib/view/pole/`: `manage_poles_screen.dart`, `pole_form_screen.dart`, `pole_scanner_screen.dart`
* `lib/view/pole/widgets/`: `pole_qr_card.dart`, `pole_tile.dart`, `scan_frame_overlay.dart`
* `lib/view/rating/`: `rate_resolution_screen.dart`
* `lib/view/rating/widgets/`: `given_rating_card.dart`, `rate_resolution_card.dart`, `rating_summary_card.dart`, `star_rating_bar.dart`
* `lib/view/report/`: `select_category_screen.dart`
* `lib/view/report/widgets/`: `anonymous_switch_card.dart`, `category_tile.dart`, `confidential_switch_card.dart`, `edit_withdraw_buttons.dart`, `sub_category_selector.dart`, `withdraw_dialog.dart`
* `lib/view/streetlight_map/`: `streetlight_map_screen.dart`
* `lib/view/streetlight_map/widgets/`: `pole_status_legend.dart`, `pole_status_marker.dart`, `pole_status_sheet.dart`, `pole_status_style.dart`
* `lib/viewmodel/`: `admin_view_model.dart`, `ai_view_model.dart`, `comment_view_model.dart`, `pole_view_model.dart`, `rating_view_model.dart`
* `ml/`: `README.md`, `evaluate_model.py`, `train_model.py`

### Anjana Sharma — 63 files
* `lib/model/`: `building_permit_model.dart`, `department_stats.dart`, `notification_model.dart`, `road_closure_model.dart`, `sla_config.dart`
* `lib/repository/`: `notification_repo.dart`, `notification_repo_impl.dart`, `permit_repo.dart`, `permit_repo_impl.dart`, `road_closure_repo.dart`, `road_closure_repo_impl.dart`, `sla_repo.dart`, `sla_repo_impl.dart`
* `lib/services/`: `push_notification_service.dart`
* `lib/view/admin/`: `admin_report_detail_screen.dart`
* `lib/view/admin/dashboards/`: `construction_admin_dashboard.dart`, `road_admin_dashboard.dart`, `water_admin_dashboard.dart`
* `lib/view/admin/widgets/`: `reject_reason_dialog.dart`, `reporter_info.dart`, `verify_reject_buttons.dart`
* `lib/view/ai/widgets/`: `pothole_suggestion_card.dart`
* `lib/view/notification/`: `notification_screen.dart`
* `lib/view/notification/widgets/`: `notification_bell.dart`, `notification_tile.dart`
* `lib/view/permit/`: `manage_permits_screen.dart`, `permit_form_screen.dart`, `permit_lookup_screen.dart`
* `lib/view/permit/widgets/`: `permit_not_found_card.dart`, `permit_result_card.dart`, `permit_search_bar.dart`, `permit_status_pill.dart`, `permit_tile.dart`
* `lib/view/report/`: `report_detail_screen.dart`, `report_success_screen.dart`, `track_report_screen.dart`
* `lib/view/report/widgets/`: `info_row.dart`, `report_info_section.dart`, `severity_option.dart`, `severity_selector.dart`, `tracking_id_box.dart`
* `lib/view/road_closure/`: `road_closure_form_screen.dart`, `road_closures_screen.dart`
* `lib/view/road_closure/widgets/`: `closure_dates_card.dart`, `closure_map_sheet.dart`, `road_closure_tile.dart`
* `lib/view/sla/`: `overdue_reports_screen.dart`, `sla_settings_screen.dart`
* `lib/view/sla/widgets/`: `overdue_alert_banner.dart`, `sla_hours_tile.dart`
* `lib/view/super_admin/`: `all_reports_screen.dart`, `departments_screen.dart`, `super_admin_home_screen.dart`
* `lib/view/super_admin/widgets/`: `all_reports_filter_sheet.dart`, `department_stats_card.dart`, `reassign_admin_sheet.dart`, `stat_cell.dart`, `summary_count_row.dart`
* `lib/viewmodel/`: `notification_view_model.dart`, `permit_view_model.dart`, `road_closure_view_model.dart`, `sla_view_model.dart`, `super_admin_view_model.dart`

Shared folders such as `lib/view/report/`, `lib/view/admin/`, `lib/repository/` contain files from several people — that is fine, Git only conflicts when two people change the **same file**.
