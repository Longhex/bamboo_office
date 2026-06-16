import React from "react";
import iconWriter from "../assets/icon_writer.svg";
import iconSheets from "../assets/icon_sheets.svg";
import iconSlides from "../assets/icon_slides.svg";
import iconOpenFile from "../assets/open_file.svg";

interface DashboardProps {
  onLaunchModule: (moduleName: string, path?: string) => void;
  onOpenFile: () => void;
}

export const Dashboard: React.FC<DashboardProps> = ({
  onLaunchModule,
  onOpenFile,
}) => {
  const apps = [
    { id: "writer", name: "Bamboo Writer", desc: "Tài liệu", icon: iconWriter, isImg: true, color: "#1a73e8" },
    { id: "sheets", name: "Bamboo Sheets", desc: "Bảng tính", icon: iconSheets, isImg: true, color: "#1e8e3e" },
    { id: "slides", name: "Bamboo Slides", desc: "Trình chiếu", icon: iconSlides, isImg: true, color: "#f9ab00" },
  ];

  const templates = [
    { id: "report", name: "Báo cáo dự án", type: "writer", color: "#1a73e8" },
    { id: "budget", name: "Ngân sách cá nhân", type: "sheets", color: "#1e8e3e" },
    { id: "presentation", name: "Bài thuyết trình kinh doanh", type: "slides", color: "#f9ab00" },
    { id: "marketing", name: "Kế hoạch marketing", type: "writer", color: "#1a73e8" },
  ];

  return (
    <div className="dashboard-layout full-width-layout">
      {/* Main Content Area */}
      <div className="dashboard-main-col">
        <header className="dashboard-header justify-end">
          <div className="header-actions">
            <div className="user-avatar" title="Tài khoản cá nhân">N</div>
          </div>
        </header>

        {/* Welcome Banner */}
        <section className="welcome-banner">
          <div className="welcome-text">
            <span className="welcome-greeting">Chào mừng bạn đến với</span>
            <h1 className="welcome-brand">Bamboo Office</h1>
            <p className="welcome-description">Không gian làm việc thông minh cho mọi ý tưởng và dự án.</p>
            <div className="welcome-buttons">
              <button className="banner-new-btn" onClick={() => onLaunchModule("writer")}>
                + Tạo mới
              </button>
              <button className="banner-open-btn" onClick={onOpenFile}>
                <img src={iconOpenFile} alt="Mở tệp" className="banner-btn-icon" />
                Mở tệp
              </button>
            </div>
          </div>
        </section>

        {/* Tạo mới App shortcuts */}
        <section className="dashboard-section">
          <div className="section-header">
            <h2 className="section-title">Tạo mới</h2>
            <button className="section-link-btn">Xem tất cả</button>
          </div>
          <div className="create-new-grid">
            {apps.map((app) => (
              <div
                key={app.id}
                className="create-app-card"
                onClick={() => onLaunchModule(app.id)}
              >
                <div className="create-app-icon-wrapper" style={{ backgroundColor: `${app.color}15` }}>
                  <img src={app.icon} alt={app.name} className="create-app-img-icon" />
                </div>
                <div className="create-app-info">
                  <span className="create-app-name">{app.name}</span>
                  <span className="create-app-desc">{app.desc}</span>
                </div>
              </div>
            ))}
          </div>
        </section>

        {/* Mẫu có sẵn list */}
        <section className="dashboard-section">
          <div className="section-header">
            <h2 className="section-title">Mẫu có sẵn</h2>
            <button className="section-link-btn">Xem tất cả</button>
          </div>
          <div className="templates-row-grid">
            {templates.map((tpl) => (
              <div
                key={tpl.id}
                className="dashboard-template-card"
                onClick={() => onLaunchModule(tpl.type)}
              >
                <div className="template-thumbnail-wrapper">
                  <div className="template-mockup-doc">
                    <div className="template-mockup-header" style={{ backgroundColor: `${tpl.color}20` }}>
                      <span className="template-mockup-icon" style={{ color: tpl.color }}>
                        {tpl.type === "writer" && (
                          <img src={iconWriter} alt="Writer" className="template-mockup-img-icon" />
                        )}
                        {tpl.type === "sheets" && (
                          <img src={iconSheets} alt="Sheets" className="template-mockup-img-icon" />
                        )}
                        {tpl.type === "slides" && (
                          <img src={iconSlides} alt="Slides" className="template-mockup-img-icon" />
                        )}
                      </span>
                    </div>
                    <div className="template-mockup-body">
                      <div className="mock-line long"></div>
                      <div className="mock-line medium"></div>
                      <div className="mock-line short"></div>
                    </div>
                  </div>
                </div>
                <div className="template-card-footer">
                  <span className="template-title">{tpl.name}</span>
                </div>
              </div>
            ))}
          </div>
        </section>
      </div>
    </div>
  );
};
