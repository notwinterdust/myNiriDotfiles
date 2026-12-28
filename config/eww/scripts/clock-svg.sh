#!/usr/bin/env bash
# Generates an analog clock SVG matching NiHiL's clock widget
hour=$(date +%I)
min=$(date +%M)
day=$(date +"%a %d")

# Remove leading zeros for arithmetic
hour=$((10#$hour))
min=$((10#$min))

hour_angle=$(( (hour % 12) * 30 + min / 2 ))
min_angle=$(( min * 6 ))

cat <<EOF > /tmp/eww-clock.svg
<svg xmlns="http://www.w3.org/2000/svg" width="140" height="140" viewBox="0 0 140 140">
  <circle cx="70" cy="70" r="62" fill="rgba(255,255,255,0.04)" stroke="rgba(255,255,255,0.14)" stroke-width="1.5"/>
  <text x="70" y="24" text-anchor="middle" fill="#e5e7eb" font-family="Inter" font-size="11" font-weight="600">12</text>
  <text x="118" y="74" text-anchor="middle" fill="#e5e7eb" font-family="Inter" font-size="11" font-weight="600">3</text>
  <text x="70" y="124" text-anchor="middle" fill="#e5e7eb" font-family="Inter" font-size="11" font-weight="600">6</text>
  <text x="22" y="74" text-anchor="middle" fill="#e5e7eb" font-family="Inter" font-size="11" font-weight="600">9</text>
  <text x="70" y="48" text-anchor="middle" fill="#9ca3af" font-family="Inter" font-size="9" font-weight="500">${day}</text>
  <g transform="rotate(${hour_angle} 70 70)">
    <line x1="70" y1="70" x2="70" y2="38" stroke="#f2f3f5" stroke-width="3.2" stroke-linecap="round"/>
  </g>
  <g transform="rotate(${min_angle} 70 70)">
    <line x1="70" y1="70" x2="70" y2="25" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round"/>
  </g>
  <circle cx="70" cy="70" r="3.5" fill="#ffffff"/>
</svg>
EOF
printf '/tmp/eww-clock.svg\n'

