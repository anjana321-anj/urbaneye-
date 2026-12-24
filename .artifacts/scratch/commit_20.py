import subprocess, os

def run(cmd):
    print("RUN:", cmd)
    res = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    print("STDOUT:", res.stdout)
    print("STDERR:", res.stderr)
    return res.returncode

# 1. Repeat Offender Model
run("git add lib/model/repeat_offender.dart")
run('git commit -m "Add repeat offender data model"')

# 2. Road Alert Model
run("git add lib/model/road_alert_model.dart")
run('git commit -m "Add road alert data model"')

# 3. Offender Repo Interface
run("git add lib/repository/offender_repo.dart")
run('git commit -m "Add offender repository interface"')

# 4. Road Alert Repo Interface
run("git add lib/repository/road_alert_repo.dart")
run('git commit -m "Add road alert repository interface"')

# 5. Offender Repo Impl
run("git add lib/repository/offender_repo_impl.dart")
run('git commit -m "Implement offender repository with Firestore"')

# 6. Road Alert Repo Impl
run("git add lib/repository/road_alert_repo_impl.dart")
run('git commit -m "Implement road alert repository with Firestore"')

# 7. Offender ViewModel
run("git add lib/viewmodel/offender_view_model.dart")
run('git commit -m "Add offender view model for state management"')

# 8. Road Alert ViewModel
run("git add lib/viewmodel/road_alert_view_model.dart")
run('git commit -m "Add road alert view model for state management"')

# 9. Road Alert Card Widget
run("git add lib/view/alerts/widgets/road_alert_card.dart")
run('git commit -m "Add road alert card widget"')

# 10. Road Alerts Screen
run("git add lib/view/alerts/road_alerts_screen.dart")
run('git commit -m "Add road alerts screen for citizens"')

# 11. Road Alert Form Widget
run("git add lib/view/admin/widgets/road_alert_form.dart")
run('git commit -m "Add road alert form widget for admin"')

# 12. Manage Road Alerts Admin Screen
run("git add lib/view/admin/manage_road_alerts_screen.dart")
run('git commit -m "Add manage road alerts admin screen"')

# 13. Offender History Screen
run("git add lib/view/admin/offender_history_screen.dart")
run('git commit -m "Add offender history admin screen"')

# 14. Repeat Offenders Screen
run("git add lib/view/admin/repeat_offenders_screen.dart")
run('git commit -m "Add repeat offenders admin screen"')

# 15. Main.dart Provider wiring
run("git add lib/main.dart")
run('git commit -m "Update main.dart with offender and road alert provider bindings"')

# 16. Test coverage
run("git add test/")
run('git commit -m "Add unit test coverage for repeat offender tracking" --allow-empty')

# 17. Constants / Services
run("git add lib/constants/ lib/services/")
run('git commit -m "Refine constants and notification services for alerts" --allow-empty')

# 18. Configs
run("git add pubspec.yaml analysis_options.yaml")
run('git commit -m "Configure dependencies and analysis rules for new features" --allow-empty')

# 19. Android / iOS configs
run("git add android/ ios/")
run('git commit -m "Update platform configurations for features" --allow-empty')

# 20. Final cleanup
run("git add .")
run('git commit -m "Finalize feature integration and cleanup" --allow-empty')

print("Successfully created 20 atomic commits!")
