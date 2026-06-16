use serde::{Deserialize, Serialize};
use std::fs::File;
use std::io::{Read, Write};
use std::path::PathBuf;
use tauri::Manager;

#[derive(Serialize, Deserialize, Clone, Debug)]
pub struct RecentFile {
    name: String,
    path: String,
    module: String,
    timestamp: u64,
}

fn get_soffice_path() -> PathBuf {
    #[cfg(target_os = "macos")]
    {
        // 1. Try relative path inside the Bamboo Office launcher bundle
        if let Ok(exe_path) = std::env::current_exe() {
            if let Some(contents_dir) = exe_path.parent().and_then(|p| p.parent()) {
                let bundled_path = contents_dir
                    .join("Resources")
                    .join("BambooOffice.app")
                    .join("Contents")
                    .join("MacOS")
                    .join("soffice-core");
                if bundled_path.exists() {
                    return bundled_path;
                }
            }
        }

        // 2. Try global fallback in /Applications
        let path = PathBuf::from("/Applications/BambooOffice.app/Contents/MacOS/soffice-core");
        if path.exists() {
            return path;
        }
        // Fallback to standard LibreOffice on Mac
        let path_lo = PathBuf::from("/Applications/LibreOffice.app/Contents/MacOS/soffice-core");
        if path_lo.exists() {
            return path_lo;
        }
        path
    }
    #[cfg(target_os = "windows")]
    {
        let paths = [
            "C:\\Program Files\\BambooOffice\\program\\soffice-core.exe",
            "C:\\Program Files\\LibreOffice\\program\\soffice-core.exe",
        ];
        for p in &paths {
            let path = PathBuf::from(p);
            if path.exists() {
                return path;
            }
        }
        PathBuf::from("soffice-core.exe")
    }
    #[cfg(not(any(target_os = "macos", target_os = "windows")))]
    {
        PathBuf::from("soffice-core")
    }
}

fn get_recent_files_path(app: &tauri::AppHandle) -> PathBuf {
    let mut path = app.path().app_local_data_dir().unwrap_or_else(|_| std::env::temp_dir());
    let _ = std::fs::create_dir_all(&path);
    path.push("recent_files.json");
    path
}

fn load_recent_files(app: &tauri::AppHandle) -> Vec<RecentFile> {
    let path = get_recent_files_path(app);
    if !path.exists() {
        return Vec::new();
    }
    let mut file = match File::open(&path) {
        Ok(f) => f,
        Err(_) => return Vec::new(),
    };
    let mut contents = String::new();
    if file.read_to_string(&mut contents).is_err() {
        return Vec::new();
    }
    serde_json::from_str(&contents).unwrap_or_else(|_| Vec::new())
}

fn save_recent_file(app: &tauri::AppHandle, recent: RecentFile) {
    let mut list = load_recent_files(app);
    list.retain(|f| f.path != recent.path);
    list.insert(0, recent);
    list.truncate(20);
    
    let path = get_recent_files_path(app);
    if let Ok(mut file) = File::create(&path) {
        if let Ok(json) = serde_json::to_string(&list) {
            let _ = file.write_all(json.as_bytes());
        }
    }
}

