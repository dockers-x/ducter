# Ducter container

Run Ducter as a headless Home on Linux amd64. This Debian image packages the upstream Linux executable after verifying its release checksum. The workflow checks for the latest stable release every six hours and publishes a matching tag to `ghcr.io/dockers-x/ducter`. [Upstream](https://github.com/wey-gu/ducter)

```sh
docker run -d --name ducter --restart unless-stopped \
  -p 127.0.0.1:8080:8080 \
  -e DUCTER_PUBLIC_URL=https://ducter.example.com \
  -v ducter-data:/home/ducter/.ducter \
  ghcr.io/dockers-x/ducter:0.1.154
docker exec ducter ducter pair
```

Point your HTTPS reverse proxy at `127.0.0.1:8080` and forward the original host and WebSocket upgrades. Open the pairing link on a phone or browser. Run `ducter worker` on each separate computer that will execute tasks. Those computers use their own Agent installations and credentials. [Upstream deployment guide](https://github.com/wey-gu/ducter/tree/main/skills/ducter-deploy)

The LazyCat package and store workflow live in [lazycat-contrib/ducter-lzcapp](https://github.com/lazycat-contrib/ducter-lzcapp).

The workflow records the latest check and its result in `.workflows/last-check.tsv`. Each verified image digest is recorded in `.workflows/update-history.tsv` with its upstream release and workflow run.
