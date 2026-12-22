class Frpc < Formula
  desc "Client app of fast reverse proxy to expose a local server to the internet"
  homepage "https://github.com/fatedier/frp"
  url "https://github.com/fatedier/frp/archive/refs/tags/v0.72.1.tar.gz"
  sha256 "9fcf620b4c56e2e6d5249ac771aa663cd41008c0de0dc63dbc24a3f891a48de1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/fatedier/frp.git", branch: "dev"

  bottle do
    manifest_sha256 "20f5c815aa7aadce4e4c41d778881183c9138dafc1be9299c3add556f49636ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "24a0547c95d4878884fbeb6e6108dba7ce31149ad89e0d8ddd8fa68c8b5aa811"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24a0547c95d4878884fbeb6e6108dba7ce31149ad89e0d8ddd8fa68c8b5aa811"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24a0547c95d4878884fbeb6e6108dba7ce31149ad89e0d8ddd8fa68c8b5aa811"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c51fe2f43cb38f4df83e1e2069a81f90ca1727921c08ee216f497e0877c00bf1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3c494a787f80f915414103a9d42c3326e81de622f94a8997a989b958de746001"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    cd "web/frpc" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
  end

  def install
    cd "web/frpc" do
      system "npm", "--offline", "run", "build-only"
    end

    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(tags: "frpc"), "./cmd/frpc"
    (etc/"frp").install "conf/frpc.toml"

    generate_completions_from_executable(bin/"frpc", "completion")
  end

  service do
    run [opt_bin/"frpc", "-c", etc/"frp/frpc.toml"]
    keep_alive true
    error_log_path var/"log/frpc.log"
    log_path var/"log/frpc.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/frpc -v")
    assert_match "Commands", shell_output("#{bin}/frpc help")
    assert_match "name should not be empty", shell_output("#{bin}/frpc http", 1)
  end
end
