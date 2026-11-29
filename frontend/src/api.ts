export async function apiFetch(
  endpoint: string,
  options: RequestInit = {}
) {
  const token = sessionStorage.getItem("token");

  const headers = new Headers(options.headers);

  if (token) {
    headers.set("Authorization", `Bearer ${token}`);
  }

  if (options.body && !(options.body instanceof FormData)) {
    headers.set("Content-Type", "application/json");
  }

  const response = await fetch(endpoint, {
    ...options,
    headers,
  });

  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    const message = body.message || body.detail;
    throw new Error(message || `Request failed: ${response.status}`);
  }

  return response;
}
