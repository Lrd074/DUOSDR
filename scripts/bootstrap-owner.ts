import { readFile } from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";

type Env = Record<string, string | undefined>;
type AuthUser = { id: string; email?: string; email_confirmed_at?: string | null; confirmed_at?: string | null };
type FetchLike = (input: URL | string, init?: RequestInit) => Promise<Response>;

const PER_PAGE = 1000;
const MAX_PAGES = 1000;
const SECRET_ENV_KEYS = ["SUPABASE_URL", "SUPABASE_SECRET_KEY", "SUPABASE_SERVICE_ROLE_KEY"];

function parseLocalEnv(content: string): Env {
  const parsed: Env = {};
  for (const line of content.split(/\r?\n/)) {
    const match = line.match(/^\s*([A-Z][A-Z0-9_]*)\s*=\s*(.*?)\s*$/);
    if (!match || match[1].startsWith("#")) continue;
    let value = match[2];
    if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
      value = value.slice(1, -1);
    } else {
      value = value.replace(/\s+#.*$/, "").trim();
    }
    parsed[match[1]] = value;
  }
  return parsed;
}

async function loadLocalEnv(env: Env, cwd: string): Promise<Env> {
  let fileEnv: Env = {};
  try {
    fileEnv = parseLocalEnv(await readFile(path.join(cwd, ".env.local"), "utf8"));
  } catch (error) {
    if ((error as NodeJS.ErrnoException).code !== "ENOENT") throw new Error("Não foi possível ler o arquivo local de configuração.");
  }
  return Object.fromEntries(SECRET_ENV_KEYS.map((key) => [key, env[key] || fileEnv[key]]));
}

function normalizeEmail(value: string): string {
  return value.trim().toLowerCase();
}

function parseArgs(args: string[]): string {
  if (args.length !== 2 || args[0] !== "--email" || !args[1]) {
    throw new Error("Uso: npm run bootstrap:owner -- --email SEU_EMAIL");
  }
  const email = normalizeEmail(args[1]);
  if (email.length > 320 || !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    throw new Error("Informe um endereço de e-mail válido.");
  }
  return email;
}

function projectUrl(value: string): URL {
  let url: URL;
  try { url = new URL(value); } catch { throw new Error("SUPABASE_URL inválida."); }
  const local = ["localhost", "127.0.0.1", "::1"].includes(url.hostname);
  if ((!local && url.protocol !== "https:") || (local && !["http:", "https:"].includes(url.protocol)) || url.username || url.password || url.search || url.hash) {
    throw new Error("SUPABASE_URL deve ser uma origem HTTPS válida (ou localhost para desenvolvimento).");
  }
  return new URL(`${url.origin}/`);
}

