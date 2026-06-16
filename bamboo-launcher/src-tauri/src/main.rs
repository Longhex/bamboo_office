// Prevents additional console window on Windows in release, DO NOT REMOVE!!
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::path::PathBuf;

fn get_soffice_core_path() -> PathBuf {
    #[cfg(target_os = "macos")]
    {
        if let Ok(mut exe_path) = std::env::current_exe() {
            exe_path.pop(); // Remove the executable name (soffice)
            exe_path.push("soffice-core");
            if exe_path.exists() {
                return exe_path;
            }
        }
        PathBuf::from("/Applications/BambooOffice.app/Contents/MacOS/soffice-core")
    }
    #[cfg(target_os = "windows")]
    {
        if let Ok(mut exe_path) = std::env::current_exe() {
            exe_path.pop();
            exe_path.push("soffice-core.exe");
            if exe_path.exists() {
                return exe_path;
            }
        }
        PathBuf::from("C:\\Program Files\\BambooOffice\\program\\soffice-core.exe")
    }
    #[cfg(not(any(target_os = "macos", target_os = "windows")))]
    {
        PathBuf::from("soffice-core")
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    
    // Check if we have file arguments or standard office arguments
    let has_file_or_module_args = args.iter().skip(1).any(|arg| {
        // Ignore -psn argument passed by macOS Finder
        if arg.starts_with("-psn") {
            return false;
        }
        true
    });

    if has_file_or_module_args {
        // Forward arguments to soffice-core and exit
        let soffice_core_path = get_soffice_core_path();
        let mut cmd = std::process::Command::new(soffice_core_path);
        
        // Pass all arguments except the first one (which is the current binary name)
        for arg in args.iter().skip(1) {
            // Forward everything except -psn
            if !arg.starts_with("-psn") {
                cmd.arg(arg);
            }
        }
        
        match cmd.spawn() {
            Ok(_) => std::process::exit(0),
            Err(e) => {
                eprintln!("Failed to spawn soffice-core: {}", e);
                std::process::exit(1);
            }
        }
    } else {
        // Otherwise run the Tauri launcher app!
        bamboo_launcher_lib::run();
    }
}
