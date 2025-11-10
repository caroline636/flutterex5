import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthly_expense/main.dart'; // Replace with your project name

void main() {
testWidgets('Expense app form and result screen test', (WidgetTester tester) async {
// Build our app and trigger a frame.
await tester.pumpWidget(const ExpenseApp());

// Verify that form fields are present expect(find.text('Monthly Income'), findsOneWidget); expect(find.text('Rent/EMI'), findsOneWidget); expect(find.text('Food Expenses'), findsOneWidget); expect(find.text('Transport Expenses'), findsOneWidget); expect(find.text('Other Expenses'), findsOneWidget);

// Enter some values
await tester.enterText(find.widgetWithText(TextFormField, 'Monthly Income'), '10000'); await tester.enterText(find.widgetWithText(TextFormField, 'Rent/EMI'), '3000');
await tester.enterText(find.widgetWithText(TextFormField, 'Food Expenses'), '2000'); await tester.enterText(find.widgetWithText(TextFormField, 'Transport Expenses'), '1000'); await tester.enterText(find.widgetWithText(TextFormField, 'Other Expenses'), '500');

// Tap the calculate button
await tester.tap(find.text('Calculate')); await tester.pumpAndSettle();
 

// Check if ResultScreen is displayed
expect(find.text('Monthly Income'), findsWidgets); // Appears again in result screen expect(find.text('Remaining Balance'), findsOneWidget);

// Verify the remaining balance value
// Remaining balance = 10000 - (3000+2000+1000+500) = 3500 expect(find.text('3500.00'), findsOneWidget); expect(find.textContaining('You are saving money!'), findsOneWidget);
});
}



budget_form_screen.dart

import 'package:flutter/material.dart'; import 'result_screen.dart';

class BudgetFormScreen extends StatefulWidget { const BudgetFormScreen({super.key});

@override
State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> { final _formKey = GlobalKey<FormState>();

final TextEditingController incomeController = TextEditingController(); final TextEditingController rentController = TextEditingController(); final TextEditingController foodController = TextEditingController(); final TextEditingController transportController = TextEditingController(); final TextEditingController othersController = TextEditingController();

@override
Widget build(BuildContext context) { return Scaffold(
appBar: AppBar(title: const Text("Budget Form")), body: Padding(
padding: const EdgeInsets.all(16.0), child: Form(
key: _formKey, child: ListView( children: [
buildNumberField("Monthly Income", incomeController, mustBePositive: true), buildNumberField("Rent/EMI", rentController),
buildNumberField("Food Expenses", foodController), buildNumberField("Transport Expenses", transportController), buildNumberField("Other Expenses", othersController),
const SizedBox(height: 20), ElevatedButton(
onPressed: () {
if (_formKey.currentState!.validate()) { Navigator.push(
 
context, MaterialPageRoute(
builder: (_) => ResultScreen(
income: double.parse(incomeController.text),
rent: double.parse(rentController.text.isEmpty ? "0" : rentController.text), food: double.parse(foodController.text.isEmpty ? "0" : foodController.text), transport: double.parse(transportController.text.isEmpty ? "0" :
transportController.text),
others: double.parse(othersController.text.isEmpty ? "0" : othersController.text),
),
),
);
}
},
child: const Text("Calculate"),
),
],
),
),
),
);
}

Widget buildNumberField(String label, TextEditingController controller, {bool mustBePositive
= false}) {
return TextFormField( controller: controller,
keyboardType: TextInputType.number,
decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()), validator: (value) {
if (value == null || value.isEmpty) return 'Enter $label'; final number = double.tryParse(value);
if (number == null) return 'Enter a valid number';
if (mustBePositive && number <= 0) return '$label must be positive'; return null;
},
);
}
}

main.dart

import 'package:flutter/material.dart'; import 'budget_form_screen.dart';

void main() {
runApp(const ExpenseApp());
}

class ExpenseApp extends StatelessWidget { const ExpenseApp({super.key});

@override
Widget build(BuildContext context) { return MaterialApp(
 
title: 'Monthly Expense Manager',
theme: ThemeData(primarySwatch: Colors.blue), home: const BudgetFormScreen(), debugShowCheckedModeBanner: false,
);
}
}


result_screen.dart

import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget { final double income, rent, food, transport, others;

const ResultScreen({ super.key,
required this.income, required this.rent, required this.food, required this.transport, required this.others,
});

@override
Widget build(BuildContext context) {
final double remainingBalance = income - (rent + food + transport + others); final bool isNegative = remainingBalance < 0;

return Scaffold(
appBar: AppBar(title: const Text("Result")), body: Padding(
padding: const EdgeInsets.all(16.0), child: Card(
elevation: 4,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(
padding: const EdgeInsets.all(16.0), child: Column(
crossAxisAlignment: CrossAxisAlignment.start, children: [
buildRow("Monthly Income", income), buildRow("Rent/EMI", rent), buildRow("Food Expenses", food), buildRow("Transport Expenses", transport), buildRow("Other Expenses", others),
const Divider(),
buildRow("Remaining Balance", remainingBalance, color: isNegative ? Colors.red : Colors.green),
const SizedBox(height: 10), Center(
child: Text( isNegative
? " You are overspending!"
 
: " You are saving money!", style: TextStyle(
color: isNegative ? Colors.red : Colors.green, fontWeight: FontWeight.bold,
fontSize: 16,
),
),
),
],
),
),
),
),
);
}

Widget buildRow(String label, double value, {Color? color}) { return Padding(
padding: const EdgeInsets.symmetric(vertical: 4.0), child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)), Text(
value.toStringAsFixed(2),
style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
),
],
),
);
}
}
