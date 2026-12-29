class Frpc < Formula
  desc "Client app of fast reverse proxy to expose a local server to the internet"
  homepage "https://github.com/fatedier/frp"
  url "https://github.com/fatedier/frp/archive/refs/tags/v0.73.0.tar.gz"
  sha256 "3ddbe2aadc56d43004a5ac140829731648e14de2fb7e443a00b3e6b3a69060fd"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/fatedier/frp.git", branch: "dev"

  bottle do
    manifest_sha256 "67bb899de27bbcd39259b47fbbc031991f09982b8068fd1c5d3729f2e4eaf2be"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6b1b9f25a9dba78133acd39801a2a6e29577cd6ac23b35ef8db60e993a623f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6b1b9f25a9dba78133acd39801a2a6e29577cd6ac23b35ef8db60e993a623f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6b1b9f25a9dba78133acd39801a2a6e29577cd6ac23b35ef8db60e993a623f3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e71527c7e93a346bc335c7675a7ad929dea9c4f6c3352bc6d4beac894a2e9c48"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "845fc6cb0f9115c34ae38176cc417da166796edc634879001fd27204fe1e77a3"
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
