class Jqp < Formula
  desc "TUI playground to experiment and play with jq"
  homepage "https://github.com/noahgorstein/jqp"
  url "https://github.com/noahgorstein/jqp/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "9867603fa20773b6bc701b15cfd1b1ea984c741151825eb83e8d6778fde6d18a"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "2f1756ade12fc6e6d66eff95a33eb43cc731b14c041dccf2b84768c9d7b86bfb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "091827ac5bd8bf976e2392f16b0f18299f063c04d6c14216a846f31f04860310"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aad8b70dd5386d6cd26c7aed40cafb238ba26175ca3592c0ccc9c29720ff82b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aad8b70dd5386d6cd26c7aed40cafb238ba26175ca3592c0ccc9c29720ff82b1"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "aad8b70dd5386d6cd26c7aed40cafb238ba26175ca3592c0ccc9c29720ff82b1"
    sha256 cellar: :any_skip_relocation, sonoma:            "2a1f293efd1fdbd3ba47f82e3f14a87dbd23c2e06844cf6b856e3ae837bcbea7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "58a43e2ab2c33c66ce1756830fa2f0f871135f216967ce847bccc61517446c09"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3e402ca44a3bcb9ca8ce67ac679b202c548019b7f57042ba153c5a72fed04ab1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"jqp", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jqp --version")

    require "pty"
    output = ""
    PTY.spawn(bin/"jqp") do |r, _w, pid|
      r.each_line { |line| output += line }
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end
    assert_match "Error: please provide an input file", output
  end
end
