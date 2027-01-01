# Sally is a KERI-based vLEI verification service; Pages is not a runtime for it.
FROM gleif/keri:1.2.8-rc2

ENV PYTHONUNBUFFERED=1 \
    HOME=/var/lib/sally \
    SALLY_HTTP_PORT=9723

WORKDIR /keripy
RUN pip install --no-cache-dir -e .

COPY . /sally
WORKDIR /sally
RUN pip install --no-cache-dir -r requirements.txt \
    && chmod 0755 /sally/containers/entrypoint.sh \
    && mkdir -p /var/lib/sally

VOLUME ["/var/lib/sally"]
EXPOSE 9723

HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:9723/health', timeout=3)" || exit 1

ENTRYPOINT ["/sally/containers/entrypoint.sh"]
