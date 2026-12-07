FROM python:3.12-slim
ENV FLASK_APP=counter.py
ENV FLASK_RUN_HOST=0.0.0.0
ENV FLASK_DEBUG=True
RUN pip install flask && pip install redis
RUN useradd -m appuser
USER appuser
WORKDIR /src
# COPY src /src
# ENTRYPOINT ["flask", "run"]
