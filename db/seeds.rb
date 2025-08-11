# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

require 'faker'

puts "Start adding seeds"

# === Teachers ===

if Teacher.count.zero?
  puts "Creating teachers..."
  10.times do
    retries = 0

    begin
      first_name = Faker::Name.first_name
      last_name = Faker::Name.last_name
      Teacher.create!(first_name: first_name, last_name: last_name)
    rescue ActiveRecord::RecordInvalid
      retries += 1
      raise "ActiveRecord::RecordInvalid: Validation failed" if retries >= 5
      retry
    end
  end
end

# === Students ===

if Student.count.zero?
  puts "Creating students..."
  10.times do
    retries = 0

    begin
      first_name = Faker::Name.first_name
      last_name = Faker::Name.last_name
      Student.create!(first_name: first_name, last_name: last_name)
    rescue ActiveRecord::RecordInvalid
      retries += 1
      raise "ActiveRecord::RecordInvalid: Validation failed" if retries >= 5
      retry
    end
  end
end

# === Classrooms ===

if Classroom.count.zero?
  puts "Creating classrooms..."
  10.times do
    retries = 0

    begin
      name = "#{Faker::Address.street_name} #{rand(100..499)}"
      Classroom.create!(name: name)
    rescue ActiveRecord::RecordInvalid
      retries += 1
      raise "ActiveRecord::RecordInvalid: Validation failed" if retries >= 5
      retry
    end
  end
end

# === Subjects ===

if Subject.count.zero?
  puts "Creating subjects..."
  10.times do
    retries = 0

    begin
      name = Faker::Educator.subject
      Subject.create!(name: name)
    rescue ActiveRecord::RecordInvalid
      retries += 1
      raise "ActiveRecord::RecordInvalid: Validation failed" if retries >= 5
      retry
    end
  end
end



weekdays_options = [
  [ "Mon", "Wed", "Fri" ],
  [ "Tue", "Thu" ],
  [ "Mon", "Tue", "Wed", "Thu", "Fri" ]
]

start_times = [
  "07:30", "08:30", "09:30", "10:30", "11:30",
  "13:00", "14:00", "15:00", "16:00", "17:00",
  "18:00", "19:00", "20:00", "21:00"
]

durations = [ 50, 80 ]

if Section.count == 0
  puts "Creating sections..."

  50.times do
    retries = 0

    begin
      teacher = Teacher.order('RANDOM()').first
      subject = Subject.order('RANDOM()').first
      classroom = Classroom.order('RANDOM()').first
      start_time = Time.zone.parse(start_times.sample)
      duration = durations.sample
      end_time = (start_time + duration.minutes)
      weekdays = weekdays_options.sample

      Section.create!(
        teacher: teacher,
        subject: subject,
        classroom: classroom,
        start_time: start_time,
        end_time: end_time,
        duration: duration,
        weekdays: weekdays
      )
    rescue ActiveRecord::RecordInvalid
      retries += 1
      raise "ActiveRecord::RecordInvalid: Validation failed" if retries >= 5
      retry
    end
  end
end

puts "Seed complete."
