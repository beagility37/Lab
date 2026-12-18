require "devise/orm/active_record"

Devise.setup do |config|
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]
  config.password_length = 10..72
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end
