FROM eclipse-temurin:17-jdk-jammy AS build

WORKDIR /workspace
COPY mvnw ./
COPY .mvn .mvn
COPY pom.xml ./
COPY src ./src
RUN chmod +x mvnw && ./mvnw clean package -DskipTests

FROM ubuntu:22.04 AS runtime

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends openjdk-17-jre-headless apache2 \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod proxy proxy_http \
    && printf '%s\n' \
        '<VirtualHost *:80>' \
        '    ProxyPreserveHost On' \
        '    ProxyPass / http://127.0.0.1:8081/' \
        '    ProxyPassReverse / http://127.0.0.1:8081/' \
        '</VirtualHost>' \
        > /etc/apache2/sites-available/000-default.conf

WORKDIR /app
COPY --from=build /workspace/target/*.jar /app/app.jar
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/entrypoint.sh"]
