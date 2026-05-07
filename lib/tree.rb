require_relative 'node'

class Tree
  attr_accessor :root
  def initialize(array)
    @root = build_tree(array)
  end

  def pretty_print(node = @root, prefix = '', is_left: true)
    return unless node

    pretty_print(node.right, "#{prefix}#{is_left ? '│   ' : '    '}", is_left: false)
    puts "#{prefix}#{is_left ? '└── ' : '┌── '}#{node.data}"
    pretty_print(node.left, "#{prefix}#{is_left ? '    ' : '│   '}", is_left: true)
  end

  def insert(value, node = @root)
    unless create_root?(value)
      insert_value(value)
    end
  end

  def delete(value, root = @root)
    return root if root.nil?

    if root.data > value 
      root.left = delete(value, root.left)
    elsif root.data < value 
      root.right = delete(value, root.right)
    else 
      # 0 or 1 child
      return root.right if root.left.nil?
      return root.left if root.right.nil? 

      # 2 children 
      successor = smallest_value_node(root.right)
      root = delete(successor.data, root)
      root.data = successor.data 
    end
    
    root 
  end

  def smallest_value_node(root)
    # find smallaest value node
    return root if root.left.nil?
    smallest_value_node(root.left)
  end

  def level_order
    return to_enum(:level_order) unless block_given?
    return nil if @root.nil?

    queue = Array.new
    queue.push(@root)

    until queue.empty?
      # one element of the queue, add children to the queue 
      first = queue.first 
      queue.push(first.left) unless first.left.nil? 
      queue.push(first.right) unless first.right.nil? 
      # remove one element. (first of the queue) 
      yield queue.shift.data
    end  
  end

  def inorder(root = @root, &block)
    return to_enum(:inorder) unless block_given?
    return if root.nil? 

    inorder(root.left, &block)
    yield root 
    inorder(root.right, &block)

  end

  def preorder(root = @root, &block)
    return to_enum(:preorder) unless block_given?
    return if root.nil? 

    yield root
    preorder(root.left, &block)
    preorder(root.right, &block)
  end

  def postorder(root = @root, &block)
    return to_enum(:postorder) unless block_given?
    return if root.nil? 

    postorder(root.left, &block)
    postorder(root.right, &block)
    yield root

  end

  def height(key)
    # find key's node  
    # return nil if key not found 
    root =  find_root(key)
    return nil if root.nil?
    # if key found dive using recusrion and calculate the height 
    calculate_height(root)
  end

  def include?(value, node = @root)
    
    return false if node.nil?
    return true if node.data == value 

    return true if value < node.data ? include?(value, node.left) : include?(value, node.right)
    
    false
  end

  def balanced? 
    rule_one = inorder.all? do |node|
      1 >= calculate_height(node.left) - calculate_height(node.right)
    end

    rule_two = calculate_height(@root.left) == calculate_height(@root.right)

    return true if rule_one && rule_two

    false
  end

  def rebalance
    unless balanced?
      nodes_list = []
      inorder { |node| nodes_list << node.data }
      @root = build_tree(nodes_list)
    end
  end
  private 

  def calculate_height(root)
    return -1 if root.nil?

    # find deepest leaf 
    # count 1 at each step 
    left_h = calculate_height(root.left)
    right_h = calculate_height(root.right)

    return 1 + [left_h,right_h].max
  end

  def find_root(key, root = @root)
    inorder { |node| return node if node.data == key }
  end

  def insert_value(value, node = @root)
    # search for the value in the tree using binery search
    # if value found return 
    return if node.data == value 

    direction = value < node.data ? 'left' : 'right'
    # if dont find add new node to the tree and link it else keep digging 
    node.send(direction).nil? ? node.send("#{direction}=", Node.new(value))  : insert_value(value, node.send(direction))
    

  end

  def create_root?(value)
    if @root.nil? 
      @root = Node.new(value) 
      return true 
    end 

    false 
  end

  


  def build_tree(array)
    sorted_array = array.uniq.sort
    create_tree_nodes(sorted_array)
  end

  def create_tree_nodes(sorted_array, first = 0 , last = sorted_array.length - 1)
    return nil if first > last 
      
    mid_index = first + (last - first ) / 2
    # create root node with mid 
    # recursive left
    left = create_tree_nodes(sorted_array, first, mid_index - 1)
    # recursive right
    right = create_tree_nodes(sorted_array, mid_index + 1, last) 

    root = Node.new(sorted_array[mid_index], left, right)
    
    root 
  end
end

tree = Tree.new((Array.new(15) { rand(1..100) }))

puts tree.pretty_print 
puts "balanced ? #{tree.balanced?}"
puts "inorder: "
tree.inorder { |n| print "#{n.data}, "}
puts "\npreorder: "
tree.preorder  { |n| print "#{n.data}, "}
puts "\npostorder: "
tree.postorder  { |n| print "#{n.data}, "}

(Array.new(15) { rand(101..200) }).each { |v| tree.insert(v)}

puts "\nUnbalanced ? #{tree.balanced?}"
tree.pretty_print

puts "balancing the tree..."
tree.rebalance

puts "\nbalanced ? #{tree.balanced?}"

tree.pretty_print

puts "inorder: "
tree.inorder { |n| print "#{n.data}, "}
puts "\npreorder: "
tree.preorder  { |n| print "#{n.data}, "}
puts "\npostorder: "
tree.postorder  { |n| print "#{n.data}, "}

