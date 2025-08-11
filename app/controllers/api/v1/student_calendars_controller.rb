module Api
  module V1
    class StudentCalendarsController < ApplicationController
      before_action :set_student
      before_action :set_calendar, only: :destroy

      def index
        calendars = @student.student_calendars.includes(section: [ :teacher, :subject, :classroom ])
        render json: calendars
      end

      def create
        section = Section.find(student_calendar_params[:section_id])
        if section_conflicts?(section)
          render json: { error: "Section conflicts with existing calendar" }, status: :unprocessable_entity
        else
          calendar = @student.student_calendars.build(section: section)
          if calendar.save
            render json: calendar, status: :created
          else
            render json: { errors: calendar.errors.full_messages }, status: :unprocessable_entity
          end
        end
      end

      def destroy
        @calendar.destroy
        head :no_content
      end

      def generate_calendar
        attachment_uuid = SecureRandom.uuid
        Sidekiq::GenerateCalendarJob.perform_async(@student.id, sanitized_format, attachment_uuid)
        render json: { attachment_uuid: attachment_uuid, message: "Calendar generation in progress" }, status: :accepted
      end

      def download_calendar
        attachment = CalendarAttachment.find_by(attachment_uuid:  params[:attachment_uuid].gsub(/\A"|"\z/, ""))
        if attachment.file_path.present? && File.exist?(attachment.file_path)
          send_file attachment.file_path,
                    filename: File.basename(attachment.file_path),
                    type: attachment.content_type,
                    disposition: :attachment
        elsif attachment.file_path.blank?
          render plain: "Please wait, the file is still being prepared.", status: :accepted
        else
          render plain: "File not found", status: :not_found
        end
      end

      private

      def set_student
        @student = Student.find(params[:student_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Student not found" }, status: :not_found
      end

      def set_calendar
        @calendar = @student.student_calendars.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Calendar not found" }, status: :not_found
      end

      def student_calendar_params
        params.require(:student_calendar).permit(:section_id)
      end

      def section_conflicts?(section)
        SectionOverlapChecker.new(@student, section).conflict?
      end

      def sanitized_format
        params[:format]&.downcase.presence_in([ "pdf" ]) || "pdf"
      end

      def mime_type_for(format)
        { "pdf" => "application/pdf" }[format] || "application/octet-stream"
      end
    end
  end
end
