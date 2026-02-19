# ⚙️ Backend - Mi Anotador (API REST)

Este repositorio contiene la lógica de negocio, la API RESTful y la gestión de la base de datos para el proyecto **Mi Anotador**.

**Autor:** Ezequiel Suarez

---

## 🧠 Explicación del Funcionamiento

El backend está desarrollado utilizando **Node.js** como entorno de ejecución y **Express** como framework para la gestión del enrutamiento HTTP. Su arquitectura se basa en el patrón Cliente-Servidor y expone una API RESTful que el frontend consume.

### Componentes Principales:
* **Autenticación y Seguridad:** Implementa un sistema de login seguro. Las contraseñas viajan desde el cliente y son encriptadas con `bcryptjs` antes de guardarse. Al iniciar sesión exitosamente, el servidor emite un **JSON Web Token (JWT)** que autoriza las transacciones posteriores del usuario.
* **Capa de Datos (ORM):** Utiliza **Prisma ORM** para interactuar con la base de datos. Esto abstrae las sentencias SQL, previene ataques de inyección y garantiza que los datos coincidan estrictamente con los modelos definidos.
* **Filtro de Privacidad:** Todas las operaciones CRUD (Crear, Leer, Actualizar, Eliminar) orientadas a las Notas están protegidas y vinculadas al ID del usuario autenticado, garantizando que ninguna persona pueda acceder o modificar información de un espacio de trabajo ajeno.
* **Base de Datos:** Configurado con **SQLite** por su eficiencia, persistiendo la información de forma transaccional en un archivo local (`dev.db`).

---

## 📊 Diagrama Entidad-Relación (DER)

La base de datos relacional se compone de dos entidades estrictamente vinculadas mediante una relación de "Uno a Muchos" (1:N), manteniendo la integridad referencial del sistema.

```mermaid
erDiagram
    USUARIO ||--o{ NOTA : "crea / posee"
    
    USUARIO {
        Int id PK "Autoincremental"
        String nombre
        String email "UNIQUE"
        String password "Hash encriptado"
    }
    
    NOTA {
        Int id PK "Autoincremental"
        String titulo
        String descripcion
        String etiqueta
        Boolean archivada "Default: false"
        String fechaDesde "Opcional"
        String fechaHasta "Opcional"
        DateTime creadoEn "Timestamp"
        Int usuarioId FK "Ref. Usuario(id)"
    }
```

---

## 💻 Forma de Instalación y Ejecución

Sigue estos pasos para levantar el servidor de desarrollo en tu máquina local.

### Prerrequisitos
* Node.js instalado (v16 o superior).

### Pasos
1. **Clonar el repositorio y acceder a la carpeta:**
   Abre tu terminal e ingresa a la raíz del proyecto backend.

2. **Instalar dependencias:**
   Ejecuta el siguiente comando para descargar todos los paquetes necesarios (Express, Prisma, Bcryptjs, JWT, etc.):
   ```bash
   npm install
   ```

3. **Configurar Variables de Entorno:**
   Crea un archivo llamado `.env` en la raíz del proyecto (al mismo nivel que `package.json`) y agrega tu clave secreta para la firma de tokens:
   ```env
   SECRET_KEY="clave_secreta_pps_ezequiel"
   ```

4. **Inicializar y migrar la Base de Datos:**
   Sincroniza el esquema de Prisma para que cree el archivo SQLite y las tablas correspondientes:
   ```bash
   npx prisma db push
   ```

5. **Levantar el Servidor:**
   Inicia el entorno de desarrollo:
   ```bash
   npm run dev
   ```
   *Si todo está correcto, la consola mostrará: `🚀 Servidor corriendo en http://localhost:3000`*