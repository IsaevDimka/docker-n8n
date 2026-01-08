# docker-n8n

This repo contains local environment for m8m project.

### Prerequisites

1. Install [Docker](https://www.docker.com/)
2. Copy [hosts](./etc/hosts) to [your hosts file](https://www.howtogeek.com/howto/27350/beginner-geek-how-to-edit-your-hosts-file/)

#### How to recreate a service?

This is destructive operation! All data volumes will be lost!
```shell
make recreate-service SERVICE=<name>
```
