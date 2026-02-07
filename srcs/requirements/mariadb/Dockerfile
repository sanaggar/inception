FROM alpine:3.19

RUN apk update && apk add --no-cache mariadb mariadb-client gettext

COPY ./conf/my.cnf /etc/my.cnf
COPY ./conf/init.sql /docker-entrypoint-initdb.d/init.sql
COPY ./conf/sanaggar.sh /usr/local/bin/sanaggar.sh

RUN mkdir -p /run/mysqld && \
    mkdir -p /var/lib/mysql && \
    chown -R mysql:mysql /run/mysqld /var/lib/mysql && \
    chown -R mysql:mysql /docker-entrypoint-initdb.d

RUN chmod +x /usr/local/bin/sanaggar.sh

EXPOSE 3306

CMD ["/usr/local/bin/sanaggar.sh"]
