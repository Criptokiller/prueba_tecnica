class ClientsController < ApplicationController
  # Filtro para cargar el cliente antes de las acciones específicas
  before_action :set_client, only: %i[ show edit update destroy ]

  # GET /clients
  # Obtiene todos los clientes
  def index
    @clients = Client.all
  end

  # GET /clients/:id
  # Obtiene detalles de un cliente específico
  def show
  end

  # GET /clients/new
  # Muestra formulario para crear nuevo cliente
  def new
    @client = Client.new
  end

  # GET /clients/:id/edit
  # Muestra formulario para editar un cliente
  def edit
  end

  # POST /clients
  # Crea un nuevo cliente en la base de datos
  def create
    @client = Client.new(client_params)

    respond_to do |format|
      if @client.save
        format.html { redirect_to @client, notice: "Cliente creado exitosamente." }
        format.json { render :show, status: :created, location: @client }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @client.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /clients/:id
  # Actualiza un cliente existente
  def update
    respond_to do |format|
      if @client.update(client_params)
        format.html { redirect_to @client, notice: "Cliente actualizado exitosamente.", status: :see_other }
        format.json { render :show, status: :ok, location: @client }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @client.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /clients/:id
  # Elimina lógicamente un cliente (soft delete)
  def destroy
    @client.discard

    respond_to do |format|
      format.html { redirect_to clients_path, notice: "Cliente eliminado exitosamente.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  # Carga el cliente por su ID
  def set_client
    @client = Client.find(params[:id])
  end

  # Valida y filtra los parámetros permitidos
  def client_params
    params.require(:client).permit(:name, :email, :phone)
  end
end
