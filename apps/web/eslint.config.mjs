import nextVitals from "eslint-config-next/core-web-vitals";
import nextTypescript from "eslint-config-next/typescript";

const config = [
  ...nextVitals,
  ...nextTypescript,
  {
    ignores: [
      ".next/**",
      "coverage/**",
      "playwright-report/**",
      "test-results/**",
      "next-env.d.ts",
    ],
  },
  {
    rules: {
      // RTL: physical directions break Hebrew layouts. Use logical utilities (ms-, pe-, start-).
      "no-restricted-syntax": [
        "error",
        {
          selector:
            "JSXAttribute[name.name='className'] Literal[value=/(^|\\s)-?(ml|mr|pl|pr|left|right|rounded-l|rounded-r|border-l|border-r|text-left|text-right)-/], JSXAttribute[name.name='className'] TemplateElement[value.raw=/(^|\\s)-?(ml|mr|pl|pr|left|right|rounded-l|rounded-r|border-l|border-r|text-left|text-right)-/]",
          message:
            "Use logical Tailwind utilities (ms-/me-/ps-/pe-/start-/end-/text-start) for RTL.",
        },
      ],
      "@typescript-eslint/consistent-type-imports": "error",
    },
  },
];

export default config;
