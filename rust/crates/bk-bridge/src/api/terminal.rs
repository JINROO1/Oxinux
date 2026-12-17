//! PTY bridge. Calls are asynchronous from Dart, including blocking reads.
use anyhow::{anyhow, bail, Result};
use bk_core::pty::Session;
use flutter_rust_bridge::frb;
use std::io::{Read, Write};
use std::sync::Mutex;

const MAX_CHUNK: usize = 65_536;

/// Opaque handle; distinct locks let close or input proceed while output blocks.
#[frb(opaque)]
pub struct TerminalSession {
    session: Mutex<Session>,
    reader: Mutex<Box<dyn Read + Send>>,
    writer: Mutex<Box<dyn Write + Send>>,
}

/// Spawn an executable directly. This is not a BrowKnow or proot session.
pub fn open_terminal(program: String, rows: u16, cols: u16) -> Result<TerminalSession> {
    if program.is_empty() || program.contains('\0') {
        bail!("invalid executable path");
    }
    let mut session = Session::spawn(&program, &[], rows, cols)?;
    let reader = session
        .take_reader()
        .ok_or_else(|| anyhow!("missing reader"))?;
    let writer = session
        .take_writer()
        .ok_or_else(|| anyhow!("missing writer"))?;
    Ok(TerminalSession {
        session: Mutex::new(session),
        reader: Mutex::new(reader),
        writer: Mutex::new(writer),
    })
}

impl TerminalSession {
    /// Read raw PTY bytes; an empty vector means end of stream. Blocks a worker.
    pub fn read(&self, max_bytes: u32) -> Result<Vec<u8>> {
        let size = usize::try_from(max_bytes)?;
        if size == 0 || size > MAX_CHUNK {
            bail!("read size out of range");
        }
        let mut buffer = vec![0; size];
        let mut reader = self
            .reader
            .lock()
            .map_err(|_| anyhow!("reader lock poisoned"))?;
        let count = match reader.read(&mut buffer) {
            Ok(count) => count,
            // Linux PTY masters report EIO when the slave has closed.
            #[cfg(any(target_os = "linux", target_os = "android"))]
            Err(error) if error.raw_os_error() == Some(5) => 0,
            Err(error) => return Err(error.into()),
        };
        buffer.truncate(count);
        Ok(buffer)
    }

    pub fn write(&self, data: Vec<u8>) -> Result<()> {
        if data.len() > MAX_CHUNK {
            bail!("write size out of range");
        }
        let mut writer = self
            .writer
            .lock()
            .map_err(|_| anyhow!("writer lock poisoned"))?;
        writer.write_all(&data)?;
        writer.flush()?;
        Ok(())
    }

    pub fn resize(&self, rows: u16, cols: u16) -> Result<()> {
        let session = self
            .session
            .lock()
            .map_err(|_| anyhow!("session lock poisoned"))?;
        session.resize(rows, cols)
    }

    /// Terminate and reap the immediate child; descendants are not managed yet.
    pub fn close(&self) -> Result<()> {
        let mut session = self
            .session
            .lock()
            .map_err(|_| anyhow!("session lock poisoned"))?;
        session.terminate()?;
        session.wait()?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn invalid_limits_fail_without_starting_a_process() {
        assert!(open_terminal(String::new(), 24, 80).is_err());
        assert!(open_terminal("sh".to_owned(), 0, 80).is_err());
    }

    #[cfg(unix)]
    #[test]
    fn session_accepts_input_and_closes() {
        let terminal = open_terminal("sh".to_owned(), 24, 80).unwrap();
        assert!(terminal.read(0).is_err());
        assert!(terminal.write(vec![0; MAX_CHUNK + 1]).is_err());
        terminal.resize(30, 100).unwrap();
        terminal.write(b"echo ready\n".to_vec()).unwrap();
        terminal.close().unwrap();
    }
}
