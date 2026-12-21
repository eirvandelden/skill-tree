import js from "@eslint/js"
import globals from "globals"

export default [
  { ignores: ["vendor/**", "public/**", "tmp/**"] },
  js.configs.recommended,
  {
    languageOptions: {
      globals: globals.browser
    }
  }
]
