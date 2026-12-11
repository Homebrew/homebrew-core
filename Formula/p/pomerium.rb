class Pomerium < Formula
  desc "Identity and context-aware access proxy"
  homepage "https://www.pomerium.com"
  url "https://github.com/pomerium/pomerium/archive/refs/tags/v0.34.3.tar.gz"
  sha256 "7b4e5638e7af90a5dd16c6814c324671fea98ba46775d9e4eca70f13856d2e5a"
  license "Apache-2.0"
  head "https://github.com/pomerium/pomerium.git", branch: "main"

  bottle do
    manifest_sha256 "d3c019425a05ae17a1e415695327a5519976a267b3b034c3b2d4df9ea9a2f4f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7d026d6d55f656054b9482a8ec8c19ec4007708d4da7142ba1898bb5f814963"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3fb2c504f83dd039d0ae84074fd6f69be6a136ebc63f0fb46ac21772c690fd5a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b28c1d5c24e85a81c1b133f326f6689a07170c12e81af9d5c25b0415f28b2931"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b828626e4c561a2eaaf9a82018b44b6d153b4961f2705b041e3b001f4a0ec71"
    sha256 cellar: :any,                 x86_64_linux:      "2e5996cfc4bce9a885aa4f5f6efe5e472bb8d04e0ebf2897b6990acc2c0de245"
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
