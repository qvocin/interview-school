FactoryBot.define do
  factory :calendar_attachment do
    student
    sequence(:attachment_uuid) { SecureRandom.uuid }
    file_path { nil }
    content_type { nil }
  end
end
