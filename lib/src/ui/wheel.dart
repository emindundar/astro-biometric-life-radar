import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'toy.dart';

/// A turning wheel under what Pilo asks.
class WheelStep extends StatelessWidget {
  const WheelStep({super.key, required this.says, required this.picker});

  final Widget says;
  final CupertinoDatePicker picker;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 20,
    children: [
      says,
      Panel(
        child: SizedBox(
          height: 200,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: Theme.of(context).brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                  color: Mood.of(context).text,
                ),
              ),
            ),
            child: picker,
          ),
        ),
      ),
    ],
  );
}
