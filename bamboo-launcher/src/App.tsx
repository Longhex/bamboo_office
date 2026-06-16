import { useState, useEffect } from "react";
import { invoke } from "@tauri-apps/api/core";
import { Sidebar } from "./components/Sidebar";
import { Dashboard } from "./components/Dashboard";
import { Templates } from "./components/Templates";
import { AIAssistant } from "./components/AIAssistant";
import { RecentDocs } from "./components/RecentDocs";
import "./App.css";

interface RecentFile {
  name: string;
  path: string;
  module: string;
  timestamp: number;
}

function App() {
  const [activeTab, setActiveTab] = useState("home");
  const [recentFiles, setRecentFiles] = useState<RecentFile[]>([]);
  const [searchQuery, setSearchQuery] = useState("");

  const loadRecentFiles = async () => {
    try {
      const files = await invoke<RecentFile[]>("get_recent_documents");
      setRecentFiles(files);
    } catch (err) {
      console.error("Failed to load recent files:", err);
    }
  };

  const handleRemoveRecentFile = async (path: string) => {
    try {
      await invoke("remove_recent_document", { path });
      loadRecentFiles();
    } catch (err) {
      console.error("Failed to remove recent file:", err);
    }
  };

  const handleClearRecentFiles = async () => {
    try {
      await invoke("clear_recent_documents");
      loadRecentFiles();
    } catch (err) {
      console.error("Failed to clear recent files:", err);
    }
  };

  const handleLaunchModule = async (moduleName: string, path?: string) => {
    try {
      await invoke("open_office_module", { module: moduleName, filePath: path || null });
      // Wait a bit and refresh recent files
      setTimeout(loadRecentFiles, 800);
    } catch (err) {
      console.error("Failed to launch module:", err);
      alert("Không thể mở ứng dụng: " + err);
    }
  };

  const handleOpenFile = async () => {
    try {
      const path = await invoke<string | null>("select_and_open_file");
      if (path) {
        loadRecentFiles();
      }
    } catch (err) {
      console.error("Failed to open file:", err);
      alert("Lỗi khi mở file: " + err);
    }
  };


  useEffect(() => {
    loadRecentFiles();
  }, [activeTab]);

  return (
    <div className="app-container">
      <Sidebar
        activeTab={activeTab}
        setActiveTab={setActiveTab}
        onOpenFile={handleOpenFile}
        onNewFile={() => handleLaunchModule("writer")}
        onLaunchModule={handleLaunchModule}
      />
      <main className="content-area">
        {activeTab === "home" && (
          <Dashboard
            onLaunchModule={handleLaunchModule}
            onOpenFile={handleOpenFile}
          />
        )}
        {activeTab === "recent" && (
          <RecentDocs
            recentFiles={recentFiles}
            onLaunchModule={handleLaunchModule}
            onOpenFile={handleOpenFile}
            searchQuery={searchQuery}
            setSearchQuery={setSearchQuery}
            onRemoveRecentFile={handleRemoveRecentFile}
            onClearRecentFiles={handleClearRecentFiles}
          />
        )}
        {activeTab === "templates" && (
          <Templates onLaunchModule={handleLaunchModule} />
        )}
        {activeTab === "ai" && (
          <AIAssistant onLaunchModule={handleLaunchModule} />
        )}
      </main>
    </div>
  );
}

export default App;
