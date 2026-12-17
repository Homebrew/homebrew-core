class Traefik < Formula
  desc "Modern reverse proxy"
  homepage "https://traefik.io/"
  url "https://github.com/traefik/traefik/releases/download/v3.8.3/traefik-v3.8.3.src.tar.gz"
  sha256 "9d16fbe0c59d93bb009ec42270ec87211a9ebe48e87c35fd3e3f08b0c5bb0bbd"
  license "MIT"
  head "https://github.com/traefik/traefik.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ab5cfca9fb89ac8013417053a51ac4b98662f4955e3a3b41f69da728d10a943c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d774b46475085610e502f127f51e63f60518ef4af69f2d6f6f65cf64daf552b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f008d903f417ce5350a03b1a7bcf53a17ec16e4bf8239e266dc8e723c6596991"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08fbd2cb803b199d89e7b72f1765095a294cce6b7240d71dfa849242e986829b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "af624917dfd967cffa9b602e0c30855391a4cf6e316c8ba37daa50ab2359fc7c"
    sha256 cellar: :any,                 x86_64_linux:      "de3402ecf44572abed4cbc97b4f517022d6e439b6cc3e327baf55fa570f2de0a"
  end

  depends_on "corepack" => :build
  depends_on "go" => :build
  depends_on "node" => :build

  allow_network_access! :test

  def fetch
    ENV["COREPACK_ENABLE_DOWNLOAD_PROMPT"] = "0"
    system "corepack", "enable", "--install-directory", buildpath
    system buildpath/"yarn", "--cwd=webui", "install", "--immutable"
    system "go", "mod", "download"
  end

  def install
    system buildpath/"yarn", "--cwd=webui", "build"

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

    with_test_process(bin/"traefik", "--configfile=#{testpath}/traefik.toml") do
      sleep 8
      cmd_ui = "curl -sIm3 -XGET http://127.0.0.1:#{http_port}/"
      assert_match "404 Not Found", shell_output(cmd_ui)
      sleep 1
      cmd_ui = "curl -sIm3 -XGET http://127.0.0.1:#{ui_port}/dashboard/"
      assert_match "200 OK", shell_output(cmd_ui)

      # Make sure webui assets for dashboard are present at expected destination
      cmd_ui = "curl -XGET http://127.0.0.1:#{ui_port}/dashboard/"
      assert_match "<title>Traefik Proxy</title>", shell_output(cmd_ui)
    end

    assert_match version.to_s, shell_output("#{bin}/traefik version 2>&1")
  end
end
