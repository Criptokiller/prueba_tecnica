# Sistema de Órdenes de Trabajo

Sistema CRUD para gestionar órdenes de trabajo de una empresa de servicios técnicos. Permite registrar clientes, crear órdenes de servicio, cambiar estados y generar PDFs.

## Características

- **Interfaz** con Bootstrap 5
- **Panel de Control** con estadísticas en tiempo real
- **Gestión completa de clientes**
- **Gestión completa de órdenes de servicio**
- **Cambio de estado de órdenes** (pendiente → en progreso → completada)
- **Generación automática de folio único** para cada orden
- **Descarga de PDF** con detalles de orden y cliente
- **Soft delete** - los registros nunca se eliminan físicamente

## Stack Técnico

- **Ruby on Rails** 8.1.3
- **MySQL** (base de datos)
- **Bootstrap 5** (interfaz gráfica)
- **Font Awesome** (iconos)
- **Prawn** (generación de PDFs)
- **Discard** (soft delete)

## Requisitos Previos

- **Ruby** 3.1.0 o superior
- **Rails** 8.1.3
- **MySQL** 8.0 o superior
- **Bundler** (incluido con Ruby)
- **Git** para clonar el repositorio

## Instalación y Configuración

### 1. Clonar el repositorio
```bash

git clone URL_DEL_REPOSITORIO
cd sistema_ordenes
```

### 2. Instalar dependencias
```bash
bundle install
```

### 3. Configurar base de datos
Editar `config/database.yml` con las credenciales de MYSQL:
```yaml
development:
  adapter: mysql2
  host: localhost
  username: usuario              
  password: contraseña       
  database: sistema_ordenes_development
```


### 4. Crear y migrar la base de datos
#El proyecto ya tiene algunos datos para agregar por default
```bash
# Crea las bases de datos
bundle exec rails db:create

# crea las tablas
bundle exec rails db:migrate
```

### 5. Cargar datos de prueba (seed)
```bash
bundle exec rails db:seed
```

Esto creará:
- 3 clientes de prueba: Juan Pérez, María García, Carlos López
- 4 órdenes de servicio asociadas

### 6. Iniciar el servidor
```bash
bundle exec rails server
```

En el navegador abrir el host en **`http://localhost:3000`**

El servidor corre en puerto 3000 por defecto. Si está en uso, usa:
```bash
bundle exec rails server -p 3001
```

## Estructura del Proyecto

```
app/
├── models/
│   ├── client.rb              # Modelo de Cliente
│   └── service_order.rb       # Modelo de Orden de Servicio
├── controllers/
│   ├── clients_controller.rb
│   └── service_orders_controller.rb
├── views/
│   ├── clients/
│   └── service_orders/
db/
├── migrate/                   # Migraciones (crean/modifican tablas)
└── seeds.rb                   # Datos de prueba
```

## Migraciones

Las migraciones son archivos que controlan los cambios en la estructura de la base de datos. Se ejecutan con:

```bash
bundle exec rails db:migrate       # Aplicar migraciones
bundle exec rails db:rollback      # Deshacer última migración
```

### Migraciones creadas:
1. `CreateClients` - Tabla de clientes
2. `CreateServiceOrders` - Tabla de órdenes
3. `AddDiscardedAtToClients` - Columna para soft delete
4. `AddDiscardedAtToServiceOrders` - Columna para soft delete

## Decisiones Técnicas

### Soft Delete con Discard
Se utilizó la gema `discard` para implementar eliminación lógica (soft delete). Los registros nunca se borran físicamente, solo se marcan con un timestamp de eliminación.

#### ¿Cómo funciona?
1. Al eliminar un cliente: se agrega fecha en columna `discarded_at`
2. Las vistas muestran solo registros con `discarded_at IS NULL`
3. Los datos históricos se conservan para auditoría y recuperación

#### Ejemplo de uso:
```ruby
client = Client.find(1)
client.discard           # Marca como eliminado
Client.all               # No lo muestra 
Client.unscoped          # Lo muestra 
client.undiscard         # Lo recupera
```

#### En la base de datos:
```sql
-- Antes de eliminar
SELECT * FROM clients WHERE id = 1;
-- id | name | email | discarded_at
-- 1  | Juan | juan@... | NULL

-- Después de eliminar
SELECT * FROM clients WHERE id = 1;
-- id | name | email | discarded_at
-- 1  | Juan | juan@... | 2026-05-17 10:30:45
```

