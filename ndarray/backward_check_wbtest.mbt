// Argument validation for the neural-network backward passes.
//
// Every backward function indexes `shape[0 .. rank+1]` and reads `output_grad`
// at offsets derived from an inferred output shape. These tests pin the guard:
// malformed ranks, strides, channel counts and gradient buffers must raise
// `InvalidArgument` instead of indexing out of bounds (panic on native, trap on
// wasm). The positive controls below make sure the guard does not reject valid
// calls.

///|
fn _bc_arr(n : Int32, shape : Array[Int32]) -> Ndarray raise {
  of_array(Array::make(n, 1.0), shape)
}

///|
/// Return the `InvalidArgument` message raised by `f`, or `""` if it does not
/// raise that error. Asserting on the message pins *which* guard fired; only
/// asserting "it raised" lets one check mask another (see mutation M14/M20).
fn _bc_invalid_message(f : () -> Unit raise) -> String {
  try {
    f()
    ""
  } catch {
    @core.OwlError::InvalidArgument(msg) => msg
    _ => ""
  } noraise {
    _ => ""
  }
}

///|
test "conv backward rejects malformed arguments" {
  let x = _bc_arr(18, [1, 3, 3, 2])
  let k = _bc_arr(24, [2, 2, 2, 3])
  let g = _bc_arr(12, [1, 2, 2, 3])
  // positive control: the valid call still works and keeps the input shape
  let dx = conv2d_backward_input(x, k, [1, 1], g)
  _tc_assert_shape("conv2d dx", [1, 3, 3, 2], dx)
  // input rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(_bc_arr(18, [3, 3, 2]), k, [1, 1], g)
    }),
  )
  // kernel rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(x, _bc_arr(12, [2, 2, 3]), [1, 1], g)
    }),
  )
  // output_grad rank: assert the message, not just "it raised" — a raw
  // out-of-range read on the shape array also happens to raise here.
  let grad_rank_msg = _bc_invalid_message(fn() raise {
    let _ = conv2d_backward_kernel(x, k, [1, 1], _bc_arr(12, [2, 2, 3]))
  })
  assert_true(grad_rank_msg.contains("output_grad must have rank"))
  // stride arity
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(x, k, [1], g)
    }),
  )
  // non-positive stride
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(x, k, [1, 0], g)
    }),
  )
  // kernel in_channel mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(x, _bc_arr(36, [2, 2, 3, 3]), [1, 1], g)
    }),
  )
  // batch mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_kernel(x, k, [1, 1], _bc_arr(24, [2, 2, 2, 3]))
    }),
  )
  // out_channel mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(x, k, [1, 1], _bc_arr(8, [1, 2, 2, 2]))
    }),
  )
  // zero-sized spatial dimension
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv2d_backward_input(_bc_arr(0, [1, 0, 3, 2]), k, [1, 1], g)
    }),
  )
  // conv3d and conv1d reject a rank that belongs to the other arity
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv3d_backward_input(x, k, [1, 1, 1], g)
    }),
  )
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = conv1d_backward_kernel(x, k, [1], g)
    }),
  )
}

///|
test "pool backward rejects malformed arguments" {
  let a = _bc_arr(32, [1, 4, 4, 2])
  let g = _bc_arr(8, [1, 2, 2, 2])
  // positive control: Same / kernel 2 / stride 2 keeps the inferred shape
  let da = max_pool2d_backward(@core.Padding::Same, a, [2, 2], [2, 2], g)
  _tc_assert_shape("max_pool2d da", [1, 4, 4, 2], da)
  let ca = avg_pool2d_backward(@core.Padding::Same, a, [2, 2], [2, 2], g)
  _tc_assert_shape("avg_pool2d da", [1, 4, 4, 2], ca)
  // input rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool2d_backward(
        @core.Padding::Same,
        _bc_arr(32, [4, 4, 2]),
        [2, 2],
        [2, 2],
        g,
      )
    }),
  )
  // output_grad rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = avg_pool2d_backward(
        @core.Padding::Same,
        a,
        [2, 2],
        [2, 2],
        _bc_arr(8, [2, 2, 2]),
      )
    }),
  )
  // kernel arity
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool2d_backward(@core.Padding::Same, a, [2], [2, 2], g)
    }),
  )
  // non-positive kernel
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = avg_pool2d_backward(@core.Padding::Same, a, [0, 2], [2, 2], g)
    }),
  )
  // non-positive stride
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool2d_backward(@core.Padding::Same, a, [2, 2], [2, 0], g)
    }),
  )
  // output_grad spatial size inconsistent with kernel/stride/padding
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool2d_backward(
        @core.Padding::Same,
        a,
        [2, 2],
        [2, 2],
        _bc_arr(18, [1, 3, 3, 2]),
      )
    }),
  )
  // Valid padding with kernel 2 on a 1x1 spatial input yields no output at
  // all. The gradient buffer is then legitimately empty, so only the explicit
  // "output size must be positive" guard rejects the call.
  let empty_msg = _bc_invalid_message(fn() raise {
    let _ = avg_pool2d_backward(
      @core.Padding::Valid,
      _bc_arr(4, [1, 1, 1, 4]),
      [2, 2],
      [1, 1],
      _bc_arr(0, [1, 0, 0, 4]),
    )
  })
  assert_true(empty_msg.contains("not positive"))
  // 1d / 3d entry points reject the wrong arity
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool1d_backward(@core.Padding::Same, a, [2], [2], g)
    }),
  )
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = avg_pool1d_backward(
        @core.Padding::Same,
        _bc_arr(8, [1, 4, 2]),
        [2],
        [2],
        g,
      )
    }),
  )
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = max_pool3d_backward(
        @core.Padding::Same,
        a,
        [2, 2, 2],
        [2, 2, 2],
        g,
      )
    }),
  )
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = avg_pool3d_backward(
        @core.Padding::Same,
        a,
        [2, 2, 2],
        [2, 2, 2],
        g,
      )
    }),
  )
}

///|
test "upsampling2d_backward rejects malformed arguments" {
  let a = _bc_arr(8, [1, 2, 2, 2])
  let g = _bc_arr(32, [1, 4, 4, 2])
  // positive control
  let da = upsampling2d_backward(a, [2, 2], g)
  _tc_assert_shape("upsampling da", [1, 2, 2, 2], da)
  // input rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = upsampling2d_backward(_bc_arr(8, [2, 2, 2]), [2, 2], g)
    }),
  )
  // size arity
  assert_true(
    _tc_raises_invalid(fn() raise { let _ = upsampling2d_backward(a, [2], g) }),
  )
  // non-positive scale
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = upsampling2d_backward(a, [2, 0], g)
    }),
  )
  // gradient rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = upsampling2d_backward(a, [2, 2], _bc_arr(32, [4, 4, 2]))
    }),
  )
  // gradient shape mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = upsampling2d_backward(a, [2, 2], _bc_arr(24, [1, 4, 3, 2]))
    }),
  )
}
