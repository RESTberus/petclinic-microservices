# Stage 1: Build & Package
FROM eclipse-temurin:17-jdk AS builder
WORKDIR /workspace

COPY .mvn .mvn
COPY mvnw pom.xml ./
COPY spring-petclinic-config-server spring-petclinic-config-server
COPY spring-petclinic-discovery-server spring-petclinic-discovery-server
COPY spring-petclinic-customers-service spring-petclinic-customers-service
COPY spring-petclinic-vets-service spring-petclinic-vets-service
COPY spring-petclinic-visits-service spring-petclinic-visits-service
COPY spring-petclinic-api-gateway spring-petclinic-api-gateway
COPY spring-petclinic-admin-server spring-petclinic-admin-server

ARG SERVICE_NAME
RUN chmod +x ./mvnw && ./mvnw clean package -DskipTests -pl ${SERVICE_NAME} -am

# Download JaCoCo agent & CLI artifacts
ARG JACOCO_VERSION=0.8.12
RUN mkdir -p /infrastructure/jacoco && \
    curl -fL https://repo1.maven.org/maven2/org/jacoco/org.jacoco.agent/${JACOCO_VERSION}/org.jacoco.agent-${JACOCO_VERSION}-runtime.jar -o /infrastructure/jacoco/org.jacoco.agent-runtime.jar && \
    curl -fL https://repo1.maven.org/maven2/org/jacoco/org.jacoco.cli/${JACOCO_VERSION}/org.jacoco.cli-${JACOCO_VERSION}-nodeps.jar -o /infrastructure/jacoco/org.jacoco.cli-nodeps.jar && \
    cp /infrastructure/jacoco/org.jacoco.agent-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar && \
    cp /infrastructure/jacoco/org.jacoco.cli-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# Stage 2: Runtime Image
FROM eclipse-temurin:17-jre
WORKDIR /api

ARG SERVICE_NAME
ARG EXPOSED_PORT=8080
EXPOSE ${EXPOSED_PORT} 12345

ENV SPRING_PROFILES_ACTIVE=docker
ENV JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-nodeps.jar
ENV JACOCO_CLASSFILES=/api/classes/

COPY --from=builder /infrastructure/jacoco/ /infrastructure/jacoco/
COPY --from=builder /workspace/${SERVICE_NAME}/target/classes /api/classes/
COPY --from=builder /workspace/${SERVICE_NAME}/target/*.jar /api/application.jar

ENTRYPOINT ["java", "-javaagent:/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar=includes=*,output=tcpserver,port=12345,address=*", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "/api/application.jar"]
