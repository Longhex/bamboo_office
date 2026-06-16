import React, { useState, useEffect, useRef } from "react";

interface Message {
  sender: "user" | "ai";
  text: string;
  action?: {
    label: string;
    module: string;
  };
}

interface AIAssistantProps {
  onLaunchModule: (moduleName: string) => void;
}

export const AIAssistant: React.FC<AIAssistantProps> = ({ onLaunchModule }) => {
  const [messages, setMessages] = useState<Message[]>([
    {
      sender: "ai",
      text: "Xin chào! Tôi là trợ lý ảo Bamboo AI. Tôi có thể hỗ trợ bạn soạn thảo văn bản, thiết lập bảng tính, phân tích dữ liệu, hoặc lên kế hoạch bài thuyết trình. Bạn cần tôi trợ giúp điều gì hôm nay?",
    },
  ]);
  const [input, setInput] = useState("");
  const [isTyping, setIsTyping] = useState(false);
  const chatEndRef = useRef<HTMLDivElement>(null);

  const suggestions = [
    { text: "Soạn thảo văn bản họp đồng thử việc", module: "writer" },
    { text: "Lập bảng cân đối thu chi cá nhân", module: "sheets" },
    { text: "Thiết kế outline slide giới thiệu dự án", module: "slides" },
  ];

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, isTyping]);

  const handleSend = (text: string) => {
    if (!text.trim()) return;

    const newMessages = [...messages, { sender: "user", text } as Message];
    setMessages(newMessages);
    setInput("");
    setIsTyping(true);

    // Simulate AI response
    setTimeout(() => {
      setIsTyping(false);
      let responseText = "";
      let action = undefined;

      const lowerText = text.toLowerCase();
      if (lowerText.includes("hợp đồng") || lowerText.includes("văn bản") || lowerText.includes("thư") || lowerText.includes("writer")) {
        responseText = "Tôi đã phác thảo khung mẫu nội dung cho tài liệu văn bản này. Bạn có muốn tạo ngay tài liệu trong Bamboo Writer để chỉnh sửa không?";
        action = { label: "📝 Tạo tài liệu trong Bamboo Writer", module: "writer" };
      } else if (lowerText.includes("bảng tính") || lowerText.includes("thu chi") || lowerText.includes("chi tiêu") || lowerText.includes("sheets") || lowerText.includes("ngân sách")) {
        responseText = "Tôi đã chuẩn bị cấu trúc bảng tính với đầy đủ công thức tính toán tự động phù hợp với yêu cầu của bạn. Bấm nút dưới đây để khởi tạo trang tính mới trong Bamboo Sheets!";
        action = { label: "📊 Tạo bảng tính trong Bamboo Sheets", module: "sheets" };
      } else if (lowerText.includes("slide") || lowerText.includes("thuyết trình") || lowerText.includes("slides") || lowerText.includes("giới thiệu")) {
        responseText = "Tôi đã thiết lập bộ khung outline bài thuyết trình gồm các slide tiêu chuẩn (Mở đầu, Vấn đề, Giải pháp, Kết luận). Bấm vào đây để bắt đầu thiết kế slide trong Bamboo Slides nhé!";
        action = { label: "🎨 Tạo trình chiếu trong Bamboo Slides", module: "slides" };
      } else {
        responseText = "Yêu cầu của bạn rất thú vị! Tôi có thể giúp bạn tạo tài liệu mẫu để thực hiện công việc này nhanh nhất. Hãy chọn một mô-đun ứng dụng phù hợp để bắt đầu:";
        action = { label: "📝 Tạo văn bản mới", module: "writer" };
      }

      setMessages([...newMessages, { sender: "ai", text: responseText, action }]);
    }, 1200);
  };

  return (
    <div className="ai-assistant-page">
      <header className="page-header">
        <h1>Trợ lý AI Bamboo AI</h1>
        <p>Hỏi đáp thông minh, tạo nhanh tài liệu mẫu chỉ với vài câu lệnh tự nhiên.</p>
      </header>

      <div className="chat-container">
        <div className="messages-list">
          {messages.map((msg, index) => (
            <div key={index} className={`message-bubble-wrapper ${msg.sender}`}>
              <div className="message-avatar">
                {msg.sender === "ai" ? "🤖" : "👤"}
              </div>
              <div className="message-bubble">
                <div className="message-text">{msg.text}</div>
                {msg.action && (
                  <button
                    className="message-action-btn"
                    onClick={() => onLaunchModule(msg.action!.module)}
                  >
                    {msg.action.label}
                  </button>
                )}
              </div>
            </div>
          ))}
          {isTyping && (
            <div className="message-bubble-wrapper ai">
              <div className="message-avatar">🤖</div>
              <div className="message-bubble typing-bubble">
                <span className="dot"></span>
                <span className="dot"></span>
                <span className="dot"></span>
              </div>
            </div>
          )}
          <div ref={chatEndRef} />
        </div>

        {messages.length === 1 && !isTyping && (
          <div className="suggestions-container">
            <p className="suggestions-title">Gợi ý dành cho bạn:</p>
            <div className="suggestions-list">
              {suggestions.map((sug, i) => (
                <button
                  key={i}
                  className="suggestion-item"
                  onClick={() => handleSend(sug.text)}
                >
                  {sug.text}
                </button>
              ))}
            </div>
          </div>
        )}

        <form
          className="chat-input-form"
          onSubmit={(e) => {
            e.preventDefault();
            handleSend(input);
          }}
        >
          <input
            type="text"
            placeholder="Nhập câu hỏi hoặc yêu cầu tạo tài liệu (ví dụ: 'Lập bảng chi tiêu hàng tháng')..."
            value={input}
            onChange={(e) => setInput(e.target.value)}
            className="chat-input"
          />
          <button type="submit" className="chat-send-btn">
            Gửi ➔
          </button>
        </form>
      </div>
    </div>
  );
};
