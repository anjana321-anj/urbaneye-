# Reshma Bhurtel — UrbanEye Sprint 1 to 5 Features

This document provides a summary of the features and modules completed for UrbanEye under Reshma Bhurtel's ownership.

## Feature Modules Summary

### 1. Photo and Video Upload (US-05)
- **Files**: `lib/services/media_upload_service.dart`, `lib/services/media_validator_service.dart`, `lib/model/media_item.dart`, `lib/view/common/widgets/video_preview_widget.dart`
- **Capabilities**: Photo & short video picking, file size constraint validation (max 15MB/50MB), thumbnail previewing.

### 2. Timestamp and Location Watermark (US-07)
- **Files**: `lib/services/watermark_service.dart`, `lib/view/common/widgets/watermark_overlay.dart`, `lib/view/common/widgets/watermark_badge.dart`
- **Capabilities**: Formats ISO date, Ward number, and 5-decimal GPS latitude/longitude into a visible verification watermark overlay on photo proofs.

### 3. Garbage Pile & Overflowing Bin Reports (US-21, US-22)
- **Files**: `lib/constants/report_categories.dart`, `lib/view/report/create_garbage_report_screen.dart`, `lib/view/report/create_overflow_bin_screen.dart`, `lib/model/garbage_request_model.dart`, `lib/repository/waste_repo_impl.dart`
- **Capabilities**: Categorization, hazardous waste flagging, overflow severity slider, bin ID input, and Firestore reporting.

### 4. Auto-Forwarding to Department Admin (US-16)
- **Files**: `lib/repository/routing_repo_impl.dart`, `lib/services/auto_routing_rules.dart`, `lib/services/routing_escalation_service.dart`, `lib/services/department_notification_builder.dart`
- **Capabilities**: Automated routing of waste reports to Waste Management Department Admin based on category and ward rules.

### 5. "I Face This Too" Upvoting (US-12)
- **Files**: `lib/model/report_model.dart`, `lib/view/common/widgets/upvote_button.dart`, `lib/view/common/widgets/animated_upvote_button.dart`, `lib/constants/sort_by.dart`
- **Capabilities**: Upvote count tracking, duplicate voter prevention, animated feedback, and sorting by most upvoted.

### 6. Collection Day Reminder Notification (US-26)
- **Files**: `lib/model/schedule_model.dart`, `lib/services/local_notification_service.dart`, `lib/view/citizen/collection_schedule_screen.dart`, `lib/view/citizen/widgets/reminder_time_picker.dart`, `lib/services/reminder_snooze_service.dart`
- **Capabilities**: Weekly 7:00 AM local scheduled notifications on garbage pickup mornings with customizable time & snooze options.

### 7. Waste Management Admin Dashboard (US-33)
- **Files**: `lib/view/admin/waste_admin_dashboard_screen.dart`, `lib/view/admin/widgets/waste_truck_tracker.dart`, `lib/view/admin/widgets/waste_staff_dispatch_panel.dart`, `lib/view/admin/widgets/waste_kpi_card.dart`, `lib/view/admin/widgets/waste_report_search_bar.dart`, `lib/services/waste_export_service.dart`
- **Capabilities**: Real-time KPI summary, live collection truck route tracking %, staff dispatch panel, search/filter bar, and CSV report export.
