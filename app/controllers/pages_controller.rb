# Controlador para páginas estáticas
# Autor: System
class PagesController < ApplicationController
  # Página de inicio con estadísticas
  def home
    @total_clients = Client.count
    @total_orders = ServiceOrder.count
    @pending_orders = ServiceOrder.where(status: 'pendiente').count
    @in_progress_orders = ServiceOrder.where(status: 'en_progreso').count
    @completed_orders = ServiceOrder.where(status: 'completada').count
  end
end
