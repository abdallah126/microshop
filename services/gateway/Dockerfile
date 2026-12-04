FROM node:20-alpine

WORKDIR /app/services/gateway

COPY services/gateway/package*.json ./
RUN npm ci --omit=dev

COPY services/gateway/src ./src
COPY frontend /app/frontend

ENV FRONTEND_DIR=/app/frontend

RUN chown -R node:node /app
USER node

CMD ["node", "src/index.js"]
