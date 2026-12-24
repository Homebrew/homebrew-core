class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.26.3.tar.gz"
  sha256 "727a102d8a20006d72204dd783d15b01f599579cfe9b6bb5db4f61a9350696b4"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "4a91be4d7c3b9665f384bc84baa0b74f7e2d251d94bb615b9cede711931a15ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cea404d8913d50de5a783534b9526603cdb4401f817d95862d720d9db84c03a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cea404d8913d50de5a783534b9526603cdb4401f817d95862d720d9db84c03a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cea404d8913d50de5a783534b9526603cdb4401f817d95862d720d9db84c03a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "618a6b305e6392e5bf1f90451d838c6997aa0f45a8871bd72bcae034421b7fe9"
    sha256 cellar: :any,                 x86_64_linux:      "edd7d28b52d162f018820deb0a64914f2ef3de54caba02253a0fbfb655af0839"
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
