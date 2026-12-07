///|
/// Graph-API white-box tests (0.3.10).
///
/// `Node.neuron` / `Network.size` / `Network.topo` are package-private, and
/// `Add` / `Concatenate` have no public constructor, so the graph-level
/// contracts below can only be asserted from inside the package:
///   * `to_name` has one name per `Neuron` variant;
///   * `get_roots` / `get_outputs` report the real entry and sink nodes;
///   * `collect_output` rejects nodes that have not run yet;
///   * `add_node` rejects duplicate edges (no double push into `prev`/`next`);
///   * `update_network` validates the parameter block count instead of
///     indexing out of bounds.

///|
fn _gw_raises_invalid(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "graph to_name covers every neuron variant" {
  let x = input([2])
  @test.assert_eq("input", to_name(x.neuron.val))
  @test.assert_eq("linear", to_name(linear(x, 3).neuron.val))
  @test.assert_eq("linear_nobias", to_name(linear_nobias(x, 3).neuron.val))
  @test.assert_eq("activation", to_name(activation(x, act_relu()).neuron.val))
  @test.assert_eq("flatten", to_name(flatten(input([2, 3])).neuron.val))
  @test.assert_eq("reshape", to_name(reshape(input([6]), [2, 3]).neuron.val))
  @test.assert_eq("dropout", to_name(dropout(input([4]), 0.5).neuron.val))
  @test.assert_eq("lambda", to_name(lambda(input([2]), fn(t) { t }).neuron.val))
  // Add / Concatenate are only reachable through the private constructors.
  let empty : Array[Int32] = []
  @test.assert_eq(
    "add",
    to_name(Add({ in_shape: Ref(empty), out_shape: Ref(empty), })),
  )
  @test.assert_eq(
    "concatenate",
    to_name(
      Concatenate({ axis: 0, in_shape: Ref(empty), out_shape: Ref(empty), }),
    ),
  )
}

///|
test "graph get_roots / get_outputs track entry and sink" {
  let x = input([2])
  let nn = get_network(x)
  @test.assert_eq(1, get_roots(nn).length())
  @test.assert_eq("input_0", get_roots(nn)[0].name.val)
  // Nothing has run yet: the sink list is empty.
  @test.assert_eq(0, get_outputs(nn).length())
  let inp = @algodiff.pack_arr(@ndarray.from_data([1, 2], [1.0, -2.0]))
  let y = run(inp, nn)
  @test.assert_eq(@algodiff.arr_shape(inp), @algodiff.arr_shape(y))
  @test.assert_eq(1, get_outputs(nn).length())
  @test.assert_eq("input_0", get_outputs(nn)[0].name.val)
}

///|
test "graph collect_output rejects nodes without output" {
  let x = input([2])
  let nn = get_network(x)
  @test.assert_eq(
    true,
    _gw_raises_invalid(fn() raise { collect_output([x]) |> ignore }),
  )
  let inp = @algodiff.pack_arr(@ndarray.from_data([1, 2], [3.0, 4.0]))
  let _ = run(inp, nn)
  let outs = collect_output([x])
  @test.assert_eq(1, outs.length())
  @test.assert_eq(@algodiff.arr_shape(inp), @algodiff.arr_shape(outs[0]))
}

///|
test "graph add_node with act_typ appends an activation child" {
  let x = input([2])
  let h = linear(x, 3, act_typ=Some(act_relu()))
  let nn = get_network(x)
  // input + linear + auto activation.
  @test.assert_eq(3, nn.topo.val.length())
  @test.assert_eq(2, nn.size.val)
  @test.assert_eq("activation", to_name(h.neuron.val))
  @test.assert_eq(1, h.prev.val.length())
  @test.assert_eq("linear", to_name(h.prev.val[0].neuron.val))
  @test.assert_eq(h.name.val, nn.topo.val[2].name.val)
}

///|
test "graph duplicate edges are not appended twice" {
  let x = input([2])
  let b = linear(x, 3)
  let nn = get_network(x)
  @test.assert_eq(1, b.prev.val.length())
  // Re-running add_node on the same parent/child pair exercises the
  // _contains_node positive branch and must leave the edge lists intact.
  let _ = add_node(nn, [x], b)
  @test.assert_eq(1, b.prev.val.length())
  @test.assert_eq(1, x.next.val.length())
}

///|
test "graph update_network validates block count" {
  let x = input([2])
  let _ = linear(x, 2)
  let nn = get_network(x)
  init_network(nn)
  let none : Array[Array[@algodiff.T]] = []
  @test.assert_eq(
    true,
    _gw_raises_invalid(fn() raise { update_network(nn, none) }),
  )
  // A short but non-empty list must fail too (it used to index out of bounds).
  let short : Array[Array[@algodiff.T]] = [[]]
  @test.assert_eq(
    true,
    _gw_raises_invalid(fn() raise { update_network(nn, short) |> ignore }),
  )
  // Correctly sized blocks are accepted and the network keeps running.
  let inp = @algodiff.pack_arr(@ndarray.from_data([1, 2], [1.0, 2.0]))
  let (_, params) = forward(nn, inp)
  @test.assert_eq(nn.topo.val.length(), params.length())
  update_network(nn, params)
  let (y, _) = forward(nn, inp)
  @test.assert_eq([2], @algodiff.arr_shape(y))
}
