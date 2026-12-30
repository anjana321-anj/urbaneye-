import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/permit/widgets/permit_not_found_card.dart';
import 'package:urban_eye/view/permit/widgets/permit_result_card.dart';
import 'package:urban_eye/view/permit/widgets/permit_search_bar.dart';
import 'package:urban_eye/view/report/create_report_screen.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Sprint 6 - US-51 Building permit verification lookup (citizen)
///  1. search by permit number, house number or ward
///  2. result shows permit status, approved floors and validity date
///  3. no permit found -> "Report this building"
class PermitLookupScreen extends StatefulWidget {
  const PermitLookupScreen({super.key});

  @override
  State<PermitLookupScreen> createState() => _PermitLookupScreenState();
}

class _PermitLookupScreenState extends State<PermitLookupScreen> {
  final TextEditingController searchController = TextEditingController();
  int? ward;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<PermitViewModel>().reset(),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _search(PermitViewModel vm) async {
    FocusScope.of(context).unfocus();
    await vm.search(text: searchController.text, ward: ward);
    if (vm.error != null && vm.error!.isNotEmpty) {
      Fluttertoast.showToast(msg: tr(vm.error!));
    }
  }

  /// Opens a construction report ("Report this building").
  void _report() {
    context.read<ReportViewModel>().startDraft(Categories.construction);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateReportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PermitViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Check building permit")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TText(
            "Check if a building has an approved construction permit before reporting it.",
            style: TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 14),
          PermitSearchBar(
            searchBy: vm.searchBy,
            onSearchByChanged: (value) {
              searchController.clear();
              vm.setSearchBy(value);
            },
            controller: searchController,
            ward: ward,
            onWardChanged: (value) => setState(() => ward = value),
            loading: vm.loading,
            onSearch: () => _search(vm),
          ),
          const SizedBox(height: 16),
          if (vm.loading)
            const ReportListShimmer(count: 2, scrollable: false)
          else if (vm.notFound)
            PermitNotFoundCard(onReport: _report)
          else
            for (final permit in vm.results)
              PermitResultCard(permit: permit, onReport: _report),
        ],
      ),
    );
  }
}
