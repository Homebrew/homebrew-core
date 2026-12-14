class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.107.tar.gz"
  sha256 "d3acb2b6232a11804984dc084a5125631aa5b0ff2bdfb41a1ebbb71ea90b4bd7"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2d1ce40ccc774fe2ef8f8baf0b0d791f9fdf9337c7d8f045533f2904eb5574e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9630e9ab85c36a1ebe9d2d69d0796b839a704f76a7b6bdcc03c09d16fee750cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "636ca01e2ccdd1e25bea0ac02f4ea389709a47e475c963d4e0f9d7f08f0ab448"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6f886aec80a3603ffd43d4d023d25302a6aae890f480128153990077910384a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd6febf4ec75ebf88d3a37df02954ddc7af04aff927742d3665d8f6081165c8f"
    sha256 cellar: :any,                 x86_64_linux:      "0c04fb31caa94bd6ae3270dc145af418968d7708d74a7a81617d1cd16212b398"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/goretk/redress/blob/develop/Makefile#L11-L14
    gore_version = File.read(buildpath/"go.mod").scan(%r{goretk/gore v(\S+)}).flatten.first

    ldflags = %W[
      -X main.redressVersion=#{version}
      -X main.goreVersion=#{gore_version}
      -X main.compilerVersion=#{Formula["go"].version}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"redress", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Version:  #{version}", shell_output("#{bin}/redress version")

    test_bin_path = bin/"redress"
    output = shell_output("#{bin}/redress info '#{test_bin_path}'")
    assert_match "Build ID", output
  end
end
