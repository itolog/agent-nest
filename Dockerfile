# syntax=docker/dockerfile:1

ARG NODE_VERSION=24.8.0

################################################################################
# Use node image for base image for all stages.
FROM node:${NODE_VERSION}-alpine AS base

WORKDIR /usr/src/app

################################################################################
# Install production dependencies.
FROM base AS deps

RUN --mount=type=bind,source=package.json,target=package.json \
    --mount=type=bind,source=yarn.lock,target=yarn.lock \
    --mount=type=cache,target=/root/.yarn \
    yarn install --production --frozen-lockfile

################################################################################
# Build the application.
FROM base AS build

RUN --mount=type=bind,source=package.json,target=package.json \
    --mount=type=bind,source=yarn.lock,target=yarn.lock \
    --mount=type=cache,target=/root/.yarn \
    yarn install --frozen-lockfile

COPY . .
RUN yarn run build

################################################################################
# Final runtime image with minimal footprint и правильными правами
FROM node:${NODE_VERSION}-alpine AS final

WORKDIR /usr/src/app

ENV NODE_ENV="production"

# Сначала копируем файлы от root
COPY --chown=node:node package.json .
COPY --from=deps --chown=node:node /usr/src/app/node_modules ./node_modules
COPY --from=build --chown=node:node /usr/src/app/dist ./dist

# Меняем владельца рабочей директории на пользователя node
RUN chown -R node:node /usr/src/app

USER node

# Возможно, удалим лишние файлы (опционально)
RUN rm -rf node_modules/**/*.md node_modules/**/*.ts node_modules/**/test node_modules/**/__tests__
