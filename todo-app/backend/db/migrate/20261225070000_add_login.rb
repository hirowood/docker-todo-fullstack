class AddLogin < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :created_at, null: false
    end

    add_reference :todos, :user, null: false, foreign_key: true
  end
end
