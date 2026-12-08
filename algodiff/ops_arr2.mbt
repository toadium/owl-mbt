///|
/// Transpose an AD array node.
///
/// `axis` follows `@ndarray.transpose`: empty means "reverse all axes",
/// otherwise it must be a permutation of `0..<rank`. The adjoint applies the
/// inverse permutation, so a non-self-inverse permutation differentiates
/// correctly.
pub fn transpose(x : T, axis~ : Array[Int32] = []) -> T raise {
  match x {
    F(_) => x
    Arr(arr) => Arr(@ndarray.transpose(arr, axis~))
    DF(ap, at, ai) => {
      let cp = transpose(ap, axis~)
      DF(cp, transpose(at, axis~), ai)
    }
    DR(ap, _, _, _, ai, _) => {
      // Forward first: `@ndarray.transpose` validates the permutation, so the
      // inverse below can safely index `shape[perm[i]]`.
      let cp = transpose(ap, axis~)
      let captured_x = x
      let n = shape(x).length()
      let perm = if axis.length() == 0 {
        Array::makei(n, fn(i) { n - 1 - i })
      } else {
        axis
      }
      let inv = Array::make(n, 0)
      for i in 0..<n {
        inv[perm[i]] = i
      }
      let op : Op = {
        adjoint: fn(
          _cp : T,
          ca : Ref[T],
          t : Array[(T, T)],
        ) -> Array[(T, T)] raise {
          _prepend((transpose(ca.val, axis=inv), captured_x), t)
        },
        register: fn(t : Array[T]) -> Array[T] { _prepend(captured_x, t) },
        label_name: "transpose",
        label_parents: [captured_x],
      }
      DR(cp, Ref(zero(cp)), op, Ref(0), ai, Ref(0))
    }
  }
}

///|
/// Concatenate AD array nodes along an axis.
pub fn concatenate(arrs : Array[T], axis~ : Int32 = 0) -> T raise {
  if arrs.length() == 0 {
    raise @core.OwlError::InvalidArgument("concatenate: empty input")
  }
  if arrs.length() == 1 {
    return arrs[0]
  }
  // Dispatch on "does any input carry a derivative?" rather than on the shape
  // of the first element: a constant array in front of a variable used to hit
  // the `Arr` arm and return a plain array, silently dropping the graph.
  let mut has_dr = false
  let mut has_df = false
  for a in arrs {
    match a {
      DF(_, _, _) => has_df = true
      DR(_, _, _, _, _, _) => has_dr = true
      // Constant arrays and any non-array node are handled below: `unpack_arr`
      // rejects the latter with the same `InvalidArgument`.
      _ => ()
    }
  }
  if has_dr {
    let mut ai = 0
    for a in arrs {
      match a {
        DR(_, _, _, _, tag, _) => ai = tag
        _ => ()
      }
    }
    let primal_arrs = []
    for a in arrs {
      primal_arrs.push(primal_(a))
    }
    let cp = concatenate(primal_arrs, axis~)
    let captured_arrs = arrs
    // The adjoint splits the incoming gradient and reads each part's length
    // from the primal shape, so the axis has to be a real index here — a
    // negative axis used to reach `shape[-1]` and panic natively.
    let captured_axis = @ndarray.axis_index(
      "concatenate",
      axis,
      shape(arrs[0]).length(),
    )
    let op : Op = {
      adjoint: fn(
        _cp : T,
        ca : Ref[T],
        t : Array[(T, T)],
      ) -> Array[(T, T)] raise {
        let ca_arr = unpack_arr(ca.val)
        let parts = Array::make(captured_arrs.length(), 0)
        for k in 0..<captured_arrs.length() {
          parts[k] = unpack_arr(captured_arrs[k]).shape[captured_axis]
        }
        let segments = @ndarray.split(ca_arr, parts, axis=captured_axis)
        let result = t
        for k in 0..<captured_arrs.length() {
          result.insert(0, (Arr(segments[k]), captured_arrs[k]))
        }
        result
      },
      register: fn(t : Array[T]) -> Array[T] {
        let mut result = t
        for a in captured_arrs {
          result = _prepend(a, result)
        }
        result
      },
      label_name: "concatenate",
      label_parents: captured_arrs,
    }
    DR(cp, Ref(zero(cp)), op, Ref(0), ai, Ref(0))
  } else if has_df {
    let primal_arrs = []
    let tangent_arrs = []
    let mut captured_ai = 0
    for a in arrs {
      match a {
        DF(ap, at, ai) => {
          primal_arrs.push(ap)
          tangent_arrs.push(at)
          captured_ai = ai
        }
        _ => {
          // A constant input still needs a zero tangent so the concatenated
          // tangent keeps the same shape as the primal. Non-array nodes never
          // get here: they make `unpack_arr` raise.
          let arr = unpack_arr(a)
          primal_arrs.push(a)
          tangent_arrs.push(Arr(@ndarray.zeros(arr.shape)))
        }
      }
    }
    // Primals and tangents are plain arrays here, so both stay `Arr` nodes and
    // the result simply inherits the tag of the last forward operand.
    let cp = concatenate(primal_arrs, axis~)
    let ct = concatenate(tangent_arrs, axis~)
    DF(cp, ct, captured_ai)
  } else {
    let primal_arrs = []
    for a in arrs {
      primal_arrs.push(unpack_arr(a))
    }
    Arr(@ndarray.concatenate(primal_arrs, axis~))
  }
}
