import 'package:flutter/material.dart';
import '../data/notification_model.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  // Exemplo de notificações mockadas para MVP
  List<NotificationModel> _mockNotifications() {
    return [
      NotificationModel(
        id: '1',
        title: 'Alerta de Emergência',
        message: 'Um chamado de pânico foi registrado com sucesso.',
        dateTime: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      NotificationModel(
        id: '2',
        title: 'Bem-vinda!',
        message: 'Seu cadastro foi realizado com sucesso.',
        dateTime: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      // Adicione mais notificações fake se quiser
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _mockNotifications();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        backgroundColor: Colors.pink[50],
      ),
      body:
          notifications.isEmpty
              ? const Center(child: Text('Nenhuma notificação encontrada.'))
              : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final n = notifications[index];
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.pink,
                      child: Icon(Icons.notifications, color: Colors.white),
                    ),
                    title: Text(
                      n.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(n.message),
                    trailing: Text(
                      "${n.dateTime.hour.toString().padLeft(2, '0')}:${n.dateTime.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
