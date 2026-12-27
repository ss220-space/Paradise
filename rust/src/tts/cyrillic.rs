//! `latin_to_cyrillic` from our rust_g fork (`src/text.rs`): the same table and the same `translit` 0.5.0 crate,
//! with two table fixes: `ö`/`Ö` gave the other case, and `Ä`/`ä` had a second, dead pair of rows.

use std::sync::LazyLock;

use translit::{CharsMapping, Transliterator};

/// `Transliterator::new` sorts the table on every call; the sorted table never changes, so it is built once.
static FROM_LATIN: LazyLock<Transliterator> =
    LazyLock::new(|| Transliterator::new(table_from_latin()));

pub fn latin_to_cyr(text: &str) -> String {
    FROM_LATIN.convert(text, true)
}

fn table_from_latin() -> CharsMapping {
    [
        ("А", "A"),
        ("Б", "B"),
        ("В", "V"),
        ("В", "W"),
        ("Г", "G"),
        ("Д", "D"),
        ("Дж", "J"),
        ("Э", "E"),
        ("Ё", "Yo"),
        ("Ж", "Zh"),
        ("З", "Z"),
        ("З", "Th"),
        ("Зэ", "The"),
        ("И", "I"),
        ("Й", "I"),
        ("К", "C"),
        ("К", "K"),
        ("К", "Q"),
        ("К", "Ck"),
        ("Кс", "X"),
        ("Л", "L"),
        ("М", "M"),
        ("Н", "N"),
        ("О", "O"),
        ("Оу", "Ow"),
        ("П", "P"),
        ("Р", "R"),
        ("С", "S"),
        ("Т", "T"),
        ("У", "U"),
        ("Ф", "F"),
        ("Х", "Kh"),
        ("Х", "H"),
        ("Ц", "Ts"),
        ("Ч", "Ch"),
        ("Ш", "Sh"),
        ("Щ", "Shch"),
        ("Ъ", "Ie"),
        ("Ы", "Y"),
        ("Ь", "'"),
        ("Е", "E"),
        ("Ю", "Iu"),
        ("Я", "Ia"),
        ("а", "a"),
        ("б", "b"),
        ("в", "v"),
        ("в", "w"),
        ("г", "g"),
        ("д", "d"),
        ("дж", "j"),
        ("е", "e"),
        ("ё", "yo"),
        ("ж", "zh"),
        ("з", "z"),
        ("з", "th"),
        ("зэ", "the"),
        ("и", "i"),
        ("й", "i"),
        ("к", "c"),
        ("к", "k"),
        ("к", "q"),
        ("к", "ck"),
        ("кс", "x"),
        ("л", "l"),
        ("м", "m"),
        ("н", "n"),
        ("о", "o"),
        ("оу", "ow"),
        ("п", "p"),
        ("р", "r"),
        ("с", "s"),
        ("т", "t"),
        ("у", "u"),
        ("ф", "f"),
        ("х", "kh"),
        ("х", "h"),
        ("ц", "ts"),
        ("ч", "ch"),
        ("ш", "sh"),
        ("щ", "shch"),
        ("ъ", "ie"),
        ("ы", "y"),
        ("ь", "'"),
        ("э", "e"),
        ("ю", "iu"),
        ("я", "ia"),
        ("е", "ѣ"),
        ("Е", "Ѣ"),
        ("И", "І"),
        ("и", "і"),
        ("а", "ä"),
        ("А", "Ä"),
        ("йо", "ö"),
        ("Йо", "Ö"),
        ("Оэ", "Ø"),
        ("оэ", "ø"),
        ("А", "Æ"),
        ("а", "æ"),
        ("О", "Å"),
        ("о", "å"),
        ("Оо", "Ꝏ"),
        ("оо", "ꝏ"),
        ("Ау", "Ꜽ"),
        ("ау", "ꜽ"),
        ("Ое", "Œ"),
        ("ое", "œ"),
        ("№", "#"),
    ]
    .to_vec()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Expected values come from running the fork's `src/text.rs` (rust_g fork, `translit` 0.5.0) on each input,
    /// except `ö`/`Ö`, whose case the fork swapped.
    #[test]
    fn output_matches_rust_g_fork() {
        let pinned = [
            (
                "ѣ Ѣ І і ä Ä ö Ö Ø ø Æ æ Å å Ꝏ ꝏ Ꜽ ꜽ Œ œ №",
                "е Е И и а А йо Йо Оэ оэ А а О о Оо оо Ау ау Ое ое №",
            ),
            (
                "The quick brown fox jumps over the lazy dog!",
                "Зэ куик броун фокс джумпс овер зэ лазы дог!",
            ),
            (
                "THE QUICK BROWN FOX JUMPS OVER THE LAZY DOG!",
                "ТХЭ КУИКК БРОВН ФОКс ДжУМПС ОВЭР ТХЭ ЛАЗЫ ДОГ!",
            ),
            (
                "Privet mir! Hello world! Zhypyr perotin kuroden.",
                "Привет мир! Хелло ворлд! Жыпыр перотин куроден.",
            ),
            ("Привет мир! Hello world!", "Привет мир! Хелло ворлд!"),
            (
                "Shchuka Ckx #1 Owl ow Jack Kh Ts Ch Iu Ia Yo ' - 3.14 Theo the",
                "Щука Ккс №1 Оул оу Джак Х Ц Ч Ю Я Ё Ь - 3.14 Зэо зэ",
            ),
            ("", ""),
        ];
        for (input, expected) in pinned {
            assert_eq!(latin_to_cyr(input), expected, "input {input:?}");
        }
    }
}
