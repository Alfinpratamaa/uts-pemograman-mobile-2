# Gunakan image yang sudah punya tool build untuk native modules
FROM node:22-bullseye AS build

WORKDIR /app

# Install tools build hanya saat fase build
RUN apt-get update && apt-get install -y build-essential python3

COPY package*.json ./
RUN npm install

COPY . .

# --- Stage 2: Runtime (Agar image akhir lebih ringan & aman) ---
FROM node:22-bullseye-slim

WORKDIR /app
COPY --from=build /app .

EXPOSE 5000
CMD ["node", "index.js"]