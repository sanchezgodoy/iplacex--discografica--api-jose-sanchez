#STAGE 1: Build 
# Etapa de construcción - utiliza imagen completa con Gradle y JDK

FROM gradle:jdk21 as builder
# Establece el directorio de trabajo dentro del contenedor
WORKDIR /app    

# Copia los archivos de configuración de Gradle primero
# Esto permite aprovechar el cache de Docker si solo cambia el código
COPY ./build.gradle .
COPY ./settings.gradle .

# Copia el código fuente de la aplicación
COPY src ./src

# Compila la aplicación, ejecuta tests y genera el JAR
# --no-daemon evita procesos en segundo plano (mejor para contenedores)
RUN gradle build --no-daemon

#STAGE 2: Runtime

FROM openjdk:21-jre-slim
WORKDIR /app


COPY --from=builder /app/build/libs/*.jar discografia.jar

EXPOSE 443


CMD ["java", "-jar", "discografia.jar"]