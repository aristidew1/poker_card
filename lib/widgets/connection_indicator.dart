import 'package:flutter/material.dart';

import '../services/client_connection.dart';

class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({this.status, this.host = false, super.key});

  final ClientConnectionStatus? status;
  final bool host;

  @override
  Widget build(BuildContext context) {
    final effective = host ? ClientConnectionStatus.connected : status;
    final (label, color) = switch (effective) {
      ClientConnectionStatus.connected => ('Connecté', const Color(0xFF32D583)),
      ClientConnectionStatus.connecting => ('Connexion…', Colors.amber),
      ClientConnectionStatus.reconnecting => ('Reconnexion…', Colors.amber),
      ClientConnectionStatus.disconnected ||
      null => ('Déconnecté', Colors.redAccent),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
