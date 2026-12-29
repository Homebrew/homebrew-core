class Frps < Formula
  desc "Server app of fast reverse proxy to expose a local server to the internet"
  homepage "https://github.com/fatedier/frp"
  url "https://github.com/fatedier/frp/archive/refs/tags/v0.73.0.tar.gz"
  sha256 "3ddbe2aadc56d43004a5ac140829731648e14de2fb7e443a00b3e6b3a69060fd"
  license "Apache-2.0"
  head "https://github.com/fatedier/frp.git", branch: "dev"

  bottle do
    manifest_sha256 "8e4741016ccd3fa5a50bd5f4beac0ffe66ad227bcfd68add393b7af212a293dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f19ac187fc8e25780bb9d83f643658b3cbbc124d2d0978149539961b27ac298d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f19ac187fc8e25780bb9d83f643658b3cbbc124d2d0978149539961b27ac298d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f19ac187fc8e25780bb9d83f643658b3cbbc124d2d0978149539961b27ac298d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c132a98cedc34754ddb342d06b5881c88c490b78833bf89faeb3a98812196f2b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b47df885ac1ed5c1a7edc571ce745e9ea2b1b6ffa561cbec49111803aae2a32c"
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
