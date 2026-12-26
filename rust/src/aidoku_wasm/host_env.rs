//! `env` WASM host imports (print/sleep/partial-result variant used by some
//! Aidoku modules alongside or instead of the `std` namespace).

use wasmi::{Caller, Linker};

use super::{host_std, HostState};

pub(crate) fn link(linker: &mut Linker<HostState>) -> anyhow::Result<()> {
    linker.func_wrap("env", "abort", host_std::abort)?;
    linker.func_wrap("env", "print", host_std::print)?;

    linker.func_wrap("env", "sleep", host_std::sleep)?;

    linker.func_wrap(
        "env",
        "send_partial_result",
        |caller: Caller<'_, HostState>, value_ptr: i32| {
            host_std::send_partial_result(&caller, value_ptr);
        },
    )?;

    Ok(())
}
