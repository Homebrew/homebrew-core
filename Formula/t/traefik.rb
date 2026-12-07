class Traefik < Formula
  desc "Modern reverse proxy"
  homepage "https://traefik.io/"
  url "https://github.com/traefik/traefik/releases/download/v3.8.1/traefik-v3.8.1.src.tar.gz"
  sha256 "1643f6e1443c72b920b2e1860d7d07d811a80cddd3a2c9b5789e40753fe98478"
  license "MIT"
  head "https://github.com/traefik/traefik.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bb983641c3b457e81f51f89827e6ac55783f1c784933616a7cbb024d38ca5f95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d62a397293e78b806174b6bec7e5a513188ab1ee07d05ff895d312f5590870b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3da95140b3352dc633f6fa1901853b94c2532fe0d73eb3bf739e315156dc2a65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "117df04a477c5afabdd3560f31c7d51c0126b252ce55d4abeeeda7d92401b6fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a1969b4a638ce9e474027a22dd415de4b088a6a7638862efed7ba4e5e478e63"
    sha256 cellar: :any,                 x86_64_linux:      "b7e4a2a6ffb999f43aed24a6f45a5b2a2f1a65e726e0956c16f01caff1aa3ed5"
  end

  depends_on "corepack" => :build
  depends_on "go" => :build
  depends_on "node" => :build

  def install
    ENV["COREPACK_ENABLE_DOWNLOAD_PROMPT"] = "0"

    system "corepack", "enable", "--install-directory", buildpath

    cd "webui" do
      system buildpath/"yarn", "install"
      system buildpath/"yarn", "build"
    end

    ldflags = %W[-X github.com/traefik/traefik/v#{version.major}/pkg/version.Version=#{version}]
    system "go", "generate"
    system "go", "build", *std_go_args(ldflags:), "./cmd/traefik"
  end

  service do
    run [opt_bin/"traefik", "--configfile=#{etc}/traefik/traefik.toml"]
    keep_alive false
    working_dir var
    log_path var/"log/traefik.log"
    error_log_path var/"log/traefik.log"
  end

  test do
    ui_port = free_port
    http_port = free_port

    (testpath/"traefik.toml").write <<~TOML
      [entryPoints]
        [entryPoints.http]
          address = ":#{http_port}"
        [entryPoints.traefik]
          address = ":#{ui_port}"
      [api]
        insecure = true
        dashboard = true
    TOML

    begin
      pid = fork do
        exec bin/"traefik", "--configfile=#{testpath}/traefik.toml"
      end
      sleep 8
      cmd_ui = "curl -sIm3 -XGET http://127.0.0.1:#{http_port}/"
      assert_match "404 Not Found", shell_output(cmd_ui)
      sleep 1
      cmd_ui = "curl -sIm3 -XGET http://127.0.0.1:#{ui_port}/dashboard/"
      assert_match "200 OK", shell_output(cmd_ui)

      # Make sure webui assets for dashboard are present at expected destination
      cmd_ui = "curl -XGET http://127.0.0.1:#{ui_port}/dashboard/"
      assert_match "<title>Traefik Proxy</title>", shell_output(cmd_ui)
    ensure
      Process.kill(9, pid)
      Process.wait(pid)
    end

    assert_match version.to_s, shell_output("#{bin}/traefik version 2>&1")
  end
end
