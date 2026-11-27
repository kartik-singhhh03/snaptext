import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  output: 'export',
  images: { unoptimized: true },
  trailingSlash: true,
  // Avoid Next.js writing AGENTS.md into the marketing site tree.
  agentRules: false,
};

export default nextConfig;
