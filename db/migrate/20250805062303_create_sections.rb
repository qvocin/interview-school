class CreateSections < ActiveRecord::Migration[7.2]
  def change
    create_table :sections do |t|
      t.references :teacher, null: false, foreign_key: true
      t.references :subject, null: false, foreign_key: true
      t.references :classroom, null: false, foreign_key: true

      t.time :start_time, null: false
      t.time :end_time, null: false
      t.integer :duration, null: false, default: 50
      t.string :weekdays, array: true, default: [], null: false

      t.timestamps
    end

    add_index :sections, :weekdays, using: :gin
  end
end
