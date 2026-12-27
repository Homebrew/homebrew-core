class Kool < Formula
  desc "Web apps development with containers made easy"
  homepage "https://kool.dev"
  url "https://github.com/kool-dev/kool/archive/refs/tags/3.12.0.tar.gz"
  sha256 "8947120f6efb84becf8463713ddaf24f17faa6f1def11c40a8f463e830d0c13a"
  license "MIT"
  head "https://github.com/kool-dev/kool.git", branch: "main"

  bottle do
    manifest_sha256 "a81b71d3188d4cf716dc18aa9c4ea67b4d6fcd3e30ee7afd0857c23d11d9edb8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3aaa191118a950c01ebb58a0c26526076eaf077354b29fdf2224538a0a92aa29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3aaa191118a950c01ebb58a0c26526076eaf077354b29fdf2224538a0a92aa29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3aaa191118a950c01ebb58a0c26526076eaf077354b29fdf2224538a0a92aa29"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "572b00a6f20d0063e9df5a4f7881cc7cc7e2e4abac681bd1b9b549c49508044b"
    sha256 cellar: :any,                 x86_64_linux:      "42603823587f447320d0eec0a05d51e07dd1c4079183fe991fe803cfb0a345f5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X kool-dev/kool/commands.version=#{version}")

    generate_completions_from_executable(bin/"kool", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kool --version")
    assert_match "docker doesn't seem to be installed", shell_output("#{bin}/kool status 2>&1", 1)
  end
end