function apiUrl(base: URL, resource: string): URL {
  return new URL(resource.replace(/^\//, ""), base);
}

async function requestJson<T>(fetchImpl: FetchLike, url: URL, key: string, init: RequestInit = {}): Promise<T> {
  let response: Response;
  try {
    response = await fetchImpl(url, {
      ...init,
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        Accept: "application/json",
        ...(init.body ? { "Content-Type": "application/json" } : {}),
        ...init.headers,
      },
    });
  } catch {
    throw new Error("Não foi possível conectar ao Supabase. Verifique a URL e a rede.");
  }
  if (!response.ok) {
    if (response.status === 409) throw new Error("Já existe um OWNER ou a promoção foi realizada em paralelo; nenhuma segunda promoção foi feita.");
    throw new Error(`O Supabase recusou a operação (HTTP ${response.status}). Nenhum segredo foi exibido.`);
  }
  if (response.status === 204 || response.headers.get("content-length") === "0") return undefined as T;
  try { return await response.json() as T; } catch { return undefined as T; }
}

async function findUser(fetchImpl: FetchLike, base: URL, key: string, email: string): Promise<AuthUser> {
  for (let page = 1; page <= MAX_PAGES; page += 1) {
    const url = apiUrl(base, "auth/v1/admin/users");
    url.searchParams.set("page", String(page));
    url.searchParams.set("per_page", String(PER_PAGE));
    const result = await requestJson<{ users?: AuthUser[] } | AuthUser[]>(fetchImpl, url, key);
    const users = Array.isArray(result) ? result : result?.users;
    if (!Array.isArray(users)) throw new Error("A resposta da API administrativa de autenticação não tem o formato esperado.");
    const matches = users.filter((user) => normalizeEmail(user.email || "") === email);
    if (matches.length > 1) throw new Error("Mais de uma conta corresponde ao e-mail; a operação foi recusada.");
    if (matches.length === 1) return matches[0];
    if (users.length < PER_PAGE) break;
  }
  throw new Error("Nenhuma conta existente foi encontrada para esse e-mail.");
}

async function getOwners(fetchImpl: FetchLike, base: URL, key: string): Promise<Array<{ user_id: string }>> {
  const url = apiUrl(base, "rest/v1/user_roles");
  url.searchParams.set("select", "user_id");
  url.searchParams.set("role", "eq.OWNER");
  const owners = await requestJson<Array<{ user_id: string }>>(fetchImpl, url, key);
  if (!Array.isArray(owners)) throw new Error("Não foi possível validar a quantidade atual de OWNERs.");
  return owners;
}

export async function runBootstrap(options: {
  args: string[];
  env?: Env;
  cwd?: string;
  fetchImpl?: FetchLike;
  write?: (message: string) => void;
}): Promise<"created" | "already-owner"> {
  const email = parseArgs(options.args);
  const cwd = options.cwd || process.cwd();
  const env = await loadLocalEnv(options.env || process.env, cwd);
  const key = env.SUPABASE_SECRET_KEY || env.SUPABASE_SERVICE_ROLE_KEY;
  if (!env.SUPABASE_URL || !key) {
    throw new Error("Configure SUPABASE_URL e SUPABASE_SECRET_KEY (ou SUPABASE_SERVICE_ROLE_KEY) no ambiente local ou em .env.local.");
  }
  const fetchImpl = options.fetchImpl || fetch;
  const base = projectUrl(env.SUPABASE_URL);
  const user = await findUser(fetchImpl, base, key, email);
  if (!user.id || normalizeEmail(user.email || "") !== email) throw new Error("A conta retornada não corresponde ao e-mail informado.");
  if (!(user.email_confirmed_at || user.confirmed_at)) throw new Error("O e-mail da conta ainda não foi confirmado; nenhuma alteração foi feita.");

  const owners = await getOwners(fetchImpl, base, key);
  if (owners.length > 1) throw new Error("Há mais de um OWNER cadastrado; a operação foi recusada para revisão manual.");
  if (owners.length === 1) {
    if (owners[0].user_id === user.id) {
      options.write?.("Esta conta já é OWNER. Nenhuma alteração foi feita.");
      return "already-owner";
    }
    throw new Error("Já existe outro OWNER; a primeira promoção foi recusada.");
  }

  const insertUrl = apiUrl(base, "rest/v1/user_roles");
  try {
    await requestJson(fetchImpl, insertUrl, key, {
      method: "POST",
      headers: { Prefer: "return=minimal" },
      body: JSON.stringify({ user_id: user.id, role: "OWNER" }),
    });
  } catch (error) {
    if (error instanceof Error && /HTTP 409|em paralelo|Já existe um OWNER/.test(error.message)) {
      const currentOwners = await getOwners(fetchImpl, base, key);
      if (currentOwners.length === 1 && currentOwners[0].user_id === user.id) {
        options.write?.("Esta conta já é OWNER. Nenhuma alteração foi feita.");
        return "already-owner";
      }
      throw new Error("Outro OWNER foi registrado durante a operação; nenhuma segunda promoção foi feita.");
    }
    throw error;
  }
  options.write?.(`OWNER provisionado para ${email}. A operação foi registrada no log administrativo.`);
  return "created";
}

async function main(): Promise<void> {
  try {
    await runBootstrap({ args: process.argv.slice(2), write: (message) => console.log(message) });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Falha inesperada no provisionamento.";
    console.error(message);
    process.exitCode = 1;
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  void main();
}

