class Rtk < Formula
  desc "CLI proxy to minimize LLM token consumption"
  homepage "https://www.rtk-ai.app/"
  url "https://github.com/rtk-ai/rtk/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "7274c2ba24075b7271c35e959027af6cb9ed36aecaf1ef6adba7ffdae5fe2f91"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/rtk-ai/rtk.git", branch: "develop"

  bottle do
    manifest_sha256 "a25d06a8561a27fd034cba831686300c228a45859d1079f579a0cfc3cc373ea2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89560e59dc5e3ed11a833cca5c2dbe96d13bf8e18f21bd7d649ae908367ec3bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3addee1a08ebfbc30cb8e458262e38f79426144b2dc344cc9982538193da704"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aaeec490c7eb63b1d092bd13ecf65a37ba56ab95281b13a64a424d2bd0b46c06"
    sha256 cellar: :any,                 arm64_linux:       "78cb38fbbf5b003313b5e36537d3d31f1a8dd7b1936649e080de3f7c6b081a32"
    sha256 cellar: :any,                 x86_64_linux:      "ba739dc0e121811d425c42865797c65e44f8054b7a0718094f4dcc674700835c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rtk --version")

    (testpath/"homebrew.txt").write "hello from homebrew\n"
    output = shell_output("#{bin}/rtk ls #{testpath}")
    assert_match "homebrew.txt", output
  end
end
