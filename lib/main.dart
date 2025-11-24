import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';  // ← Add this line at the top with other imports

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
      ),
      home: CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  // ========== ZONE A: Variables ==========
  String display = '0';
  String firstNumber = '';
  String operator = '';
  bool shouldResetDisplay = false;

  // ========== ZONE B: Functions ==========
  void onNumberPressed(String number) {
    setState(() {
      if (display == '0' || shouldResetDisplay) {
        display = number;
        shouldResetDisplay = false;
      } else {
        display = display + number;
      }
    });
  }

  void onOperatorPressed(String op) {
    setState(() {
      firstNumber = display;
      operator = op;
      display = '$display $op';  // ← NEW! Show operator on display
      shouldResetDisplay = true;
    });
  }

  void onEqualsPressed() {
    setState(() {
      // Extract just the first number (before operator)
      String currentDisplay = display;
      List<String> parts = currentDisplay.split(' ');
      
      if (parts.length >= 2) {
        firstNumber = parts[0];
        operator = parts[1];
      }
      
      // Get the second number (what's currently being typed)
      String secondNumber = firstNumber == display ? display : display.split(' ').last;
      
      double num1 = double.parse(firstNumber);
      double num2 = double.parse(secondNumber);
      double result = 0;

      switch (operator) {
        case '+':
          result = num1 + num2;
          break;
        case '-':
          result = num1 - num2;
          break;
        case '×':
          result = num1 * num2;
          break;
        case '÷':
          result = num1 / num2;
          break;
      }

      if (result == result.toInt()) {
        display = result.toInt().toString();
      } else {
        display = result.toString();
      }

      firstNumber = '';
      operator = '';
    });
  }

  void onClearPressed() {
    setState(() {
      display = '0';
      firstNumber = '';
      operator = '';
      shouldResetDisplay = false;
    });
  }

  void onSquareRootPressed() {
  setState(() {
    double number = double.parse(display);
    double result = sqrt(number);
    
    if (result == result.toInt()) {
      display = result.toInt().toString();
    } else {
      display = result.toStringAsFixed(2);  // 2 decimal places
    }
  });
}

  Widget buildButton(String text, Color color, VoidCallback onPressed, {bool isWide = false}) {
    return Expanded(
      flex: isWide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isWide ? 40 : 50),
            ),
            padding: EdgeInsets.all(0),
          ),
          child: Container(
            alignment: isWide ? Alignment.centerLeft : Alignment.center,
            padding: isWide ? EdgeInsets.only(left: 32) : EdgeInsets.zero,
            child: Text(
              text,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNumberButton(String number) {
    return buildButton(
      number,
      Color(0xFF333333),
      () => onNumberPressed(number),
    );
  }

  Widget buildOperatorButton(String op) {
    return buildButton(
      op,
      Color(0xFFFF9500),
      () => onOperatorPressed(op),
    );
  }

  // ========== ZONE C: Build UI ==========
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Display Area
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Text(
                  display,
                  style: TextStyle(
                    fontSize: display.length > 10 ? 60 : 80,  // ← NEW! Smaller text for long displays
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ),

            // Buttons Area
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  // Row 1: AC, +/-, %, ÷
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('AC', Color(0xFFA5A5A5), onClearPressed),
                        buildButton('√', Color(0xFFA5A5A5), onSquareRootPressed),
                        buildButton('%', Color(0xFFA5A5A5), () {}),
                        buildOperatorButton('÷'),
                      ],
                    ),
                  ),

                  // Row 2: 7, 8, 9, ×
                  Expanded(
                    child: Row(
                      children: [
                        buildNumberButton('7'),
                        buildNumberButton('8'),
                        buildNumberButton('9'),
                        buildOperatorButton('×'),
                      ],
                    ),
                  ),

                  // Row 3: 4, 5, 6, -
                  Expanded(
                    child: Row(
                      children: [
                        buildNumberButton('4'),
                        buildNumberButton('5'),
                        buildNumberButton('6'),
                        buildOperatorButton('-'),
                      ],
                    ),
                  ),

                  // Row 4: 1, 2, 3, +
                  Expanded(
                    child: Row(
                      children: [
                        buildNumberButton('1'),
                        buildNumberButton('2'),
                        buildNumberButton('3'),
                        buildOperatorButton('+'),
                      ],
                    ),
                  ),

                  // Row 5: 0, ., =
                  Expanded(
                    child: Row(
                      children: [
                        buildButton('0', Color(0xFF333333), () => onNumberPressed('0'), isWide: true),
                        buildButton('.', Color(0xFF333333), () => onNumberPressed('.')),
                        buildButton('=', Color(0xFFFF9500), onEqualsPressed),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}