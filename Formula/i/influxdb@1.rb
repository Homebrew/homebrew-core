class InfluxdbAT1 < Formula
  desc "Time series, events, and metrics database"
  homepage "https://influxdata.com/time-series-platform/influxdb/"
  url "https://github.com/influxdata/influxdb/archive/refs/tags/v1.13.2.tar.gz"
  sha256 "b14af6f3eeb2a81f1fef94f867348d399ee528230fbcc9b947303f3f500ee1f1"
  # 1.x is using MIT license while 1.x and 3.x is using dual license (Apache-2.0/MIT)
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(1(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1390c17f489440f7da3190bfa1acd2639cc9d99da90853ccef70931a8a4b3ca2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "547734fd16584d8a5aec851062d49b2bec94d5345e3f82f8cf930fe516a334bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c99ac93d42f58a9937287ce06f54bd41578dda299142c31467eec9bc1d3805e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "166bb7c6e0dca84a4ff51f2bb4e6ef8f89cfa7b45e8f18cc2e22f9b5216233df"
    sha256 cellar: :any,                 arm64_linux:       "337e6ce73dfd2160f3c1eba64180daf367332750680ad7ec7d95c338025b16f8"
    sha256 cellar: :any,                 x86_64_linux:      "d57fd348fe58b0955af44cc88f0c7d0f0544b5f14902b342b5bb054d3d588e49"
  end

  keg_only :versioned_formula

  depends_on "go" => :build
  depends_on "pkg-config-wrapper" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    gopath = Utils.safe_popen_read("go", "env", "GOPATH").strip
    flux_version = File.read("go.mod")[%r{influxdata/flux v(\d+(?:\.\d+)+)}, 1]
    libflux_manifest = "#{gopath}/pkg/mod/github.com/influxdata/flux@v#{flux_version}/libflux/Cargo.toml"

    system "go", "mod", "download"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", libflux_manifest
  end

  def install
    # Workaround for `error: hiding a lifetime that's elided elsewhere is confusing` with `rust` 1.89+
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

    %w[influxd influx influx_tools influx_inspect].each do |f|
      system "go", "build", *std_go_args(output: bin/f, ldflags: "-X main.version=#{version}"), "./cmd/#{f}"
    end

    etc.install "etc/config.sample.toml" => "influxdb.conf"
    inreplace etc/"influxdb.conf" do |s|
      s.gsub! "/var/lib/influxdb/data", "#{var}/influxdb/data"
      s.gsub! "/var/lib/influxdb/meta", "#{var}/influxdb/meta"
      s.gsub! "/var/lib/influxdb/wal", "#{var}/influxdb/wal"
    end

    (var/"influxdb/data").mkpath
    (var/"influxdb/meta").mkpath
    (var/"influxdb/wal").mkpath
  end

  service do
    run [opt_bin/"influxd", "-config", HOMEBREW_PREFIX/"etc/influxdb.conf"]
    keep_alive true
    working_dir var
    log_path var/"log/influxdb.log"
    error_log_path var/"log/influxdb.log"
  end

  test do
    (testpath/"config.toml").write shell_output("#{bin}/influxd config")
    inreplace testpath/"config.toml" do |s|
      s.gsub! %r{/.*/.influxdb/data}, testpath/"influxdb/data"
      s.gsub! %r{/.*/.influxdb/meta}, testpath/"influxdb/meta"
      s.gsub! %r{/.*/.influxdb/wal}, testpath/"influxdb/wal"
    end

    with_test_process(bin/"influxd", "-config", testpath/"config.toml") do
      sleep 6
      output = shell_output("curl -Is localhost:8086/ping")
      assert_match "X-Influxdb-Version:", output
    end
  end
end
