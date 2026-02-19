import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nota.dart';

class NotasProvider extends ChangeNotifier {

  String baseUrl = 'http://127.0.0.1:3000/api'; 
  
  List<Nota> _notas = [];
  bool _isLoading = false;
  bool _isDarkMode = false;

  int? _usuarioId;
  String _usuarioNombre = '';
  String? _token; // El "Pase VIP"

  List<Nota> get notas => _notas;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  
  bool get isAuth => _token != null; 
  String get usuarioNombre => _usuarioNombre;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"email": email, "password": password})
      );
      final data = json.decode(res.body);
      
      if (res.statusCode == 200) {
        _token = data['token'];
        _usuarioId = data['usuario']['id'];
        _usuarioNombre = data['usuario']['nombre'];
        notifyListeners();
        await getNotas(); 
        return null; 
      }
      return data['msg'] ?? 'Error al iniciar sesión';
    } catch (e) {
      return 'Error de conexión con el servidor';
    }
  }

  Future<String?> register(String nombre, String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"nombre": nombre, "email": email, "password": password})
      );
      final data = json.decode(res.body);
      
      if (res.statusCode == 201) {
        return null; 
      }
      return data['msg'] ?? 'Error al registrar usuario';
    } catch (e) {
      return 'Error de conexión con el servidor';
    }
  }

  void logout() {
    _token = null;
    _usuarioId = null;
    _usuarioNombre = '';
    _notas = []; 
    notifyListeners();
  }

  Future<void> getNotas() async {
    if (_usuarioId == null) return; 

    _isLoading = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse('$baseUrl/notas?usuarioId=$_usuarioId'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        _notas = (data['data'] as List).map((e) => Nota.fromJson(e)).toList();
      }
    } catch (e) {
      print("Error conexión: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addNota(Nota nota) async {
    try {
      final bodyData = nota.toJson();
      bodyData['usuarioId'] = _usuarioId ?? 1; 

      await http.post(
        Uri.parse('$baseUrl/notas'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(bodyData)
      );
      await getNotas(); // Recargamos la lista actualizada
    } catch (e) {
      print("Error al crear: $e");
    }
  }

  Future<void> deleteNota(int id) async {
    _notas.removeWhere((n) => n.id == id);
    notifyListeners();
    try {
      await http.delete(Uri.parse('$baseUrl/notas/$id'));
    } catch (e) {
      print("Error al borrar: $e");
    }
  }
  
  Future<void> toggleArchivar(int id, bool estadoActual) async {
    final index = _notas.indexWhere((n) => n.id == id);
    if(index != -1) {
       _notas[index].archivada = !estadoActual;
       notifyListeners();
    }
    try {
      await http.put(
        Uri.parse('$baseUrl/notas/$id'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"archivada": !estadoActual})
      );
    } catch (e) {
      print("Error al archivar: $e");
    }
  }
}