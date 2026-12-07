// Structural validation shared by the neural-network backward passes.
//
// Every backward function indexes `shape[0] .. shape[rank + 1]` and reads
// `output_grad` at offsets derived from the inferred output shape. Without a
// guard, a caller that passes a wrong-rank tensor or a mismatched gradient
// buffer gets an out-of-bounds index instead of a diagnosable error. These
// helpers turn that into `InvalidArgument`.

///|
/// Validate the contract shared by `conv{1,2,3}d_backward_{input,kernel}`.
///
/// `rank` is the number of spatial dimensions:
/// - input: `[batch, spatial..., in_channel]`
/// - kernel: `[kernel_spatial..., in_channel, out_channel]`
/// - output_grad: `[batch, out_spatial..., out_channel]`
fn _check_conv_backward(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  rank : Int32,
) -> Unit raise {
  let expected = rank + 2
  let input_shape = input.shape
  let kernel_shape = kernel.shape
  let grad_shape = output_grad.shape
  if input_shape.length() != expected {
    raise @core.OwlError::InvalidArgument(
      "conv backward: input must have rank \{expected}, got \{input_shape.length()}",
    )
  }
  if kernel_shape.length() != expected {
    raise @core.OwlError::InvalidArgument(
      "conv backward: kernel must have rank \{expected}, got \{kernel_shape.length()}",
    )
  }
  if grad_shape.length() != expected {
    raise @core.OwlError::InvalidArgument(
      "conv backward: output_grad must have rank \{expected}, got \{grad_shape.length()}",
    )
  }
  _check_positive_dims("conv backward", input_shape, 1, rank + 1)
  _check_positive_dims("conv backward", kernel_shape, 0, rank)
  _check_positive_dims("conv backward", grad_shape, 1, rank + 1)
  _check_batch_and_channel(
    "conv backward", input_shape, kernel_shape, grad_shape, rank,
  )
  _check_stride("conv backward", stride, rank)
}

///|
/// Validate the contract shared by `{max,avg}_pool{1,2,3}d_backward`.
///
/// Pooling backward recomputes the output shape from the input, kernel and
/// stride, so `output_grad` must match that shape exactly; any other shape
/// would make the computed flat index read outside the buffer.
fn _check_pool_backward(
  input : Ndarray,
  kernel : Array[Int32],
  stride : Array[Int32],
  output_grad : Ndarray,
  rank : Int32,
  padding : @core.Padding,
) -> Unit raise {
  let expected = rank + 2
  let input_shape = input.shape
  let grad_shape = output_grad.shape
  if input_shape.length() != expected {
    raise @core.OwlError::InvalidArgument(
      "pool backward: input must have rank \{expected}, got \{input_shape.length()}",
    )
  }
  if grad_shape.length() != expected {
    raise @core.OwlError::InvalidArgument(
      "pool backward: output_grad must have rank \{expected}, got \{grad_shape.length()}",
    )
  }
  if kernel.length() != rank {
    raise @core.OwlError::InvalidArgument(
      "pool backward: kernel_size length must be \{rank}, got \{kernel.length()}",
    )
  }
  _check_positive_dims("pool backward", input_shape, 1, rank + 1)
  for i in 0..<rank {
    if kernel[i] <= 0 {
      raise @core.OwlError::InvalidArgument(
        "pool backward: kernel_size[\{i}] must be positive, got \{kernel[i]}",
      )
    }
  }
  _check_stride("pool backward", stride, rank)
  let expected_shape = Array::make(rank + 2, 0)
  expected_shape[0] = input_shape[0]
  expected_shape[rank + 1] = input_shape[rank + 1]
  for i in 0..<rank {
    let out = match padding {
      @core.Padding::Same => _ceil_div(input_shape[i + 1], stride[i])
      @core.Padding::Valid =>
        _ceil_div(input_shape[i + 1] - kernel[i] + 1, stride[i])
    }
    if out <= 0 {
      raise @core.OwlError::InvalidArgument(
        "pool backward: computed output size \{out} at axis \{i} is not positive",
      )
    }
    expected_shape[i + 1] = out
  }
  for i in 0..<expected_shape.length() {
    if grad_shape[i] != expected_shape[i] {
      raise @core.OwlError::InvalidArgument(
        "pool backward: output_grad axis \{i} is \{grad_shape[i]}, expected \{expected_shape[i]}",
      )
    }
  }
}

///|
/// Validate that every dimension in `[from, to)` is strictly positive.
fn _check_positive_dims(
  who : String,
  shape : Array[Int32],
  from : Int32,
  to : Int32,
) -> Unit raise {
  for i in from..<to {
    if shape[i] <= 0 {
      raise @core.OwlError::InvalidArgument(
        "\{who}: dimension \{i} must be positive, got \{shape[i]}",
      )
    }
  }
}

///|
/// Validate that input, kernel and output_grad agree on batch, in_channel and
/// out_channel.
fn _check_batch_and_channel(
  who : String,
  input_shape : Array[Int32],
  kernel_shape : Array[Int32],
  grad_shape : Array[Int32],
  rank : Int32,
) -> Unit raise {
  if kernel_shape[rank] != input_shape[rank + 1] {
    raise @core.OwlError::InvalidArgument(
      "\{who}: kernel in_channel \{kernel_shape[rank]} != input channel \{input_shape[rank + 1]}",
    )
  }
  if grad_shape[0] != input_shape[0] {
    raise @core.OwlError::InvalidArgument(
      "\{who}: output_grad batch \{grad_shape[0]} != input batch \{input_shape[0]}",
    )
  }
  if grad_shape[rank + 1] != kernel_shape[rank + 1] {
    raise @core.OwlError::InvalidArgument(
      "\{who}: output_grad channel \{grad_shape[rank + 1]} != kernel out_channel \{kernel_shape[rank + 1]}",
    )
  }
}

///|
/// Validate stride arity and positivity.
fn _check_stride(
  who : String,
  stride : Array[Int32],
  rank : Int32,
) -> Unit raise {
  if stride.length() != rank {
    raise @core.OwlError::InvalidArgument(
      "\{who}: stride length must be \{rank}, got \{stride.length()}",
    )
  }
  for i in 0..<rank {
    if stride[i] <= 0 {
      raise @core.OwlError::InvalidArgument(
        "\{who}: stride[\{i}] must be positive, got \{stride[i]}",
      )
    }
  }
}
