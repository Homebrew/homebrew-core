class Ktea < Formula
  desc "Kafka TUI client"
  homepage "https://github.com/jonas-grgt/ktea"
  url "https://github.com/jonas-grgt/ktea/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "abe79f6768fd47fa37be94755d1bccc8fbd4242866300e8dff22098cffc37fdb"
  license "Apache-2.0"
  head "https://github.com/jonas-grgt/ktea.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "378e7f78483362fd9a93da586ddb0ec0369c01b24e0d752797bcba839556f3d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "248c8d5bd124b95d23c2958f1c9a82b14b37e0fface1460d7f525a895e022683"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "248c8d5bd124b95d23c2958f1c9a82b14b37e0fface1460d7f525a895e022683"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "248c8d5bd124b95d23c2958f1c9a82b14b37e0fface1460d7f525a895e022683"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0918c17704cf70b5ab124f15987d5a9298c8bda762b59857140e4ce2892b021"
    sha256 cellar: :any,                 x86_64_linux:      "83efe750444b33a6f5c5c126f57f63539896588d6d1a72bc1add7cc7069050c1"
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
