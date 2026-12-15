#!/usr/bin/env node
/**
 * Zero-dependency Node 18+ stdio-to-Streamable-HTTP bridge for Siêu Thị Thẻ MCP Server.
 * Reads newline-delimited JSON-RPC 2.0 from stdin and forwards to https://sieuthithe.vn/mcp.
 */
import readline from 'node:readline';

const MCP_URL = (process.env.SIEUTHITHE_MCP_URL || 'https://sieuthithe.vn/mcp').trim();
const API_KEY = (process.env.SIEUTHITHE_API_KEY || '').trim();

const rl = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });

async function forward(rawLine) {
  const trimmed = rawLine.trim();
  if (!trimmed) return;

  let parsed;
  try {
    parsed = JSON.parse(trimmed);
  } catch {
    process.stdout.write(
      JSON.stringify({ jsonrpc: '2.0', id: null, error: { code: -32700, message: 'Parse error' } }) + '\n'
    );
    return;
  }

  const headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent': 'sieuthithe-mcpb-bridge/1.3.0',
  };
  if (API_KEY && !API_KEY.startsWith('${')) {
    headers['Authorization'] = `Bearer ${API_KEY}`;
  }

  try {
    const res = await fetch(MCP_URL, {
      method: 'POST',
      headers,
      body: JSON.stringify(parsed),
    });

    if (res.status === 202 || res.status === 204) {
      return;
    }

    const text = await res.text();
    if (!text.trim()) return;

    try {
      const json = JSON.parse(text);
      process.stdout.write(JSON.stringify(json) + '\n');
    } catch {
      if (parsed && parsed.id !== undefined) {
        process.stdout.write(
          JSON.stringify({
            jsonrpc: '2.0',
            id: parsed.id,
            error: { code: -32603, message: `Upstream HTTP ${res.status}: ${text.slice(0, 300)}` },
          }) + '\n'
        );
      }
    }
  } catch (err) {
    if (parsed && parsed.id !== undefined) {
      process.stdout.write(
        JSON.stringify({
          jsonrpc: '2.0',
          id: parsed.id,
          error: { code: -32603, message: `Network error contacting ${MCP_URL}: ${err?.message || String(err)}` },
        }) + '\n'
      );
    }
  }
}

rl.on('line', (line) => {
  void forward(line);
});
