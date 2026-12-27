FROM nginx:alpine

# Only copy the site, so nothing else in the repo is served
COPY site/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
