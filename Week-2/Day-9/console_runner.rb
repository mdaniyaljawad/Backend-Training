ActiveRecord::Base.logger = nil
lines = File.readlines(File.join(__dir__, "console_session.rb"), chomp: true)

ActiveRecord::Base.transaction do
  b = binding
  lines.each do |line|
    puts "irb> #{line}"
    begin
      result = ActiveRecord::Base.transaction(requires_new: true) { b.eval(line) }
      puts "=> #{result.is_a?(String) ? result : result.inspect}"
    rescue StandardError => e
      puts "#{e.class}: #{e.message.lines.first.strip}"
    end
    puts
  end
  raise ActiveRecord::Rollback
end
