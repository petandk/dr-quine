macro_rules! CODE {
    () => {
        "macro_rules! CODE {{\n    () => {{\n        {:?}\n    }};\n}}\n\nfn main(){{\n    let mut i = {1};\n    if file!().contains(\"Sully_\"){{\n        i -= 1;\n    }}\n    if i < 0{{\n        return;\n    }}\n    let filename = format!(\"Sully_{{}}.rs\", i);\n    if std::fs::write(&filename, format!(CODE!(), CODE!(), i)).is_err(){{\n        std::process::exit(1);\n    }}\n    let command = format!(\"rustc -D warnings {{}} -o Sully_{{1}} && ./Sully_{{1}}\", filename, i);\n    let status = std::process::Command::new(\"sh\")\n        .arg(\"-c\")\n        .arg(&command)\n        .status()\n        .unwrap();\n    if !status.success(){{\n        std::process::exit(1);\n    }}\n}}\n"
    };
}

fn main(){
    let mut i = 5;
    if file!().contains("Sully_"){
        i -= 1;
    }
    if i < 0{
        return;
    }
    let filename = format!("Sully_{}.rs", i);
    if std::fs::write(&filename, format!(CODE!(), CODE!(), i)).is_err(){
        std::process::exit(1);
    }
    let command = format!("rustc -D warnings {} -o Sully_{1} && ./Sully_{1}", filename, i);
    let status = std::process::Command::new("sh")
        .arg("-c")
        .arg(&command)
        .status()
        .unwrap();
    if !status.success(){
        std::process::exit(1);
    }
}
