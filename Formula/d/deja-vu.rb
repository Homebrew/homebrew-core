class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.25.4.tar.gz"
  sha256 "4212988e1e9c75e58f6d2dcd3fbb5689fc6d005d33826f6a36d2ca5b80c1d5cc"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "1ce6b6a20636d9e1c426e0f72269bedd650a5a9055d70f22a09561f10042326b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1df8698977e6aba108640deca787365091ce79d7c1c1eae71f79f4f832dd431"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1df8698977e6aba108640deca787365091ce79d7c1c1eae71f79f4f832dd431"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1df8698977e6aba108640deca787365091ce79d7c1c1eae71f79f4f832dd431"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f426e306d4639af1b4688cf23216ee9ae7e8b8cafc610cc369627b3354194c2"
    sha256 cellar: :any,                 x86_64_linux:      "b092404f528f4423217a3c8bc9e9a3bc693249f610aaa90890b4a6dc0bb0b6cf"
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
