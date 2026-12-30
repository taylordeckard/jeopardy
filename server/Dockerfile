FROM node:22-alpine
WORKDIR /server
ENV NODE_ENV=production
COPY package.json .npmrc ./
RUN npm install --omit=dev
COPY src src
USER node
EXPOSE 3000
CMD ["node", "src/app.js"]
