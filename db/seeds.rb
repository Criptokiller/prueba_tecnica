# Este archivo carga datos iniciales para el desarrollo
# Se ejecuta con: bundle exec rails db:seed

# Limpiar datos anteriores (solo para desarrollo)
Client.discard_all
ServiceOrder.discard_all

puts "🔄 Limpiando datos anteriores..."

# Crear clientes de prueba
puts "👤 Creando clientes..."
client1 = Client.create!(
  name: "Juan Pérez",
  email: "juan@example.com",
  phone: "+56912345678"
)

client2 = Client.create!(
  name: "María García",
  email: "maria@example.com",
  phone: "+56987654321"
)

client3 = Client.create!(
  name: "Carlos López",
  email: "carlos@example.com",
  phone: "+56998765432"
)

# Crear órdenes de servicio con clientes asignados
puts "📋 Creando órdenes de servicio..."
ServiceOrder.create!(
  client: client1,
  title: "Reparación de computadora",
  description: "Revisar y reparar problemas de rendimiento en la computadora de escritorio.",
  status: "pendiente"
)

ServiceOrder.create!(
  client: client1,
  title: "Instalación de software",
  description: "Instalar software de oficina y actualizar sistemas operativo.",
  status: "en_progreso"
)

ServiceOrder.create!(
  client: client2,
  title: "Mantenimiento preventivo",
  description: "Limpieza y mantenimiento preventivo de equipos informáticos.",
  status: "completada"
)

ServiceOrder.create!(
  client: client3,
  title: "Recuperación de datos",
  description: "Recuperar datos de disco duro dañado.",
  status: "pendiente"
)

puts "\n✅ Seeds completadas exitosamente:"
puts "   👤 #{Client.count} clientes creados"
puts "   📋 #{ServiceOrder.count} órdenes de servicio creadas"
puts "\n💡 Accede a http://localhost:3000 para ver el sistema"
