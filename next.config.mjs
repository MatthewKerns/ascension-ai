/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  images: {
    unoptimized: true,
  },
  // This is important for Amplify deployment
  trailingSlash: true,
}

export default nextConfig