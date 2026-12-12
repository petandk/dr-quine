macro_rules! FILENAME {
    () => {"Grace_kid.rs"};
}

macro_rules! CODE {
    () => {
        "macro_rules! FILENAME {{\n    () => {{\"Grace_kid.rs\"}};\n}}\n\nmacro_rules! CODE {{\n    () => {{\n        {:?}\n    }};\n}}\n\nmacro_rules! CLONE {{\n    () => {{\n        fn main() {{\n            std::fs::write(FILENAME!(), format!(CODE!(), CODE!())).unwrap();\n        }}\n    }};\n}}\n// now we run the magic\nCLONE!();\n"
    };
}

macro_rules! CLONE {
    () => {
        fn main() {
            std::fs::write(FILENAME!(), format!(CODE!(), CODE!())).unwrap();
        }
    };
}
// now we run the magic
CLONE!();
