class Grafana < Formula
  desc "Gorgeous metric visualizations and dashboards for timeseries databases"
  homepage "https://grafana.com"
  url "https://github.com/grafana/grafana/archive/refs/tags/v13.4.1.tar.gz"
  sha256 "e9c0963e8bcb7f8d1fc81b1d1f74a3d001942ffcd10a0abbfcb94ea4c99f8866"
  license "AGPL-3.0-only"
  head "https://github.com/grafana/grafana.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "98e7f7ba4bb1d01821875b963dec1463afcfa782ba049f06939c1926cec07e60"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfc39ac6eeb90e0cb9374a5739705c9ea882b31573cf0a6c6ad1a01c5f0463ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0888d40ded2255a17be217f4da6405d59f6f4929f27fab4a76cbf5e089cb9521"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "860521a63ca6246f109bc1c33f839146ab879ebf43dfa60b98da4a3867d97015"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53d9633a97cde0ef1502fa83cc7b10c4d5603d1a2252e6be772b0777a286529b"
    sha256 cellar: :any,                 x86_64_linux:      "ba8e696f848275448069d0c1036706493eebb12bb5795dc65b1c4600c4b03099"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  uses_from_macos "python" => :build

  on_linux do
    depends_on "fontconfig"
    depends_on "freetype"
    depends_on "zlib-ng-compat"
  end

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    ENV["NODE_OPTIONS"] = "--max-old-space-size=8000"
    ENV["npm_config_build_from_source"] = "true"

    system "go", "mod", "download"
    system "pnpm", "with", "current", "fetch", "--ignore-scripts"
  end

  def install
    ENV["COMMIT_SHA"] = tap.user
    ENV["BUILD_NUMBER"] = revision.to_s
    ENV["NODE_OPTIONS"] = "--max-old-space-size=8000"
    ENV["npm_config_build_from_source"] = "true"

    system "make", "gen-go"
    system "make", "build-backend"

    # Avoid Nx daemon and plugin worker sockets, which the build sandbox blocks
    ENV["NX_DAEMON"] = "false"
    ENV["NX_ISOLATE_PLUGINS"] = "false"
    system "pnpm", "--offline", "with", "current", "build"

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    bin.install buildpath/"bin"/os/arch/"grafana"

    # Require an explicit configuration change to accept remote connections.
    inreplace ["conf/defaults.ini", "conf/sample.ini"], "http_addr =", "http_addr = 127.0.0.1"
    cp "conf/sample.ini", "conf/grafana.ini.example"
    pkgetc.install "conf/sample.ini" => "grafana.ini"
    pkgetc.install "conf/grafana.ini.example"
    pkgshare.install "conf", "public", "tools"

    (var/"log/grafana").mkpath
    (var/"lib/grafana/plugins").mkpath
  end

  service do
    run [opt_bin/"grafana", "server",
         "--config", etc/"grafana/grafana.ini",
         "--homepath", opt_pkgshare,
         "--packaging=brew",
         "cfg:default.paths.logs=#{var}/log/grafana",
         "cfg:default.paths.data=#{var}/lib/grafana",
         "cfg:default.paths.plugins=#{var}/lib/grafana/plugins"]
    keep_alive true
    error_log_path var/"log/grafana-stderr.log"
    log_path var/"log/grafana-stdout.log"
    working_dir var/"lib/grafana"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/grafana --version")

    cp_r pkgshare.children, testpath
    port = free_port
    with_test_process(bin/"grafana", "server", "--homepath", pkgshare,
                      "cfg:server.http_port=#{port}",
                      "cfg:default.paths.data=#{testpath}/data",
                      "cfg:default.paths.logs=#{testpath}/log",
                      "cfg:log.mode=file") do
      sleep 30
      assert_match "ok", shell_output("curl -fs http://localhost:#{port}/api/health")
      assert_match "address=127.0.0.1:#{port}", (testpath/"log/grafana.log").read
    end
  end
end
