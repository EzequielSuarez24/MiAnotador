const express = require('express');
const cors = require('cors');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const prisma = new PrismaClient();
const app = express();

app.use(cors());
app.use(express.json());

const SECRET_KEY = 'EzequielGS19972204'; 

// ==========================================
// RUTAS DE AUTENTICACIÓN (LOGIN Y REGISTRO)
// ==========================================

// 1. REGISTRAR UN NUEVO USUARIO
app.post('/api/register', async (req, res) => {
    const { nombre, email, password } = req.body;
    try {
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const nuevoUsuario = await prisma.usuario.create({
            data: {
                nombre,
                email,
                password: hashedPassword
            }
        });

        res.status(201).json({ status: 'ok', msg: 'Usuario registrado exitosamente' });
    } catch (error) {
        console.log(error);
        res.status(400).json({ status: 'error', msg: 'El email ya existe o hay un error' });
    }
});

// 2. INICIAR SESIÓN (LOGIN)
app.post('/api/login', async (req, res) => {
    const { email, password } = req.body;
    try {

        const usuario = await prisma.usuario.findUnique({ where: { email } });
        if (!usuario) return res.status(404).json({ msg: 'Usuario no encontrado' });

        const passwordValida = await bcrypt.compare(password, usuario.password);
        if (!passwordValida) return res.status(401).json({ msg: 'Contraseña incorrecta' });

        const token = jwt.sign({ id: usuario.id }, SECRET_KEY, { expiresIn: '1d' });

        res.json({ 
            status: 'ok', 
            token, 
            usuario: { id: usuario.id, nombre: usuario.nombre, email: usuario.email } 
        });
    } catch (error) {
        console.log(error);
        res.status(500).json({ status: 'error', msg: 'Error interno del servidor' });
    }
});

// ==========================================
// RUTAS DE NOTAS (CRUD)
// ==========================================

// 1. OBTENER LAS NOTAS DEL USUARIO LOGUEADO
app.get('/api/notas', async (req, res) => {
    const { usuarioId } = req.query; 
    
    try {
        const notas = await prisma.nota.findMany({
            where: {
                usuarioId: usuarioId ? parseInt(usuarioId) : -1 
            },
            orderBy: { id: 'desc' }
        });
        res.json({ status: 'ok', data: notas });
    } catch (error) {
        console.log(error);
        res.status(500).json({ status: 'error', msg: 'Error al obtener notas' });
    }
});

// 2. CREAR UNA NOTA
app.post('/api/notas', async (req, res) => {
    const { titulo, descripcion, etiqueta, fechaDesde, fechaHasta, usuarioId } = req.body;
    try {
        const nuevaNota = await prisma.nota.create({
            data: {
                titulo,
                descripcion: descripcion || '',
                etiqueta: etiqueta || 'General',
                fechaDesde: fechaDesde || '',
                fechaHasta: fechaHasta || '',
                usuarioId: usuarioId || 1 
            }
        });
        res.status(201).json({ status: 'ok', data: nuevaNota });
    } catch (error) {
        console.log(error);
        res.status(400).json({ status: 'error', msg: 'Error al crear nota' });
    }
});

// 3. ARCHIVAR / DESARCHIVAR NOTA
app.put('/api/notas/:id', async (req, res) => {
    const { id } = req.params;
    const { archivada } = req.body;
    try {
        const notaActualizada = await prisma.nota.update({
            where: { id: parseInt(id) },
            data: { archivada }
        });
        res.json({ status: 'ok', data: notaActualizada });
    } catch (error) {
        res.status(400).json({ status: 'error', msg: 'Error al actualizar nota' });
    }
});

// 4. ELIMINAR NOTA
app.delete('/api/notas/:id', async (req, res) => {
    const { id } = req.params;
    try {
        await prisma.nota.delete({
            where: { id: parseInt(id) }
        });
        res.json({ status: 'ok', msg: 'Nota eliminada' });
    } catch (error) {
        res.status(400).json({ status: 'error', msg: 'Error al eliminar nota' });
    }
});

// ==========================================
// INICIAR SERVIDOR
// ==========================================
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`🚀 Servidor corriendo en http://localhost:${PORT}`);
});