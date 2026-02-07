FROM alpine:3.19

RUN apk add --no-cache nginx openssl

COPY ./conf/nginx.conf /etc/nginx/nginx.conf

RUN mkdir -p /etc/nginx/http.d/

COPY ./conf/server.conf /etc/nginx/http.d/

RUN mkdir -p /etc/nginx/ssl/

RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/nginx/ssl/inception.key -out /etc/nginx/ssl/inception.crt -subj "/C=FR/ST=Paris/L=Paris/O=MyOrg/CN=sanaggar.42.fr"

COPY ./conf/sanaggar.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/sanaggar.sh

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/sanaggar.sh"]
