FROM ruby:4.0.2 AS build
WORKDIR /opt/buffy
RUN apt-get update --yes --quiet \
  && apt-get install --yes --quiet --no-install-recommends libgit2-dev cmake pkg-config
COPY Gemfile* ./
RUN bundle install

FROM ruby:4.0.2 AS runtime
WORKDIR /opt/buffy
RUN apt-get update --yes --quiet \
  && apt-get install --yes --quiet --no-install-recommends cloc \
  && rm -rf /var/lib/apt/lists/*
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY app app
COPY config.ru Gemfile* puma-config.rb ./
COPY config config
ENV RACK_ENV=production
EXPOSE 3000
CMD ["bundle", "exec", "puma", "-C", "puma-config.rb"]
