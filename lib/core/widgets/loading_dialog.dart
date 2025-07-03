import 'package:flutter/material.dart';

void showCustomLoadingDialog(BuildContext context, {String? text}) {
  showDialog(
    context: context,
    barrierDismissible: false, // impede fechar ao clicar fora
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: CircularProgressIndicator(
                  strokeWidth: 5,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD8006C)),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                text ?? 'Salvando suas informações...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  color: Color(0xFFD8006C),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Para fechar o modal:
void closeCustomLoadingDialog(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop();
}
