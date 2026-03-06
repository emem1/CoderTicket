class CreateNotes < ActiveRecord::Migration[5.0]
  def change
    create_table :notes do |t|
      t.string :title, null: false
      t.text :body
      t.string :color, default: '#ffffff'
      t.timestamps
    end
  end
end
