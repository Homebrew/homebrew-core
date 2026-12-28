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
    manifest_sha256 "83cdc86fd2320922c8cb23a6f6a677862dc9180b559883dd884adad5ec8f5528"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0aa6ccdea2b12f31927ee84b06b4f4fd4076350b4004333b09144bc365aadf0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e82d81d9efb26c9e3cbd356d426d51dd9ae957b69bb50ea6add35a3aee2cce4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40966f6430e06cf66fa6c15409394b26fda9711c33eac60916328317c019b8f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd1d73da2e8b2d76c7817a84dad0d326a592700e69fdd192c51185d8e0741545"
    sha256 cellar: :any,                 x86_64_linux:      "117bceb7895c8468e40b0ebf3fdbfbbda183e3d66eae99cdc7d8f2a7a146c557"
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
