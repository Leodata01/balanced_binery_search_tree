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

  def include?(value, node = @root)
    
    return false if node.nil?
    return true if node.data == value 

    return true if value < node.data ? include?(value, node.left) : include?(value, node.right)
    
    false
  end
  private 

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

tree = Tree.new([1, 4, 7, 10, 11, 17, 99]) 

tree.insert(3)
tree.pretty_print


tree.root = tree.delete(17)
tree.pretty_print

