import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/custom_dialog.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
import 'package:swipe/modules/goals/presentation/widgets/goals_dialog_action_box.dart';

import 'widgets/goal_widgets_exporter.dart';

class GoalMainView extends HookConsumerWidget {
  final bool? isTherapist;
  const GoalMainView({
    super.key,
    this.isTherapist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(goalsViewModelProvider.notifier);

    useEffect(() {
      Future.microtask(() {
        // keep global context if you rely on it elsewhere
        ref.read(globalBuildContextProvider.notifier).state = context;
        notifier.fetchGoals();
      });
      return null;
    }, []);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: isTherapist == true
          ? AppBar(
              backgroundColor: context.backgroundColor,
              elevation: 0,
              centerTitle: true,
              title: Text(
                "Goals",
                style: TextStyle(
                  color: context.blackColor,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Lato",
                ),
              ),
            )
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showCustomDialog(context, child: GoalsDialogActionBox());
        },
        shape: const CircleBorder(),
        backgroundColor: context.primaryColor,
        elevation: 3,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: GoalBuilder(
          isTherapist: isTherapist!,
        ),
      ),
    );
  }
}
