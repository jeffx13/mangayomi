//! Helpers for reading/writing WASM linear memory

use wasmi::{AsContext, AsContextMut, Memory};

#[derive(Debug)]
pub(crate) struct MemoryError(pub String);
impl std::fmt::Display for MemoryError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.0)
    }
}
impl std::error::Error for MemoryError {}

pub(crate) type MemResult<T> = Result<T, MemoryError>;

pub(crate) fn read_string(
    mem: Memory,
    ctx: impl AsContext,
    offset: i32,
    length: i32,
) -> MemResult<String> {
    let bytes = read_bytes(mem, ctx, offset, length)?;
    String::from_utf8(bytes).map_err(|e| MemoryError(format!("invalid utf8: {e}")))
}

pub(crate) fn read_bytes(
    mem: Memory,
    ctx: impl AsContext,
    offset: i32,
    length: i32,
) -> MemResult<Vec<u8>> {
    if length <= 0 {
        return Ok(Vec::new());
    }
    if offset < 0 {
        return Err(MemoryError(format!("negative offset {offset}")));
    }
    let data = mem.data(ctx.as_context());
    let (offset, length) = (offset as usize, length as usize);
    match offset.checked_add(length) {
        Some(end) if end <= data.len() => Ok(data[offset..end].to_vec()),
        _ => Err(MemoryError(format!(
            "memory out of bounds: reading {length} bytes at {offset} (buffer size: {})",
            data.len()
        ))),
    }
}

fn read_word(mem: Memory, ctx: impl AsContext, offset: i32) -> MemResult<[u8; 4]> {
    read_bytes(mem, ctx, offset, 4)?
        .try_into()
        .map_err(|_| MemoryError("short read".into()))
}

pub(crate) fn read_u32(mem: Memory, ctx: impl AsContext, offset: i32) -> MemResult<u32> {
    Ok(u32::from_le_bytes(read_word(mem, ctx, offset)?))
}

pub(crate) fn read_i32(mem: Memory, ctx: impl AsContext, offset: i32) -> MemResult<i32> {
    Ok(i32::from_le_bytes(read_word(mem, ctx, offset)?))
}

pub(crate) fn write_bytes(
    mem: Memory,
    mut ctx: impl AsContextMut,
    offset: i32,
    data: &[u8],
) -> MemResult<()> {
    if offset < 0 {
        return Err(MemoryError("negative offset".into()));
    }
    mem.write(ctx.as_context_mut(), offset as usize, data)
        .map_err(|e| MemoryError(format!("memory write out of bounds: {e}")))
}

pub(crate) fn write_u32(
    mem: Memory,
    ctx: impl AsContextMut,
    offset: i32,
    value: u32,
) -> MemResult<()> {
    write_bytes(mem, ctx, offset, &value.to_le_bytes())
}

pub(crate) fn write_i32(
    mem: Memory,
    ctx: impl AsContextMut,
    offset: i32,
    value: i32,
) -> MemResult<()> {
    write_bytes(mem, ctx, offset, &value.to_le_bytes())
}

#[cfg(test)]
mod tests {
    use super::*;
    use wasmi::{Engine, MemoryType, Store};

    #[test]
    fn bad_pointers_are_errors_not_panics() {
        let mut store = Store::new(&Engine::default(), ());
        let mem = Memory::new(&mut store, MemoryType::new(1, None)).unwrap();
        assert!(read_u32(mem, &store, -4).is_err());
        assert!(read_i32(mem, &store, i32::MAX).is_err());
        assert!(read_bytes(mem, &store, -1, 8).is_err());
        assert_eq!(read_u32(mem, &store, 0).unwrap(), 0);
    }
}
