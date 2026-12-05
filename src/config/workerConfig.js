/**
 * Cấu hình kết nối máy chủ Cloudflare Workers (tài khoản, lưu cloud & WebSocket thời gian thực).
 * Bạn có thể dán URL `.workers.dev` trực tiếp vào DEFAULT_WORKER_URL hoặc nhập ngay trong phần Cài Đặt / Màn Đăng Nhập.
 */
export const DEFAULT_WORKER_URL = "https://cotienlo-online.cotienlo-vuq.workers.dev";

const WORKER_STORAGE_KEY = "ctl_worker_url";

export function normalizeWorkerUrl(raw) {
  const s = String(raw || "").trim().replace(/\/+$/, "");
  if (!s) return "";
  if (s.startsWith("http://") || s.startsWith("https://")) return s;
  return `https://${s}`;
}

export function getWorkerApiUrl() {
  try {
    const saved = localStorage.getItem(WORKER_STORAGE_KEY);
    if (saved) return normalizeWorkerUrl(saved);
  } catch {
    // Ignore storage restriction
  }
  return normalizeWorkerUrl(DEFAULT_WORKER_URL);
}

export function setWorkerApiUrl(url) {
  const norm = normalizeWorkerUrl(url);
  try {
    if (norm) localStorage.setItem(WORKER_STORAGE_KEY, norm);
    else localStorage.removeItem(WORKER_STORAGE_KEY);
  } catch {
    // Ignore
  }
  return norm;
}

export function getWorkerWsUrl(mapId, params = {}) {
  const base = getWorkerApiUrl();
  if (!base) return "";
  const wsBase = base.replace(/^https:\/\//i, "wss://").replace(/^http:\/\//i, "ws://");
  const qs = new URLSearchParams(params);
  return `${wsBase}/ws/world/${encodeURIComponent(mapId || "ta_gia_trai")}?${qs.toString()}`;
}
