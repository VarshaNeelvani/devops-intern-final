FROM nginx:1.27-alpine

ARG BUILD_SHA=local

COPY nginx.conf /etc/nginx/nginx.conf

COPY index.html /usr/share/nginx/html/index.html

RUN sed -i "s/BUILD_ID_PLACEHOLDER/${BUILD_SHA}/g" /usr/share/nginx/html/index.html

# Create temporary directories required by NGINX
RUN mkdir -p /tmp/client_temp /tmp/proxy_temp /tmp/fastcgi_temp /tmp/uwsgi_temp /tmp/scgi_temp \
    && chown -R nginx:nginx /usr/share/nginx/html /tmp

# Run NGINX as a non-root user
USER nginx

EXPOSE 8080

# Check whether NGINX is healthy
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1

# Start NGINX in the foreground
CMD ["nginx", "-g", "daemon off;"]