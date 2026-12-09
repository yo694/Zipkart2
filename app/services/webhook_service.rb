require "net/http"
require "uri"

class WebhookService
  def self.call(event:, data:)
    url = ENV["ZIPKART_WEBHOOK_URL"]

    unless url.present?
      Rails.logger.error("Webhook URL is missing!")
      return
    end

    uri = URI.parse(url)

    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"

    request.body = {
      event: event,
      data: data,
      occurred_at: Time.current.iso8601
    }.to_json

    response = Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: 5,
      read_timeout: 5
    ) do |http|
      http.request(request)
    end

    Rails.logger.info("Webhook response: #{response.code}")
    Rails.logger.info("Webhook body: #{response.body}")

  rescue StandardError => e
    Rails.logger.error("Webhook failed: #{e.class} - #{e.message}")
  end
end
