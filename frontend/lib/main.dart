import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/notas_provider.dart';
import 'models/nota.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotasProvider()..loadPreferences()),
      ],
      child: Consumer<NotasProvider>(
        builder: (ctx, provider, _) => MaterialApp(
          title: 'Mi Anotador',
          debugShowCheckedModeBanner: false,
          theme: provider.isDarkMode ? ThemeData.dark() : ThemeData.light(),
          // LA MAGIA ESTÁ AQUÍ: Si está autenticado muestra el Home, si no, el Login
          home: provider.isAuth ? HomeScreen() : LoginScreen(),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA DE LOGIN / REGISTRO
// ==========================================
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true; // Alterna entre Login y Registro
  bool _isLoading = false;
  
  final _nombreC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  void _submit() async {
    final provider = Provider.of<NotasProvider>(context, listen: false);
    
    if (_emailC.text.isEmpty || _passC.text.isEmpty || (!_isLogin && _nombreC.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Por favor, completa todos los campos"), backgroundColor: Colors.orange));
      return;
    }

    setState(() => _isLoading = true);
    String? error;

    if (_isLogin) {
      error = await provider.login(_emailC.text, _passC.text);
    } else {
      error = await provider.register(_nombreC.text, _emailC.text, _passC.text);
      if (error == null) {
        setState(() => _isLogin = true);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Registro exitoso. ¡Ahora inicia sesión!"), backgroundColor: Colors.green));
      }
    }

    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'logo_app',
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
              
              SizedBox(height: 20),
              Text(
                _isLogin ? "Bienvenido a Mi Anotador" : "Crear Cuenta", 
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)
              ),
              SizedBox(height: 30),
              
              if (!_isLogin)
                TextField(
                  controller: _nombreC, 
                  decoration: InputDecoration(labelText: "Tu Nombre", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: Icon(Icons.person))
                ),
              if (!_isLogin) SizedBox(height: 15),
              
              TextField(
                controller: _emailC, 
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: "Correo Electrónico", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: Icon(Icons.email))
              ),
              SizedBox(height: 15),
              
              TextField(
                controller: _passC, 
                obscureText: true,
                decoration: InputDecoration(labelText: "Contraseña", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: Icon(Icons.lock))
              ),
              SizedBox(height: 25),
              
              _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white
                    ),
                    onPressed: _submit,
                    child: Text(_isLogin ? "Ingresar" : "Registrarse", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
              SizedBox(height: 15),
              
              TextButton(
                onPressed: () => setState(() { _isLogin = !_isLogin; _passC.clear(); }),
                child: Text(_isLogin ? "¿No tienes cuenta? Regístrate aquí" : "¿Ya tienes cuenta? Inicia sesión", style: TextStyle(fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA PRINCIPAL (EL TABLERO)
// ==========================================
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filtroBusqueda = '';

  DateTime? _parsearFecha(String fechaStr) {
    if (fechaStr.isEmpty) return null;
    try {
      final partes = fechaStr.split('/');
      return DateTime(int.parse(partes[2]), int.parse(partes[1]), int.parse(partes[0]));
    } catch (e) { return null; }
  }

  List<Nota> _obtenerNotasOrdenadas(List<Nota> notas) {
    List<Nota> filtradas = notas.where((n) => n.titulo.toLowerCase().contains(_filtroBusqueda.toLowerCase())).toList();
    List<Nota> sinFecha = filtradas.where((n) => n.fechaDesde.isEmpty).toList();
    List<Nota> conFecha = filtradas.where((n) => n.fechaDesde.isNotEmpty).toList();

    conFecha.sort((a, b) {
      DateTime fechaA = _parsearFecha(a.fechaDesde) ?? DateTime(2100);
      DateTime fechaB = _parsearFecha(b.fechaDesde) ?? DateTime(2100);
      return fechaA.compareTo(fechaB);
    });

    return [...sinFecha, ...conFecha];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NotasProvider>(context);
    final notasOrdenadas = _obtenerNotasOrdenadas(provider.notas);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/images/logo.png'),
        ),
        
        title: Text("Anotador de ${provider.usuarioNombre.split(' ')[0]}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: "Cerrar sesión",
            onPressed: () => provider.logout(),
          ),
          IconButton(
            icon: Icon(provider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => provider.toggleTheme(),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (valor) => setState(() => _filtroBusqueda = valor),
              decoration: InputDecoration(
                hintText: "Buscar notas por título...",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: provider.isDarkMode ? Colors.grey[800] : Colors.grey[200],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: provider.isLoading
                ? Center(child: CircularProgressIndicator())
                : notasOrdenadas.isEmpty
                    ? Center(child: Text(_filtroBusqueda.isEmpty ? "No hay notas. ¡Crea una!" : "No se encontraron resultados", style: GoogleFonts.lato(fontSize: 18, color: Colors.grey)))
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        itemCount: notasOrdenadas.length,
                        itemBuilder: (ctx, i) {
                          final nota = notasOrdenadas[i];
                          return Dismissible(
                            key: Key('nota_${nota.id}'),
                            background: Container(color: Colors.red, alignment: Alignment.centerLeft, padding: EdgeInsets.only(left: 20), child: Icon(Icons.delete, color: Colors.white)),
                            secondaryBackground: Container(color: Colors.orange, alignment: Alignment.centerRight, padding: EdgeInsets.only(right: 20), child: Icon(Icons.archive, color: Colors.white)),
                            confirmDismiss: (direction) async {
                              if (direction == DismissDirection.startToEnd) {
                                provider.deleteNota(nota.id);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nota eliminada')));
                                return true;
                              } else {
                                provider.toggleArchivar(nota.id, nota.archivada);
                                return false; 
                              }
                            },
                            child: Card(
                              margin: EdgeInsets.symmetric(vertical: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: _getColor(nota.etiqueta).withOpacity(0.5), width: 2)),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                title: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (nota.fechaDesde.isNotEmpty)
                                      Container(
                                        margin: EdgeInsets.only(bottom: 8),
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.calendar_today, size: 14), SizedBox(width: 5),
                                            Text("Inicio: ${nota.fechaDesde}", style: GoogleFonts.lato(fontSize: 13, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                    Text(nota.titulo, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, decoration: nota.archivada ? TextDecoration.lineThrough : null, color: nota.archivada ? Colors.grey : null)),
                                  ],
                                ),
                                trailing: Icon(Icons.chevron_right, color: Colors.grey),
                                onTap: () => _mostrarDetalle(context, nota, provider),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _mostrarForm(context),
      ),
    );
  }

  Color _getColor(String etiqueta) {
    if (etiqueta == 'Urgente') return Colors.red;
    if (etiqueta == 'Trabajo') return Colors.blue;
    return Colors.green;
  }

  void _mostrarDetalle(BuildContext context, Nota nota, NotasProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(nota.titulo, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📝 Descripción:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            Text(nota.descripcion, style: TextStyle(fontSize: 16)),
            SizedBox(height: 15),
            Text("🏷️ Etiqueta:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            Chip(label: Text(nota.etiqueta), backgroundColor: _getColor(nota.etiqueta).withOpacity(0.3)),
            SizedBox(height: 10),
            if (nota.fechaDesde.isNotEmpty) ...[
              Text("📅 Fecha de Inicio:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              Text(nota.fechaDesde, style: TextStyle(fontSize: 16)),
              SizedBox(height: 5),
            ],
            if (nota.fechaHasta.isNotEmpty) ...[
              Text("⏳ Fecha de Fin:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              Text(nota.fechaHasta, style: TextStyle(fontSize: 16)),
            ],
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.archive, color: Colors.orange), onPressed: () { provider.toggleArchivar(nota.id, nota.archivada); Navigator.pop(context); }),
          IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () { provider.deleteNota(nota.id); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nota eliminada'))); }),
          TextButton(child: Text("Cerrar"), onPressed: () => Navigator.pop(context))
        ],
      ),
    );
  }

  void _mostrarForm(BuildContext context) {
    final tituloC = TextEditingController();
    final descC = TextEditingController();
    final fechaDesdeC = TextEditingController();
    final fechaHastaC = TextEditingController();
    String etiqueta = 'Personal';

    Future<void> _seleccionarFecha(BuildContext context, TextEditingController controller) async {
      final DateTime? seleccion = await showDatePicker(
        context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2101), helpText: 'Seleccionar fecha', cancelText: 'Cancelar', confirmText: 'Aceptar'
      );
      if (seleccion != null) { controller.text = "${seleccion.day}/${seleccion.month}/${seleccion.year}"; }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Nueva Tarea", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
              TextField(controller: tituloC, decoration: InputDecoration(labelText: "Título")),
              TextField(controller: descC, decoration: InputDecoration(labelText: "Descripción")),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: fechaDesdeC, readOnly: true, decoration: InputDecoration(labelText: "Desde", suffixIcon: Icon(Icons.calendar_today)), onTap: () => _seleccionarFecha(context, fechaDesdeC))),
                  SizedBox(width: 10),
                  Expanded(child: TextField(controller: fechaHastaC, readOnly: true, decoration: InputDecoration(labelText: "Hasta", suffixIcon: Icon(Icons.event)), onTap: () => _seleccionarFecha(context, fechaHastaC))),
                ],
              ),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: etiqueta,
                decoration: InputDecoration(labelText: "Etiqueta"),
                items: ['Personal', 'Trabajo', 'Urgente'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => etiqueta = v!,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15)),
                onPressed: () {
                  if (fechaDesdeC.text.isNotEmpty && fechaHastaC.text.isNotEmpty) {
                    DateTime inicio = _parsearFecha(fechaDesdeC.text)!;
                    DateTime fin = _parsearFecha(fechaHastaC.text)!;
                    if (fin.isBefore(inicio)) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('⚠️ Error: La fecha "Hasta" no puede ser anterior a "Desde"'), backgroundColor: Colors.redAccent));
                      return; 
                    }
                  }
                  if (tituloC.text.isNotEmpty) {
                    final n = Nota(id: 0, titulo: tituloC.text, descripcion: descC.text, etiqueta: etiqueta, archivada: false, fechaDesde: fechaDesdeC.text, fechaHasta: fechaHastaC.text);
                    Provider.of<NotasProvider>(context, listen: false).addNota(n);
                    Navigator.pop(context);
                  }
                },
                child: Text("Guardar Nota", style: TextStyle(fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }
}