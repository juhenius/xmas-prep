FROM node:24-alpine AS builder
WORKDIR /workspace

COPY server/package.json server/package-lock.json* ./
RUN npm ci --omit=dev

COPY server/ .

FROM node:24-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /home/node/app

COPY --from=builder --chown=node:node /workspace /home/node/app
USER node
EXPOSE 3000
CMD ["npx", "tsx", "server.ts"]
