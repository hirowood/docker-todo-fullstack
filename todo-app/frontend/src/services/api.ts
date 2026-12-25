export class ApiError extends Error {
  constructor(public readonly status: number, message: string) {
    super(message);
  }
}

// 画面と同じ住所の /api に送る。next.config.js の設定で backend へ中継される
export async function request<T>(endpoint: string, options: RequestInit = {}): Promise<T> {
  const response = await fetch(`/api/v1${endpoint}`, {
    ...options,
    headers: { 'Content-Type': 'application/json', ...options.headers },
  });

  if (!response.ok) {
    const body = await response.json().catch(() => null);
    throw new ApiError(response.status, body?.error ?? `HTTP error! status: ${response.status}`);
  }

  // 204 は本文がない
  return response.status === 204 ? (undefined as T) : response.json();
}
