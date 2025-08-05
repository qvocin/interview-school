FactoryBot.define do
  factory :section do
    teacher
    subject
    classroom
    start_time   { Time.zone.now.change(hour: 7, min: 30, sec: 0) }
    end_time     { Time.zone.now.change(hour: 22, min: 00, sec: 0) }
    duration     { 50 }
    weekdays     { %w[Mon Tue Wed Thu Fri] }
  end
end
