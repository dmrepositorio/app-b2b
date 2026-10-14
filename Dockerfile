# Install Operating system and dependencies
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update 
RUN apt-get install -y curl git wget unzip libgconf-2-4 gdb libstdc++6 libglu1-mesa fonts-droid-fallback python3 lsof psmisc
RUN apt-get clean

ENV DEBIAN_FRONTEND=dialog
ENV PUB_HOSTED_URL=https://pub.flutter-io.cn
ENV FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

ARG APP_ENV=${APP_ENV}
ARG APP_SECRET=${APP_SECRET}
ARG API_URL=${API_URL}
ARG ACCESS_TOKEN_CONTENTFUL=${ACCESS_TOKEN_CONTENTFUL}
ARG ENVIRONMENT_CONTENTFUL=${ENVIRONMENT_CONTENTFUL}
ARG SPACE_ID_CONTENTFUL=${SPACE_ID_CONTENTFUL}
ARG SSH_CONTENT_API=${SSH_CONTENT_API}
ARG JS_LABS_THEME=${JS_LABS_THEME}
ARG SSH_DEPLOY_KEY=${SSH_DEPLOY_KEY}
ARG SENTRY_AUTH_TOKEN=${SENTRY_AUTH_TOKEN}
ARG API_KEY=${API_KEY}
ARG SENTRY_DSN=${SENTRY_DSN}
ARG SENTRY_ORG=${SENTRY_ORG}
ARG SENTRY_PROJECT=${SENTRY_PROJECT}

RUN mkdir /root/.ssh/ &&\
    echo "${SSH_DEPLOY_KEY}" > /root/.ssh/id_rsa &&\
    chmod 600 /root/.ssh/id_rsa &&\
    touch /root/.ssh/known_hosts &&\
    ssh-keyscan github.com >> /root/.ssh/known_hosts


# download Flutter SDK from Flutter Github repo
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter

# Set flutter environment path
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Run flutter doctor
RUN flutter doctor

# Enable flutter web
RUN flutter channel 

#change flutte version
RUN git -C /usr/local/flutter checkout 3.24.1

RUN flutter config --enable-web

# Copy files to container and build
RUN mkdir /app/
COPY . /app/
WORKDIR /app/
RUN flutter pub get
RUN  flutter build web --release \
    --target lib/main_${APP_ENV}.dart \
    --web-renderer html \
    --source-maps \
    --dart-define API_URL=${API_URL} \
    --dart-define APP_SECRET=${APP_SECRET} \
    --dart-define ACCESS_TOKEN_CONTENTFUL=${ACCESS_TOKEN_CONTENTFUL} \
    --dart-define ENVIRONMENT_CONTENTFUL=${ENVIRONMENT_CONTENTFUL} \
    --dart-define SPACE_ID_CONTENTFUL=${SPACE_ID_CONTENTFUL} \
    --dart-define APP_FLAVOR=${APP_ENV} \
    --dart-define SENTRY_DSN=${SENTRY_DSN} \
    --dart-define API_KEY=${API_KEY}
# RUN flutter build web --release --target lib/main_production.dart --web-renderer html --dart-define API_URL=https://api.jspecas.com.br/api --dart-define APP_SECRET=uGbxrQ2pNFZnsU19

#ENV symbols Sentry
ENV SENTRY_AUTH_TOKEN=${SENTRY_AUTH_TOKEN}
ENV SENTRY_ORG=${SENTRY_ORG}
ENV SENTRY_PROJECT=${SENTRY_PROJECT}

#Upload debug symbols to Sentry
RUN dart run sentry_dart_plugin --ignore-missing || echo "Warning: failed upload Sentry symbols on build web"

# Record the exposed port
EXPOSE 80

# make server startup script executable and start the web server
RUN ["chmod", "+x", "/app/scripts/server.sh"]

ENTRYPOINT [ "/app/scripts/server.sh"]