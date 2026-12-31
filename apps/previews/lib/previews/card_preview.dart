import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

class CardPreview extends StatelessWidget {
  const CardPreview({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 280,
      child: LumenCard(
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LumenCardTitle(child: Text('Project Atlas')),
              SizedBox(height: 8),
              LumenCardDescription(
                child: Text('A focused space for the work that matters.'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
