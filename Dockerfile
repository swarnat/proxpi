FROM python:3.14-alpine

RUN \
    --mount=type=cache,target=/root/.cache/pip \
    --mount=source=app.requirements.txt,target=/mnt/src/app.requirements.txt \
    uname -a && cat /etc/issue && python --version && pip --version \
 && pip install --no-deps --requirement /mnt/src/app.requirements.txt \
 && pip list

RUN mkdir -p /srv/proxpi

COPY src/proxpi /srv/proxpi/src/proxpi

ENV PYTHONPATH=/srv/proxpi/src

ENTRYPOINT [ \
    "gunicorn", \
    "--preload", \
    "--access-logfile", "-", \
    "--access-logformat", "%(h)s \"%(r)s\" %(s)s %(b)s %(M)dms", \
    "--logger-class", "proxpi.server._GunicornLogger", \
    "proxpi.server:app" \
]
CMD ["--bind", "0.0.0.0:5000", "--threads", "2", "--no-control-socket"]