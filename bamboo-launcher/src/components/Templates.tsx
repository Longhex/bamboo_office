import React, { useState } from "react";
import iconWriter from "../assets/icon_writer.svg";
import iconSheets from "../assets/icon_sheets.svg";
import iconSlides from "../assets/icon_slides.svg";

interface TemplatesProps {
  onLaunchModule: (moduleName: string) => void;
}

export const Templates: React.FC<TemplatesProps> = ({ onLaunchModule }) => {
  const [filter, setFilter] = useState("all");

  const templates = [
    { id: "w_cv", name: "Sơ yếu lý lịch (CV)", type: "writer", icon: "📄", desc: "Mẫu hồ sơ xin việc chuyên nghiệp và thanh lịch." },
    { id: "w_letter", name: "Thư ngỏ công việc", type: "writer", icon: "✉️", desc: "Mẫu thư gửi đối tác hoặc khách hàng trang trọng." },
    { id: "w_report", name: "Báo cáo thường niên", type: "writer", icon: "📊", desc: "Khung báo cáo doanh nghiệp đầy đủ đề mục." },
    
    { id: "s_budget", name: "Quản lý tài chính", type: "sheets", icon: "💵", desc: "Bảng tính theo dõi chi tiêu cá nhân và gia đình." },
    { id: "s_invoice", name: "Hoá đơn bán hàng", type: "sheets", icon: "🧾", desc: "Mẫu hóa đơn tự động tính thuế và chiết khấu." },
    { id: "s_schedule", name: "Kế hoạch tuần", type: "sheets", icon: "📅", desc: "Thời khóa biểu chi tiết, sắp xếp công việc khoa học." },

    { id: "p_pitch", name: "Pitch Deck Gọi Vốn", type: "slides", icon: "🚀", desc: "Mẫu thuyết trình giới thiệu dự án với nhà đầu tư." },
    { id: "p_lecture", name: "Bài giảng điện tử", type: "slides", icon: "🎓", desc: "Thiết kế giáo án sinh động dành cho giảng dạy." },
    { id: "p_profile", name: "Hồ sơ công ty", type: "slides", icon: "🏢", desc: "Giới thiệu năng lực và dịch vụ của doanh nghiệp." },
  ];

  const filteredTemplates = filter === "all" ? templates : templates.filter(t => t.type === filter);

  return (
    <div className="templates-page">
      <header className="page-header">
        <h1>Mẫu tài liệu có sẵn</h1>
        <p>Bắt đầu công việc nhanh hơn với các mẫu tài liệu được thiết kế chuyên nghiệp.</p>
        
        <div className="filter-bar">
          <button className={`filter-tab ${filter === "all" ? "active" : ""}`} onClick={() => setFilter("all")}>Tất cả</button>
          <button className={`filter-tab ${filter === "writer" ? "active" : ""}`} onClick={() => setFilter("writer")}>📝 Bamboo Writer</button>
          <button className={`filter-tab ${filter === "sheets" ? "active" : ""}`} onClick={() => setFilter("sheets")}>📊 Bamboo Sheets</button>
          <button className={`filter-tab ${filter === "slides" ? "active" : ""}`} onClick={() => setFilter("slides")}>🎨 Bamboo Slides</button>
        </div>
      </header>

      <div className="templates-grid">
        {filteredTemplates.map((tpl) => (
          <div key={tpl.id} className="template-card" onClick={() => onLaunchModule(tpl.type)}>
            <div className="template-card-preview">
              {tpl.type === "writer" && (
                <img src={iconWriter} alt="Writer" className="template-card-img-icon" />
              )}
              {tpl.type === "sheets" && (
                <img src={iconSheets} alt="Sheets" className="template-card-img-icon" />
              )}
              {tpl.type === "slides" && (
                <img src={iconSlides} alt="Slides" className="template-card-img-icon" />
              )}
              <span className={`template-badge ${tpl.type}`}>{tpl.type.toUpperCase()}</span>
            </div>
            <div className="template-card-info">
              <h3>{tpl.name}</h3>
              <p>{tpl.desc}</p>
              <button className="template-use-btn">Sử dụng mẫu này</button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};
