import Fastify, { FastifyReply, FastifyRequest } from "fastify";
import { writeFile, readFile } from "node:fs/promises";

const fastify = Fastify({ logger: true });
const PORT = process.env.PORT ? parseInt(process.env.PORT, 10) : 3000;
const DATA_FILE = "./data.json";
const API_KEY = process.env.API_KEY ?? "";
const START_DATE = new Date(process.env.START_DATE ?? `${new Date().getFullYear()}-12-01T00:00:00+0200`);

type GameState = { started: boolean, starts?: Date, main: number; side: number };

function isGameState(x: unknown): x is GameState {
  return (
    !!x &&
    typeof x === "object" &&
    typeof (x as any).started === "boolean" &&
    typeof (x as any).main === "number" &&
    typeof (x as any).side === "number"
  );
}

fastify.addHook("onRequest", async (req: FastifyRequest, reply: FastifyReply) => {
  const key = req.headers["x-api-key"];
  if (!API_KEY || key !== API_KEY) {
    return reply.code(401).send({ error: "Unauthorized" });
  }
});

fastify.post<{ Body: GameState }>("/game-state", async (request, reply) => {
  const body = request.body;
  if (!isGameState(body)) {
    return reply.code(400).send({ error: "Invalid data format" });
  }
  await writeFile(DATA_FILE, JSON.stringify(body, null, 2), "utf8");
  return { status: "ok" };
});

fastify.get("/game-state", async (_request, reply): Promise<GameState> => {
  const now = new Date()
  if (now < START_DATE) {
    return { started: false, starts: START_DATE, main: 0, side: 0 }
  }

  try {
    const raw = await readFile(DATA_FILE, "utf8");
    const data: GameState = JSON.parse(raw);
    if (isGameState(data)) {
      return data
    }
  } catch {
    // ignore
  }

  return { started: true, main: 0, side: 0 }
});

const start = async () => {
  try {
    await fastify.listen({ port: PORT, host: "0.0.0.0" });
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};
start();
