class Teslamate < Formula
  desc "Self-hosted data logger for your Tesla"
  homepage "https://docs.teslamate.org"
  url "https://github.com/teslamate-org/teslamate/archive/refs/tags/v4.6.0.tar.gz"
  sha256 "49094c34c9c583af844edff53fa20c62a6f12fcdba3dd34ad7357dd7f547da01"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "be3d495af9b9a6f4fa0310870c203e73e266fbd5e107db1af313915edff9bac1"
    sha256 cellar: :any, arm64_golden_gate: "9777ee9d962a91db7e662ac39ccacd635119e88590b86d67f69ab90438a2a44e"
    sha256 cellar: :any, arm64_tahoe:       "1b4a7385f9e44b01f76c80eb2daaabfb3a4885507fc27f3ee65f9c8821d355a9"
    sha256 cellar: :any, arm64_sequoia:     "385ab9b63a39a729b04f465f3c70e112c1b7475ef5191d68088d56df83399bc4"
    sha256 cellar: :any, arm64_linux:       "360247ee80f183c5f42458dea27e9219cac33f39f2f69703eaee80d3289d4baa"
    sha256 cellar: :any, x86_64_linux:      "a1b89659e04ae3ed831e179bca2ceb0ba4f89987726632188a0c0d5c4024a4ed"
  end

  depends_on "elixir" => :build
  depends_on "erlang" => :build
  depends_on "node" => :build
  depends_on "postgresql@19" => :test
  depends_on "openssl@4"

  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    cd "elixir" do
      system "mix", "local.hex", "--force"
      system "mix", "local.rebar", "--force"
      system "mix", "deps.get", "--only", "prod"
      system "npm", "install", "--prefix", "./assets", *std_npm_args(prefix: false)
    end
  end

  def install
    ENV["MIX_ENV"] = "prod"
    ENV["MIX_OS_CONCURRENCY_LOCK"] = "0"

    # See https://docs.teslamate.org/docs/installation/unsupported/debian
    cd "elixir" do
      system "npm", "run", "deploy", "--prefix", "./assets"
      system "mix", "do", "phx.digest,", "release", "--overwrite"
      libexec.install Dir["_build/prod/rel/teslamate/*"]
    end

    touch "teslamate.env"
    etc.install "teslamate.env"
    bin.install_symlink libexec/"bin/teslamate"

    # Corresponds to https://github.com/teslamate-org/teslamate/blob/main/entrypoint.sh
    (bin/"teslamate_brew_services").write <<~BASH
      #!/bin/bash
      set -e
      source #{etc}/teslamate.env
      #{bin}/teslamate eval "TeslaMate.Release.migrate"
      exec #{bin}/teslamate start
    BASH

    # Use brewed ca-certificates PEM file instead of the bundled copy
    cacerts = libexec.glob("lib/castore-*/priv/cacerts.pem").fetch(0)
    rm cacerts
    cacerts.make_relative_symlink Formula["openssl@4"].pkgetc/"cert.pem"
  end

  service do
    run opt_bin/"teslamate_brew_services"
    keep_alive true
    log_path var/"log/teslamate.log"
    error_log_path var/"log/teslamate.log"
    working_dir var
  end

  test do
    ENV["LC_ALL"] = "C"

    pg_port = free_port
    pg_bin = dep("postgresql").opt_bin
    pg_ctl = pg_bin/"pg_ctl"
    datadir = testpath/"postgres"
    system pg_ctl, "init", "-D", datadir

    (datadir/"postgresql.conf").write <<~EOS, mode: "a+"
      port = #{pg_port}
      unix_socket_directories = '#{datadir}'
    EOS

    system pg_ctl, "start", "-D", datadir, "-l", testpath/"postgres.log"
    begin
      system pg_bin/"createdb", "-h", datadir, "-p", pg_port.to_s, "teslamate"
      system pg_bin/"createuser", "-h", datadir, "-p", pg_port.to_s, "-s", "teslamate"

      # Run Teslamate with the test database
      ENV["DATABASE_USER"] = "teslamate"
      ENV["DATABASE_PASS"] = ""
      ENV["DATABASE_NAME"] = "teslamate"
      ENV["DATABASE_HOST"] = "127.0.0.1"
      ENV["DATABASE_PORT"] = pg_port.to_s
      ENV["DISABLE_MQTT"] = "true"

      log_file = testpath/"teslamate_test.log"
      endpoint_message = "Access TeslaMateWeb.Endpoint at http://localhost"

      File.open(log_file, "w") do |file|
        pid = spawn(opt_bin/"teslamate_brew_services", out: file, err: file)
        sleep 1 until log_file.read.include?(endpoint_message)
        system opt_bin/"teslamate", "stop"
        Process.kill("KILL", pid)
        Process.wait(pid)
      end
      assert_match endpoint_message, log_file.read
    ensure
      system pg_ctl, "stop", "-D", datadir
    end
  end
end
