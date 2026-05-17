class Client < ApplicationRecord
  include Discard::Model
  default_scope -> { kept }

  has_many :service_orders, dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true
end
