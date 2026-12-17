//! Incremental ANSI decoding into terminal events; screen rendering is separate.
use vte::{Params, Parser, Perform};

#[derive(Debug, PartialEq, Eq)]
pub enum Event {
    Print(char),
    Control(u8),
    Csi {
        params: Vec<Vec<u16>>,
        intermediates: Vec<u8>,
        ignore: bool,
        action: char,
    },
}

#[derive(Default)]
pub struct Decoder {
    parser: Parser,
}

impl Decoder {
    /// Decode a chunk; escape sequences and UTF-8 may span multiple calls.
    pub fn feed(&mut self, bytes: &[u8]) -> Vec<Event> {
        let mut sink = Sink::default();
        for &byte in bytes {
            self.parser.advance(&mut sink, byte);
        }
        sink.events
    }
}

#[derive(Default)]
struct Sink {
    events: Vec<Event>,
}

impl Perform for Sink {
    fn print(&mut self, c: char) {
        self.events.push(Event::Print(c));
    }

    fn execute(&mut self, byte: u8) {
        self.events.push(Event::Control(byte));
    }

    fn csi_dispatch(&mut self, params: &Params, intermediates: &[u8], ignore: bool, action: char) {
        self.events.push(Event::Csi {
            params: params.iter().map(|p| p.to_vec()).collect(),
            intermediates: intermediates.to_vec(),
            ignore,
            action,
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn decodes_split_utf8_and_ansi_sequences() {
        let mut decoder = Decoder::default();
        assert_eq!(decoder.feed(b"A\x1b[3"), vec![Event::Print('A')]);
        assert_eq!(
            decoder.feed(b"1m\xc3"),
            vec![Event::Csi {
                params: vec![vec![31]],
                intermediates: vec![],
                ignore: false,
                action: 'm',
            }]
        );
        assert_eq!(
            decoder.feed(b"\xb1\n"),
            vec![Event::Print('ñ'), Event::Control(b'\n')]
        );
    }

    #[test]
    fn preserves_csi_parameters() {
        let mut decoder = Decoder::default();
        assert_eq!(
            decoder.feed(b"\x1b[2;10H"),
            vec![Event::Csi {
                params: vec![vec![2], vec![10]],
                intermediates: vec![],
                ignore: false,
                action: 'H',
            }]
        );
    }
}
