class Grafana < Formula
  desc "Gorgeous metric visualizations and dashboards for timeseries databases"
  homepage "https://grafana.com"
  url "https://github.com/grafana/grafana/archive/refs/tags/v13.4.0.tar.gz"
  sha256 "b1e8b23b2e5cfdc5979d122f305951803ae600c648f084f6d212461abe5d2b51"
  license "AGPL-3.0-only"
  head "https://github.com/grafana/grafana.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c249fdff70442466b4620f812523be90ec56913993d125ba3827294dd885f149"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f67f5b90cfbc77f3e9be4cf8befe6418bdb763af2bb0c4be431b7a90131573c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "847c6b050b65cd841ef6401a3f2ee4e9fc0aa44a34a1c29500a09dbc4893c2f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5af03ab6ec6877a61f0b573325dae7b23f59d8e3156fb6361da153b26df57ddf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ae7b11eea02b118bd2508f74653b1c1ea851b530f3b8bb1f77aab13fd71ea372"
    sha256 cellar: :any,                 x86_64_linux:      "e407cf23a1e1747ea1c06e2d6c1d7584c115ca67fd48ad8fca8c588a9be585d5"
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
