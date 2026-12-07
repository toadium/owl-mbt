///|
/// A node in the computation graph.
pub struct Node {
  id : Ref[Int32]
  name : Ref[String]
  op : Ref[Op]
  prev : Ref[Array[Node]]
  next : Ref[Array[Node]]
  shape : Ref[Array[Array[Int32]?]]
  value : Ref[@ndarray.Ndarray?]
  freeze : Ref[Bool]
  reuse : Ref[Bool]
  state : Ref[State]
  is_assigned : Ref[Bool]
}

///|
/// The computation graph.
pub struct Graph {
  name : Ref[String]
  input : Ref[Array[Node]]
  output : Ref[Array[Node]]
  nodes : Ref[Array[Node]]
  counter : Ref[Int32]
}

///|
/// Create a new empty graph.
pub fn make_graph(name : String) -> Graph {
  {
    name: Ref(name),
    input: Ref([]),
    output: Ref([]),
    nodes: Ref([]),
    counter: Ref(0),
  }
}

///|
/// Create a new node in the graph.
pub fn make_node(graph : Graph, op : Op, name : String) -> Node {
  let id = graph.counter.val
  graph.counter.val = id + 1
  let node : Node = {
    id: Ref(id),
    name: Ref(name),
    op: Ref(op),
    prev: Ref([]),
    next: Ref([]),
    shape: Ref([None]),
    value: Ref(None),
    freeze: Ref(false),
    reuse: Ref(false),
    state: Ref(Invalid),
    is_assigned: Ref(false),
  }
  graph.nodes.val.push(node)
  node
}

///|
/// Get the ID of a node.
pub fn node_id(n : Node) -> Int32 {
  n.id.val
}

///|
/// Get the name of a node.
pub fn node_name(n : Node) -> String {
  n.name.val
}

///|
/// Get the op of a node.
pub fn node_op(n : Node) -> Op {
  n.op.val
}

///|
/// Connect nodes: parent -> child.
/// The same parent may be connected twice on purpose: a binary op such as
/// `Add(x, x)` is expressed by `connect(x, add)` twice.
pub fn connect(parent : Node, child : Node) -> Unit {
  child.prev.val.push(parent)
  parent.next.val.push(child)
}

///|
/// Set graph inputs.
pub fn set_inputs(graph : Graph, inputs : Array[Node]) -> Unit {
  graph.input.val = inputs
}

///|
/// Set graph outputs.
pub fn set_outputs(graph : Graph, outputs : Array[Node]) -> Unit {
  graph.output.val = outputs
}

///|
/// Get graph inputs.
pub fn get_inputs(graph : Graph) -> Array[Node] {
  graph.input.val
}

///|
/// Get graph outputs.
pub fn get_outputs(graph : Graph) -> Array[Node] {
  graph.output.val
}

///|
/// Get all nodes in the graph.
pub fn get_nodes(graph : Graph) -> Array[Node] {
  graph.nodes.val
}

///|
/// Mark all transitive successors of `node` as `Invalid`, so that the next
/// `eval_graph` recomputes them. The node itself keeps its state and value.
///
/// Iterative (explicit stack) so that long chains cannot overflow the call
/// stack. Nodes that are already invalid are skipped: their whole subtree is
/// already invalid by construction.
pub fn invalidate(node : Node) -> Unit {
  let stack : Array[Node] = []
  for child in node.next.val {
    stack.push(child)
  }
  while stack.length() > 0 {
    match stack.pop() {
      None => ()
      Some(current) =>
        match current.state.val {
          Invalid => ()
          Valid => {
            current.state.val = Invalid
            for child in current.next.val {
              stack.push(child)
            }
          }
        }
    }
  }
}

///|
/// Set a node's value.
///
/// Assigning a value means "this node is up to date with this value", so its
/// state becomes `Valid` and its inferred shape is refreshed from the value.
/// Every downstream node is invalidated: it was computed from the previous
/// value and must be recomputed on the next `eval_graph`.
pub fn set_node_value(node : Node, v : @ndarray.Ndarray) -> Unit {
  node.value.val = Some(v)
  node.is_assigned.val = true
  node.state.val = Valid
  node.shape.val = [Some(@ndarray.shape(v))]
  invalidate(node)
}

///|
/// Get a node's value.
///
/// Raises if the node has never been assigned a value, or if the value it
/// holds is stale (an upstream node changed since it was computed). The stale
/// check is what prevents silently returning results from an outdated graph.
pub fn get_node_value(node : Node) -> @ndarray.Ndarray raise {
  match node.value.val {
    Some(v) =>
      match node.state.val {
        Valid => v
        Invalid =>
          raise @core.OwlError::InvalidArgument(
            "get_node_value: value of node is stale, run eval_graph first",
          )
      }
    None =>
      raise @core.OwlError::InvalidArgument("get_node_value: node has no value")
  }
}

///|
/// Check whether a node holds a value that is up to date.
pub fn is_valid(node : Node) -> Bool {
  match node.state.val {
    Valid => true
    Invalid => false
  }
}

///|
/// Check if a node is assigned.
pub fn is_assigned(node : Node) -> Bool {
  node.is_assigned.val
}

///|
/// Set a node's shape.
pub fn set_node_shape(node : Node, shape : Array[Array[Int32]?]) -> Unit {
  node.shape.val = shape
}

///|
/// Get a node's shape.
pub fn get_node_shape(node : Node) -> Array[Array[Int32]?] {
  node.shape.val
}

///|
/// Collect all ancestor nodes of the given nodes in topological order.
/// Uses recursive post-order DFS: parents are fully processed before the node.
fn collect_ancestors(nodes : Array[Node], total_nodes : Int32) -> Array[Node] {
  let visited = Array::make(total_nodes, false)
  let result : Array[Node] = []
  fn _dfs(n : Node) -> Unit {
    let nid = n.id.val
    if nid < total_nodes && !visited[nid] {
      visited[nid] = true
      for p in n.prev.val {
        _dfs(p)
      }
      result.push(n)
    }
  }
  for n in nodes {
    _dfs(n)
  }
  result
}

///|
/// Topological sort of all nodes reachable from outputs.
pub fn topological_sort(graph : Graph) -> Array[Node] {
  collect_ancestors(graph.output.val, graph.counter.val)
}

///|
/// Whether the sub-graph reachable from the graph outputs contains a
/// dependency cycle. `topological_sort` breaks cycles by construction (a node
/// is emitted only once), so a cycle shows up as an edge whose parent is
/// emitted at or after the child.
pub fn has_cycle(graph : Graph) -> Bool {
  let topo = topological_sort(graph)
  let total = graph.counter.val
  let pos = Array::make(total, -1)
  for i in 0..<topo.length() {
    pos[topo[i].id.val] = i
  }
  for i in 0..<topo.length() {
    for p in topo[i].prev.val {
      let pid = p.id.val
      if pid >= 0 && pid < total && pos[pid] >= i {
        return true
      }
    }
  }
  false
}
