import { request } from './api';

export const authService = {
  login: (email: string, password: string) =>
    request<{ email: string }>('/session', {
      method: 'POST',
      body: JSON.stringify({ email, password }),
    }),

  logout: () => request<void>('/session', { method: 'DELETE' }),
};
