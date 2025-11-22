# Database Setup - PostgreSQL with Docker

## Configuración Completada

Base de datos PostgreSQL configurada y corriendo en Docker con 20 personajes de prueba.

## Detalles de Conexión

- **Host:** localhost
- **Puerto:** 5454
- **Usuario:** postgres
- **Contraseña:** postgres
- **Base de datos:** nortwind

## Comandos Útiles

### Iniciar la base de datos
```bash
docker-compose up -d
```

### Detener la base de datos
```bash
docker-compose down
```

### Ver logs del contenedor
```bash
docker logs crud-postgres
```

### Verificar que el contenedor está corriendo
```bash
docker ps
```

### Conectarse a la base de datos con psql
```bash
docker exec -it crud-postgres psql -U postgres -d nortwind
```

### Consultas de ejemplo

#### Ver todos los personajes
```bash
docker exec crud-postgres psql -U postgres -d nortwind -c "SELECT * FROM characters;"
```

#### Contar personajes
```bash
docker exec crud-postgres psql -U postgres -d nortwind -c "SELECT COUNT(*) FROM characters;"
```

#### Ver primeros 5 personajes
```bash
docker exec crud-postgres psql -U postgres -d nortwind -c "SELECT id, name, age, occupation, country FROM characters LIMIT 5;"
```

## Estructura de la Tabla

```sql
CREATE TABLE characters (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INTEGER,
    occupation VARCHAR(100),
    country VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Datos Insertados

La base de datos contiene **20 personajes** con la siguiente información:
- Nombre completo
- Edad (rango: 24-44 años, promedio: 33.6 años)
- Ocupación (diversos roles de tecnología)
- País de origen
- Email único

## Archivos Creados

1. **docker-compose.yml** - Configuración de Docker para PostgreSQL
2. **init.sql** - Script de inicialización con la tabla y los 20 personajes
3. **list-tables.js** - Script Node.js para listar tablas (existente)
