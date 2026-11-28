# Stage 1: Compile Java sources and assemble ROOT.war
FROM eclipse-temurin:17-jdk AS builder
WORKDIR /app

COPY src ./src
COPY WebContent ./WebContent

# Download Servlet API 4.0 only if not present in build libs
ADD https://repo1.maven.org/maven2/javax/servlet/javax.servlet-api/4.0.1/javax.servlet-api-4.0.1.jar /tmp/servlet-api.jar

RUN mkdir -p /app/build/classes && \
    find src -name "*.java" > /tmp/sources.txt && \
    javac --release 17 -encoding UTF-8 -cp "/app/WebContent/WEB-INF/lib/*:/tmp/servlet-api.jar" -d /app/build/classes @/tmp/sources.txt && \
    mkdir -p /app/WebContent/WEB-INF/classes && \
    cp -r /app/build/classes/* /app/WebContent/WEB-INF/classes/ && \
    cd /app/WebContent && jar -cvf /app/ROOT.war .

# Stage 2: Run on Apache Tomcat 9 (JDK 17)
FROM tomcat:9.0-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=builder /app/ROOT.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["sh", "-c", "sed -i 's/port=\"8080\" protocol=\"HTTP\\/1.1\"/port=\"'\"${PORT:-8080}\"'\" protocol=\"HTTP\\/1.1\" compression=\"on\" compressionMinSize=\"1024\" compressibleMimeType=\"text\\/html,text\\/xml,text\\/plain,text\\/css,application\\/javascript,application\\/json\"/' /usr/local/tomcat/conf/server.xml && exec catalina.sh run"]
