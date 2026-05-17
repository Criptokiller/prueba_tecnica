class ServiceOrdersController < ApplicationController
  # Filtro para cargar la orden antes de las acciones específicas
  before_action :set_service_order, only: %i[ show edit update destroy download_pdf ]

  # GET /service_orders
  # Obtiene todas las órdenes de servicio
  def index
    @service_orders = ServiceOrder.all
  end

  # GET /service_orders/:id
  # Obtiene detalles de una orden específica
  def show
  end

  # GET /service_orders/new
  # Muestra formulario para crear nueva orden
  def new
    @service_order = ServiceOrder.new
  end

  # GET /service_orders/:id/edit
  # Muestra formulario para editar una orden
  def edit
  end

  # POST /service_orders
  # Crea una nueva orden en la base de datos
  def create
    @service_order = ServiceOrder.new(service_order_params)

    respond_to do |format|
      if @service_order.save
        format.html { redirect_to @service_order, notice: "Orden creada exitosamente." }
        format.json { render :show, status: :created, location: @service_order }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @service_order.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /service_orders/:id
  # Actualiza una orden existente
  def update
    respond_to do |format|
      if @service_order.update(service_order_params)
        format.html { redirect_to @service_order, notice: "Orden actualizada exitosamente.", status: :see_other }
        format.json { render :show, status: :ok, location: @service_order }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @service_order.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /service_orders/:id
  # Elimina lógicamente una orden (soft delete)
  def destroy
    @service_order.discard

    respond_to do |format|
      format.html { redirect_to service_orders_path, notice: "Orden eliminada exitosamente.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # GET /service_orders/:id/download_pdf
  # Descarga PDF con información de la orden y cliente
  def download_pdf
    pdf = generate_order_pdf(@service_order)
    send_data pdf.render, filename: "order_#{@service_order.folio}.pdf", type: 'application/pdf', disposition: 'attachment'
  end

  private

  # Carga la orden por su ID
  def set_service_order
    @service_order = ServiceOrder.find(params[:id])
  end

  # Valida y filtra los parámetros permitidos
  def service_order_params
    params.require(:service_order).permit(:client_id, :title, :description, :status)
  end

  # Genera documento PDF con información de la orden
  def generate_order_pdf(service_order)
    Prawn::Document.new do |pdf|
      # Estilos
      pdf.font_size 12

      # Encabezado
      pdf.text "ORDEN DE SERVICIO", size: 20, style: :bold, align: :center
      pdf.move_down 20

      # Información de la orden
      pdf.text "Folio: #{service_order.folio}", size: 10, style: :bold
      pdf.text "Estado: #{service_order.status}", size: 10
      pdf.text "Fecha: #{service_order.created_at.strftime('%d/%m/%Y')}", size: 10
      pdf.move_down 15

      # Información del cliente
      pdf.text "INFORMACIÓN DEL CLIENTE", size: 12, style: :bold
      if service_order.client.present?
        pdf.text "Nombre: #{service_order.client.name}", size: 10
        pdf.text "Email: #{service_order.client.email}", size: 10
        pdf.text "Teléfono: #{service_order.client.phone}", size: 10
      else
        pdf.text "Sin cliente asignado", size: 10, style: :italic
      end
      pdf.move_down 15

      # Detalles de la orden
      pdf.text "DETALLES DE LA ORDEN", size: 12, style: :bold
      pdf.text "Título: #{service_order.title}", size: 10
      pdf.text "Descripción:", size: 10, style: :bold
      pdf.text service_order.description, size: 10
    end
  end
end
