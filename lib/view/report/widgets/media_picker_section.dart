import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/report/widgets/media_add_tile.dart';
import 'package:urban_eye/view/report/widgets/media_source_sheet.dart';
import 'package:urban_eye/view/report/widgets/media_thumb.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-05: camera or gallery. Up to 5 photos (5 MB each) OR 1 video (30 s).
class MediaPickerSection extends StatelessWidget {
  const MediaPickerSection({super.key});

  Future<void> _pick(BuildContext context, {required bool video}) async {
    final vm = context.read<ReportViewModel>();
    final source = await showMediaSourceSheet(context, video: video);
    if (source == null) return;
    if (video) {
      await vm.addVideo(source);
    } else {
      await vm.addPhoto(source);
    }
    if ((vm.error ?? "").isNotEmpty) Fluttertoast.showToast(msg: tr(vm.error!));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;
    final canAddPhoto =
        draft.video == null && draft.photos.length < AppRules.maxPhotos;
    final canAddVideo = draft.photos.isEmpty && draft.video == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          "Photo or video proof",
          subtitle: vm.isEditing
              ? "Add new media only if you want to replace the old one"
              : "${tr("Required")} · ${tr("up to")} ${AppRules.maxPhotos} ${tr("photos or one")} ${AppRules.maxVideoSeconds}s ${tr("video")}",
        ),
        SizedBox(
          height: 96,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              if (canAddPhoto)
                MediaAddTile(
                  icon: Icons.add_a_photo_outlined,
                  label: "Photo",
                  onTap: () => _pick(context, video: false),
                ),
              if (canAddVideo)
                MediaAddTile(
                  icon: Icons.videocam_outlined,
                  label: "Video",
                  onTap: () => _pick(context, video: true),
                ),
              for (int i = 0; i < draft.photos.length; i++)
                MediaThumb(file: draft.photos[i], onRemove: () => vm.removePhoto(i)),
              if (draft.video != null) MediaThumb(onRemove: vm.removeVideo),
            ],
          ),
        ),
        if (vm.isParking)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: TText(
              "Parking photos are stamped with date, time and GPS. Gallery photos older than 24 hours are not accepted.",
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ),
      ],
    );
  }
}
