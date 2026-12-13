class GoHassAgent < Formula
  desc "Native Home Assistant agent for desktop/laptop devices"
  homepage "https://github.com/joshuar/go-hass-agent"
  url "https://github.com/joshuar/go-hass-agent/archive/refs/tags/v14.19.1.tar.gz"
  sha256 "91e1f0757e66bbc67eab0784eec4543ed9044a3aee966c7c7e791581918449ae"
  license "MIT"

  bottle do
    manifest_sha256 "6d933179dfcc482a3e6c2398e9f1d7078d3a6c7f9fc1c417aa8e978351a7facf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9673a649eeb31c3c2687501100f462e1e1692be52c7be4c191618afb86fa73f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec20da0ef5d63990bd2279b6a6b731c03e02ef7856ba811e29a980f15915ca0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ab4afc3b6e2c7fb13ce2cb5e072a03a2772c8adc3055ddd20684e81230d3b68c"
    sha256 cellar: :any,                 arm64_linux:       "4b5dbf772e96acfb556900269b4bd7656a1f0f24b364e5f6f7dc651eae63129b"
    sha256 cellar: :any,                 x86_64_linux:      "fd9ca962b53a673e0a33e0dbc6774f4b4a1ba182f9604bcf879361fbde438e65"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  allow_network_access! :test

  def fetch
    system "npm", "ci", *std_npm_args(prefix: false)
    system "go", "mod", "download"
  end

  def install
    system "npm", "run", "build:js"
    system "npm", "run", "build:css"
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[-X github.com/joshuar/go-hass-agent/config.AppVersion=#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"go-hass-agent")
  end

  service do
    run [opt_bin/"go-hass-agent", "run"]
    keep_alive true
    working_dir var
    log_path var/"log/go-hass-agent.log"
    error_log_path var/"log/go-hass-agent.log"
  end

  test do
    # test UI load, primarily
    port = free_port
    hostname = "127.0.0.1"
    addr = "http://#{hostname}:#{port}"
    with_test_process(bin/"go-hass-agent", "run", "--server-port=#{port}", "--server-hostname=#{hostname}") do
      sleep 3
      assert_match "Register", shell_output("curl #{addr}/register")
    end
  end
end
