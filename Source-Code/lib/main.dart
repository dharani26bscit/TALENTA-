import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'state/talenta_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = TalentaController();
  await controller.initialize();
  runApp(TalentaApp(controller: controller));
}
