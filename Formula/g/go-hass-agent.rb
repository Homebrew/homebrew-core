class GoHassAgent < Formula
  desc "Native Home Assistant agent for desktop/laptop devices"
  homepage "https://github.com/joshuar/go-hass-agent"
  url "https://github.com/joshuar/go-hass-agent/archive/refs/tags/v14.20.0.tar.gz"
  sha256 "b681e5f93db2a0fb2d5a1234340fa18b5cac137f2465e74cdd82267b18bd2811"
  license "MIT"

  bottle do
    manifest_sha256 "679e81022a2147744664adb9d64f8a2779c12d86cdf36892c5528fcf004d1f1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da680154dafda8af5d23948f353f9726324d50f5b6214c35d36091c59172af35"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6666b50e3b51b6ef551cf00896e1fe4b463fc8def6f8181176e209e1969f00f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6818bdd8eff3e7733c5030200345f4399086ce84ed18204c6dc27dfbac66cfca"
    sha256 cellar: :any,                 arm64_linux:       "946a4f81d7837e9133c333381d4c0167bd4cde386c74ab7747f948fb98bf3c2f"
    sha256 cellar: :any,                 x86_64_linux:      "cc3bf93e8d4a11129d3e1d714a68a89625087cbe98e0b3b5068cb23af012e6e5"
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
