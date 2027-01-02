import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/account_review/widgets/account_tile.dart';
import 'package:urban_eye/view/account_review/widgets/block_account_sheet.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/spam_view_model.dart';

/// Sprint 7 - US-04 Spam and abuse protection (Super Admin)
///  Flagged: accounts with 3 or more reports rejected as fake
///  Blocked: accounts that cannot submit reports
///  Search:  find any account by email to block or unblock it
class AccountReviewScreen extends StatefulWidget {
  const AccountReviewScreen({super.key});

  @override
  State<AccountReviewScreen> createState() => _AccountReviewScreenState();
}

class _AccountReviewScreenState extends State<AccountReviewScreen> {
  late final Stream<List<UserModel>> _flagged;
  late final Stream<List<UserModel>> _blocked;
  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final vm = context.read<SpamViewModel>();
    _flagged = vm.watchFlagged();
    _blocked = vm.watchBlocked();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Widget _list(Stream<List<UserModel>> stream, String emptyTitle) {
    return StreamBuilder<List<UserModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const ListTileShimmer();
        final users = snapshot.data!;
        if (users.isEmpty) {
          return EmptyState(icon: Icons.verified_user_outlined, title: emptyTitle);
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final u in users)
              AccountTile(user: u, onTap: () => showBlockAccountSheet(context, u)),
          ],
        );
      },
    );
  }

  Widget _search(SpamViewModel vm) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppTextField(
          controller: emailController,
          label: "Email of the account",
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.alternate_email,
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: "Find account",
          icon: Icons.search,
          loading: vm.loading,
          onPressed: () => vm.search(emailController.text),
        ),
        const SizedBox(height: 16),
        if (vm.found != null)
          AccountTile(user: vm.found!, onTap: () => showBlockAccountSheet(context, vm.found!))
        else if (vm.searched)
          const EmptyState(icon: Icons.person_off_outlined, title: "No account with this email"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SpamViewModel>();

    return RoleGuard(
      allowed: const [Roles.superAdmin],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const TText("Account review"),
            bottom: TabBar(
              tabs: [
                Tab(text: tr("Flagged")),
                Tab(text: tr("Blocked")),
                Tab(text: tr("Search")),
              ],
            ),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                color: AppColors.skyLight,
                padding: const EdgeInsets.all(12),
                child: const TText(
                  "Accounts with 3 or more reports rejected as fake are flagged. Blocked accounts cannot submit reports. Each account can submit up to 10 reports per hour.",
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _list(_flagged, "No flagged accounts"),
                    _list(_blocked, "No blocked accounts"),
                    _search(vm),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
