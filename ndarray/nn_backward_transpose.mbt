// Transpose (a.k.a. fractionally-strided) convolution, forward and backward.
//
// Layout convention (same as conv{1,2,3}d in nn_conv.mbt):
//   1D  input [batch, len, in_ch]                  kernel [k_len, in_ch, out_ch]
//   2D  input [batch, cols, rows, in_ch]           kernel [k_cols, k_rows, in_ch, out_ch]
//   3D  input [batch, cols, rows, dpts, in_ch]     kernel [k1, k2, k3, in_ch, out_ch]
//
// Definition (one axis): out[i * stride + d - pad] += input[i] * kernel[d],
// i.e. exactly the adjoint of the gather used by conv on the same axis.
//   padding = Same  : out_extent = in_extent * stride, pad = max(0, k - stride) / 2
//   padding = Valid : out_extent = (in_extent - 1) * stride + k, pad = 0
// The forward is verified against `convNd` with the adjoint identity in
// `transpose_conv_wbtest.mbt`; every backward is verified by central finite
// differences, so the four functions cannot drift apart unsupervised.

///|
/// Padding of a transpose convolution on one axis.
fn _transpose_conv_pad(
  padding : @core.Padding,
  kernel : Int32,
  stride : Int32,
) -> Int32 {
  match padding {
    @core.Padding::Same => _max0(kernel - stride) / 2
    @core.Padding::Valid => 0
  }
}

///|
/// Output extent of a transpose convolution on one axis.
fn _transpose_conv_out_dim(
  padding : @core.Padding,
  input : Int32,
  kernel : Int32,
  stride : Int32,
) -> Int32 {
  match padding {
    @core.Padding::Same => input * stride
    @core.Padding::Valid => (input - 1) * stride + kernel
  }
}

///|
/// Validate the arguments shared by forward and backward passes.
fn _transpose_conv_check(
  rank : Int32,
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
) -> Unit raise {
  let name = "transpose_conv\{rank}d"
  if input.shape.length() != rank + 2 {
    raise @core.OwlError::InvalidArgument(
      "\{name}: input must have rank \{rank + 2}",
    )
  }
  if kernel.shape.length() != rank + 2 {
    raise @core.OwlError::InvalidArgument(
      "\{name}: kernel must have rank \{rank + 2}",
    )
  }
  if stride.length() != rank {
    raise @core.OwlError::InvalidArgument(
      "\{name}: stride must contain \{rank} value(s)",
    )
  }
  for i in 0..<rank {
    if stride[i] <= 0 {
      raise @core.OwlError::InvalidArgument("\{name}: stride must be positive")
    }
  }
  if kernel.shape[rank] != input.shape[rank + 1] {
    raise @core.OwlError::InvalidArgument(
      "\{name}: kernel in_channels must match input channels",
    )
  }
}

///|
/// Expected output shape of a transpose convolution.
fn _transpose_conv_out_shape(
  rank : Int32,
  padding : @core.Padding,
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
) -> Array[Int32] {
  let out = Array::make(rank + 2, 0)
  out[0] = input.shape[0]
  for i in 0..<rank {
    out[i + 1] = _transpose_conv_out_dim(
      padding,
      input.shape[i + 1],
      kernel.shape[i],
      stride[i],
    )
  }
  out[rank + 1] = kernel.shape[rank + 1]
  out
}

///|
/// Validate `output_grad` against the shape the forward pass would produce.
fn _transpose_conv_check_grad(
  rank : Int32,
  padding : @core.Padding,
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
) -> Unit raise {
  _transpose_conv_check(rank, input, kernel, stride)
  let expected = _transpose_conv_out_shape(rank, padding, input, kernel, stride)
  if output_grad.shape.length() != expected.length() {
    raise @core.OwlError::InvalidArgument(
      "transpose_conv backward: output_grad rank mismatch",
    )
  }
  for i in 0..<expected.length() {
    if output_grad.shape[i] != expected[i] {
      raise @core.OwlError::InvalidArgument(
        "transpose_conv backward: output_grad shape mismatch",
      )
    }
  }
}

