# Certificates for the local offline edge (optional)

Locally the offline edge (`forms-flow-edge-ee`, Envoy) runs on **plain HTTP** by
default (`OFFLINE_EDGE_TLS=false`): the browser and Envoy are on the same
computer, so no certificate is needed. Set `OFFLINE_EDGE_URL=http://localhost:8443`
(or the port you set in `OFFLINE_EDGE_PORT`).

Use HTTPS locally only when you test from a phone or another computer, or
want to test exactly like production:

1. Install [mkcert](https://github.com/FiloSottile/mkcert) and run
   `mkcert -install` once. It makes a local certificate authority that this
   computer's browsers trust, so there is no certificate warning.
2. From the `docker-compose` folder, make the two files here (add your
   computer's network address if a phone will connect):

   ```bash
   mkcert -cert-file configuration/envoy/certs/tls.crt -key-file configuration/envoy/certs/tls.key localhost 127.0.0.1
   ```

3. In your `.env` file: `OFFLINE_EDGE_TLS=true` and
   `OFFLINE_EDGE_URL=https://localhost:8443`, then recreate
   `forms-flow-edge-ee` and `forms-flow-web`.

A phone trusts the certificate only after mkcert's root certificate is
installed on it (`mkcert -CAROOT` shows where it is).

The files in this folder are never committed (`.gitignore`).
