//! A real local PTY, with explicit ownership of the child and its streams.
use portable_pty::{native_pty_system, Child, CommandBuilder, MasterPty, PtySize};
use std::io::{self, Read, Write};

/// A terminal process. Reading blocks until output is available or the PTY closes.
/// Callers should read on a dedicated worker, never on the UI thread.
pub struct Session {
    master: Box<dyn MasterPty + Send>,
    child: Box<dyn Child + Send + Sync>,
    reader: Option<Box<dyn Read + Send>>,
    writer: Option<Box<dyn Write + Send>>,
    reaped: bool,
}

impl Session {
    /// Start a program directly, without interpreting it as a shell command.
    pub fn spawn(program: &str, args: &[&str], rows: u16, cols: u16) -> anyhow::Result<Self> {
        validate_size(rows, cols)?;
        let pair = native_pty_system().openpty(PtySize {
            rows,
            cols,
            pixel_width: 0,
            pixel_height: 0,
        })?;
        let mut command = CommandBuilder::new(program);
        for arg in args {
            command.arg(arg);
        }
        let reader = pair.master.try_clone_reader()?;
        let writer = pair.master.take_writer()?;
        let child = pair.slave.spawn_command(command)?;
        drop(pair.slave);
        Ok(Self {
            master: pair.master,
            child,
            reader: Some(reader),
            writer: Some(writer),
            reaped: false,
        })
    }

    /// Transfer the reader to a single worker; it may only be taken once.
    pub fn take_reader(&mut self) -> Option<Box<dyn Read + Send>> {
        self.reader.take()
    }

    /// Transfer the writer to the input worker; it may only be taken once.
    pub fn take_writer(&mut self) -> Option<Box<dyn Write + Send>> {
        self.writer.take()
    }

    pub fn resize(&self, rows: u16, cols: u16) -> anyhow::Result<()> {
        validate_size(rows, cols)?;
        self.master.resize(PtySize {
            rows,
            cols,
            pixel_width: 0,
            pixel_height: 0,
        })?;
        Ok(())
    }

    pub fn wait(&mut self) -> io::Result<portable_pty::ExitStatus> {
        let status = self.child.wait()?;
        self.reaped = true;
        Ok(status)
    }

    pub fn terminate(&mut self) -> io::Result<()> {
        self.child.kill()
    }
}

// Drop cleans up the immediate child only, not arbitrary descendant process groups.
// Reaping may block briefly; do not destroy sessions on the UI thread.
impl Drop for Session {
    fn drop(&mut self) {
        if !self.reaped {
            match self.child.try_wait() {
                Ok(Some(_)) => {}
                Ok(None) => {
                    if self.child.kill().is_ok() {
                        let _ = self.child.wait();
                    }
                }
                Err(_) => {}
            }
        }
    }
}

fn validate_size(rows: u16, cols: u16) -> io::Result<()> {
    if rows == 0 || cols == 0 {
        return Err(io::Error::new(
            io::ErrorKind::InvalidInput,
            "PTY size must be nonzero",
        ));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::mpsc;
    use std::time::Duration;

    #[test]
    fn rejects_zero_dimensions() {
        assert!(Session::spawn("sh", &[], 0, 80).is_err());
        assert!(Session::spawn("sh", &[], 24, 0).is_err());
    }

    #[cfg(unix)]
    #[test]
    fn terminate_and_reap_child() {
        let mut session = Session::spawn("sh", &[], 24, 80).unwrap();
        session.terminate().unwrap();
        assert!(!session.wait().unwrap().success());
    }

    #[cfg(unix)]
    #[test]
    fn shell_input_output_and_resize() {
        let mut session = Session::spawn("sh", &[], 24, 80).unwrap();
        assert!(session.resize(0, 80).is_err());
        session.resize(32, 100).unwrap();
        let mut reader = session.take_reader().unwrap();
        assert!(session.take_reader().is_none());
        let mut writer = session.take_writer().unwrap();
        assert!(session.take_writer().is_none());
        let (tx, rx) = mpsc::channel();
        std::thread::spawn(move || {
            let mut bytes = [0; 1024];
            let mut output = Vec::new();
            while let Ok(count) = reader.read(&mut bytes) {
                if count == 0 {
                    break;
                }
                output.extend_from_slice(&bytes[..count]);
                if output
                    .windows(b"oxinux-pty-ok".len())
                    .any(|w| w == b"oxinux-pty-ok")
                {
                    let _ = tx.send(output);
                    return;
                }
            }
        });
        // Split the token so terminal echo alone cannot satisfy the assertion.
        writer.write_all(b"printf 'oxinux-%s\\n' pty-ok\n").unwrap();
        writer.flush().unwrap();
        let output = rx
            .recv_timeout(Duration::from_secs(10))
            .expect("PTY output timed out");
        assert!(String::from_utf8_lossy(&output).contains("oxinux-pty-ok"));
        writer.write_all(b"exit\n").unwrap();
        writer.flush().unwrap();
        assert!(session.wait().unwrap().success());
    }
}
