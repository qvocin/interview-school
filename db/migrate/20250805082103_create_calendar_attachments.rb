class CreateCalendarAttachments < ActiveRecord::Migration[7.2]
  def change
    create_table :calendar_attachments do |t|
      t.references :student, null: false, foreign_key: true
      t.string :file_path
      t.string :content_type
      t.string :attachment_uuid

      t.timestamps
    end
  end
end