///|
/// 1D transpose convolution.
#warnings("-unused_error_type")
pub fn transpose_conv1d(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check(1, input, kernel, stride)
  let batches = input.shape[0]
  let in_len = input.shape[1]
  let in_ch = input.shape[2]
  let k_len = kernel.shape[0]
  let out_ch = kernel.shape[2]
  let s = stride[0]
  let out_len = _transpose_conv_out_dim(padding, in_len, k_len, s)
  let pad = _transpose_conv_pad(padding, k_len, s)
  let out = zeros([batches, out_len, out_ch])
  for b in 0..<batches {
    for i in 0..<in_len {
      for ci in 0..<in_ch {
        let v = input.data[b * (in_len * in_ch) + i * in_ch + ci]
        for d in 0..<k_len {
          let o = i * s + d - pad
          if o >= 0 && o < out_len {
            for co in 0..<out_ch {
              let idx = b * (out_len * out_ch) + o * out_ch + co
              out.data[idx] = out.data[idx] +
                v * kernel.data[d * (in_ch * out_ch) + ci * out_ch + co]
            }
          }
        }
      }
    }
  }
  out
}

///|
/// 1D transpose convolution, gradient w.r.t. the input.
#warnings("-unused_error_type")
pub fn transpose_conv1d_backward_input(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(1, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_len = input.shape[1]
  let in_ch = input.shape[2]
  let k_len = kernel.shape[0]
  let out_ch = kernel.shape[2]
  let s = stride[0]
  let out_len = output_grad.shape[1]
  let pad = _transpose_conv_pad(padding, k_len, s)
  let grad = zeros(input.shape)
  for b in 0..<batches {
    for i in 0..<in_len {
      for ci in 0..<in_ch {
        let mut sum = 0.0
        for d in 0..<k_len {
          let o = i * s + d - pad
          if o >= 0 && o < out_len {
            for co in 0..<out_ch {
              sum = sum +
                output_grad.data[b * (out_len * out_ch) + o * out_ch + co] *
                kernel.data[d * (in_ch * out_ch) + ci * out_ch + co]
            }
          }
        }
        grad.data[b * (in_len * in_ch) + i * in_ch + ci] = sum
      }
    }
  }
  grad
}

///|
/// 1D transpose convolution, gradient w.r.t. the kernel.
#warnings("-unused_error_type")
pub fn transpose_conv1d_backward_kernel(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(1, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_len = input.shape[1]
  let in_ch = input.shape[2]
  let k_len = kernel.shape[0]
  let out_ch = kernel.shape[2]
  let s = stride[0]
  let out_len = output_grad.shape[1]
  let pad = _transpose_conv_pad(padding, k_len, s)
  let grad = zeros(kernel.shape)
  for b in 0..<batches {
    for i in 0..<in_len {
      for ci in 0..<in_ch {
        let v = input.data[b * (in_len * in_ch) + i * in_ch + ci]
        for d in 0..<k_len {
          let o = i * s + d - pad
          if o >= 0 && o < out_len {
            for co in 0..<out_ch {
              let idx = d * (in_ch * out_ch) + ci * out_ch + co
              grad.data[idx] = grad.data[idx] +
                v * output_grad.data[b * (out_len * out_ch) + o * out_ch + co]
            }
          }
        }
      }
    }
  }
  grad
}

///|
/// 2D transpose convolution.
#warnings("-unused_error_type")
pub fn transpose_conv2d(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check(2, input, kernel, stride)
  let batches = input.shape[0]
  let in_cols = input.shape[1]
  let in_rows = input.shape[2]
  let in_ch = input.shape[3]
  let k_cols = kernel.shape[0]
  let k_rows = kernel.shape[1]
  let out_ch = kernel.shape[3]
  let col_stride = stride[0]
  let row_stride = stride[1]
  let out_cols = _transpose_conv_out_dim(padding, in_cols, k_cols, col_stride)
  let out_rows = _transpose_conv_out_dim(padding, in_rows, k_rows, row_stride)
  let pad_left = _transpose_conv_pad(padding, k_cols, col_stride)
  let pad_top = _transpose_conv_pad(padding, k_rows, row_stride)
  let out = zeros([batches, out_cols, out_rows, out_ch])
  for b in 0..<batches {
    for i in 0..<in_cols {
      for j in 0..<in_rows {
        for ci in 0..<in_ch {
          let v = input.data[b * (in_cols * in_rows * in_ch) +
            i * (in_rows * in_ch) +
            j * in_ch +
            ci]
          for di in 0..<k_cols {
            for dj in 0..<k_rows {
              let oi = i * col_stride + di - pad_left
              let oj = j * row_stride + dj - pad_top
              if oi >= 0 && oi < out_cols && oj >= 0 && oj < out_rows {
                for co in 0..<out_ch {
                  let idx = b * (out_cols * out_rows * out_ch) +
                    oi * (out_rows * out_ch) +
                    oj * out_ch +
                    co
                  out.data[idx] = out.data[idx] +
                    v *
                    kernel.data[di * (k_rows * in_ch * out_ch) +
                    dj * (in_ch * out_ch) +
                    ci * out_ch +
                    co]
                }
              }
            }
          }
        }
      }
    }
  }
  out
}

///|
/// 2D transpose convolution, gradient w.r.t. the input.
#warnings("-unused_error_type")
pub fn transpose_conv2d_backward_input(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(2, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_cols = input.shape[1]
  let in_rows = input.shape[2]
  let in_ch = input.shape[3]
  let k_cols = kernel.shape[0]
  let k_rows = kernel.shape[1]
  let out_ch = kernel.shape[3]
  let col_stride = stride[0]
  let row_stride = stride[1]
  let out_cols = output_grad.shape[1]
  let out_rows = output_grad.shape[2]
  let pad_left = _transpose_conv_pad(padding, k_cols, col_stride)
  let pad_top = _transpose_conv_pad(padding, k_rows, row_stride)
  let grad = zeros(input.shape)
  for b in 0..<batches {
    for i in 0..<in_cols {
      for j in 0..<in_rows {
        for ci in 0..<in_ch {
          let mut sum = 0.0
          for di in 0..<k_cols {
            for dj in 0..<k_rows {
              let oi = i * col_stride + di - pad_left
              let oj = j * row_stride + dj - pad_top
              if oi >= 0 && oi < out_cols && oj >= 0 && oj < out_rows {
                for co in 0..<out_ch {
                  sum = sum +
                    output_grad.data[b * (out_cols * out_rows * out_ch) +
                    oi * (out_rows * out_ch) +
                    oj * out_ch +
                    co] *
                    kernel.data[di * (k_rows * in_ch * out_ch) +
                    dj * (in_ch * out_ch) +
                    ci * out_ch +
                    co]
                }
              }
            }
          }
          grad.data[b * (in_cols * in_rows * in_ch) +
          i * (in_rows * in_ch) +
          j * in_ch +
          ci] = sum
        }
      }
    }
  }
  grad
}

///|
/// 2D transpose convolution, gradient w.r.t. the kernel.
#warnings("-unused_error_type")
pub fn transpose_conv2d_backward_kernel(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(2, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_cols = input.shape[1]
  let in_rows = input.shape[2]
  let in_ch = input.shape[3]
  let k_cols = kernel.shape[0]
  let k_rows = kernel.shape[1]
  let out_ch = kernel.shape[3]
  let col_stride = stride[0]
  let row_stride = stride[1]
  let out_cols = output_grad.shape[1]
  let out_rows = output_grad.shape[2]
  let pad_left = _transpose_conv_pad(padding, k_cols, col_stride)
  let pad_top = _transpose_conv_pad(padding, k_rows, row_stride)
  let grad = zeros(kernel.shape)
  for b in 0..<batches {
    for i in 0..<in_cols {
      for j in 0..<in_rows {
        for ci in 0..<in_ch {
          let v = input.data[b * (in_cols * in_rows * in_ch) +
            i * (in_rows * in_ch) +
            j * in_ch +
            ci]
          for di in 0..<k_cols {
            for dj in 0..<k_rows {
              let oi = i * col_stride + di - pad_left
              let oj = j * row_stride + dj - pad_top
              if oi >= 0 && oi < out_cols && oj >= 0 && oj < out_rows {
                for co in 0..<out_ch {
                  let idx = di * (k_rows * in_ch * out_ch) +
                    dj * (in_ch * out_ch) +
                    ci * out_ch +
                    co
                  grad.data[idx] = grad.data[idx] +
                    v *
                    output_grad.data[b * (out_cols * out_rows * out_ch) +
                    oi * (out_rows * out_ch) +
                    oj * out_ch +
                    co]
                }
              }
            }
          }
        }
      }
    }
  }
  grad
}

///|
/// 3D transpose convolution.
#warnings("-unused_error_type")
pub fn transpose_conv3d(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check(3, input, kernel, stride)
  let batches = input.shape[0]
  let in_d1 = input.shape[1]
  let in_d2 = input.shape[2]
  let in_d3 = input.shape[3]
  let in_ch = input.shape[4]
  let k1 = kernel.shape[0]
  let k2 = kernel.shape[1]
  let k3 = kernel.shape[2]
  let out_ch = kernel.shape[4]
  let s1 = stride[0]
  let s2 = stride[1]
  let s3 = stride[2]
  let out_d1 = _transpose_conv_out_dim(padding, in_d1, k1, s1)
  let out_d2 = _transpose_conv_out_dim(padding, in_d2, k2, s2)
  let out_d3 = _transpose_conv_out_dim(padding, in_d3, k3, s3)
  let p1 = _transpose_conv_pad(padding, k1, s1)
  let p2 = _transpose_conv_pad(padding, k2, s2)
  let p3 = _transpose_conv_pad(padding, k3, s3)
  let out = zeros([batches, out_d1, out_d2, out_d3, out_ch])
  let in_plane = in_d2 * in_d3 * in_ch
  let k_plane = k2 * k3 * in_ch * out_ch
  let out_plane = out_d2 * out_d3 * out_ch
  for b in 0..<batches {
    for i1 in 0..<in_d1 {
      for i2 in 0..<in_d2 {
        for i3 in 0..<in_d3 {
          for ci in 0..<in_ch {
            let v = input.data[b * (in_d1 * in_plane) +
              i1 * in_plane +
              i2 * (in_d3 * in_ch) +
              i3 * in_ch +
              ci]
            for d1 in 0..<k1 {
              for d2 in 0..<k2 {
                for d3 in 0..<k3 {
                  let o1 = i1 * s1 + d1 - p1
                  let o2 = i2 * s2 + d2 - p2
                  let o3 = i3 * s3 + d3 - p3
                  if o1 >= 0 &&
                    o1 < out_d1 &&
                    o2 >= 0 &&
                    o2 < out_d2 &&
                    o3 >= 0 &&
                    o3 < out_d3 {
                    for co in 0..<out_ch {
                      let idx = b * (out_d1 * out_plane) +
                        o1 * out_plane +
                        o2 * (out_d3 * out_ch) +
                        o3 * out_ch +
                        co
                      out.data[idx] = out.data[idx] +
                        v *
                        kernel.data[d1 * k_plane +
                        d2 * (k3 * in_ch * out_ch) +
                        d3 * (in_ch * out_ch) +
                        ci * out_ch +
                        co]
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  out
}

///|
/// 3D transpose convolution, gradient w.r.t. the input.
#warnings("-unused_error_type")
pub fn transpose_conv3d_backward_input(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(3, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_d1 = input.shape[1]
  let in_d2 = input.shape[2]
  let in_d3 = input.shape[3]
  let in_ch = input.shape[4]
  let k1 = kernel.shape[0]
  let k2 = kernel.shape[1]
  let k3 = kernel.shape[2]
  let out_ch = kernel.shape[4]
  let s1 = stride[0]
  let s2 = stride[1]
  let s3 = stride[2]
  let out_d1 = output_grad.shape[1]
  let out_d2 = output_grad.shape[2]
  let out_d3 = output_grad.shape[3]
  let p1 = _transpose_conv_pad(padding, k1, s1)
  let p2 = _transpose_conv_pad(padding, k2, s2)
  let p3 = _transpose_conv_pad(padding, k3, s3)
  let grad = zeros(input.shape)
  let in_plane = in_d2 * in_d3 * in_ch
  let k_plane = k2 * k3 * in_ch * out_ch
  let out_plane = out_d2 * out_d3 * out_ch
  for b in 0..<batches {
    for i1 in 0..<in_d1 {
      for i2 in 0..<in_d2 {
        for i3 in 0..<in_d3 {
          for ci in 0..<in_ch {
            let mut sum = 0.0
            for d1 in 0..<k1 {
              for d2 in 0..<k2 {
                for d3 in 0..<k3 {
                  let o1 = i1 * s1 + d1 - p1
                  let o2 = i2 * s2 + d2 - p2
                  let o3 = i3 * s3 + d3 - p3
                  if o1 >= 0 &&
                    o1 < out_d1 &&
                    o2 >= 0 &&
                    o2 < out_d2 &&
                    o3 >= 0 &&
                    o3 < out_d3 {
                    for co in 0..<out_ch {
                      sum = sum +
                        output_grad.data[b * (out_d1 * out_plane) +
                        o1 * out_plane +
                        o2 * (out_d3 * out_ch) +
                        o3 * out_ch +
                        co] *
                        kernel.data[d1 * k_plane +
                        d2 * (k3 * in_ch * out_ch) +
                        d3 * (in_ch * out_ch) +
                        ci * out_ch +
                        co]
                    }
                  }
                }
              }
            }
            grad.data[b * (in_d1 * in_plane) +
            i1 * in_plane +
            i2 * (in_d3 * in_ch) +
            i3 * in_ch +
            ci] = sum
          }
        }
      }
    }
  }
  grad
}

///|
/// 3D transpose convolution, gradient w.r.t. the kernel.
#warnings("-unused_error_type")
pub fn transpose_conv3d_backward_kernel(
  input : Ndarray,
  kernel : Ndarray,
  stride : Array[Int32],
  output_grad : Ndarray,
  padding~ : @core.Padding = @core.Padding::Same,
) -> Ndarray raise {
  _transpose_conv_check_grad(3, padding, input, kernel, stride, output_grad)
  let batches = input.shape[0]
  let in_d1 = input.shape[1]
  let in_d2 = input.shape[2]
  let in_d3 = input.shape[3]
  let in_ch = input.shape[4]
  let k1 = kernel.shape[0]
  let k2 = kernel.shape[1]
  let k3 = kernel.shape[2]
  let out_ch = kernel.shape[4]
  let s1 = stride[0]
  let s2 = stride[1]
  let s3 = stride[2]
  let out_d1 = output_grad.shape[1]
  let out_d2 = output_grad.shape[2]
  let out_d3 = output_grad.shape[3]
  let p1 = _transpose_conv_pad(padding, k1, s1)
  let p2 = _transpose_conv_pad(padding, k2, s2)
  let p3 = _transpose_conv_pad(padding, k3, s3)
  let grad = zeros(kernel.shape)
  let in_plane = in_d2 * in_d3 * in_ch
  let k_plane = k2 * k3 * in_ch * out_ch
  let out_plane = out_d2 * out_d3 * out_ch
  for b in 0..<batches {
    for i1 in 0..<in_d1 {
      for i2 in 0..<in_d2 {
        for i3 in 0..<in_d3 {
          for ci in 0..<in_ch {
            let v = input.data[b * (in_d1 * in_plane) +
              i1 * in_plane +
              i2 * (in_d3 * in_ch) +
              i3 * in_ch +
              ci]
            for d1 in 0..<k1 {
              for d2 in 0..<k2 {
                for d3 in 0..<k3 {
                  let o1 = i1 * s1 + d1 - p1
                  let o2 = i2 * s2 + d2 - p2
                  let o3 = i3 * s3 + d3 - p3
                  if o1 >= 0 &&
                    o1 < out_d1 &&
                    o2 >= 0 &&
                    o2 < out_d2 &&
                    o3 >= 0 &&
                    o3 < out_d3 {
                    for co in 0..<out_ch {
                      let idx = d1 * k_plane +
                        d2 * (k3 * in_ch * out_ch) +
                        d3 * (in_ch * out_ch) +
                        ci * out_ch +
                        co
                      grad.data[idx] = grad.data[idx] +
                        v *
                        output_grad.data[b * (out_d1 * out_plane) +
                        o1 * out_plane +
                        o2 * (out_d3 * out_ch) +
                        o3 * out_ch +
                        co]
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  grad
}
