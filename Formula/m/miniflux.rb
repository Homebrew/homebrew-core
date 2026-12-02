class Miniflux < Formula
  desc "Minimalist and opinionated feed reader"
  homepage "https://miniflux.app"
  url "https://github.com/miniflux/v2/archive/refs/tags/2.3.6.tar.gz"
  sha256 "b1d3d1d800402cfe2d9d2d20a037d6c7ff16301f747c0a117f3f12008d71eefc"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "89d2bcb958077c0ef181cf854a5b0a66fa068b8321131db09526f5fa92a9a653"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5476334c90b99a73ec3f4d18dd840d6008b7284064b639d1a84457ac71ab0d7b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88af44eaa3d17126554f307139e0a21de51923081ab22a1a4546ff66cac08af3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6d79916238c4822fc0142f8e64569b889d6b70ba8a840811909d00f38320659"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e525b1dce361e1ca9dc2c5e4d3886c0d80c91f6d899e147533a643a9f8dd4ca"
    sha256 cellar: :any,                 x86_64_linux:      "d09cd9bc5a62b352cd97b6cfd9c7fc572bb5bdf8f4220d61fc19a3fa2254ac49"
  end

  depends_on "go" => :build
  depends_on "postgresql@19" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X miniflux.app/v2/internal/version.Version=#{version}
      -X miniflux.app/v2/internal/version.Commit=#{tap.user}
      -X miniflux.app/v2/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"miniflux", "-c", etc/"miniflux.conf"]
    keep_alive true
    error_log_path var/"log/miniflux.log"
    log_path var/"log/miniflux.log"
    working_dir var
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = datadir = testpath/"postgres"

    miniflux_addr = "127.0.0.1:#{free_port}"
    pg_port = free_port
    pg_bin = dep("postgresql").opt_bin
    pg_ctl = pg_bin/"pg_ctl"

    (testpath/"miniflux.conf").write <<~CONF
      DATABASE_URL=postgres://localhost:#{pg_port}/miniflux_test?sslmode=disable
      ADMIN_USERNAME=admin
      ADMIN_PASSWORD=test123
      CREATE_ADMIN=1
      RUN_MIGRATIONS=1
      LOG_LEVEL=debug
      LISTEN_ADDR=#{miniflux_addr}
    CONF

    system pg_ctl, "init", "--options=-c port=#{pg_port} -c unix_socket_directories=#{datadir}"
    system pg_ctl, "start", "--log=#{testpath}/postgres.log"
    begin
      system pg_bin/"createdb", "-h", datadir, "-p", pg_port.to_s, "miniflux_test"
      with_test_process(bin/"miniflux", "-c", testpath/"miniflux.conf") do
        output = shell_output("curl --silent --retry 5 --retry-connrefused http://#{miniflux_addr}/healthcheck")
        assert_equal "OK", output
      end
    ensure
      system pg_ctl, "stop"
    end
  end
end
