//! A bounded, initial terminal screen model. It does not yet implement VT in full.
use crate::ansi::{Decoder, Event};
use std::collections::VecDeque;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Style {
    /// ANSI palette index (0–15); None means the terminal default.
    pub foreground: Option<u8>,
    pub bold: bool,
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Cell {
    pub character: char,
    pub style: Style,
}

impl Cell {
    fn blank() -> Self {
        Self {
            character: ' ',
            style: Style::default(),
        }
    }
}

pub struct Screen {
    decoder: Decoder,
    cells: Vec<Vec<Cell>>,
    history: VecDeque<Vec<Cell>>,
    history_limit: usize,
    row: usize,
    col: usize,
    wrap_pending: bool,
    style: Style,
}

impl Screen {
    /// Dimensions and history are bounded to avoid unbounded memory allocation.
    pub fn new(rows: usize, cols: usize, history_limit: usize) -> Result<Self, &'static str> {
        if rows == 0 || cols == 0 || rows > 500 || cols > 1000 || history_limit > 10_000 {
            return Err("invalid screen dimensions or history limit");
        }
        Ok(Self {
            decoder: Decoder::default(),
            cells: vec![vec![Cell::blank(); cols]; rows],
            history: VecDeque::new(),
            history_limit,
            row: 0,
            col: 0,
            wrap_pending: false,
            style: Style::default(),
        })
    }

    pub fn rows(&self) -> &[Vec<Cell>] {
        &self.cells
    }
    pub fn history(&self) -> &VecDeque<Vec<Cell>> {
        &self.history
    }
    pub fn cursor(&self) -> (usize, usize) {
        (self.row, self.col)
    }

    pub fn feed(&mut self, bytes: &[u8]) {
        for event in self.decoder.feed(bytes) {
            match event {
                Event::Print(character) => self.print(character),
                Event::Control(byte) => self.control(byte),
                Event::Csi {
                    params,
                    intermediates,
                    ignore: false,
                    action,
                } if intermediates.is_empty() => {
                    self.csi(&params, action);
                }
                _ => {}
            }
        }
    }

    fn print(&mut self, character: char) {
        if self.wrap_pending {
            self.col = 0;
            self.line_feed();
        }
        self.cells[self.row][self.col] = Cell {
            character,
            style: self.style,
        };
        if self.col + 1 == self.cells[0].len() {
            self.wrap_pending = true;
        } else {
            self.col += 1;
        }
    }

    fn line_feed(&mut self) {
        self.wrap_pending = false;
        if self.row + 1 < self.cells.len() {
            self.row += 1;
        } else {
            let cols = self.cells[0].len();
            let line = self.cells.remove(0);
            if self.history_limit > 0 {
                if self.history.len() == self.history_limit {
                    self.history.pop_front();
                }
                self.history.push_back(line);
            }
            self.cells.push(vec![Cell::blank(); cols]);
        }
    }

    fn control(&mut self, byte: u8) {
        match byte {
            b'\r' => {
                self.col = 0;
                self.wrap_pending = false;
            }
            b'\n' | 0x0b | 0x0c => self.line_feed(),
            0x08 => {
                self.col = self.col.saturating_sub(1);
                self.wrap_pending = false;
            }
            b'\t' => {
                self.col = ((self.col / 8 + 1) * 8).min(self.cells[0].len() - 1);
                self.wrap_pending = false;
            }
            _ => {}
        }
    }

    fn csi(&mut self, params: &[Vec<u16>], action: char) {
        let value = |index: usize, default: usize| -> usize {
            match params
                .get(index)
                .and_then(|p| p.first())
                .copied()
                .unwrap_or(0)
            {
                0 => default,
                n => usize::from(n),
            }
        };
        let mode = params.first().and_then(|p| p.first()).copied().unwrap_or(0);
        match action {
            'A' => self.row = self.row.saturating_sub(value(0, 1)),
            'B' => self.row = (self.row + value(0, 1)).min(self.cells.len() - 1),
            'C' => self.col = (self.col + value(0, 1)).min(self.cells[0].len() - 1),
            'D' => self.col = self.col.saturating_sub(value(0, 1)),
            'H' | 'f' => {
                self.row = (value(0, 1) - 1).min(self.cells.len() - 1);
                self.col = (value(1, 1) - 1).min(self.cells[0].len() - 1);
            }
            'J' => {
                let rows = self.cells.len();
                let cols = self.cells[0].len();
                for r in 0..rows {
                    for c in 0..cols {
                        let clear = match mode {
                            0 => r > self.row || (r == self.row && c >= self.col),
                            1 => r < self.row || (r == self.row && c <= self.col),
                            2 => true,
                            _ => false,
                        };
                        if clear {
                            self.cells[r][c] = Cell::blank();
                        }
                    }
                }
            }
            'K' => {
                for c in 0..self.cells[0].len() {
                    let clear = match mode {
                        0 => c >= self.col,
                        1 => c <= self.col,
                        2 => true,
                        _ => false,
                    };
                    if clear {
                        self.cells[self.row][c] = Cell::blank();
                    }
                }
            }
            'm' => {
                for p in params {
                    match p.first().copied().unwrap_or(0) {
                        0 => self.style = Style::default(),
                        1 => self.style.bold = true,
                        22 => self.style.bold = false,
                        n @ 30..=37 => self.style.foreground = Some((n - 30) as u8),
                        39 => self.style.foreground = None,
                        n @ 90..=97 => self.style.foreground = Some((n - 90 + 8) as u8),
                        _ => {}
                    }
                }
                return;
            }
            _ => return,
        }
        self.wrap_pending = false;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn line(cells: &[Cell]) -> String {
        cells.iter().map(|cell| cell.character).collect()
    }

    #[test]
    fn cursor_erase_and_colors() {
        let mut screen = Screen::new(2, 6, 2).unwrap();
        screen.feed(b"abc\x1b[31;1mZ\x1b[0m\r\x1b[2C!");
        assert_eq!(line(&screen.rows()[0]), "ab!Z  ");
        assert_eq!(
            screen.rows()[0][3].style,
            Style {
                foreground: Some(1),
                bold: true
            }
        );
        screen.feed(b"\x1b[2K");
        assert_eq!(line(&screen.rows()[0]), "      ");
    }

    #[test]
    fn wrapping_and_bounded_history() {
        let mut screen = Screen::new(2, 3, 1).unwrap();
        screen.feed(b"abcdefghijkl");
        assert_eq!(line(&screen.history()[0]), "def");
        assert_eq!(line(&screen.rows()[0]), "ghi");
        assert_eq!(line(&screen.rows()[1]), "jkl");
        assert_eq!(screen.cursor(), (1, 2));
    }

    #[test]
    fn split_sequences_and_clear_screen() {
        let mut screen = Screen::new(2, 4, 0).unwrap();
        screen.feed(b"hola\x1b[");
        screen.feed(b"2J\x1b[2;2H!");
        assert_eq!(line(&screen.rows()[0]), "    ");
        assert_eq!(line(&screen.rows()[1]), " !  ");
        assert_eq!(screen.cursor(), (1, 2));
        assert!(Screen::new(0, 1, 0).is_err());
    }

    #[test]
    fn private_modes_do_not_erase_or_move_cursor() {
        let mut screen = Screen::new(1, 4, 0).unwrap();
        screen.feed(b"ab\x1b[?25l");
        assert_eq!(line(&screen.rows()[0]), "ab  ");
        assert_eq!(screen.cursor(), (0, 2));
    }
}
