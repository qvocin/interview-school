module Sidekiq
  class GenerateCalendarJob
    include Sidekiq::Job

    sidekiq_options retry: 3, queue: :default

    def perform(student_id, format = "pdf", attachment_uuid)
      puts "Current Rails.root: #{Rails.root}"

      student = Student.find(student_id)
      calendar_data = student.student_calendars.includes(section: [ :subject, :teacher, :classroom ])
      sanitized_format = format.parameterize.downcase
      filename = "#{student.id}_#{student.last_name}.#{sanitized_format}"
      tmp_dir = Rails.root.join("tmp/pdf")
      FileUtils.mkdir_p(tmp_dir)
      file_path = tmp_dir.join(filename)

      attachment = CalendarAttachment.create!(
        student: student,
        file_path: nil,
        content_type: nil,
        attachment_uuid: attachment_uuid
      )

      begin
        Calendar::Generator.new(format: sanitized_format, calendar_data: calendar_data).generate(file_path.to_s)
        mime_type = Rack::Mime.mime_type(".#{sanitized_format}")

        attachment.update!(
          file_path: file_path.relative_path_from(Rails.root).to_s,
          content_type: mime_type
        )
      rescue => e
        Rails.logger.error "Calendar generator error: #{e.message} (Attachment ID: #{attachment.id})"
        attachment.destroy
      end
    end
  end
end
