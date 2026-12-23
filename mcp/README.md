# MCP server

Minimal TypeScript MCP server using the official SDK and stdio transport.
`example_echo` is included as a starter tool.

```sh
npm install
npm run build
npm start
```

The server communicates over stdin/stdout, so do not write diagnostic output
to stdout while it is running.
