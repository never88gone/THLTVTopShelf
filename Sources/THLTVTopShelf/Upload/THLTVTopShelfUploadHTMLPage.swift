import Foundation

/// Generates the responsive mobile-friendly HTML page served by THLTVTopShelfUploadServer.
enum THLTVTopShelfUploadHTMLPage {
    static func render(appName: String, supportsLocalFiles: Bool) -> String {
        let noticeText = supportsLocalFiles
            ? "已启用共享容器：支持图片与 MP4/MOV 视频直接写入 Apple TV 并在桌面全屏播放。"
            : "当前未配置 App Group：上传图片可直接全屏展示；本地上传视频受 tvOS 沙盒限制仅展示封面图，桌面播放视频请使用下方第 3 项推送 HTTP/HTTPS 视频直链。"

        return """
        <!doctype html>
        <html lang="zh-CN">
        <head>
          <meta charset="utf-8" />
          <meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1" />
          <title>\(escapeHTML(appName)) · Top Shelf 上传助手</title>
          <style>
            :root { color-scheme: dark; }
            body {
              margin: 0; font-family: -apple-system, BlinkMacSystemFont, "PingFang SC", sans-serif;
              background: #0d121d; color: #f5f7fa; padding: 20px; line-height: 1.5;
            }
            .wrap { max-width: 560px; margin: 0 auto; }
            .card {
              background: #172033; border: 1px solid #2b3a58; border-radius: 16px;
              padding: 18px; margin-bottom: 16px;
            }
            h1 { font-size: 20px; margin: 0 0 6px; }
            h2 { font-size: 16px; margin: 0 0 12px; color: #7cd4ff; }
            .sub { font-size: 13px; color: #a7b4cc; margin: 0; }
            label { display: block; font-size: 13px; color: #c4d0e5; margin: 10px 0 6px; }
            input[type="text"], input[type="url"], select {
              width: 100%; box-sizing: border-box; padding: 10px 12px; border-radius: 10px;
              border: 1px solid #354768; background: #0f1624; color: #ffffff; font-size: 14px;
            }
            input[type="file"] {
              width: 100%; padding: 10px; border-radius: 10px; background: #0f1624;
              border: 1px dashed #45608f; color: #d8e2f3; box-sizing: border-box;
            }
            button {
              width: 100%; margin-top: 12px; padding: 12px; border: 0; border-radius: 10px;
              background: #2f7df6; color: #ffffff; font-weight: 600; font-size: 15px; cursor: pointer;
            }
            button:disabled { opacity: 0.55; }
            .status {
              margin-top: 12px; padding: 10px 12px; border-radius: 10px; font-size: 13px;
              background: #10253a; border: 1px solid #285680; display: none;
            }
          </style>
        </head>
        <body>
          <div class="wrap">
            <div class="card">
              <h1>\(escapeHTML(appName)) · Top Shelf 上传</h1>
              <p class="sub">\(escapeHTML(noticeText))</p>
            </div>

            <div class="card">
              <h2>1. 上传图片成为 Top Shelf</h2>
              <label>标题（可选）</label>
              <input id="imgTitle" type="text" placeholder="例如：家庭相册封面" />
              <label>选择图片文件（JPG / PNG）</label>
              <input id="imgFile" type="file" accept="image/*" />
              <button onclick="uploadFile('/upload/image', 'imgFile', 'imgTitle', 'imgStatus')">上传图片到 TV</button>
              <div id="imgStatus" class="status"></div>
            </div>

            <div class="card">
              <h2>2. 上传视频成为轮播图</h2>
              <label>视频标题（可选）</label>
              <input id="vidTitle" type="text" placeholder="例如：电影预告片轮播" />
              <label>选择视频文件（MP4 / MOV / M4V）</label>
              <input id="vidFile" type="file" accept="video/mp4,video/quicktime,video/x-m4v,video/*" />
              <button onclick="uploadFile('/upload/video', 'vidFile', 'vidTitle', 'vidStatus')">上传视频到 TV</button>
              <div id="vidStatus" class="status"></div>
            </div>

            <div class="card">
              <h2>3. 推送网络图片或视频直链</h2>
              <label>媒体类型</label>
              <select id="urlKind">
                <option value="image">网络图片直链 (HTTP/HTTPS)</option>
                <option value="video">网络视频轮播 (MP4 / HLS)</option>
              </select>
              <label>标题（可选）</label>
              <input id="urlTitle" type="text" placeholder="例如：精选片花" />
              <label>图片 / 视频 URL</label>
              <input id="urlValue" type="url" placeholder="https://example.com/banner.jpg 或 preview.mp4" />
              <label>视频封面图 URL（仅视频可选）</label>
              <input id="posterValue" type="url" placeholder="https://example.com/poster.jpg" />
              <button onclick="submitRemoteURL()">推送链接到 TV</button>
              <div id="urlStatus" class="status"></div>
            </div>
          </div>

          <script>
            function showStatus(id, msg) {
              const el = document.getElementById(id);
              el.style.display = 'block';
              el.textContent = msg;
            }
            function uploadFile(endpoint, fileInputId, titleInputId, statusId) {
              const input = document.getElementById(fileInputId);
              if (!input.files || !input.files.length) {
                showStatus(statusId, '请先选择一个文件');
                return;
              }
              const fd = new FormData();
              fd.append('title', document.getElementById(titleInputId).value || '');
              fd.append('file', input.files[0]);

              const xhr = new XMLHttpRequest();
              xhr.open('POST', endpoint, true);
              xhr.upload.onprogress = function (e) {
                if (e.lengthComputable) {
                  const pct = Math.round((e.loaded / e.total) * 100);
                  showStatus(statusId, '正在上传到 Apple TV：' + pct + '%');
                }
              };
              xhr.onload = function () {
                try {
                  const res = JSON.parse(xhr.responseText);
                  showStatus(statusId, res.message || (res.ok ? '上传成功，已添加到媒体库！' : '上传失败'));
                } catch (_) {
                  showStatus(statusId, '服务器响应: ' + xhr.status);
                }
              };
              xhr.onerror = function () { showStatus(statusId, '网络连接失败，请确认处于同一局域网'); };
              showStatus(statusId, '正在连接 Apple TV...');
              xhr.send(fd);
            }
            async function submitRemoteURL() {
              const payload = {
                kind: document.getElementById('urlKind').value,
                title: document.getElementById('urlTitle').value || '',
                mediaURL: document.getElementById('urlValue').value || '',
                posterURL: document.getElementById('posterValue').value || ''
              };
              showStatus('urlStatus', '正在推送到 Apple TV...');
              try {
                const resp = await fetch('/upload/url', {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify(payload)
                });
                const res = await resp.json();
                showStatus('urlStatus', res.message || (res.ok ? '已添加并生效！' : '添加失败'));
              } catch (e) {
                showStatus('urlStatus', '推送失败: ' + e);
              }
            }
          </script>
        </body>
        </html>
        """
    }

    private static func escapeHTML(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }
}