### Folio Único Automático
El folio se genera automáticamente antes de crear una orden con el formato:
```
ORD-YYYYMMDD-XXXXX
Ejemplo: ORD-20260517-3F9A2
```

**Proceso:**
1. Se ejecuta antes de validar (`before_validation`)
2. Genera un sufijo aleatorio de 5 caracteres hexadecimales
3. Verifica que no exista otro folio igual
4. Si existe, intenta nuevamente con otro sufijo
5. Se guarda en la BD

### PDF con Prawn
Se utilizó Prawn para generar PDFs con formato profesional. El PDF incluye:
- Información de la orden
- Datos del cliente
- Descripción del trabajo
- Fecha de creación

## Uso

### Gestionar Clientes
- **Ver todos**: `GET /clients`
- **Crear nuevo**: `GET /clients/new` → `POST /clients`
- **Editar**: `GET /clients/:id/edit` → `PATCH /clients/:id`
- **Eliminar**: `DELETE /clients/:id`

### Gestionar Órdenes
- **Ver todas**: `GET /service_orders`
- **Ver detalle**: `GET /service_orders/:id`
- **Crear nueva**: `GET /service_orders/new` → `POST /service_orders`
- **Editar**: `GET /service_orders/:id/edit` → `PATCH /service_orders/:id`
- **Eliminar** (soft delete): `DELETE /service_orders/:id`
- **Descargar PDF**: `GET /service_orders/:id/download_pdf`

## Validaciones

### Cliente
- Nombre: requerido
- Email: requerido y formato válido
- Teléfono: requerido

### Orden de Servicio
- Título: requerido
- Descripción: requerida
- Estado: requerido (pendiente, en_progreso, completada)
- Folio: único y requerido (generado automáticamente)

## Verificar Datos en la Base de Datos


### MySQL Workbench
```sql
USE sistema_ordenes;

-- Ver todos los clientes
SELECT * FROM clients WHERE discarded_at IS NULL;

-- Ver todas las órdenes con sus clientes
SELECT so.folio, so.title, c.name, so.status 
FROM service_orders so
LEFT JOIN clients c ON so.client_id = c.id
WHERE so.discarded_at IS NULL;

-- Ver clientes eliminados
SELECT * FROM clients WHERE discarded_at IS NOT NULL;
```

## Troubleshooting

### Error: "Unknown column 'clients.discarded_at'"
**Solución:** Ejecutar migraciones
```bash
bundle exec rails db:migrate
```

### Error: "Mysql2::Error: Can't connect to MySQL server"
**Solución:** Verificar que MySQL esté corriendo y que las credenciales en `config/database.yml` sean correctas

### Error: "Folio has already been taken"
**Solución:** El sistema intenta generar un folio único. Esto ocurre raramente. Recarga la página e intenta crear nuevamente.

### Reiniciar desde cero
```bash
bundle exec rails db:drop
bundle exec rails db:create
bundle exec rails db:migrate
bundle exec rails db:seed
```


## Notas de Desarrollo

### Arquitectura
- **Relaciones:** Un cliente tiene muchas órdenes (`has_many :service_orders`)
- **Filtrado automático:** `default_scope -> { kept }` oculta registros eliminados
- **Validaciones:** Modelo, formulario y vista


### Convenciones Rails
- Controllers: Rutas RESTful (7 acciones estándar)
- Models: Validaciones y callbacks (`before_validation`)
- Views: Partials reutilizables (`_form.html.erb`, `_service_order.html.erb`)
- Database: Migraciones versionadas en `db/migrate/`

### Stack Frontend
- **Bootstrap 5:** Framework CSS para responsividad
- **Font Awesome 6.4.0:** Iconos
- **Custom CSS:** Paleta de colores y efectos hover
- **Responsive:** Funciona en mobile, tablet y desktop

## Estructura de Carpetas Importante

```
sistema_ordenes/
├── app/
│   ├── controllers/           # Lógica de negocio
│   ├── models/               # Validaciones y relaciones
│   ├── views/                # Templates HTML
│   └── assets/               # CSS e imágenes
├── config/
│   ├── database.yml          # Credenciales MySQL
│   └── routes.rb             # Rutas de la aplicación
├── db/
│   ├── migrate/              # Historial de cambios en BD
│   └── seeds.rb              # Datos iniciales
├── Gemfile                   # Dependencias del proyecto
└── README.md                 
```
