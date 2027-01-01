import { defineConfig } from 'orval';

export default defineConfig({
  thiyabi: {
    input: { target: '../docs/openapi.yaml' },
    output: {
      mode: 'tags-split',
      target: 'src/api/generated',
      client: 'react-query',
      httpClient: 'fetch',
      clean: true,
      override: {
        mutator: { path: 'src/api/http.ts', name: 'http' },
        fetch: { includeHttpResponseReturnType: false },
      },
    },
  },
});
