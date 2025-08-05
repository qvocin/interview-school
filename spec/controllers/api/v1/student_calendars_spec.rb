require 'rails_helper'

RSpec.describe Api::V1::StudentCalendarsController, type: :controller do
  let(:student) { create(:student) }
  let(:section) { create(:section) }
  let(:calendar) { create(:student_calendar, student: student, section: section) }
  let(:valid_attributes) { { student_calendar: { section_id: section.id } } }

  before { allow(controller).to receive(:set_student).and_call_original }

  describe "GET #index" do
    it "returns a success response" do
      calendar
      get :index, params: { student_id: student.id }
      expect(response).to be_successful
      expect(JSON.parse(response.body).first["id"]).to eq(calendar.id)
    end
  end

  describe "POST #create" do
    context "with no section conflict" do
      before do
        allow_any_instance_of(Api::V1::StudentCalendarsController).to receive(:section_conflicts?).and_return(false)
      end

      it "creates a new calendar" do
        expect {
          post :create, params: valid_attributes.merge(student_id: student.id)
        }.to change(StudentCalendar, :count).by(1)
        expect(response).to have_http_status(:created)
      end
    end

    context "with section conflict" do
      before do
        allow_any_instance_of(Api::V1::StudentCalendarsController).to receive(:section_conflicts?).and_return(true)
      end

      it "returns unprocessable_entity" do
        post :create, params: valid_attributes.merge(student_id: student.id)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)["error"]).to eq("Section conflicts with existing calendar")
      end
    end
  end

  describe "DELETE #destroy" do
    it "destroys a calendar" do
      calendar # make sure it exists
      expect {
        delete :destroy, params: { student_id: student.id, id: calendar.id }
      }.to change(StudentCalendar, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "POST #generate_calendar" do
    it "enqueues Sidekiq worker and returns accepted" do
      expect(SecureRandom).to receive(:uuid).and_return("test-uuid")
      expect(Sidekiq::GenerateCalendarJob).to receive(:perform_async)
      post :generate_calendar, params: { student_id: student.id, format: "pdf" }
      expect(response).to have_http_status(:accepted)
      json = JSON.parse(response.body)
      expect(json["attachment_uuid"]).to eq("test-uuid")
      expect(json["message"]).to be_present
    end
  end

  describe "GET #download_calendar" do
    let(:attachment) { create(:calendar_attachment, student: student, attachment_uuid: "uuid-1", file_path: Rails.root.join("tmp/test.pdf").to_s, content_type: "application/pdf") }

    context "when file exists" do
      before do
        FileUtils.mkdir_p(File.dirname(attachment.file_path))
        FileUtils.touch(attachment.file_path)
      end

      after do
        FileUtils.rm_f(attachment.file_path)
      end

      it "sends the file" do
        get :download_calendar, params: { student_id: student.id, attachment_uuid: attachment.attachment_uuid }
        expect(response.header['Content-Disposition']).to include('attachment')
        expect(response.header['Content-Type']).to eq("application/pdf")
        expect(response).to have_http_status(:ok)
      end
    end

    context "when file is not ready" do
      let(:attachment) { create(:calendar_attachment, student: student, attachment_uuid: "uuid-2", file_path: nil) }

      it "returns accepted" do
        get :download_calendar, params: { student_id: student.id, attachment_uuid: attachment.attachment_uuid }
        expect(response.body).to include("Please wait")
        expect(response).to have_http_status(:accepted)
      end
    end

    context "when file not found" do
      let(:attachment) { create(:calendar_attachment, student: student, attachment_uuid: "uuid-3", file_path: "/tmp/no_such_file.pdf") }

      it "returns not_found" do
        get :download_calendar, params: { student_id: student.id, attachment_uuid: attachment.attachment_uuid }
        expect(response.body).to include("File not found")
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET with not found student" do
    it "returns not_found" do
      get :index, params: { student_id: 99999 }
      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["error"]).to eq("Student not found")
    end
  end

  describe "DELETE with not found calendar" do
    it "returns not_found" do
      delete :destroy, params: { student_id: student.id, id: 99999 }
      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["error"]).to eq("Calendar not found")
    end
  end
end
