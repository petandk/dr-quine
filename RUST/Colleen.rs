// outside comment
fn print_all(str: &str){
    print!("{}{:?}{}", &str[..149], str, &str[149..]);
}

fn main(){
    // inside comment
    let str = "// outside comment\nfn print_all(str: &str){\n    print!(\"{}{:?}{}\", &str[..149], str, &str[149..]);\n}\n\nfn main(){\n    // inside comment\n    let str = ;\n    print_all(str);\n}\n";
    print_all(str);
}
