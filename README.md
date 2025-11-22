# Ejercicio WebServer

Servidor web simple construido con Express.js que implementa endpoints GET y POST para demostrar el manejo de peticiones HTTP.

## 📋 Descripción

Este proyecto es un servidor web básico que expone dos endpoints:
- **GET /saludar**: Recibe un nombre como parámetro y devuelve un saludo personalizado
- **POST /datos**: Recibe datos JSON en el cuerpo de la petición y los procesa

## 🚀 Instalación

1. Asegúrate de tener Node.js instalado (versión 14 o superior)

2. Instala las dependencias del proyecto:
```bash
npm install
```

## ▶️ Ejecución

Para iniciar el servidor, ejecuta:

```bash
npm start
```

O alternativamente:

```bash
node server.js
```

El servidor se iniciará en el puerto **3000** y estará disponible en:
- `http://localhost:3000`

## 📡 Endpoints

### GET /saludar

Recibe un parámetro `nombre` como query parameter y devuelve un saludo personalizado.

**Ejemplo de uso:**
```bash
curl "http://localhost:3000/saludar?nombre=Juan"
```

**Respuesta exitosa (200):**
```json
{
  "mensaje": "¡Hola, Juan!"
}
```

**Respuesta de error (400):**
```json
{
  "error": "El parámetro \"nombre\" es requerido"
}
```

### POST /datos

Recibe un objeto JSON en el cuerpo de la petición, lo imprime en la consola del servidor y lo devuelve en la respuesta.

**Ejemplo de uso:**
```bash
curl -X POST http://localhost:3000/datos \
  -H "Content-Type: application/json" \
  -d '{"usuario": "Juan", "edad": 30, "ciudad": "Madrid"}'
```

**Respuesta (200):**
```json
{
  "mensaje": "Datos recibidos correctamente",
  "datosRecibidos": {
    "usuario": "Juan",
    "edad": 30,
    "ciudad": "Madrid"
  }
}
```

## 🛠️ Tecnologías Utilizadas

- **Node.js**: Entorno de ejecución de JavaScript
- **Express.js**: Framework web para Node.js

## 📦 Dependencias

- `express`: ^4.18.2

## 📝 Notas

- El servidor escucha en el puerto 3000 por defecto
- Los datos recibidos en el endpoint POST se imprimen en la consola del servidor
- El servidor utiliza el middleware `express.json()` para parsear automáticamente el cuerpo de las peticiones JSON

## 📄 Licencia

ISC

