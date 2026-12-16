# rrhh-service: imagen multi-stage (apartado 4.8 del enunciado)

# 1) Compilar con Maven y Java 21
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
# Descarga las dependencias en una capa aparte: si solo cambia el codigo, no se vuelven a bajar
RUN mvn -q dependency:go-offline
COPY src ./src
RUN mvn -q package -DskipTests

# 2) Imagen final: solo el JRE y el .jar (mucho mas pequena)
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8085
ENTRYPOINT ["java", "-jar", "app.jar"]
