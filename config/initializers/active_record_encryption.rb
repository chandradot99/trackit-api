# Allow ActiveRecord encryption keys to come from env vars.
# In production, prefer Rails credentials. In development, .env is fine.
Rails.application.config.active_record.encryption.primary_key            = ENV["AR_ENCRYPTION_PRIMARY_KEY"]
Rails.application.config.active_record.encryption.deterministic_key      = ENV["AR_ENCRYPTION_DETERMINISTIC_KEY"]
Rails.application.config.active_record.encryption.key_derivation_salt    = ENV["AR_ENCRYPTION_KEY_DERIVATION_SALT"]
