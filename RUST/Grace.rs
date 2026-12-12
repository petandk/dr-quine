macro_rules! FILENAME {
    () => {"Grace_kid.rs"};
}

macro_rules! CODE {
    () => {
        "macro_rules! FILENAME {{\n    () => {{\"Grace_kid.rs\"}};\n}}\n\nmacro_rules! CODE {{\n    () => {{\n        {:?}\n    }};\n}}\n\nmacro_rules! CLONE {{\n    () => {{\n        fn main() {{\n            if std::fs::write(FILENAME!(), format!(CODE!(), CODE!())).is_err(){{\n                std::process::exit(1);\n            }}\n        }}\n    }};\n}}\n// now we run the magic\nCLONE!();\n"
    };
}

macro_rules! CLONE {
    () => {
        fn main() {
            if std::fs::write(FILENAME!(), format!(CODE!(), CODE!())).is_err(){
                std::process::exit(1);
            }
        }
    };
}
// now we run the magic
CLONE!();
