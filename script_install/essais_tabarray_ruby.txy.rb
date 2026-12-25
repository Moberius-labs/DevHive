# Draft: experiments with Ruby iteration, not used by the project.
# It does not run to the end: "values" is never defined.
[1, 2, 3].each { |n| puts "The current number is #{n}" }


[1, 2, 3].each do |n|
    text = "The current number is #{n}"
    puts text
  end

my_hash = {min: 2, max: 5}
my_hash.each { |key, value| puts "k: #{key}, v: #{value}" }
# Expected output
# k: min, v: 2
# k: max, v: 5

my_list = [1, 2, 3, 4 ,5]
[3..-1].each { |i| puts i }
my_list[3..-1].each { |i| puts i }

[1, 2, 3, 4 ,5].drop(3).each { |i| puts i }

[1,2,3].each do |i|
    break if i == 3
    puts i
  end

  for i in [1,2,3] do
    puts i
  end
  
# This example assumes that values is an array of arrays. Display every element.
values.each do |x|
    x.each do |y|
        puts y
    end
    puts "--"
end

  # Iterate over each element.
  [1,2,3].each { |i| puts i }  

  # Use each_with_index to access the current index.
  ['a', 'b', 'c'].each_with_index { |el, i| puts i }

# Both Hash and Array include Enumerable, so both support each_with_index.

[1, 2, 3].each_with_index { |(k, v), i| puts i }

def student_data(tab)
  puts 'Nom de l’élève : '
  last_name = gets.chomp
  print "\n\n"
  tab.each do |e| 
    puts "#{e["last_name"]} #{e["first_name"]} a #{e["age"]} ans." if e["last_name"] == last_name
  end
  print "\n\n"
end