FactoryBot.define do
  factory :student_calendar do
    association :student
    association :section
  end
end
