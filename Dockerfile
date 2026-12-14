FROM ruby:3.3-slim
WORKDIR /app
COPY lib ./lib
COPY exe ./exe
RUN useradd --create-home --uid 10001 cryo
USER cryo
ENTRYPOINT ["ruby", "exe/cryo-ruby"]
CMD ["health"]
