FROM alpine:3.19

WORKDIR /var/www/html

COPY ./conf/sanaggar.sh /usr/local/bin/sanaggar.sh

RUN chmod +x /usr/local/bin/sanaggar.sh

COPY ./conf/www.conf /etc/php83/php-fpm.d/

RUN chmod 644 /etc/php83/php-fpm.d/www.conf

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/sanaggar.sh"]
