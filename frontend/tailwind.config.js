/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        'ner-navy': '#1e293b',
        'ner-blue': '#2563eb',
        'ner-light': '#f8fafc',
        'risk-low': '#22c55e',
        'risk-moderate': '#eab308',
        'risk-high': '#f97316',
        'risk-critical': '#ef4444',
      },
    },
  },
  plugins: [],
}
