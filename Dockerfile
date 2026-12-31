FROM tomcat:9.0-jdk8-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY ExploreMalaysiaWithKamini/web /usr/local/tomcat/webapps/ROOT
COPY ExploreMalaysiaWithKamini/src/java /tmp/src
RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
 && javac -encoding UTF-8 -cp "/usr/local/tomcat/lib/*" \
    -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes $(find /tmp/src -name '*.java')
EXPOSE 8080
CMD ["catalina.sh", "run"]