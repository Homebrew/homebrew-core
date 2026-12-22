class Frps < Formula
  desc "Server app of fast reverse proxy to expose a local server to the internet"
  homepage "https://github.com/fatedier/frp"
  url "https://github.com/fatedier/frp/archive/refs/tags/v0.72.1.tar.gz"
  sha256 "9fcf620b4c56e2e6d5249ac771aa663cd41008c0de0dc63dbc24a3f891a48de1"
  license "Apache-2.0"
  head "https://github.com/fatedier/frp.git", branch: "dev"

  bottle do
    manifest_sha256 "2b3c740905f622cf16bf01ae7abac6920ef268b0db5ff71a8faad6d6a5d104d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eaff67b3a3cac3dc445f3a683774229c54efcb39a2a8decd31e7eff410bb964e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaff67b3a3cac3dc445f3a683774229c54efcb39a2a8decd31e7eff410bb964e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eaff67b3a3cac3dc445f3a683774229c54efcb39a2a8decd31e7eff410bb964e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3765ee155418931d75b4c27fac1b7da9842c37a88701c189dea89f2487530f30"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6782714b10fa5699351fa5276b269d878d54322debc12f5040412f03ea500f2f"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "web/frps" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    cd "web/frps" do
      system "npm", "run", "build-only"
    end

    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(tags: "frps"), "./cmd/frps"

    (etc/"frp").install "conf/frps.toml"

    generate_completions_from_executable(bin/"frps", "completion")
  end

  service do
    run [opt_bin/"frps", "-c", etc/"frp/frps.toml"]
    keep_alive true
    error_log_path var/"log/frps.log"
    log_path var/"log/frps.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/frps -v")
    assert_match "Flags", shell_output("#{bin}/frps --help")

    read, write = IO.pipe
    with_test_process(bin/"frps", out: write) do
      sleep 3

      output = read.gets
      assert_match "frps uses command line arguments for config", output
    end
  end
end
