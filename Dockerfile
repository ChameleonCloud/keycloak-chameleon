FROM quay.io/keycloak/keycloak:26.8.3-0 AS build

ENV KC_HEALTH_ENABLED=true
ENV KC_FEATURES=token-exchange,admin-fine-grained-authz:v1
ENV KC_DB=mariadb
ENV KC_HTTP_ENABLED=true
ENV KC_HTTP_RELATIVE_PATH=/auth

# Install custom providers
COPY --chown=keycloak ./target/keycloak-chameleon-jar-with-dependencies.jar /opt/keycloak/providers/
RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:26.8.3-0 AS release

COPY --from=build /opt/keycloak/ /opt/keycloak/
WORKDIR /opt/keycloak

ENV KC_HTTP_ENABLED=true
ENV KC_HTTP_RELATIVE_PATH=/auth
ENV KC_DB=mariadb

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]