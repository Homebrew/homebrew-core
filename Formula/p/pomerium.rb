class Pomerium < Formula
  desc "Identity and context-aware access proxy"
  homepage "https://www.pomerium.com"
  url "https://github.com/pomerium/pomerium/archive/refs/tags/v0.34.4.tar.gz"
  sha256 "e80670992cce6a31403aeaa94a3cbf39258e2a56763e10ed12ebd14c0c5f67d4"
  license "Apache-2.0"
  head "https://github.com/pomerium/pomerium.git", branch: "main"

  bottle do
    manifest_sha256 "49291d1108c7db2e48ff8a20eaf977cf5b4363147646cd596cbf91e9d9187f2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e38683f5f19442699553bb7227dd364165ad59af7c9755db68f0f00e837e5354"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "508506d1c74f3479c6e13bdfd21ff5142b557a98d825e285a140431eb4c05b5a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5001a558fa26c2a94e67b655a6fba7fa803165a7a2d9d7e5d2b8e19353df17a8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1c2531b55aaeb681da7845261b01e9c1477c13a16d9f4680c8d48ad474fc8725"
    sha256 cellar: :any,                 x86_64_linux:      "1b6a5abaa96825bf5a158adb92ba8786bd29b378d232509577c138e57e5aa5a0"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  # Upstream dropped darwin x86_64 support in 0.33.0
  # https://github.com/pomerium/pomerium/pull/6141
  on_macos do
    depends_on arch: :arm64
  end

  # `test do` block runs a local HTTP server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    system "make", "get-envoy"
    cd "ui" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
  end

  def install
    cd "ui" do
      system "npm", "--offline", "run", "build"
    end

    ldflags = %W[
      -X github.com/pomerium/pomerium/internal/version.Version=#{version}
      -X github.com/pomerium/pomerium/internal/version.GitCommit=v#{version}
      -X github.com/pomerium/pomerium/internal/version.ProjectName=pomerium
      -X github.com/pomerium/pomerium/internal/version.ProjectURL=github.com/pomerium/pomerium
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pomerium"
  end

  service do
    run [opt_bin/"pomerium", "--config", etc/"pomerium.yaml"]
    keep_alive true
    working_dir HOMEBREW_PREFIX
    log_path var/"log/pomerium.log"
    error_log_path var/"log/pomerium.log"
  end

  test do
    port = free_port

    (testpath/"config.yaml").write <<~YAML
      insecure_server: true
      address: "127.0.0.1:#{port}"
      routes:
        - from: http://127.0.0.1:#{port}
          allow_public_unauthenticated_access: true
          response:
            status: 200
            body: "plain text"
    YAML

    with_test_process(bin/"pomerium", "--config", testpath/"config.yaml", signal: "INT") do
      sleep 10
      assert_match "OK", shell_output("curl -s http://127.0.0.1:#{port}/healthz")
      assert_match "plain text", shell_output("curl -s http://127.0.0.1:#{port}")
      assert_match version.to_s, shell_output("#{bin}/pomerium --version")
    end
  end
end
