# 📝 Mi Anotador - Sistema Full Stack

Repositorio principal de **Mi Anotador**.

**Autor:** Ezequiel Suarez

---

## 🚀 ¿Qué es Mi Anotador?

**Mi Anotador** es una aplicación multiplataforma (Web y Móvil) diseñada para la gestión personal de tareas, apuntes y recordatorios. 

El sistema está construido bajo una arquitectura multiusuario, lo que significa que diferentes personas pueden registrarse, iniciar sesión de manera segura mediante autenticación por Tokens (JWT) y administrar su propio espacio de trabajo privado sin interferir con los datos de otros. 

Entre sus características principales, los usuarios pueden:
* Crear, leer, eliminar y archivar notas interactivamente.
* Asignar rangos de fechas de inicio y fin a sus tareas.
* Categorizar apuntes mediante etiquetas.
* Visualizar su información en una interfaz reactiva, moderna y con soporte para modo oscuro.

---

## 📂 Estructura del Proyecto

Este repositorio contiene el sistema completo bajo una arquitectura **Cliente-Servidor**. Para mantener el código organizado y escalable, el proyecto está dividido en dos directorios principales, cada uno con su propia tecnología y documentación.

```text
📁 MiAnotador/
├── 📁 backend/       # ⚙️ API REST (Node.js, Express, Prisma, SQLite)
├── 📁 frontend/      # 📱 Aplicación Cliente (Flutter, Dart, Provider)
└── 📄 README.md      # 📍 Estás aquí (Índice principal)
```

---

## 📖 Documentación e Instalación

Debido a que el Frontend y el Backend operan de manera independiente, cada capa cuenta con sus propias instrucciones de instalación y ejecución. 

Por favor, dirígete al archivo `README.md` de la carpeta correspondiente para ver el detalle técnico, los diagramas de arquitectura y los pasos para levantar el entorno de desarrollo:

👉 **[Ver Documentación del Backend](./backend/README.md)**
👉 **[Ver Documentación del Frontend](./frontend/README.md)**

---