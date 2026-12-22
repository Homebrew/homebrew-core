class InfluxdbAT2 < Formula
  desc "Time series, events, and metrics database"
  homepage "https://influxdata.com/time-series-platform/influxdb/"
  url "https://github.com/influxdata/influxdb.git",
      tag:      "v2.10.3",
      revision: "1f52cb7148ecb476e6b0a9f9969b14334cf99238"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(2(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1048a7c0519a9588f028673909ffede6bd4b6bb78f62c8862c86049ea05955a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1431f1245cddf06f47ad3bc6ed865ef2008d844ae9202462da41afb96d85cbc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "334fc486140240cb8176cb79c1b7876911b27eff28f5a84893b1ace04bf9fb82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "07846a070ba4c6bbe686202da97a4ac63c6fa1e9280ae676e5f4c819386642a5"
    sha256 cellar: :any,                 arm64_linux:       "493b7c1a42c9159cde375b5dc33ffbbef998faf6aab1efa48095551c8e3f95ff"
    sha256 cellar: :any,                 x86_64_linux:      "8e5f028a311809384e9839f7525e3123ed521c61f66260e38a32df2066c555af"
  end

  keg_only :versioned_formula

  depends_on "breezy" => :build
  depends_on "go" => :build
  depends_on "pkg-config-wrapper" => :build
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  # NOTE: The version/URL here is specified in scripts/fetch-ui-assets.sh in influxdb.
  # If you're upgrading to a newer influxdb version, check to see if this needs upgraded too.
  resource "ui-assets" do
    url "https://github.com/influxdata/ui/releases/download/OSS-v2.10.0/build.tar.gz"
    sha256 "5f713c66800ff818a15ab450b0004ae0c74e170c638d9001916e8324d57d17a9"

    livecheck do
      url "https://raw.githubusercontent.com/influxdata/influxdb/v#{LATEST_VERSION}/scripts/fetch-ui-assets.sh"
      regex(/UI_RELEASE=["']?OSS[._-]v?(\d+(?:\.\d+)+)["']?$/i)
    end
  end

  allow_network_access! :test

  def fetch
    gopath = Utils.safe_popen_read("go", "env", "GOPATH").strip
    flux_version = File.read("go.mod")[%r{influxdata/flux v(\d+(?:\.\d+)+)}, 1]
    libflux_manifest = "#{gopath}/pkg/mod/github.com/influxdata/flux@v#{flux_version}/libflux/Cargo.toml"

    system "go", "mod", "download"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", libflux_manifest
    system "make", "static/data/swagger.json"
  end

  def install
    # Workaround for `error: hiding a lifetime that's elided elsewhere is confusing` with `rust` 1.89+
    # Issue ref: https://github.com/influxdata/flux/issues/5559
    ENV.append_to_rustflags "--allow dead_code --allow mismatched_lifetime_syntaxes"

    # Workaround to avoid patchelf corruption when cgo is required (for flux)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["OBJCOPY"] = Formula["rust"].dep("llvm").opt_bin/"llvm-objcopy" if OS.mac?
    ENV["PKG_CONFIG"] = formula_opt_bin("pkg-config-wrapper")/"pkg-config-wrapper"

    # Extract pre-build UI resources to the location expected by go-bindata.
    resource("ui-assets").stage(buildpath/"static/data/build")
    # Embed UI files into the Go source code.
    system "make", "generate-web-assets"

    # Build the server.
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{Utils.git_short_head(length: 10)}
      -X main.date=#{time.iso8601}
    ]
    tags = %w[
      assets
      sqlite_foreign_keys
      sqlite_json
    ]

    system "go", "build", *std_go_args(output: bin/"influxd", ldflags:, tags:), "./cmd/influxd"

    data = var/"lib/influxdb2"
    data.mkpath

    # Generate default config file.
    config = buildpath/"config.yml"
    config.write Utils.safe_popen_read(bin/"influxd", "print-config",
                                       "--bolt-path=#{data}/influxdb.bolt",
                                       "--engine-path=#{data}/engine")
    (etc/"influxdb2").install config

    # Create directory for DB stdout+stderr logs.
    (var/"log/influxdb2").mkpath
  end

  def caveats
    <<~EOS
      This formula does not contain command-line interface; to install it, run:
        brew install influxdb-cli
    EOS
  end

  service do
    run opt_bin/"influxd"
    keep_alive true
    working_dir HOMEBREW_PREFIX
    log_path var/"log/influxdb2/influxd_output.log"
    error_log_path var/"log/influxdb2/influxd_output.log"
    environment_variables INFLUXD_CONFIG_PATH: etc/"influxdb2/config.yml"
  end

  test do
    influxd_port = free_port
    influx_host = "http://localhost:#{influxd_port}"
    ENV["INFLUX_HOST"] = influx_host

    args = %W[
      --bolt-path=#{testpath}/influxd.bolt
      --engine-path=#{testpath}/engine
      --http-bind-address=:#{influxd_port}
      --log-level=error
    ]
    with_test_process(bin/"influxd", *args) do
      sleep 30

      # Check that the server has properly bundled UI assets and serves them as HTML.
      curl_output = shell_output("curl --silent --head #{influx_host}")
      assert_match "200 OK", curl_output
      assert_match "text/html", curl_output
    end
  end
end
