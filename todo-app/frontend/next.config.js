/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  poweredByHeader: false,
  allowedDevOrigins: ['127.0.0.1'],

  // 公開するのはこの画面だけ。API への通信はここで受けて、内側の backend へ中継する
  async rewrites() {
    return [
      { source: '/api/v1/:path*', destination: 'http://backend:3000/api/v1/:path*' },
    ]
  },
}

module.exports = nextConfig