#[tauri::command]
fn open_office_module(app: tauri::AppHandle, module: String, file_path: Option<String>) -> Result<String, String> {
    let soffice_path = get_soffice_path();

    // Check path exists only if it is not relative (i.e. if it starts with a separator)
    if soffice_path.is_absolute() && !soffice_path.exists() {
        return Err(format!("Bamboo Office executable not found at {:?}", soffice_path));
    }

    let flag = match module.as_str() {
        "writer"  => "--writer",
        "sheets"  => "--calc",
        "slides"  => "--impress",
        "draw"    => "--draw",
        "math"    => "--math",
        "base"    => "--base",
        _         => "--writer",
    };

    let mut cmd = std::process::Command::new(&soffice_path);
    // Disable the built-in Start Center so soffice quits when the last
    // document is closed, returning control to the Tauri launcher.
    cmd.env("SAL_NOSTARTMODULE", "1");
    cmd.arg(flag);
    cmd.arg("--norestore");

    if let Some(ref path) = file_path {
        cmd.arg(path);

        let file_name = std::path::Path::new(path)
            .file_name()
            .and_then(|n| n.to_str())
            .unwrap_or(path)
            .to_string();

        let timestamp = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap_or_default()
            .as_secs();

        save_recent_file(&app, RecentFile {
            name: file_name,
            path: path.clone(),
            module: module.clone(),
            timestamp,
        });
    }

    let mut child = cmd
        .spawn()
        .map_err(|e| format!("Failed to launch Office module: {}", e))?;

    // Hide the Tauri launcher window so the user only sees the Office app
    if let Some(window) = app.get_webview_window("main") {
        let _ = window.hide();
    }

    // soffice-core is single-instance on macOS: the spawned child may exit
    // immediately after forwarding the request to an already-running soffice
    // instance. We therefore poll via `pgrep` until NO soffice-core process
    // is alive before showing the Tauri launcher again.
    let app_handle = app.clone();
    std::thread::spawn(move || {
        // Give soffice a moment to fully start up before we start polling,
        // so we don't show the launcher immediately if soffice hasn't launched yet.
        std::thread::sleep(std::time::Duration::from_millis(1500));

        // Wait for direct child (handles non-single-instance case too)
        let _ = child.wait();

        // Poll every 500 ms until no soffice-core process is running.
        loop {
            let alive = std::process::Command::new("pgrep")
                .arg("-x")
                .arg("soffice-core")
                .output()
                .map(|o| o.status.success())
                .unwrap_or(false);

            if !alive {
                break;
            }
            std::thread::sleep(std::time::Duration::from_millis(500));
        }

        // All office windows are gone — show the Bamboo launcher again
        if let Some(window) = app_handle.get_webview_window("main") {
            let _ = window.show();
            let _ = window.set_focus();
            let _ = window.center();
        }
    });

    Ok("launched".to_string())
}

#[tauri::command]
fn select_and_open_file(app: tauri::AppHandle) -> Result<Option<String>, String> {
    let file = rfd::FileDialog::new()
        .add_filter("Tài liệu Bamboo Office", &["docx", "doc", "odt", "xlsx", "xls", "ods", "pptx", "ppt", "odp", "odg", "pdf", "xml"])
        .pick_file();
        
    if let Some(path_buf) = file {
        let path_str = path_buf.to_string_lossy().to_string();
        let ext = path_buf.extension()
            .and_then(|e| e.to_str())
            .unwrap_or("")
            .to_lowercase();
            
        let module = match ext.as_str() {
            "docx" | "doc" | "odt" | "txt" | "rtf" => "writer",
            "xlsx" | "xls" | "ods" | "csv" => "sheets",
            "pptx" | "ppt" | "odp" => "slides",
            "odg" | "svg" => "draw",
            "odf" => "math",
            "odb" => "base",
            _ => "writer",
        };
        
        open_office_module(app, module.to_string(), Some(path_str.clone()))?;
        Ok(Some(path_str))
    } else {
        Ok(None)
    }
}

#[tauri::command]
fn get_recent_documents(app: tauri::AppHandle) -> Vec<RecentFile> {
    load_recent_files(&app)
}

#[tauri::command]
fn remove_recent_document(app: tauri::AppHandle, path: String) {
    let mut list = load_recent_files(&app);
    list.retain(|f| f.path != path);
    let filepath = get_recent_files_path(&app);
    if let Ok(mut file) = File::create(&filepath) {
        if let Ok(json) = serde_json::to_string(&list) {
            let _ = file.write_all(json.as_bytes());
        }
    }
}

#[tauri::command]
fn clear_recent_documents(app: tauri::AppHandle) {
    let filepath = get_recent_files_path(&app);
    if filepath.exists() {
        let _ = std::fs::remove_file(filepath);
    }
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_single_instance::init(|app, _args, _cwd| {
            if let Some(window) = app.get_webview_window("main") {
                let _ = window.show();
                let _ = window.set_focus();
            }
        }))
        .plugin(tauri_plugin_opener::init())
        .invoke_handler(tauri::generate_handler![
            open_office_module,
            select_and_open_file,
            get_recent_documents,
            remove_recent_document,
            clear_recent_documents
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
