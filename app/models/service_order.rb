class ServiceOrder < ApplicationRecord
  include Discard::Model
  default_scope -> { kept }

  # Relación con Cliente
  belongs_to :client, optional: false

  # Estados posibles de la orden
  enum :status, { pendiente: 'pendiente', en_progreso: 'en_progreso', completada: 'completada' }

  
  before_validation :generate_folio, on: :create

  # Validaciones
  validates :client_id, presence: true
  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true
  validates :folio, presence: true, uniqueness: true

  private

  # Genera el folio con formato: ORD-YYYYMMDD-NNNNN
  def generate_folio
    
    loop do
      # Genera 5 dígitos aleatorios
      random_suffix = SecureRandom.random_bytes(3).unpack1('H*').upcase[0..4]
      candidate_folio = "ORD-#{Date.today.strftime('%Y%m%d')}-#{random_suffix}"
      
      # Revisa si existe o no
      unless ServiceOrder.exists?(folio: candidate_folio)
        self.folio = candidate_folio
        break
      end
    end
  end
end
