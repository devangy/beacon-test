# Stage 1: Builder
FROM node:22-bookworm-slim AS builder
WORKDIR /app
ENV NODE_ENV=production

COPY package*.json ./
RUN npm install

COPY prisma ./prisma
RUN npx prisma generate

COPY . .

# Stage 2: Production runner
FROM node:22-bookworm-slim AS production
WORKDIR /app
ENV NODE_ENV=production

# Copy application files first
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/server.js ./
# Copy any other necessary files/directories
# Add other directories as needed

# Copy node_modules AFTER other files to avoid being overwritten
COPY --from=builder /app/node_modules ./node_modules

# Create logs directory and set permissions
RUN mkdir -p /app/logs && chown -R node:node /app

USER node
EXPOSE 3082
CMD ["npm", "start"]
