const express = require('express');
const app = express();
const PORT = 3000;

// Middleware para parsear JSON en las peticiones POST
app.use(express.json());

// Endpoint GET /saludar
// Recibe un parámetro 'nombre' como query parameter
app.get('/saludar', (req, res) => {
  const nombre = req.query.nombre;
  
  if (!nombre) {
    return res.status(400).json({ 
      error: 'El parámetro "nombre" es requerido' 
    });
  }
  
  res.json({ 
    mensaje: `¡Hola, ${nombre}!` 
  });
});

// Endpoint POST
// Recibe un JSON en el body y lo imprime
app.post('/datos', (req, res) => {
  const datos = req.body;
  
  // Imprimir el JSON recibido en la consola
  console.log('JSON recibido:', JSON.stringify(datos, null, 2));
  
  res.json({ 
    mensaje: 'Datos recibidos correctamente',
    datosRecibidos: datos
  });
});

// Iniciar el servidor
app.listen(PORT, () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
  console.log(`Endpoint GET: http://localhost:${PORT}/saludar?nombre=TuNombre`);
  console.log(`Endpoint POST: http://localhost:${PORT}/datos`);
});

