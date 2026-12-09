class WebhookDeliveryJob < ApplicationJob
  queue_as :default

    retry_on StandardError, wait: 10.seconds, attempts: 5
    
  def perform(event, data)
    WebhookService.call(
      event: event,
      data: data
    )
  end
end
