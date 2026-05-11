# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users, id: :uuid do |t|
      ## Database authenticatable
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## Recoverable (kept for future password reset)
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## JWT revocation (JTI matcher strategy)
      t.string :jti, null: false

      ## Profile + push
      t.string :name
      t.string :fcm_token

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :jti,                  unique: true
  end
end
