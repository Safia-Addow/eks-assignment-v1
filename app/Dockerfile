# Stage 1: Prepare application files
FROM alpine:3.22 AS app

WORKDIR /app

COPY index.html ./
COPY favicon.ico ./
COPY js/ ./js/
COPY meta/ ./meta/
COPY style/ ./style/


# Stage 2: NGINX runtime
FROM nginx:alpine

RUN apk upgrade --no-cache

# Create a dedicated non-root user
RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

# Remove the default NGINX configuration
RUN rm /etc/nginx/conf.d/default.conf

# Copy our NGINX configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Copy only the application files from the first stage
COPY --from=app /app/ /usr/share/nginx/html/

# Give the non-root user access to required files
RUN chown -R appuser:appgroup \
        /usr/share/nginx/html \
        /var/cache/nginx

# Run as non-root
USER appuser

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]