FROM ghcr.io/hkuds/deeptutor:1.7.5

# The upstream entrypoint stays in charge (it chowns /app/data, renders the
# runtime settings and starts supervisord with the API and the web app). This
# wrapper runs first: it checks the volume and the admin variables, and on the
# first boot writes an enabled auth.json so nobody can claim the instance.
COPY railway-entrypoint.sh railway-notice.py /railway/
ENTRYPOINT ["/bin/bash", "/railway/railway-entrypoint.sh"]
