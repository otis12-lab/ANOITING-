FROM node:22-alpine

WORKDIR /app
COPY backend/package*.json ./backend/
RUN npm ci --prefix backend --omit=dev
COPY backend/ ./backend/
COPY frontend/ ./frontend/
RUN chown -R node:node /app

ENV NODE_ENV=production
ENV PORT=3000
ENV DATABASE_SSL=true
EXPOSE 3000

USER node
WORKDIR /app/backend
CMD ["node", "server.js"]
