FROM alpine:3.25
RUN apk upgrade --no-cache && apk add --no-cache nginx \
 && ln -sf /dev/stdout /var/log/nginx/access.log && ln -sf /dev/stderr /var/log/nginx/error.log \
 && chown -R nginx:nginx /run/nginx /var/lib/nginx
COPY nginx.conf /etc/nginx/http.d/default.conf
COPY site/ /usr/share/nginx/html/
USER nginx
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
