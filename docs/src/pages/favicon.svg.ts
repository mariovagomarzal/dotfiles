// The site's favicon: a tilde, the home directory the dotfiles live in, on the mauve of the header.
import type { APIRoute } from "astro";

const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect width="32" height="32" rx="7" fill="#8839ef"/>
  <path d="M8 18.5c1.2-3.2 3.4-4.6 5.6-3.4l4.8 2.4c2.2 1.2 4.4-.2 5.6-3.4" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
`;

export const GET: APIRoute = () => new Response(svg, { headers: { "Content-Type": "image/svg+xml" } });
