import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  void _editUserName(BuildContext context, AppProvider provider) {
    final controller = TextEditingController(text: provider.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Perfil'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre de usuario'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              provider.setUserName(controller.text.trim());
              Navigator.of(ctx).pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context, AppProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas salir de tu cuenta?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await provider.logout();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
            child: Text('Perfil', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(appProvider.userName?.isNotEmpty == true ? appProvider.userName! : 'Sin nombre de usuario'),
                  subtitle: Text(appProvider.currentUserEmail ?? ''),
                  trailing: const Icon(Icons.edit, size: 20),
                  onTap: () => _editUserName(context, appProvider),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  onTap: () => _logout(context, appProvider),
                ),
              ],
            ),
          ).animate().slideY(begin: 0.1),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
            child: Text('Aparariencia', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Modo Oscuro'),
              trailing: Switch(
                value: appProvider.isDarkMode,
                onChanged: (_) => appProvider.toggleTheme(),
              ),
            ),
          ).animate().slideX(begin: 0.1, delay: 100.ms),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
            child: Text('Conectividad', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Card(
            child: ListTile(
              leading: Icon(
                appProvider.isConnected ? Icons.wifi : Icons.wifi_off,
                color: appProvider.isConnected ? Colors.green : Colors.red,
              ),
              title: const Text('Estado de red'),
              subtitle: Text(appProvider.isConnected ? 'Conectado a internet' : 'Sin conexión'),
            ),
          ).animate().slideX(begin: 0.1, delay: 200.ms),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
            child: Text('Acerca de', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Información de la App'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const AlertDialog(
                        title: Text('Router Fast'),
                        content: Text('Aplicación para cálculo de rutas y tiempos estimados de llegada, con soporte para mapas offline y online.\n\nDesarrollado para proyecto escolar.'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: const Text('Calificar App'),
                  onTap: () {},
                ),
              ],
            ),
          ).animate().slideX(begin: 0.1, delay: 300.ms),
        ],
      ),
    );
  }
}
