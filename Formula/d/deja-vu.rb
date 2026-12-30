class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "3bb4d628e2ea8ba916f893e89c08c67c887dec68aac18710c592b9410b14741c"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "169cabeb24cd68cd4c600b379bc9b65829a4c656ea5d37b9ffba1d899b22f1ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6540e62eef29d9767974221485d8465cf4834a4f7e1ab7e5a137783b7eddfb87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6540e62eef29d9767974221485d8465cf4834a4f7e1ab7e5a137783b7eddfb87"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6540e62eef29d9767974221485d8465cf4834a4f7e1ab7e5a137783b7eddfb87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2cecc00b6a2f09fdfa352c929c0ca6d3fe6d313a9148eb37ae6f0ee081fa97cd"
    sha256 cellar: :any,                 x86_64_linux:      "38ea0a928fbf739c828e54d443c1abf25c7424dcea82c460b87ac33fa57f1716"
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
