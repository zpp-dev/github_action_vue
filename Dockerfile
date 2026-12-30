# ------------- 阶段1：构建Vue产物 ----------------
FROM node:20-alpine AS build
WORKDIR /app

# 先只拷贝依赖清单，充分利用Docker缓存
COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build # Vite / Vue CLI 默认的构建产物目录为/app/dist

# ------------- 阶段2：Nginx运行时 ----------------
FROM nginx:1.27-alpine
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
CMD wget -qO- http://127.0.0.1/health || exit 1
CMD ["nginx", "-g", "daemon off;"]