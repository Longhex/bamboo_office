import React from "react";
import logoSc from "../assets/logo-sc.svg";
import iconHome from "../assets/home.svg";
import iconWriter from "../assets/icon_writer.svg";
import iconSheets from "../assets/icon_sheets.svg";
import iconSlides from "../assets/icon_slides.svg";
import iconTime from "../assets/time.svg";
import iconOpenFile from "../assets/open_file.svg";
import iconTemplate from "../assets/template.svg";

interface SidebarProps {
  activeTab: string;
  setActiveTab: (tab: string) => void;
  onOpenFile: () => void;
  onNewFile: () => void;
  onLaunchModule: (moduleName: string) => void;
}

export const Sidebar: React.FC<SidebarProps> = ({
  activeTab,
  setActiveTab,
  onOpenFile,
  onNewFile,
  onLaunchModule,
}) => {
  const apps = [
    { id: "writer", name: "Bamboo Writer", icon: iconWriter, color: "#1a73e8" },
    { id: "sheets", name: "Bamboo Sheets", icon: iconSheets, color: "#1e8e3e" },
    { id: "slides", name: "Bamboo Slides", icon: iconSlides, color: "#f9ab00" },
  ];


  return (
    <aside className="sidebar">
      <div className="sidebar-brand" onClick={() => setActiveTab("home")}>
        <img src={logoSc} alt="Bamboo Office" className="logo-img-brand" />
      </div>

      <button className="new-file-main-btn" onClick={onNewFile}>
        <span className="btn-icon">+</span>
        <span className="btn-text">Tạo mới</span>
        <span className="btn-arrow">➔</span>
      </button>

      <nav className="sidebar-nav">
        <button
          className={`nav-item ${activeTab === "home" ? "active" : ""}`}
          onClick={() => setActiveTab("home")}
        >
          <span className="nav-icon">
            <img src={iconHome} alt="Trang chủ" className="nav-icon-img" />
          </span>
          <span className="nav-label">Trang chủ</span>
        </button>

        <button
          className={`nav-item ${activeTab === "recent" ? "active" : ""}`}
          onClick={() => setActiveTab("recent")}
        >
          <span className="nav-icon">
            <img src={iconTime} alt="Tài liệu gần đây" className="nav-icon-img" />
          </span>
          <span className="nav-label">Tài liệu gần đây</span>
        </button>

        <button className="nav-item" onClick={onOpenFile}>
          <span className="nav-icon">
            <img src={iconOpenFile} alt="Mở tệp" className="nav-icon-img" />
          </span>
          <span className="nav-label">Mở tệp</span>
        </button>


        <button
          className={`nav-item ${activeTab === "templates" ? "active" : ""}`}
          onClick={() => setActiveTab("templates")}
        >
          <span className="nav-icon">
            <img src={iconTemplate} alt="Mẫu có sẵn" className="nav-icon-img" />
          </span>
          <span className="nav-label">Mẫu có sẵn</span>
        </button>
      </nav>

      <div className="sidebar-apps-section">
        <span className="sidebar-section-header">ỨNG DỤNG</span>
        <div className="sidebar-apps-list">
          {apps.map((app) => (
            <button
              key={app.id}
              className="sidebar-app-item"
              onClick={() => onLaunchModule(app.id)}
            >
              <img src={app.icon} alt={app.name} className="sidebar-app-img-icon" />
              <span className="app-label">{app.name}</span>
            </button>
          ))}
        </div>
      </div>
    </aside>
  );
};
