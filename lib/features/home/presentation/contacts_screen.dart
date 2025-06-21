import 'package:flutter/material.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color magenta = const Color(0xFFD8006C);
    final Color cardBg = Colors.white;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0F0),
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        foregroundColor: magenta,
        title: const Text(
          'Contatos de Apoio',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        children: [
          // UPIS
          _ContactCard(
            title: 'Núcleo de Práticas Jurídicas (UPIS)',
            description:
                'Presta assistência jurídica mediante encaminhamentos em direito de família e criminal, bem como acompanhamento das vítimas em audiência.',
            address:
                'SEP/Sul EQ 712/912 Conj. A - CEP: 70.331-510',
            phones: ['3445-6748', '3445-6761'],
            hours:
                '2ª a 6ª: manhã (9h-12h), tarde (14h-17h), noite (19h-22h)',
            email: 'contato@upis.br',
            magenta: magenta,
          ),
          const SizedBox(height: 18),
          // Defensoria Pública
          _ContactCard(
            title: 'Defensoria Pública',
            description:
                'O Núcleo de Defesa da Mulher acolhe e orienta mulheres vítimas de violência doméstica que necessitam de auxílio jurídico. Elabora ações cíveis, de família e acompanha processos criminais.',
            address:
                'Fórum José Júlio Leal Fagundes, Setor de Múltiplas Atividades Sul, Trecho 3, Lotes 4/6, BL 4 – Térreo',
            phones: ['(61) 3103-1926', '(61) 3103-1928'],
            hours: '2ª a 6ª, 12h às 19h',
            magenta: magenta,
          ),
          const SizedBox(height: 18),
          // Plantão
          _ContactCard(
            title: 'Plantão Defensoria Pública',
            description: '',
            address:
                'Fórum José Júlio Leal Fagundes, Setor de Múltiplas Atividades Sul, Trecho 3, Lotes 4/6, BL 1',
            phones: ['(61) 3103-1765'],
            hours: '',
            magenta: magenta,
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String title;
  final String description;
  final String address;
  final List<String> phones;
  final String hours;
  final String? email;
  final Color magenta;

  const _ContactCard({
    required this.title,
    required this.description,
    required this.address,
    required this.phones,
    required this.hours,
    required this.magenta,
    this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: magenta.withOpacity(0.09),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: magenta,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              description,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 15.5,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.place, color: magenta, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  address,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.phone, color: magenta, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  phones.join('  |  '),
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
          if (email != null && email!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.email, color: magenta, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    email!,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (hours.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, color: magenta, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hours,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
