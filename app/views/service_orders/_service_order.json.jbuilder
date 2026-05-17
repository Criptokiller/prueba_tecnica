json.extract! service_order, :id, :client_id, :title, :description, :status, :created_at, :updated_at
json.url service_order_url(service_order, format: :json)
