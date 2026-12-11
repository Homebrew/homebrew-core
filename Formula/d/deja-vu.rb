class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.25.5.tar.gz"
  sha256 "61f2694175e3223da0e0c3848057b563de1569eea316c280f4316c59b6e963b4"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "d93ebc04a209d6d05a96d3d883ad952862bbb039c557739ed2ff318d5f72888d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "449c94974094831fffb65f6eba73c6c0c2306a17d1b2324d3ccd5378096cd480"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "449c94974094831fffb65f6eba73c6c0c2306a17d1b2324d3ccd5378096cd480"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "449c94974094831fffb65f6eba73c6c0c2306a17d1b2324d3ccd5378096cd480"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ddb81748c690d3cde985341c608c5e7222b7623a0cd6adc3309dad0e3ef512f8"
    sha256 cellar: :any,                 x86_64_linux:      "e960954dfa8d1649392da04060a6c8533305af85bd8edc032df8513bfd1eecdf"
  end

  depends_on "go" => :build

  conflicts_with "deja", because: "both install `deja` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"deja"), "./cmd/deja"

    generate_completions_from_executable(bin/"deja", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deja version")
    assert_match '"schema_version": 2', shell_output("#{bin}/deja doctor --json --offline")
    assert_match "no matches", shell_output("#{bin}/deja search nothing-is-indexed-here 2>&1")
  end
end
