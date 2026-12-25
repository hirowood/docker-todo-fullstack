FROM node:24-alpine AS base
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
RUN chown node:node /app
USER node
# package-lock.json のとおりの版を入れる
COPY --chown=node:node package.json package-lock.json ./
EXPOSE 3000

# 開発用
FROM base AS dev
# 取得した部品を次のビルドでも使い回す。通信が切れても、続きから取り直せる
RUN --mount=type=cache,target=/home/node/.npm,uid=1000,gid=1000 npm ci --no-audit --no-fund
COPY --chown=node:node . .
CMD ["npm", "run", "dev"]

# 本番用。部品は取得済みのものから開発用だけを除き、取り直さない
FROM dev AS build
RUN npm run build && npm prune --omit=dev

FROM base AS prod
ENV NODE_ENV=production
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/.next ./.next
COPY --chown=node:node next.config.js ./
CMD ["npm", "run", "start"]
