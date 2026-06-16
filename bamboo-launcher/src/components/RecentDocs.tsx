import React from "react";
import iconWriter from "../assets/icon_writer.svg";
import iconSheets from "../assets/icon_sheets.svg";
import iconSlides from "../assets/icon_slides.svg";
import iconTime from "../assets/time.svg";

interface RecentFile {
  name: string;
  path: string;
  module: string;
  timestamp: number;
  starred?: boolean;
}

interface RecentDocsProps {
  recentFiles: RecentFile[];
  onLaunchModule: (moduleName: string, path?: string) => void;
  onOpenFile: () => void;
  searchQuery: string;
  setSearchQuery: (query: string) => void;
  onRemoveRecentFile: (path: string) => void;
  onClearRecentFiles: () => void;
}

export const RecentDocs: React.FC<RecentDocsProps> = ({
  recentFiles,
  onLaunchModule,
  onOpenFile,
  searchQuery,
  setSearchQuery,
  onRemoveRecentFile,
  onClearRecentFiles,
}) => {
  const filteredFiles = recentFiles.filter(
    (file) =>
      file.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      file.path.toLowerCase().includes(searchQuery.toLowerCase())
  );

  const getRelativeTimeString = (ts: number) => {
    const diff = Math.floor(Date.now() / 1000) - ts;
    if (diff < 60) return "Vừa mới xong";
    if (diff < 3600) return `Đã chỉnh sửa ${Math.floor(diff / 60)} phút trước`;
    if (diff < 86400) return `Đã chỉnh sửa ${Math.floor(diff / 3600)} giờ trước`;
    if (diff < 172800) return "Đã chỉnh sửa hôm qua";
    return `Đã chỉnh sửa ${Math.floor(diff / 86400)} ngày trước`;
  };

  return (
    <div className="recent-docs-page">
      <header className="page-header">
        <div className="search-container">
          <span className="search-icon">🔍</span>
          <input
            type="text"
            placeholder="Tìm kiếm tài liệu gần đây..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="search-input"
          />
        </div>
        <div className="header-actions">
          <div className="user-avatar" title="Tài khoản cá nhân">N</div>
        </div>
      </header>

      <section className="recent-docs-full-panel">
        <div className="recent-panel-header">
          <h2 className="recent-panel-title">
            <img src={iconTime} alt="" className="recent-title-icon" />
            Tài liệu gần đây
          </h2>
          <div className="recent-panel-actions">
            {filteredFiles.length > 0 && (
              <button className="section-clear-btn" onClick={onClearRecentFiles}>
                Xóa tất cả
              </button>
            )}
            <button className="section-link-btn" onClick={onOpenFile}>Mở tệp khác</button>
          </div>
        </div>

        <div className="recent-list-container full-page-list">
          {filteredFiles.length > 0 ? (
            filteredFiles.map((file) => (
              <div
                key={file.path}
                className="recent-item-row"
                onClick={() => onLaunchModule(file.module, file.path)}
              >
                <div className="recent-item-icon-wrapper" style={{ 
                  backgroundColor: 
                    file.module === "writer" ? "#1a73e815" :
                    file.module === "sheets" ? "#1e8e3e15" :
                    file.module === "slides" ? "#f9ab0015" :
                    file.module === "base" ? "#a142f415" : "#1a73e815"
                }}>
                  <span className="recent-item-icon">
                    {file.module === "writer" && (
                      <img src={iconWriter} alt="Writer" className="recent-item-img-icon" />
                    )}
                    {file.module === "sheets" && (
                      <img src={iconSheets} alt="Sheets" className="recent-item-img-icon" />
                    )}
                    {file.module === "slides" && (
                      <img src={iconSlides} alt="Slides" className="recent-item-img-icon" />
                    )}
                    {file.module === "base" && "🗄️"}
                  </span>
                </div>
                <div className="recent-item-details">
                  <span className="recent-item-name">{file.name}</span>
                  <span className="recent-item-path" title={file.path}>{file.path}</span>
                </div>
                <div className="recent-item-meta">
                  <span className="recent-item-time">{getRelativeTimeString(file.timestamp)}</span>
                  {file.starred && (
                    <span className="starred-icon" title="Đã đánh dấu sao">⭐</span>
                  )}
                </div>
                <button
                  className="recent-item-delete-btn"
                  title="Xóa khỏi danh sách"
                  onClick={(e) => {
                    e.stopPropagation();
                    onRemoveRecentFile(file.path);
                  }}
                >
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    className="delete-icon-svg"
                  >
                    <polyline points="3 6 5 6 21 6"></polyline>
                    <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                    <line x1="10" y1="11" x2="10" y2="17"></line>
                    <line x1="14" y1="11" x2="14" y2="17"></line>
                  </svg>
                </button>
              </div>
            ))
          ) : (
            <div className="recent-empty-state">
              <span className="recent-empty-icon">📂</span>
              <span className="recent-empty-text">Không có tài liệu gần đây</span>
            </div>
          )}
        </div>
      </section>
    </div>
  );
};
