# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn package -DskipTests -B

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN mkdir -p /app/data
COPY --from=build /app/target/*.jar app.jar
ENV PORT=8000
ENV GLOW_DATA_FILE=/app/data/glow_live_db.json
EXPOSE 8000
ENTRYPOINT ["sh", "-c", "java -Dserver.port=${PORT} -jar app.jar"]
