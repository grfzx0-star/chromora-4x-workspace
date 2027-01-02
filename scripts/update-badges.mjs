// Generates two 80x20 SVG badges (stars, forks) from the GitHub API.
// Run locally:      GITHUB_REPOSITORY=owner/name node scripts/update-badges.mjs
// In a workflow:    the GITHUB_TOKEN env var is used automatically.

import { mkdirSync, writeFileSync } from "node:fs";

const repo = process.env.GITHUB_REPOSITORY || "grfzx0-star/chromora-4x-workspace";
const token = process.env.GITHUB_TOKEN || "";
const outDir = "docs/badges";

const headers = {
  accept: "application/vnd.github+json",
  "user-agent": "chromora-badges",
  ...(token ? { authorization: `Bearer ${token}` } : {}),
};

async function getNumbers() {
  const res = await fetch(`https://api.github.com/repos/${repo}`, { headers });
  if (!res.ok) throw new Error(`GitHub API ${res.status} for ${repo}`);
  const d = await res.json();
  return { stars: d.stargazers_count ?? 0, forks: d.forks_count ?? 0 };
}

// 80x20 badge: label block + value block, same geometry and palette for both badges.
function badge(label, value, valueColor) {
  const labelWidth = 46;
  const valueWidth = 80 - labelWidth;
  const valueX = labelWidth + valueWidth / 2;
  const valueText = String(value).length > 5 ? `${Math.floor(Number(value) / 1000)}k` : String(value);
  return `<svg xmlns="http://www.w3.org/2000/svg" width="80" height="20" viewBox="0 0 80 20" role="img" aria-label="${label}: ${value}">
  <title>${label}: ${value}</title>
  <clipPath id="r"><rect width="80" height="20" rx="3"/></clipPath>
  <g clip-path="url(#r)">
    <rect width="${labelWidth}" height="20" fill="#1f2937"/>
    <rect x="${labelWidth}" width="${valueWidth}" height="20" fill="${valueColor}"/>
  </g>
  <g fill="#ffffff" font-family="Verdana,Geneva,DejaVu Sans,sans-serif" font-size="10" text-anchor="middle">
    <text x="${labelWidth / 2}" y="14">${label}</text>
    <text x="${valueX}" y="14" font-weight="bold">${valueText}</text>
  </g>
</svg>
`;
}

const { stars, forks } = await getNumbers();
mkdirSync(outDir, { recursive: true });
writeFileSync(`${outDir}/stars.svg`, badge("stars", stars, "#10B981"));
writeFileSync(`${outDir}/forks.svg`, badge("forks", forks, "#818CF8"));
console.log(`badges written for ${repo}: stars=${stars} forks=${forks}`);
