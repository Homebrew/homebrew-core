class Ktea < Formula
  desc "Kafka TUI client"
  homepage "https://github.com/jonas-grgt/ktea"
  url "https://github.com/jonas-grgt/ktea/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "abe79f6768fd47fa37be94755d1bccc8fbd4242866300e8dff22098cffc37fdb"
  license "Apache-2.0"
  head "https://github.com/jonas-grgt/ktea.git", branch: "main"

  bottle do
    manifest_sha256 "8e9a074b41f97b3e4bfb7d7e99e6ded248e40a9552153e8b42ac695c59b74e45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0543fc63c85e383068c9fd8a963857669eeb829e8b7b28935958ad5875fc2c48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0543fc63c85e383068c9fd8a963857669eeb829e8b7b28935958ad5875fc2c48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0543fc63c85e383068c9fd8a963857669eeb829e8b7b28935958ad5875fc2c48"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "153ab94dcce248927cb2419e585a5371a2263fad43050bdc57678ca0dc1eceb0"
    sha256 cellar: :any,                 x86_64_linux:      "d3370a38ac3554d83689045787036aba537c96458348c58569163c8fa88cf28e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", tags: "prd"), "./cmd/ktea"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ktea --version")

    require "expect"
    require "io/console"
    require "io/wait"
    require "pty"
    require "timeout"

    config_file = testpath/".config/ktea/config.yaml"
    config_file.dirname.mkpath
    config_file.write "{clusters: [], plainFonts: true, theme: dracula}\n"

    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, bin/"ktea")
    r.winsize = [30, 120]
    r.expect(/Clusters/, 10)
    w.write "\u000c" # Open Settings.
    r.expect(/Themes/, 10)
    w.write "\r" # Open the theme list.
    r.expect(/catppuccin/, 10)
    w.write "\e[H\r" # Apply the first built-in theme.
    Timeout.timeout(10) do
      r.readpartial(4096) until YAML.load_file(config_file)["theme"] == "catppuccin"
      r.read_nonblock(4096) while r.wait_readable(0.1)
    end
    assert_equal({ "clusters" => [], "plainFonts" => true, "theme" => "catppuccin" },
                 YAML.load_file(config_file))
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
