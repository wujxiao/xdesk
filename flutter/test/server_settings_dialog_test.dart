import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/mobile/pages/server_page.dart';
import 'package:flutter_hbb/mobile/widgets/dialog.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';

class _Binding extends Fake implements RustdeskImpl {
  @override
  bool isCustomClient({dynamic hint}) => false;

  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;
}

class _Server extends Fake implements ServerModel {}

void main() {
  testWidgets('scam warning unlocks agreement after ten seconds',
      (tester) async {
    platformFFI.setBindingForTesting(_Binding());
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ScamWarningDialog(serverModel: _Server())),
    ));

    final agree = find.byType(ElevatedButton);
    expect(find.text('I Agree (10s)'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(agree).onPressed, isNull);

    await tester.pump(const Duration(seconds: 9));
    expect(find.text('I Agree (1s)'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(agree).onPressed, isNull);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('I Agree'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(agree).onPressed, isNotNull);
  });

  testWidgets('server settings do not expose the configured API server',
      (tester) async {
    platformFFI.setBindingForTesting(_Binding());
    await tester.pumpWidget(MaterialApp(
      navigatorKey: globalKey,
      home: const Scaffold(),
    ));

    showServerSettingsWithValue(
      ServerConfig(
        idServer: 'id.example.com',
        apiServer: 'https://api.example.com',
      ),
      OverlayDialogManager(),
      null,
    );
    await tester.pumpAndSettle();

    expect(find.text('ID Server'), findsOneWidget);
    expect(find.text('Key'), findsOneWidget);
    expect(find.text('API Server'), findsNothing);
    expect(find.text('https://api.example.com'), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('server key is visible while focused and masked on blur',
      (tester) async {
    final controller = TextEditingController(text: 'short-key');
    final otherFocus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(otherFocus.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            serverSettingsTextFormField(
              label: 'Key',
              controller: controller,
              errorMsg: '',
              maskStoredKey: true,
            ),
            TextField(focusNode: otherFocus),
          ],
        ),
      ),
    ));

    final mask = find.text('*' * 32);
    final keyField = find.byType(TextField).first;
    final editable = find.byType(EditableText).first;
    expect(mask, findsOneWidget);
    expect(tester.widget<EditableText>(editable).obscureText, isTrue);

    await tester.tap(keyField);
    await tester.pump();
    expect(mask, findsNothing);
    expect(tester.widget<EditableText>(editable).obscureText, isFalse);
    final replacement = 'b' * 80;
    await tester.enterText(keyField, replacement);

    otherFocus.requestFocus();
    await tester.pump();
    expect(mask, findsOneWidget);
    expect(tester.widget<EditableText>(editable).obscureText, isTrue);
    expect(controller.text, replacement);

    controller.clear();
    await tester.pump();
    expect(mask, findsNothing);
  });

  testWidgets('server settings text fields preserve literal input',
      (tester) async {
    final controller = TextEditingController(text: 'AbCdR1c1E=');
    addTearDown(controller.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: serverSettingsTextFormField(
          label: 'Key',
          controller: controller,
          errorMsg: '',
          autofocus: true,
        ),
      ),
    ));

    final textField = tester.widget<TextField>(find.byType(TextField));

    expect(textField.controller, controller);
    expect(textField.autofocus, isTrue);
    expect(textField.keyboardType, TextInputType.visiblePassword);
    expect(textField.textCapitalization, TextCapitalization.none);
    expect(textField.autocorrect, isFalse);
    expect(textField.enableSuggestions, isFalse);
    expect(textField.smartDashesType, SmartDashesType.disabled);
    expect(textField.smartQuotesType, SmartQuotesType.disabled);
    expect(textField.enableIMEPersonalizedLearning, isFalse);
    expect(
      textField.spellCheckConfiguration,
      const SpellCheckConfiguration.disabled(),
    );
  });
}
