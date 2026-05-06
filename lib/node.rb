class Node
  attr_accessor :left, :right, :data 
  def initialize(data = nil, left_children = nil , right_children = nil)
    @data = data
    @left = left_children
    @right = right_children
  end
end